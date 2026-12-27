# 49. Databases

## PostgreSQL: `use std/pgsql`

The protocol itself, in Lume: nothing to install beside the program. (`std/postgres` is the other way, libpq through the
chameleon.)

```lume
use std/pgsql

let o = pgsql_open(os_getenv("DATABASE_URL"), 10000)
let made = pgsql_exec(o.db, "create table if not exists person(id serial primary key, name text, age int)")
let put = pgsql_query(o.db, "insert into person(name, age) values ($1, $2) returning id", ["Ana", 41])
let q = pgsql_query(o.db, "select name, age from person where age > $1", [40])
print if q.ok == 1 then str(q.rows) else q.err
```

- **A value goes as what it is**: `["Ana", 41, true, None, 2.5, buf]` are a text, an integer, a bool, NULL, a number and bytes (std/dbvalue; the
  same in `sqlite`, `mysql`, `duckdb` and `postgres`). A number written as a text stays a text: PostgreSQL reads it from its place, SQLite compares it
  as a text, and there no number is greater than a text. `pgsql_int` and the like say a type by name.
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

## MySQL: `use std/mysql`

The protocol of MySQL in Lume, with no libmysqlclient, for MySQL, MariaDB and Percona Server. The calls are those of `pgsql`, with `?` for a
value.

```lume
use std/mysql

fn pay(db) =
    let a = mysql_query(db, "update accounts set cents = cents - ? where id = ?", [500, 1]) in
    let b = mysql_query(db, "update accounts set cents = cents + ? where id = ?", [500, 2]) in
    {ok: if a.changed == 1 and b.changed == 1 then 1 else 0, err: a.err + b.err}
fn main_() =
    let o = mysql_open("mysql://root@localhost/shop", 10000) in
    if o.ok != 1 then o.err
    else let t = mysql_tx(o.db, pay) in if t.ok == 1 then "paid" else t.err
print main_()
```

- The address is `mysql://user:password@host:3306/shop`, `mysqls://` with TLS 1.3, or `mysql://user@/run/mysqld/mysqld.sock?db=shop`. Another
  computer needs TLS; `?tls=off` gives it up on purpose, `?roots=FILE` names a private authority.
- The text of a statement and its values travel apart. `mysql_query` gives strings (NULL is `""`), `mysql_query_typed` cells `{t, v}`,
  `mysql_query_args` takes typed values; `LIMIT ?` wants a number, not a text. `mysql_each` reads an answer larger than memory row by row.
- An UPDATE counts the rows it found, also those that had the value already.
- CREATE, ALTER, DROP and the like end a transaction in MySQL, and so does a deadlock. What the body of `mysql_tx` does after that is refused,
  and the answer says why. `mysql_tx_level(db, level, tries, body)` runs it again after a deadlock or a wait for a lock that ended.
- `mysql_many` sends a statement for each row, in one transaction. For many rows, one INSERT with many `(?, ?)` is faster.
- The server cannot ask this client for a file (LOAD DATA LOCAL is refused), and gets the password whole only under TLS or a unix socket.

Run on 2026-12-17 with MySQL 8.4.13 on Linux: `mysql_ok.src`, 19 tests (every type, the three ways to log in, TLS 1.3, a deadlock between two
programs, a statement cut short, 19 MB in one value). On 2026-12-24 from Windows, against the same server on another
system: 18 tests, without TLS and the unix socket. **Not run:** MariaDB and Percona, a real server from macOS.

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
- Migrations held by the program instead of a folder: a list of `{name, text}` (names ending `.sql`, in the order of their
  names), given to `pgschema_from(files)`, `pgschema_up_from(db, files, limit)` and `pgschema_check_from(db, files)`. The rules
  are the same as for files: the text is kept in the database, a changed text is refused. `examples/apps/saas/schema.src`
  holds its migrations this way, so the program carries them and the repository holds no `.sql` file.

## Queries checked before the program runs: `lume db queries`

