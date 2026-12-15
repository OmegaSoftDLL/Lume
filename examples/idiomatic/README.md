# Idiomatic examples

Larger programs written the way Lume is meant to be written. Each one passes `lume check`, `lume test` and
`lume prove` with every contract and law proven; `tests/docs/examples_gate.src` holds them to that.

| File | What it shows |
|---|---|
| `line_server.src` | A TCP line protocol: the protocol is a pure function from a request line to a reply, the socket loop only cuts the stream into lines; a named record type; one real connection on the loopback in a test. |
| `chunk_parser.src` | A binary container read from a byte buffer: no read past the end (a proven bounds function), errors with their offset instead of half results, a writer that is the inverse of the reader. |
| `supervised_workers.src` | Two actors and a supervisor from `use std/actor` (with a selective import): a crash is data, the restart budget is proven arithmetic, a run is deterministic and replayed by a test. |

Run one: `lume run examples/idiomatic/supervised_workers.src`. Read them with `lume explain <name>` and
`lume exports <file>` at hand.
