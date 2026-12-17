# 49. Databases

## PostgreSQL: `use std/pgsql`

The protocol itself, in Lume: nothing to install beside the program. (`std/postgres` is the other way, libpq through the
chameleon.)

```lume
use std/pgsql

let o = pgsql_open(os_getenv("DATABASE_URL"), 10000)
let made = pgsql_exec(o.db, "create table if not exists person(id serial primary key, name text, age int)")
let put = pgsql_query(o.db, "insert into person(name, age) values ($1, $2) returning id", ["Ana", "41"])
let q = pgsql_query(o.db, "select name, age from person where age > $1", ["40"])
print if q.ok == 1 then str(q.rows) else q.err
```

- **Values never enter the SQL text.** `$1 $2` are sent apart. Names of tables and columns that come from outside go
  through `pgsql_ident`.
- **Errors** are answers, not stops: `ok` 0, `err` the server's message, `code` its SQLSTATE (`23505` is a duplicate key).
- **Transactions**: `pgsql_tx(db, fn(d) => ..)` commits when the answer of the body has `ok` 1 and undoes it otherwise. If a
  statement failed and the body went on as if it had not, nothing is committed. Inside another transaction it is a
  savepoint. `pgsql_tx_level(db, "serializable", 5, body)` runs the body again when another transaction got in the way,
  so the body must do nothing outside the database that cannot be done twice.
- **Pool**: `pgsql_pool(url, 8, 10000)`, then `pgsql_with(pool, fn(d) => ..)`. A connection the server closed while idle is
  opened again before it is lent. After `os_fork` (so in the workers of `std/par` too) the child opens its own.
- **Much data**: `pgsql_each` hands over each row as it arrives; `pgsql_copy_rows` puts rows in with COPY.
- **Notifications**: `pgsql_listen`, then `pgsql_wait(db, ms)`; with an event loop, `pgsql_fd(db)` in `epoll_add`.
- **Time**: `ms` is the longest silence accepted. When it passes, the server is asked to stop the statement and the
  connection is closed, because the answer could still come and be taken for the one of the next statement.

Security: see the header of `compiler/stage1/pgsql.src`. In short, `sslmode=require` here means what `verify-full` means in
libpq. A server with a certificate of a private authority (Amazon RDS, a company's own) needs `sslrootcert=FILE`.

Tests: `compiler/stage1/pgsql_ok.src`, with the servers named by LUME_TEST_PGSQL and, for connections that must be
refused, LUME_TEST_PGSQL_REFUSED.

## Migrations: `lume db`

```
export DATABASE_URL=postgres://user:password@host/name
lume db new person          # migrations/0001_person.sql
lume db check               # up, down, up: does `down` bring the schema back? Nothing stays
lume db up
lume db status
lume db down
```

```sql
-- up
create table person (id serial primary key, name text not null);
-- down
drop table person;
```

- A file that has no way back says `-- down: none`. A file that says nothing is refused.
- Each file and its record (table `lume_migrations`) are one transaction, so a file may not hold `commit` or `rollback`. What
  PostgreSQL refuses inside a transaction (`create index concurrently`) goes in a file of one statement that starts with
  `-- up: no transaction`. If such a file fails half way, nothing undoes it.
- Programs that start together wait for one another (a lock of the server); each file is applied once. The lock belongs to the
  session, so do not point DATABASE_URL at a pooler in transaction mode.
- A file that changed after it was applied, and one that comes before another already applied, are refused.
- `down` uses the text kept in the database when the file was applied. An older version of the program can therefore be put
  back after `lume db down` ran with the newer one.
- `check` compares schemas, tables, columns, constraints, indexes, views, sequences, triggers, policies, functions, types,
  extensions, permissions and comments of tables. It does not compare the rows: a `down` that brings a column back does not
  bring its values back. It takes the same locks as the migration, so run it on a copy and not on the database in use.
- From a program: `pgschema_up(db, "migrations", 0)` when it starts.

## Queries checked before the program runs: `lume db queries`

Each text given to `pgsql_query`, `pgsql_query_typed`, `pgsql_query_args`, `pgsql_prepared`, `pgsql_each`, `pgsql_many`,
`pgsql_copy_out` or `pgsql_exec` in the sources goes to the server, which says whether it understands it; the statement does
not run. The migrations not applied yet are applied first and undone after. The check finds tables and columns that do not
exist, syntax errors, a wrong number of values, and values whose type cannot go in their place. A text with a hole or joined
with a name is known only while the program runs: it is listed as `not checked`, and so is what changes the schema.