Each text given to `pgsql_query`, `pgsql_query_typed`, `pgsql_query_args`, `pgsql_prepared`, `pgsql_each`, `pgsql_many`,
`pgsql_copy_out` or `pgsql_exec` in the sources goes to the server, which says whether it understands it; the statement does
not run. The migrations not applied yet are applied first and undone after. The check finds tables and columns that do not
exist, syntax errors, a wrong number of values, and values whose type cannot go in their place. A text with a hole or joined
with a name is known only while the program runs: it is listed as `not checked`, and so is what changes the schema.

## A table in a file: `use std/persist`

```lume
use std/persist

let columns = [{name: "id", type: "int"}, {name: "name", type: "str"}, {name: "amount", type: "decimal"}]
let t = persist_table("accounts.tbl", columns, 1)          # the first column is the key
let a = persist_set(t, ["1", "Ana", "100.00"])
let b = persist_change(a, fn(d) => persist_put(persist_put(d, ["1", "Ana", "70.00"]), ["2", "Bia", "30.00"]))
print if b.ok == 1 then str(persist_rows(b)) else b.err
```

- A change is on the disk when the function returns, whole; a machine that stops in the middle leaves the table as it was
  before the change.
- Several programs may use the file. Inside `persist_change` no other one writes, so a value read there and written back is
  not lost. Outside it, `persist_refresh(t)` brings what others wrote.
- `persist_to_table(t)` gives the rows to `std/table`: filters, groups, joins, sums, CSV.
- A file damaged by the disk is refused with the place of the damage, never read in part. `persist_repair(path)` cuts it there
  and keeps the whole file as `path.damaged`.

### Which one, and both together

| | `std/persist` | PostgreSQL |
|---|---|---|
| Needs | nothing but the program | a server |
| Size | what fits in memory; each opening reads the file | any |
| Who writes | programs of one computer, one at a time | many computers at once |
| Queries | in the program, over the rows | SQL, indexes |
| Good for | settings, state, a queue, the data of one shop or one desktop program | the data a company shares |

They work together when the program must go on without the network: what happens is written in the file first, and goes to
PostgreSQL when it answers. `examples/data/offline_orders.lume` does that. Three rules make it safe: the key is made on the
computer, the insert says `on conflict (id) do nothing`, and a row leaves the file only after the server has committed it.
Do not put the file on a network folder: the lock and the flush are only certain on a disk of the computer.

## Many customers in one database: `use std/pgtenant`

Each table has a column with the customer (tenant) of the row, and the server compares it with the tenant of the transaction.
A `where` that somebody forgot shows nothing of another customer.

```sql
-- up                                  what pgtenant_sql("invoice", "tenant_id", "uuid", "shop_app") writes, after the table itself
create table invoice (tenant_id uuid not null, id bigint not null, total numeric(12, 2), primary key (tenant_id, id));
alter table "invoice" enable row level security;
alter table "invoice" force row level security;
create policy lume_tenant on "invoice" using ("tenant_id" = nullif(current_setting('lume.tenant', true), '')::uuid)
    with check ("tenant_id" = nullif(current_setting('lume.tenant', true), '')::uuid);
revoke all on "invoice" from "shop_app";
grant select, insert, update, delete on "invoice" to "shop_app";
```

```lume
let r = pgtenant_run(db, tenant, fn(d) =>
    let q = pgsql_query(d, "select id, total from invoice", Nil) in {ok: q.ok, rows: q.rows})
```

Two roles: one owns the tables and runs `lume db up`; the program uses another one, which owns nothing. Then, with
DATABASE_URL naming the role of the program:

```
lume db tenants --shared=country,plan
```

It ends with status 0 only when nothing the role can reach goes around the policies. The header of
`compiler/stage1/pgtenant.src` lists each condition; what it takes for granted is PostgreSQL itself, and that the program sets
the tenant only with `pgtenant_run`. Run it in the tests of the program after the migrations. `note:` lines tell of unique
values without the tenant in them: they show no row, but the error of a repeated value says that some customer has it.

The tenant comes from the session of the user, checked by the program, never from a field of the request.
