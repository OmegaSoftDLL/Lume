# 55. Jobs, schedules, actors and supervised processes

The work a program does later is kept in PostgreSQL. Any number of programs on any number of machines share it, and one that dies loses
nothing. `jobs_sql()` is the text of the tables, for a migration ([docs/49](49-databases.md)).

```
use std/jobs
use std/pgsql

fn mail(db, j) = let r = send(j.body) in if r.ok == 1 then jobs_ok() else jobs_fail(r.err)
fn close_day(db, j) = jobs_once(db, j, fn(d) => let q = pgsql_query(d, "insert into day_total select ..", Nil) in if q.ok == 1 then jobs_ok() else jobs_fail(q.err))
fn cart(d, m) = jobs_state(m.state + m.body + ";")

print jobs_run({jobs_options(os_getenv("DATABASE_URL")) with workers: 8},
    [jobs_on("mail", mail), jobs_on("close_day", close_day), jobs_at("close_day", "5 0 * * *", "America/Sao_Paulo", ""), jobs_actor("cart", cart)])
```

Another program, for instance the web server, asks for work with `jobs_put(db, jobs_new("mail", address))`. Inside `pgsql_tx` the job is
part of the transaction: when the order is undone, so is its mail.

## What is promised

| | |
|---|---|
| a job | runs **at least once**. When its process or its machine dies in the middle, it runs again, so a handler that writes outside of the database must bear being repeated |
| a job closed with `jobs_once` | counts **exactly once** for what it writes in this same database: the work and the end of the job are one transaction |
| a message to an actor | the same, exactly once for its state, for what it writes with `d` and for the messages it sends with `d`; one at a time for each key, in the order they came |
| a schedule | puts one job for each time, however many machines run it. After an outage only the last time that was missed is done. The first time a schedule is seen nothing is made up for the past |

All times are those of the database, never of the machine of a worker. A job is of a worker for a lease (60 s), which the first process keeps
making longer while the worker lives. Each attempt has a number, and only who has that number can close the job: a worker that comes back
after its job was given to another changes nothing. When a worker dies and its service lives, the job is free at once, not after the lease.

A job that fails is tried again after 5, 10, 20 .. seconds, an hour at most. After its last attempt it is dead: `jobs_dead` shows it with
its error and `jobs_again` puts it back. `limit` stops a job that takes too long.

An actor's handler runs inside a transaction: keep it short, and leave slow work to a job.

## Schedules

`std/cron` has the five fields of cron, in a zone of `std/tz`. On the day the clocks change, a job at a fixed hour runs once: at the first of
two equal times, and right after the jump when its time was jumped over. On Windows there are no zone files: set `TZDIR`, or give the rule
(`"<-03>3"`).

## Processes that are started again

```
use std/supervise
print supervise_run(supervise_options(), [supervise_child("web", fn(u) => httpd_run(opts, app)), supervise_child("jobs", fn(u) => jobs_run(work, handlers))])
```

Each child is a process. One that ends is started again, alone or with those that depend on it (`strategy`). When too many end in a short
time, all are stopped and the program says why, for who started it to decide. SIGTERM and Ctrl-C reach all of them, the last one first.

## What several machines share

```
use std/pgshare
let l = pgshare_lock(db, "import", 60) in if l.got == 1 then import(l.token) else 0
let page = pgshare_fetch(db, "front page", 30, fn(d) => {ok: 1, value: draw(d), err: ""})
let n = (pgshare_count(db, "login " + address, 1, 60)).n
let s = {session_new("shop", keys) with store: [pgshare_sessions(pgsql_pool(address, 4, 5000))]}
```

`pgshare_sql()` is the text of the tables. A lock has an end: a program that stops for longer than its time may go on without knowing that the
lock is of another. Its `token` grows at each change of hands, so send it with each write and refuse a smaller one. `pgshare_alone` needs no
time: it holds for one transaction. `pgshare_fetch` makes a missing value once, and who asks meanwhile waits for it. The cache is an unlogged
table: it is empty after a crash of the server. The sessions and the locks are not lost.

## What was run

`jobs_ok.src` against PostgreSQL 18 on Linux: 300 jobs and eight workers in two services, each job once; a service killed in the middle of a
job; a worker that closes too late; three programs racing for the same schedule; sixty messages to five actors with a failure and a crash
among them; two actors that write to each other while both work. On Windows, against PostgreSQL too, the first twelve tests passed; the test of a
service whose supervisor is killed counted a worker of another test there, was corrected, and passed on Linux; on Windows the same end was
run without a database (`supervise.src`).

`pgshare_ok.src`, on Linux and on Windows: four programs that add to one number under the lock, a lock taken after its end, six programs that
want the same value, two hundred additions from four programs, a login read by another process. Nine protections were removed one by one and
the tests failed each time.
