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
