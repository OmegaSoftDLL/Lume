# Security notices

Each fault of Lume that could be used against a program or a machine: what it was, which deliveries have it, which one corrects it, and what to do before that.
How to report one, and how long the answer takes: [SECURITY.md](../SECURITY.md). The newest is first; the number is the one of the ledger (docs/47-request-ledger.md).

| Notice | Fault | Has it | Corrected in | Until then |
|---|---|---|---|---|
| LUME-834 | std/pgsql, and the clients of Redis, NATS, AMQP, Kafka and MySQL (std/wire), took a host whose name only begins with `127.` for this computer and spoke without TLS: the password could go in the clear | deliveries 2026.51 to 2026.51.33 | 2026.51.34; public 1.3.0 never had it | write `sslmode=verify-full`, or the TLS option of the client |
| LUME-179 | `os_kill_tree` could end a process that is no child of the program: on Windows any process, on every system one that was given the number of a child already waited for | public 1.2.0 (the number given again); deliveries up to 2026.51.15 | 2026.51.16 and public 1.3.0 | call it only for a child not waited for yet |

A notice is written the day the correction goes out, and its number goes in the text of the version (docs/what-may-break.md or CHANGELOG.md).
A row says "never had it" for a public version only after the source of that version was looked at.
