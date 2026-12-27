# 56. Redis, NATS, RabbitMQ and Kafka

Four clients written in Lume, with no library of another language: `use std/redis`, `std/nats`, `std/amqp`, `std/kafka`. The head of
each source lists every call. They share `std/wire`, a connection read by lengths or by lines, which serves to write the client of
another protocol.

| Need | Module |
|---|---|
| cache, counters, sessions and a lock shared by machines; messages that may be lost | `redis` |
| messages and questions between services; streams that stay on disk (JetStream) | `nats` |
| a queue of work, with routes, retries and dead letters | `amqp` (RabbitMQ) |
| a record of events that many groups read, each at its own pace | `kafka` |
| the same needs with the PostgreSQL that is there already | `pgshare`, `jobs` ([docs/55](55-jobs-schedules-actors.md)) |

## What is the same in the four

- The address is a text: `redis://`, `nats://`, `amqp://`, `kafka://`, and `rediss://`, `tls://`, `amqps://`, `kafkas://` with TLS 1.3.
  Another computer needs TLS; `?tls=off` in the address gives it up on purpose. `?roots=FILE` names a private authority.
- Every call answers `ok` and `err`, and none waits for ever: the second argument of `_open` is the longest silence accepted, in
  milliseconds. After an answer that cannot be read, the connection is over, and `_open` (or `_reopen`) makes another.
- `ok` of a publication means that the server has the message and keeps it (`nats_put`, `amqp_publish`, `kafka_send`). When the connection
  falls before the answer, the error says that the message **may have been kept**.
- A message is given again when the program ends before it says that the work is done. The work must bear it.
- A connection belongs to the process that opened it. A process made with `os_fork` opens its own.

## Examples

```lume
use std/amqp

fn work(c) =
    let w = amqp_wait(c, 5000) in
    if w.ok != 1 then w.err else done(c, w.got)
fn done(c, ms) = match ms
    Nil        => work(c)
    Cons(m, t) => let z = os_fd_write(1, m.data + "\n") in let a = amqp_ack(c, m) in done(c, t)

fn main_() =
    let o = amqp_open("amqp://guest:guest@127.0.0.1", 10000) in
    let q = amqp_queue(o.c, "orders") in
    let p = amqp_publish(o.c, "", "orders", "order 1") in
    let s = amqp_consume(o.c, "orders", 20) in
    if o.ok != 1 then o.err else work(o.c)
print main_()
```

```lume
use std/kafka

fn read_(g) =
    let r = kafka_poll(g, 5000) in
    if r.ok != 1 then r.err
    else
        let n = show(r.got) in
        let c = kafka_commit(g) in
        read_(g)
fn show(ms) = match ms
    Nil        => 0
    Cons(m, t) => let z = os_fd_write(1, m.key + " " + m.value + "\n") in show(t)

fn main_() =
    let o = kafka_open("kafka://127.0.0.1:9092", 10000) in
    let t = kafka_topic(o.k, "events", 6, 1) in
    let s = kafka_send(o.k, "events", "client 7", "entered") in
    let g = kafka_join(o.k, "report", ["events"], "first") in
    if g.ok != 1 then g.err else read_(g.g)
print main_()
```

## What was run (2026-12-17, Linux)

| Module | Server | Tests |
|---|---|---|
| `redis` | Redis 8.0.5 | `redis_ok.src` 15: eight programs under one lock, a cache that one of six fills |
| `nats` | nats-server 2.15.4 | `nats_ok.src` 16: streams after the server is killed, TLS, passwords, keys, the JWT of a user |
| `amqp` | RabbitMQ 4.0.5 | `amqp_ok.src` 15: refusals, dead letters, a worker that ends in the middle, 5000 messages |
| `kafka` | Kafka 4.4.0, one server | `kafka_ok.src` 18: passwords, a group whose program is killed, the compressions written by the programs of Kafka |

On Windows: the tests that make their own server pass for `redis` and `nats`. **Not run yet:** the real servers from Windows, anything on
macOS, TLS with real Redis, RabbitMQ and Kafka, and a Kafka of several servers that loses one.

## What they do not do

Redis Cluster and Sentinel; NATS key-value and object stores; transactions of AMQP and its plugins of streams; writing in a Kafka
transaction (what others write in one is read correctly), and the new kind of group of Kafka 4.
