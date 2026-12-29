# Examples

## Official examples (checked on every release)

- `topics/` -- one `.src` file per topic, each runs with `lume test examples/topics/NAME.src`: `01_basics`,
  `02_lists`, `03_records`, `04_types`, `05_strings`, `06_contracts` (also `lume prove`), `07_buffers`, `08_floats`,
  `09_modules`, `10_files`, `11_xml`, `12_plugins` (WebAssembly modules of others, with limits).
- `library/` -- one small program for each module of the library (`lume run examples/library/NAME.src`): what it prints is at its end, after `# prints:`, and the
  release is refused when it prints another thing. One that needs a server, a screen or another system says so in a line `# needs:`. `lume explain NAME` shows it.
- `data/` -- a table in a file beside PostgreSQL (`lume run examples/data/offline_orders.lume`): orders wait on the shop's computer
  and arrive at the server once.
- `parallel/` -- a picture is taken while the one before it is worked on in another processor (`use std/lane`)
- `web/` -- applications in a page (`lume serve examples/web/counter.lume`): counter, table, login with its server, and a
  remote screen; `scripts/web_selftest.src` tries them in real browsers (`lume manual web`).
- `web/saml_server.lume` -- a server where people log in with the identity provider of their company (SAML 2.0), and leave there too (single logout).
- `diagnostics/` -- for each diagnostic code, `CODE_name.bad` is a program that gives it (its second line names the
  command) and `CODE_name.fixed.src` is the corrected program.

`tests/docs/examples_gate.src` runs both in the test battery: a topic that stops passing, a diagnostic that changes
code or a fixed program that fails blocks the release.

## Older examples

| File | Stage | Shows |
|---|---|---|
| `01_hello.lume` | 0 | script mode, interpolation |
| `02_basics.lume` | 0 | bindings, loops, `if` expressions |
| `03_records_enums.lume` | 0 | records, enums with payloads, `match`, UFCS |
| `04_errors_optionals.lume` | 0 | error sets, `fail`, `?`, `catch`, `T?`, `??`, `?.` |
| `05_collections_closures.lume` | 0 | lists/maps/sets, comprehensions, closures, `|>` |
| `06_traits_generics.lume` | 0/1 | traits, defaults, generics with bounds, `dyn` |
| `07_contracts_defer.lume` | 0 | `requires/ensures/invariant`, range types, `decimal`, `defer`, `assert` |
| `08_shell_script.lume` | 1 | `std.sh` as a Bash replacement |
| `09_stdlib.lume` | 0 | standard library: strings, lists, maps, math, higher-order functions |
| `apps/inventory/` | 2 | **Stage 2 capstone app**: multi-module inventory, invoicing & reports (`use`, `decimal`, `table`, `query`, `comptime`, hygienic macros, `lume.toml`/`lume.lock`, `lume test`) |
| `apps/p0_tenant_ledger/` | P0 | Bounded real HTTP/1.1 multi-tenant ledger with WAL persistence and independent adversarial client tests |
| `apps/p0_rtc_kernel/` | P0 | Freestanding x86-64 CMOS RTC driver executed against two QEMU hardware clocks |
| `future/10_data_query.lume` | 2 | `table`, `index`, `query`, `persist` |
| `future/11_concurrency.lume` | 3 | `scope`, `spawn`, channels, `select`, `par for` |
| `future/12_model_training.lume` | 4 | `model`, `tensor` shapes, `grad` |
| `future/13_llm_agent.lume` | 4 | `extern llm fn`, typed tools, table memory, supervisor |
| `future/14_kernel_freestanding.lume` | 5 | `@mmio`, `@bits`, `interrupt`/`realtime`, capabilities |
| `future/15_multi_agent.lume` | 3/4 | many agents running at once: supervisor, workers, channels, typed `llm fn` |

Stage-0 examples are also conformance tests: `tests/conformance/stage0/` holds each with its
expected output.
