# Idiomatic examples

Larger programs written the way Lume is meant to be written. Each one passes `lume check`, `lume test` and
`lume prove` with every contract and law proven (the two that stand on the server: check and test);
`tests/docs/examples_gate.src` holds them to that.

| File | What it shows |
|---|---|
| `line_server.src` | A TCP line protocol: the protocol is a pure function from a request line to a reply, the socket loop only cuts the stream into lines; a named record type; one real connection on the loopback in a test. |
| `chunk_parser.src` | A binary container read from a byte buffer: no read past the end (a proven bounds function), errors with their offset instead of half results, a writer that is the inverse of the reader. |
| `supervised_workers.src` | Two actors and a supervisor from `use std/actor` (with a selective import): a crash is data, the restart budget is proven arithmetic, a run is deterministic and replayed by a test. |
| `https_server.src` | HTTPS for production with `std/httpd`: the rules are pure functions with contracts, a route only reads and answers, every limit in one record; its tests ask it over TLS. |
| `settings_vault.src` | Settings with types (`std/config`) whose secrets come from a vault (`std/vault`); what is told at the start shows no secret. |
| `backpressure.src` | A source faster than the work (`std/lane`): wait, or leave out and count; a place that is forgotten does not compile. |
| `fuzzed_parser.src` | A reader of outside data held by contracts, tests and `lume fuzz`: an answer or the place and the reason, and a writer that is its inverse. |
| `streaming_chat.src` | A chat in the terminal whose answers are written while they come (`std/evloop`, `std/sse`): the state goes from event to event, a timer shows that it still thinks; a server made by the example answers in the form of the providers. |

Run one: `lume run examples/idiomatic/supervised_workers.src`. Read them with `lume explain <name>` and
`lume exports <file>` at hand.
