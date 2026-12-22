# 47. Request ledger

Every open or delivered request on the language, in one numbered list. Rules: a request that arrives gets a number the
same day; a number is never reused or removed; an item is `done` only when it ran on a real machine, and the line says
where; what was not run says so. Sources: the 61-item list of 2026-12-14 (items 1 to 61, same numbers) and the LumeDesk
requests 73 and 78 to 86.

Status: `done`, `part` (some of it delivered, the rest is named), `open`, `outside` (needs hardware, a server, a machine or a
decision that is not in the repository), `confirm` (believed delivered, to be checked again before it is closed).

Order of work: 62 to 69 (errors the check lets through, places of errors, deliveries), 70 to 76 (the same cache in test and
verify), 125 to 127 (the web target), then the rest by impact.

## A. Validation

| N | Item | Status |
|---|---|---|
| 1 | The battery on the Acer | part: 439 passed, 0 failed on 9e023d32 (2026-12-17), every extra with exit status 0; to run again on every delivered version |
| 2 | The test universe on the Mac | done: 175 files clean on db16c1c2 |
| 3 | PostgreSQL client library on Linux and Windows | done: PostgreSQL 18.7 on the Acer, Linux (`postgres_ok.src` 25/0) and Windows (`db_windows_ok.src`) |
| 4 | DuckDB on Linux and Windows | done: DuckDB 2.0.1 on the Acer, Linux (`duckdb_ok.src` 20/0) and Windows (`db_windows_ok.src`) |
| 5 | Go session on Linux and Windows | done on Linux (the Acer, Go 1.26) and macOS; on Windows no machine has Go |
| 6 | F#, Octave, MATLAB, Swift through the isolated door | done on the Mac: F# (.NET 10.0.405), Octave 10.3 (`matlab` is the same program), Swift 6.2.4; `lchameleon.src` 135/0 |
| 7 | Every installed language on the Acer | done: lchameleon 135/0 |
| 8 | Windows Hello, WebAuthn prompt, XInput pad, Wintun adapter, elevated NRPT | outside: hardware or an elevated session |
| 9 | Check of the large LumeDesk modules | done: the developer checks the whole application |

## B. Chameleon

| N | Item | Status |
|---|---|---|
| 10 | In-process hosts (CPython, JNI, N-API, .NET) | done |
| 11 | `lume bind` from a C header or an export table | done: `lbind.src` 17/0 and the modules of `lume adapt` built and called on the Acer (`adapt_ok.src`) |
| 12 | The nine ecosystems of manual 6.2.1 | done: nothing invented, each flag is its check |
| 13 | Virtual game pad (requests 68, 71) | outside: no pad to test; ViGEmBus is the owner's decision |
| 14 | USB redirection | outside: third-party driver, the owner's decision |
| 15 | A Lume library called by C never collects memory | done: `gc_library()`; `use std/napi` calls it |
| 16 | gRPC compression, bidirectional streaming, server | done: `grpc_stream_*` (both sides speak when they want) and the server `grpcd` (2026-12-19), compression before |

## C. Compiler and language

| N | Item | Status |
|---|---|---|
| 17 | Capitalized local or parameter | done: P0002, R0206 |
| 18 | Builtin names as function names | done |
| 19 | Clash with a runtime routine | done: R0201 at build; `check` does not link and is silent |
| 20 | `@capability` with comptime `embed` scoped by reach | done (2026-12-19): the line of an imported module is its own (lmod `cap_*`); devloop_selftest `dv_caps` |
| 21 | Line at column 0 inside a function accepted in silence | open: needs the exact repro |
| 22 | `buf_addr(f(...))` in an argument list | done: R0207 |
| 23 | `priv` renaming inside comments | done |
| 24 | Column of an error after a qualified call | done |
| 25 | `lume run --profile` | done |
| 26 | `for i in 0..n` sugar | done (2026-12-19): parsefor, `frl_*` (04_parser_decls); tests/runtime/for_loop_ok.src |
| 27 | Logical shift right | done: `std/bits` |
| 28 | Named arguments, early return, errors that name the fix, every exit with its cause, `check --changed` | part: the last two done |

## D. Prover and scale

| N | Item | Status |
|---|---|---|
| 29 | Analysis cache for check and verify | part: check by difference delivered; prove, certify and test open (71 to 73) |
| 30 | Linear lists in the prover | open |
| 31 | Wider decidable fragment | open |
| 32 | Proof-carrying binaries, next slices | part: build, verify and rebuild done |

## E. Performance

| N | Item | Status |
|---|---|---|
| 33 | `bn_modexp` over buffers | done 2026-12-17: the product of Montgomery is a runtime routine (`crypto_mont_mul`, constant time), `bn_mod` and P-384 work on buffers, P-256 of certificates goes to `crypto_p256_verify`. On the Acer: an RSA-2048 signature checked in 160 ms, now under 10; P-384 112 ms, now 16; a TLS connection to a P-256 certificate 709 ms, now 26 (with the profiler on) |
| 34 | P-256 field multiplication allocates per limb | done 2026-12-17: the curve is a runtime routine (`rt/rt_p256.src`) on ten limbs in memory, nothing allocated per limb, constant time; a signature 31 ms -> 1.5 ms |
| 35 | Hot builtins at 1.5x of the assembly | open |
| 36 | Collection floor and its limit by the environment | done: `LUME_GC_HEADROOM` |
| 37 | SIMD and unboxed loops | open |
| 38 | lasm peak memory | done 2026-12-19: a quarter of it (the compiler 1612 to 394 MB, a server 630 to 123 MB), twice as fast |
| 39 | epoll on Windows polls | done for sockets 2026-12-17: one `WSAPoll` for all of them, which waits; a wait that has a pipe in it still looks every 0.2 ms |

## F. Runtime and Windows

| N | Item | Status |
|---|---|---|
| 40 | Stack intrinsics for `ctfail`, `__lume_try_*`, `__rt_die*` | done: `frame_ptr` and `long_jump` of the raw language; all of them, and since 2026-12-19 the fault handler, are in `compiler/stage1/rt/rt_fail.src` |
| 41 | Value-model builtins and `printval` / `showval` in Lume | done: all of them in `compiler/stage1/rt/rt_text.src`. Left as assembly on purpose: the converters of a value word that take and answer it in `%rax` (`__rt_uint`, `__rt_cond`, `__rt_isstr` ..: no calling convention of Lume; `lume tv-rt` proves them), and `mkarray` / `lset`, which only the Stage-0 generator calls |
| 42 | `fs_is_private` on a service file | done |
| 43 | `pty_spawn_as` on Windows | done: refuses instead of running as the caller |
| 44 | UDP `::ffff` on Windows | done 2026-12-17: a `::` socket sends to an IPv4 address written either way (`netctl_ok.src`) |
| 45 | Viewer window stops during a drag | part (2026-12-19; a real mouse was not tried): `win_window_live_move(hwnd, 1)` in `winsys`; the steps are tested on a real window with given pointer positions, the hand on a real mouse was not tried |
| 46 | `lume` in Git Bash falls to Stage-0 | done: the script refuses; the developer's version is older |
| 47 | Doc 42 section 9, items 4 and 8 to 12 | part |
| 48 | Library output and io_uring with mapped rings | part |
| 49 | Older LumeDesk items: UDP multicast, sysinfo, 14, 15, 23 | done, 2026-12-19: multicast (`net_udp_group`); the others were delivered in November (14: `win_notify`, 15: icon and manifest, 23: workers that end with their parent, `std/sysinfo`) |

## G. macOS and other targets

| N | Item | Status |
|---|---|---|
| 50 | Swift import through a generated shim | done: run on the Mac; it wrote nothing for most libraries before |
| 51 | Mach-O, cocoa, Darwin layer, Apple Silicon, universal binary | part: Intel done; Apple Silicon open |
| 52 | Battery, universe and performance on macOS | part: universe and benchmark done |
| 53 | Complete runtime on aarch64, riscv64, wasm, bare metal, GPU | open (wasm: 125) |

## H. Depth and house rules

| N | Item | Status |
|---|---|---|
| 54 | 39 model-only and 10 mixed domains into real computation | open |
| 55 | Gate: the documentation cannot claim what the code does not do | part (2026-12-19): `tests/docs/claims_gate.src`, in the battery: every command, function, module, variable, code and file named in the 23 documents in use is there (and `lume channel add` refuses a version that lost one); the examples of the reference are run since before. What a sentence says in words is still read by a person |
| 56 | False claims of the plan, section 6: build what is missing | open |
| 57 | `.lume` extension everywhere; a `.src` file must not exist in Lume (owner, golden rule of 2026-12-09, said again 2026-12-21) | part: the driver takes `.lume` first and `.src` still (1b99fd1c). On 2026-12-21 the repository has 1282 `.src` files and 190 `.lume`. Next item after the memory work is joined, because it renames the files that every branch of that work changes. Steps in section Y.4 |
| 58 | Development scripts in Lume | open |
| 59 | Orphan lcaas processes | done: confirmed by the developer |
| 60 | `unix_ms` in `term_bcast.src` | done: confirmed by the developer |
| 61 | Wintun on a real adapter | outside |

## I. Errors the check lets through, places, deliveries (requests 84, 85, 86)

| N | Item | Status |
|---|---|---|
| 62 | 85: operators on types known without annotation (literals, builtins, function results) | done: T0604, seven cases in `scripts/locate_selftest.src`; 1191 repository sources checked on the Acer, none newly refused |
| 63 | 85: optional warning where the check could not decide (`any`) | done (2026-12-19): `lume check --undecided FILE`, [W0007] with file, line and column; devloop_selftest `dv_undecided` |
| 64 | 86: V0001 in the file of the function | done: `scripts/locate_selftest.src`; the six T2001 of parameters declared `any` beside it are gone (2026-12-17) |
| 65 | 86: false C1001 of `embed` beside a real error | done: `scripts/locate_selftest.src` |
| 66 | 84: certify refuses `hi * 2147483648 + lo` | done: coefficients up to 10^15; the false variant stays refused |
| 67 | Warn before an installation, never in the middle of a run | done (2026-12-19): `inuse.src`; the installer names the commands that run from the folder, waits for them (600 s) and changes nothing when they do not end; a command started meanwhile waits (`inuse_ok.src`) |
| 68 | Every delivery says whether the 439 tests ran, and the result | part: ad09a544, delivered 2026-12-17: not finished when it was installed; the last one that ran whole is b8fdad54, 439 passed, 0 failed, plus the chameleon extras. Every delivery has to repeat it |
| 69 | Previous version installable side by side, and how to go back in the three folders | part: the install keeps the whole previous version runnable in `<folder>/previous` |

## J. Cycle time (requests 79, 82 section 1, and the measurements)

| N | Item | Status |
|---|---|---|
| 70 | `lume test --timings`: compiling apart from running | done: "tests run (the program itself)" |
| 71 | Reuse of unchanged imported modules between the files of one run, in test and verify | done: 21 real modules on the Acer 408 s -> 141 s, 21 passed with both (`scripts/testonce_selftest.src`); each file still compiles its imports: 72 |
| 72 | Tests of several files in one executable | done (2026-12-19): `lume test --together` (`ltg_*`); devloop_selftest `dv_together` |
| 73 | Per-function cache in prove and certify | part: in verify, prove uses the answer of check; certify generates no code any more, but proves the whole program |
| 74 | Memory per file in verify, so that `--jobs` helps; which phase uses most | open |
| 75 | verify proportional to the change | open |
| 76 | Check after a leaf change under 5 s, cold under 60 s | part: cold 33.6 s; leaf 9 to 17 s |
| 77 | An edit taken back keeps the shortcut | done: two states kept; `scripts/check_delta_selftest.src` |
| 78 | Phases of `--timings` add up to the total | done: the last line gives the whole command and the rest no phase accounts for |
| 79 | A broken contract in one function should not redo everything | done: a body in the first column was taken for a declaration; `--timings` gives the reason when everything is checked |
| 80 | Incremental build under 15 s: object cache per module in lumec and lasm | open |
| 81 | Resident checker (server mode) | open: `--watch` exists |
| 82 | Compiler memory of 2 to 4 GB | part: lasm done (38); lumec and lcaas open |
| 83 | Hot reload of a server | done, 2026-12-19: `next` in `std/httpd` (docs/51), HTTP/3 too (`httpd3_road.src`, with OpenSSL on Windows and Linux), and `lume run --watch`, no request lost under load on Windows, Linux and macOS, `scripts/httpd_next_selftest.src`, `scripts/runwatch_selftest.src` |

## K. Generated code (requests 80, 82 section 2)

| N | Item | Status |
|---|---|---|
| 84 | Registers in hot loops | part: first step done |
| 85 | Bounds and overflow checks removed where a proof covers them | open |
| 86 | Inlining and specialization of higher-order functions | part: small calls are inlined |
| 87 | SIMD for copy, XOR, ChaCha20, SHA-256, colour, DCT; AES-NI and SHA-NI | part, 2026-12-19: AES-NI, PCLMUL, SHA-NI, ChaCha20 and colour in vectors, copies 32 bytes a turn, in Lume (`rt/rt_xcrypto.src`, `rt/rt_xvideo.src`), the same results as the portable code (`LUME_CPU=plain`, `xcrypto_ok.src`). This PC on Windows: AES-128-CTR 4266 MiB/s, GHASH 9142, SHA-256 1777, ChaCha20 1254, copy 8767, a 1080p picture to I420 1.7 ms and back 1.2 ms. The DCT was in SSE2 already. Left: Poly1305 (850 MiB/s, scalar) and AVX2 |
| 88 | Collector with a known longest pause; arena per request or frame | open |
| 89 | Public benchmark against C, Rust and Go, table per version | part: eleven kernels; no table, no server, no crypto |
| 90 | Buffer loops of the H.264 encoder in the benchmark (DCT, quantization, SAD, deblocking) | done, 2026-12-19: `sad`, `dct`, `quant`, `deblock` in `scripts/bench_vs.src`; the results agree with C, Rust and Go |
| 91 | Crypto and binary parser at 1.5x of C; TCP server at 1.2x of Go | open |
| 92 | Profile-guided optimization | open |
| 93 | Optimize for size; LumeDesk executable of 10 MB or less | part: 21.5 to 12.4 MB |
| 94 | Closure dispatcher | done |

## L. Debugging (request 82 section 3)

| N | Item | Status |
|---|---|---|
| 95 | Debug symbols: DWARF in ELF, CodeView / PDB in PE, with source lines | done, 2026-12-19: `lume build -g` on the three systems, in programs, dynamic ones and libraries (`pdb.src`, `ldf_*` in the compiler, `dw_*` / `mo_*` in lasm); `scripts/symbols_selftest.src`. Read with gdb, addr2line, atos, dwarfdump and dbghelp.dll. Left out: the values of the variables; a breakpoint on a function copied into its caller is never met |
| 96 | `lume debug`: breakpoints, steps, readable lists and ADTs; VS Code | part, 2026-12-19 (the VS Code window itself was not tried by hand): breakpoints on any line, steps from line to line, lists, records and constructors as in the source, values opened like a tree in the Debug Adapter Protocol, VS Code (F5); `scripts/debug_selftest.src`. The body of an anonymous function is run without stopping. The VS Code window itself was not tried: no machine of the project has it set up for the test |
| 97 | Name and line in every runtime stop | done (2026-12-19): the line where the statement begins (`lln_*` in 05_codegen, `rtt_linen` in rt_trace.src), also for a contract that does not hold; the line of the function where the statement cannot be told for certain, in a tight loop and in an `--incremental` build. `LUME_LINES=off` leaves it out |
| 98 | Sampling profiler, flame graph, memory profile | done 2026-12-19: `lume run --profile --flame=f.svg --flame-memory=m.svg` (`rt_prof.src`, `flame.src`): the tree of calls is kept exactly, not sampled, the same way on the three systems; SVG or folded stacks, KiB per function in the table. `scripts/flame_selftest.src` |
| 99 | Race and deadlock detector for actors | open |
| 100 | `--sanitize` | open |
| 101 | Readable crash dump | done (2026-12-19): the calls also after a stack overflow, an invalid access and the heap cap (`__rt_trace_uc`; `__rt_on_segv` is Lume now), a repeated line counted, and `LUME_CRASH_FILE` keeps every stop; `scripts/trace_selftest.src` 13 cases |

## M. Large code and traps for who writes (requests 78, 82 section 4)

| N | Item | Status |
|---|---|---|
| 102 | Name collision is a compile error | done |
| 103 | `priv` by default, `pub` exports | open: plan to be agreed with the developer (about 260 files) |
| 104 | A module is its own namespace, no prefixes | open: same plan |
| 105 | Selective import, also inside string holes | done |
| 106 | `lume fix --imports` | part: `std/` rewriting done; selective form and prefixes open |
| 107 | Named record types; T0001 with place and the fields the record has | done: T1003 lists the fields too |
| 108 | One complete list of reserved words in `lume manual ref` | done: every word tried against the compiler |

## N. Documentation (requests 81, 82 section 5)

| N | Item | Status |
|---|---|---|
| 109 | Maturity labels | done (2026-12-19): commands, builtins and modules (one place, the reference; shown by `manual ai`, `explain`, `--help`), the skill |
| 110 | Production apart from research in the manual | part: labels only |
| 111 | Every example of a stable feature runs in CI | part |
| 112 | Standard library comments checked against behaviour | open |
| 113 | Written language specification | open |
| 114 | Catalogue of what the chameleon already offers | done 2026-12-19: [docs/59](59-chameleon-catalogue.md); `tests/chameleon/catalogue_ok.src` fails when a language is in the code and not there, or the other way |

## O. Ecosystem and project (requests 79, 82 sections 6 and 7)

| N | Item | Status |
|---|---|---|
| 115 | Package registry: semver, lockfile with hash, signatures | done: signatures were missing; Ed25519, `[trust]`, the key in `lume.lock` |
| 116 | Complete LSP | done, 2026-12-19: `llsp.src`, the client in the VS Code extension, `scripts/lsp_selftest.src`; on the way: texts of several lines lost lines when modules were joined, and `lume fmt` changed them (`multiline.src`) |
| 117 | More idiomatic examples (TLS server, QUIC client, vault, backpressure, fuzzed parser) | part (2026-12-19): `https_server`, `settings_vault`, `backpressure`, `fuzzed_parser` in examples/idiomatic, held by the examples gate; a QUIC client waits for one in the library (it has the server side) |
| 118 | `lume fuzz`, coverage guided | done, 2026-12-19: `fuzzrun.src`, the marks of `testcover`; `tests/fuzz/readers_fuzz.src` found seven defects in the library on its first day (http, yaml, redact) |
| 119 | `lume test --coverage` | done, 2026-12-19: functions, branches and arms with their lines (`testcover.src`); cases in `scripts/devloop_selftest.src` |
| 120 | Compiler architecture and contributing guide; a second maintainer | part (2026-12-19): [docs/60](60-compiler-architecture.md), from a source to a program, the passes, the runtime, the seed, what to run after each kind of change; the person is the owner's decision |
| 121 | Reproducible build and documented bootstrap | done: doc 43, `trust_root_gate` in the 439 tests |
| 122 | Compatibility and deprecation policy | done (2026-12-19): `docs/STABILITY.md`; `## Deprecated:` with [W0005]; `lume channel add` refuses a version that lost a function of the manual without saying so (`chn_gone`, `channel_ok.src`) |
| 123 | Public CI on Windows and Linux | outside: the billing of the account, the owner's decision |
| 124 | A physical FIDO2 key with `std/ctap` and `std/webauthn_plugin` | outside: no key |

## P. Web front end (requests 73, 83 section 1)

| N | Item | Status |
|---|---|---|
| 125 | The whole language on `wasm32-web-dom`: records, lists, match, strings. Today integers only | done: `lwasm.src`, the same front end and runtime; 120 test files give the native counts in Node, the 56 that need processes, sockets or hardware are refused when building ([T0902]) |
| 126 | DEFECT: `print "text"` on that target compiles and prints 0; it must be a compile error until it works | done: [T0900] on every target that prints integers only |
| 127 | `.wasm` plus the generated HTML loader with `-o site/`; `lume targets` must not say shipped before it is | done: `-o site/` writes index.html, app.wasm, lume.js, sw.js and copies `public/`; `lume targets` says what the target covers |
| 128 | DOM elements, attributes, classes, text; events; animation frame. Acceptance: a button that shows "Cliques: N" | done: `use std/web`; `examples/web/counter.lume` |
| 129 | Declarative `view(state)` with a DOM diff | done: only what changed is written; a keyed row is moved, not drawn again |
| 130 | fetch, WebSocket, SSE | done: `web_fetch`, `web_socket`, `web_events`; the server side is `std/websocket` and `web_serve_live` |
| 131 | canvas / WebGL, WebCodecs, clipboard, storage, WebAuthn, notifications, service worker | done: canvas, WebGL, WebCodecs, storage and the service worker in `tests/web`; clipboard, notifications and passkeys tried by hand with the developer protocol of Chrome and Edge |
| 132 | Client routes; server rendering with hydration | done: `web_go`, `web_on_route`; `web_page` on the server, taken over in the page |
| 133 | Scoped styles and accessible components | done: `web_styled`, `web_field`, `web_dialog`, `web_tabs`, `web_live` |
| 134 | Hot reload in the browser | done: `lume serve` builds at every change and the open pages load again, or show the error of the compiler |
| 135 | A simple application under 200 KB compressed | done: the counter is 34 KB with gzip, loader and page included |
| 136 | Counter, login and table examples on Chrome, Edge and Firefox | done: `scripts/web_selftest.src`, Chrome 159 and Edge 159 (Windows), Firefox 162 (macOS) |
| 137 | 73: the LumeDesk web client (WebSocket, video, keyboard) | part: what it needs exists and is tried by `examples/web/remote.lume` (H.264 over a WebSocket, keys, mouse); the client of LumeDesk itself is written in the LumeDesk project |

## Q. Databases (request 83 section 2)

| N | Item | Status |
|---|---|---|
| 138 | PostgreSQL protocol in Lume over TLS: parameters, pool, transactions, LISTEN / NOTIFY | done: `use std/pgsql` (docs/49); `pgsql_ok.src` against PostgreSQL 17 with five ways in (unix socket, trust, MD5, SCRAM, SCRAM tied to TLS) and nine connections that must be refused |
| 139 | MySQL, embedded SQLite, Redis | part, 2026-12-17: `use std/redis` ([docs/56](56-redis-nats-rabbitmq-kafka.md)) and `use std/mysql` ([docs/49](49-databases.md)): `mysql_ok.src` 19 tests against MySQL 8.4.13 on Linux. Found with it and fixed: AES-GCM of TLS ran at 0.6 MB/s, now about 15 MB/s, in constant time (`crypto_aes_ctr`, `crypto_ghash`). From Windows too (2026-12-18). Left: the place of SQLite in the library; MariaDB; macOS |
| 140 | Queries checked against the schema | done for PostgreSQL: `lume db queries` (`pgschema_queries`, docs/49): the server itself understands each statement written in the sources, with the migrations not applied yet; a text put together while the program runs is listed as not checked |
| 141 | `lume db migrate` with a way back | done for PostgreSQL: `lume db new`, `up`, `down`, `status`, `check` (`std/pgschema`, docs/49); `check` applies, undoes and applies each file again and compares the schema; `pgschema_ok.src`, `scripts/db_selftest.src` |
| 142 | `persist table` documented with an example, and how it lives beside PostgreSQL | done: `use std/persist` (the snapshots of `table.src` wrote the whole table at every commit), docs/49, `examples/data/offline_orders.lume`; `persist_ok.src` cuts a record at every byte, damages every byte, kills the writer 25 times, and runs four writers together, on the three systems |
| 143 | Tenant isolation proved | done for PostgreSQL: `use std/pgtenant`, `lume db tenants` (docs/49): row level security whose every condition is checked in the catalog; `pgtenant_ok.src` attacks a database that passes, and opens 17 ways around it one by one, each told: 15 are used to leak or to lift a protection, 2 only told (a role it could become, a missing FORCE); a tenant left in the session is told too |

## R. Integrations (request 83 section 3)

| N | Item | Status |
|---|---|---|
| 144 | Official SDKs through the chameleon, running examples: Stripe, S3, Twilio, mail, OpenAI / Anthropic | open; live calls need accounts |
| 145 | "For X use Y" in `lume manual ai`, with what goes along in the deployment | done: `lume manual ai for [<word>]` and the first part of `lume manual ai`: 39 needs, each with the module, the functions and what goes to the machine; `scripts/need_selftest.src` looks for every module and function it names |
| 146 | Foreign code with least permissions, time limits, no access to Lume secrets | done: `confine.src`, `chameleon_run_confined`, `chameleon_call_confined`, `chameleon_session_open_confined`; every language of the test machines runs confined (Acer 32, Mac 20, Windows 7); escape tests on the three systems, each shown to fail without its protection on Linux |
| 147 | Native signed webhook, S3 SigV4, SMTP | done: `std/webhook`, `std/s3`, `std/smtp` (docs/50): the examples published by GitHub, Standard Webhooks and Amazon give the same signatures; `s3_ok.src` and `smtp_ok.src` talk to servers in Node that check by themselves, and Python reads the mail; no account of a real provider was used |

## S. Production server and operation (request 83 sections 4 and 5)

| N | Item | Status |
|---|---|---|
| 148 | HTTP framework: typed routes, middlewares, typed JSON, streamed upload, compression | done 2026-12-17: `use std/httpd` ([docs/51](51-http-server.md)), tested on Linux, Windows and macOS with the clients of Node, Python and curl. TLS, HTTP/2 and HTTP/3 are item 149, SIGTERM 155, the speed against Go 157 |
| 149 | HTTP/2 and HTTP/3 server, ACME certificates | part, 2026-12-17: TLS 1.3 and HTTP/2 in `httpd` (`tls: [httpd_cert(..)]`, [docs/51](51-http-server.md)): `httpd2_ok.src` with raw frames and the clients of Node, OpenSSL and Lume; curl, Chrome and Edge by hand; P-256 in the runtime (`rt_p256.src`), a signature 31 ms -> 1.5 ms; RSA keys of a server (PKCS #1 and #8, 2048 bits or more, RSA-PSS in constant time, each signature checked before it goes; an EC and an RSA key side by side, the client gets the one it takes; `tlscert_ok.src` with the clients of Lume and Node). Certificates of clients on both sides (`tlsd_clients`, the httpd option `clients`, `tls_identity` / `tls_open_id` in the client; tested against Node as client and as server on Linux, 2026-12-18). The RSA signature went from 24 to 6.3 ms (Acer, 2026-12-18, `crypto_modexp`). ACME (`acme.src`, the httpd option `acme`: tls-alpn-01 on port 443 itself, http-01, dns-01, external account binding, renewal without a restart; `acme_ok.src` against an authority in Node that checks every message and signs with OpenSSL, Linux, 2026-12-18; Let's Encrypt itself was not asked). HTTP/3 (2026-12-18, the httpd option `http3`; `quicwire`, `quic`, `h3wire`): `httpd3_ok.src` 10 tests with the QUIC of OpenSSL 3.5 on Linux, a road that loses, repeats and turns round packets, a change of address, four processes; the same 10 on Windows The time of a renewal is asked of the authority (RFC 9773, 2026-12-19) |
| 150 | Sessions, cookies, OAuth2 / OIDC, JWT in the library | part, 2026-12-17: `use std/jwt`, `cookie`, `session`, `oidc` ([docs/52](52-login-and-sessions.md)); the vectors of RFC 7515, 8037 and 4231, tokens made and read by the crypto of Node, a login service in Node that answers wrongly in eleven ways; Linux and Windows; a login at Keycloak 26.8.3 (Linux, `test_oidc_with_keycloak`). Found with it and fixed: `http` sent a form again, password included, after a 301 or 302 to another site. From Windows too (2026-12-18). Left: a login at a service of the Internet, which needs an account there; signing with RSA |
| 151 | Queues, scheduled jobs, distributed supervised actors | done 2026-12-17: `use std/jobs`, `cron`, `supervise` ([docs/55](55-jobs-schedules-actors.md)); `jobs_ok.src` 12 tests against PostgreSQL 18 on Linux (Acer): services killed in the middle, late workers, races. On Windows against PostgreSQL: `jobs_ok.src` 13, `pgshare_ok.src` 9, `pgsql_ok.src` 17, `pgschema_ok.src` 10, `pgtenant_ok.src` 5, all passed |
| 152 | Typed HTML templates with escaping by construction | done, 2026-12-17: `use std/html` ([docs/53](53-html.md)); `scripts/html_selftest.src`: 828 hostile texts in every place a value can go, read by Chrome and Edge, nothing ran and every text came out the same. The same rules hold for `web` in the browser |
| 153 | Shared cache and session, NATS / Kafka / RabbitMQ, distributed lock | part, 2026-12-17: `use std/pgshare` (lock with a fencing token, cache, counters, sessions) in PostgreSQL; `pgshare_ok.src` 9 tests on Linux and Windows ([docs/55](55-jobs-schedules-actors.md)). `use std/redis`, `nats`, `amqp`, `kafka` ([docs/56](56-redis-nats-rabbitmq-kafka.md)), against the real servers on Linux. From Windows too, all 64 tests (2026-12-18). Left: the same on macOS, TLS with the real ones but NATS, a Kafka of several servers that loses one |
| 154 | Prometheus, OpenTelemetry, JSON logs that redact secrets, `/health`, `/ready` | done, 2026-12-17: `use std/observe`, `otlp`, `redact`, and `httpd_health`, `httpd_ready`, `httpd_metrics` ([docs/51](51-http-server.md)); `scripts/observe_selftest.src` on Linux and Windows; the page read by the parser of the Prometheus client for Python, the messages read strictly with the definitions of OpenTelemetry; against the real OpenTelemetry Collector 0.167.0 and Prometheus 3.17.0 (Linux, `scripts/observe_real_selftest.src`) |
| 155 | `lume package docker`, graceful stop on SIGTERM | part, 2026-12-17: the stop is done on Linux, Windows and macOS (`os_stop_catch`, `scripts/stop_selftest.src`); the image is made on the three with the same bytes, read by the system's `tar` and run on Linux as process 1 of a chroot (`scripts/docker_selftest.src`, [docs/51](51-http-server.md)). Left: `docker load` in a real Docker, which no machine here has |
| 156 | Typed configuration, Vault / KMS | part, 2026-12-17: `use std/config`, `vault`, `kms` ([docs/54](54-settings-and-secrets.md)); the signatures Amazon publishes for services other than S3; `secrets_ok.src` against a server in Node that checks every request by itself, Linux and Windows; against OpenBao 2.7.3 (Linux, with users of MySQL made by its database engine). From Windows too (2026-12-18). Left: an account of Amazon |
| 157 | Requests per second at least those of Go net/http | in progress: `scripts/bench_http.src`, the same clients against both. macOS, 2026-12-19, 6 processes: text 1.16, JSON 1.08, 1 KB echo 1.05 times Go 1.27.5; 99th percentile 2.5, 3.8, 4.2 ms against 2.4, 3.0, 3.2. With 8 processes beside the clients it is 6 to 7 ms: more processes than free processors (measured with 4, 6, 8 and 16). The connections are shared out among the processes since 2026-12-18; that alone did not shorten it. Left: Linux and Windows |

## T. Proof by use (request 83 sections 6 and 7)

| N | Item | Status |
|---|---|---|
| 158 | `lume new saas`: login, PostgreSQL, panel, deployment; under 10 minutes to deploy | part, 2026-12-17: `lume new saas <directory>` copies examples/apps/saas (159), which the installer now carries, and names the package after the directory; `scripts/new_selftest.src` (7 cases; run it with LUME_BIN of an installed toolchain). All 7 pass from an installed tree on Linux (2026-12-18). Nobody has timed a deployment from it yet |
| 159 | The official multi-tenant SaaS example, checked, tested and proved | part, 2026-12-17: `examples/apps/saas` (sign-up, sign-in with Argon2id, panel, members and notes within the plan, a JSON API, `/health`, `/ready`, `--migrate`, `--check`, TLS by two settings, README with the deployment). The tenants are kept apart by row level security, checked by `pgtenant_check` before the server starts; the plan limits are counted under an advisory lock. `rules.src`: 3 of 3 proven; the pages without a database tested on Windows. `saas_ok.src` passes against PostgreSQL 18 on Linux (2026-12-18; the role of LUME_TEST_PGSQL_ADMIN must be able to create roles) |
| 160 | Found here: the `qasm3` target writes one fixed circuit whatever the program is | done: `lqasm.src` compiles each integer function to a reversible OpenQASM 3 subroutine and the tests simulate it; found with it: the targets dropped contract checks that only samples supported, now `ltgproof.src` must prove them |
| 161 | Found here: on Linux a program with the JVM inside did its work and never ended; the battery hid it behind a time limit | done: `exit_group`; `test_exit_ends_foreign_threads`; the battery prints the exit status and HUNG |
| 162 | LumeDesk: on Windows a UDP socket bound to `::` answered -14 to `net_udp_send_to` with an IPv4 address; Linux sends it | done 2026-12-17: the Windows layer sends it to `::ffff:a.b.c.d`; `netctl_ok` `test_udp_from_v6_to_v4` on both systems |
| 163 | LumeDesk: `check --full` takes 36.9 s (3.6 GB free), 24.5 s of them in "the compiler's own checks", the same with 0.5 GB free and one process: that step is not divided among the processes | done 2026-12-17: `--full` takes the same road as the plain check (checks, types and proofs in up to three processes), and the code generator runs in the process of the types, without the text nobody reads (peephole, runtime, expansion, evaluation). A bundle of 5.5 MB on the Acer: 58.7 s -> 28.0 s, largest process 2.4 -> 1.5 GB; what is left is the generator itself (18 s) and the proofs (18 s), side by side. `scripts/check_full_selftest.src`. LumeDesk, 2026-12-18, on 53b1052d: 20.8 s and 16.9 s with 3 to 4 GB free (it was 36.9) |
| 164 | LumeDesk: `check --full` repeated with nothing changed answers in 2 s from the kept answer; the name suggests that everything is done again | done 2026-12-17: decided that `--full` does everything again each time, without the kept answer and without the state of the last check; what it finds is kept for the plain `lume check`. In the manual and in `--help` |
| 165 | LumeDesk: a site for tests of certificates refused the connection with the alert 40 (no algorithm in common), so the refusal of an expired certificate was not seen. `std/tls` speaks only TLS 1.3 | done on our side 2026-12-17: `tlscert_ok.src` tries a certificate that ended, one that has not begun, one of another host, an unknown root and a root that ended, each against a server of ours and each refused with its reason. The refusal now says what the alert means ("alert 40, handshake_failure: no version or algorithm in common; this client speaks TLS 1.3 only"). TLS 1.2 in the client, for servers that have nothing newer: not asked, not done. LumeDesk, 2026-12-18: Google, Microsoft and GitHub answer; expired.badssl.com says no version or algorithm in common; the others of badssl gave no answer in 15 s, to curl neither (2026-12-18) |
| 166 | LumeDesk: loops over bytes in native code. Its H.264 decoder (`decode_access_unit`), 1080p on Windows: 99 ms a picture at 8 Mbit/s (worst 227), 421 ms at 20 Mbit/s (worst 681); 33 ms are needed for 30 pictures a second on Linux. Asked: the time of each function in a native program, `buf_*` in loops without a limit check that is already proven, and what in their code stops the compiler | done 2026-12-17: the profile showed CAVLC read into lists and the residual computed in records. New builtins for the decoder's half (`buf_h264_ue`, `_cavlc_read`, `_cavlc_luma_read`, `_cavlc_chroma_read`, `_add4x4`, `_add_luma`, `_add_chroma`, `_rec_i4`), faster chroma motion compensation, and a rewrite of their macroblock functions on top of them, tried in a copy of their decoder: the same pictures byte for byte, and the same answer on 500 damaged streams. 1080p P pictures, Acer (i7-7700HQ, Linux): 115 KB about 275 -> 45 ms, 11 KB 84 -> 19 ms; this PC (WSL) about 195 -> 33 ms for 115 KB. Not yet measured: exactly 20 Mbit/s (83 KB a picture), the Windows build, their own application. `h264_dec_ok.src` 18 tests (Linux, WebAssembly). LumeDesk, 2026-12-18, Windows, 1080p, 60 pictures a file, the same pictures byte for byte, also with 320 damaged inputs: 108 to 117 ms -> 29 to 49 ms. `df_mb` (deblocking) was 32 % of what was left: `buf_h264_deblock_mb` was in use already, the cost was their own filling of `cfg` field by field; with `buf_copy` it went from 1868 to 704 ms in 120 pictures (35be4fa8), nothing to do here. The text of the manual says now that a -1 of `buf_h264_add_luma` / `_add_chroma` / `_rec_i4` refuses the slice (our example had left it out) |
| 167 | LumeDesk: `lume test` keeps the result of each module and leaves out those that did not change, nor what they import; the slowest tests are shown. Today five files take almost 25 minutes (575 to 1427 tests each, the tests of the imported modules again in each) | done 2026-12-17: `lume test --changed` remembers each module by its text and that of all it imports, so a file runs only what changed, and one that fails does not make the others run again; `--slow[=n]` lists the slowest tests; `--jobs` goes with both. `scripts/testonce_selftest.src` 12 cases on Linux (Windows: 11, before the last was added). Not measured on their sources. LumeDesk, 2026-12-18: three files, 39.8 s the first time, 1.3 s the second |
| 168 | LumeDesk: plain loops over bytes as fast as C, so that the next algorithm is written in Lume and not asked for as a builtin: `buf_get` / `buf_set` in a loop without repeating a limit check that is proven, small records without memory of their own. Ready when: an image filter at 1080p in pure Lume takes at most twice the time of the same code in C with -O2 | in progress: part 1 done (loops over bytes; Linux 1.3x filter, 1.85x gain, 1.6x sum of C -O2; Windows the same times; a filter that was 2 to 5 times slower by chance there is fixed 2026-12-18: every large buffer began at the same offset of a page, now at 32 different ones, `large_place_ok.src`); part 2 done 2026-12-18: a small record that does not leave a loop takes no memory (`small_records_ok.src` 12 tests, no collection; the same answers with and without it in 400 random programs on macOS); left: the times of part 2 on a quiet machine |
| 169 | LumeDesk: parallel work inside one program (a picture is captured while the one before it is encoded): threads or actors on other processors, a buffer of 8 MB handed over without a copy, the compiler refusing two owners at once. An example of the recommended way, if there is one. Ready when: two computations end in about half the time, on Windows and Linux | done, 2026-12-18: `use std/lane` ([docs/57](57-work-on-several-processors.md)), a place of shared memory as a `resource type`; `lane_ok.src` 5 tests on Linux and Windows; two equal computations 1601 -> 822 ms (Linux), 1859 -> 1007 ms (Windows); 20 pictures of 8 MB 2.4 -> 1.1 s on both. Found with it and fixed: two false refusals of the ownership check, and `-o app.exe` on Linux, which did not hold the program |
| 170 | LumeDesk: a stable channel: one version a week, with the whole battery ended on Windows and Linux, an installation that is not changed while it is used, and the list of what may break; the daily versions in another channel. Ready when: four weeks without a new defect that makes them change code | in progress, 2026-12-18: the mechanism is done (`lume channel`, `lume +stable`, [docs/58](58-channels.md), [what may break](what-may-break.md)): a version is a folder of its own that nothing changes, and it becomes stable only with a report of the whole battery of each system; `channel_ok.src`, `scripts/channel_selftest.src` on Linux, macOS and Windows; 2026.51 is the first version, in the channel `daily`. Left: the first stable version, then the four weeks |
| 171 | LumeDesk: the browser (their request 73): an example for `wasm32-web-dom` with text, click, keyboard, WebSocket, canvas and video. Ready when: it works in Chrome, Edge and Firefox | done before it was asked: `examples/web/remote.lume` with `remote_server.lume` (text, pointer, keyboard, WebSocket, canvas, H.264 through WebCodecs), run by `scripts/web_selftest.src` in Chrome 159, Edge 159 and Firefox 162 |
| 172 | Found here: `httpd_ok` failed now and then on Windows, and once a process stayed for ever | done 2026-12-18: `accept` of a non-blocking socket looks and then waits without a limit in Winsock, and another process can take the connection between the two. `net_tcp_accept_now` (`std/netctl`, AcceptEx, which can be taken back); the test fails with the old call and passes with the new one; `httpd_ok` 8 of 8 on Windows |
| 173 | Found here: one request that calls itself without end could take 4 GiB in a process of `httpd` | done 2026-12-18: `stack_limit` (`std/sysinfo`), `os_stack_limit`, the option `stack` of `httpd` (256 MiB), on Linux, Windows and macOS |
| 174 | Found here: macOS refused `net_udp_send_to` with an IPv4 address on a socket bound to `::` (item 162 on the Mac) | done 2026-12-18: `__rt_udp_to` in the runtime writes it as `::ffff:a.b.c.d` |
| 175 | Found here, in the round on macOS: `kafka_ok` did not compile any more ([C0012], a shift count of -1) | done 2026-12-18: the count became a literal when a call was replaced by the body of the function, in a branch that never runs. The check looks at the text of the program now (`lsh_chk`); `shift_dead_ok.src` |
| 176 | A test that could not run says so: today the tests of the databases and queues answer `ok` without a server, and nothing of the module ran (found with --coverage) | done, 2026-12-19: `std/testing`, `lume test --no-skip` |
| 177 | LumeDesk: say when the whole battery has passed on Windows and Linux; their next version is made with that delivery | open, 2026-12-19: the last whole battery is of 9e023d32, and the machine that runs it has been off since 2026-12-18; 2026-12-19: LumeDesk passed 489 tests with 2026.51.17 and waits only for this |
| 178 | LumeDesk: `check --full` of their program took 25.9 and 23.9 s with fb8407d4; with 53b1052d it was 20.8 and 16.9 s (not measured side by side) | done, 2026-12-19: no loss found. The three versions on one quiet machine (macOS, `check --full` of lume_driver.src, third round): 53b1052d 9.34 s, fb8407d4 9.12 s, 533fb0c4 9.42 s; httpd.src 2.35, 2.30, 2.44 s. The last is 1 to 4 % longer |
| 179 | LumeDesk, security: `os_kill_tree` on Windows ended a process that is not a child (its last step was `os_kill`, which reaches any process since 2026.51.12) | done, 2026-12-19: only a child not waited for, or its Job Object; the same rule on Linux and macOS; two tests in process.src; confirmed by LumeDesk with 2026.51.17 |
| 180 | LumeDesk: know on Linux and macOS that a child has ended without taking its status (`os_child_exited`), so that `os_kill_tree` can come before the wait | done, 2026-12-19: on the three systems; tests in process.src; confirmed by LumeDesk on Windows and Linux, in its agent |

## U. LumeDesk's five points (2026-12-19)

Their order: stability, safety of memory, compile time, speed, tools. The goals are theirs. What was already in the list keeps its
number: stable channel 170, sanitizer 100, races 99, incremental 80, resident checker 81, compiler memory 82, registers 84,
checks a proof covers 85, inlining 86, vectors 37 and 87, collector pauses 88, benchmark 89, small records 168.

| # | Item | Status |
|---|---|---|
| 181 | The battery does not wait for a machine that somebody has to turn on | open: needs a machine that is always on, or public CI (123); the owner's decision |
| 182 | Security fixes are carried to the version in the stable channel | open |
| 183 | What changes behaviour warns first, and changes only in a new edition | open: today `docs/what-may-break.md` tells it in the version that changes it |
| 184 | Real projects are compiled and tested before each stable version; LumeDesk offers itself as one | open |
| 185 | Goal: eight weeks without a serious defect in the stable channel | open: counts from the first stable version |
| 186 | Every day, random programs give the same result with and without each optimization, also with places outside of a buffer and sums that overflow. Goal: 30 days without a difference | part, 2026-12-19: `scripts/optfuzz.src` makes the programs (numbers, buffers, records, places outside, overflow) and compares five ways of building them; left: every day by itself, and the count of days |
| 187 | The code that uses addresses (`sys_call`, `buf_addr`, native calls) is marked and listed | done 2026-12-20 |
| 188 | Processes by a safe identifier (a handle on Windows, pidfd on Linux), not by number | open: `os_kill_tree` and `os_child_exited` look only at children not waited for (179, 180) |
| 189 | A review of memory safety by somebody from outside | outside: the owner's decision |
| 190 | `--incremental` on a program of the size of LumeDesk, also on Windows: what it reuses, measured. Goals: whole build under 20 s, 2 s after a change in one file | open |
| 191 | Code generation in several processes, within a limit of memory | open |
| 192 | `check --full` generates code only when something needs it (13.7 s of 20.8 s there) | done, 2026-12-19: `cv_*` in lcaas; the phase 5.2 s to 0.35 s for 8401 functions; to be measured at LumeDesk |
| 193 | `lume run FILE` starts at once (a small program under 0.3 s): only what is used is compiled, or interpreted | open |
| 194 | `lume run --watch` changes only the function that changed, in the running program | open: the program starts again; `httpd` hands its socket to the next one (83) |
| 195 | Plain numbers, fields and locals in registers in ordinary code, not only in loops that end by calling themselves. Goal: their H.264 decoder at 1080p under 16.7 ms a picture (24 to 35 now); 1.2 times Rust in the public benchmark | open |
| 196 | Vector types for programs, and loops turned into vectors by the compiler | open |
| 197 | `lume debug` and `lume lsp` go from experimental to stable on Windows and Linux | open |
| 198 | Debug a program that already runs, a Windows service too, and several processes | open |
| 199 | A crash record opened with function, line and variables, from symbols kept apart from the program | part: the record has the calls with their lines (101), and `build -g` writes the symbols apart on Windows (95); variables open |
| 200 | Editor answers under 200 ms in a project of 262 files; the VS Code extension as a package to install | open |
| 201 | A profiler with little interference that can be turned on in a program in use | open: `--profile` is chosen at build time (98) |
| 202 | `lume help` separates the commands of every day from the experimental ones | done, 2026-12-19: `ld_help_short`; `lume help --all` has every command |
| 203 | Owner: every debt to the languages Lume was made from goes into this list (docs/01, "Lume takes"; docs/03). Items 205 to 248; this one closes when they do | done 2026-12-21: the 44 items 205 to 248 are done |
| 204 | `lume test` on Windows of a module that is for Linux and macOS (`cabi`, `clr_ok`, `cpython_ok`, `duckdb_ok`, `httpd3_ok`) ends with 127 and `undefined symbol: dlopen`; it should say that the module is not for this system | done 2026-12-20 |

## V. What the other languages have and Lume said it would take

Tried on 2026-12-19 with 163 small programs on the installed compiler (2026.51.17), each with the answer it had to give.
PRIORITY ZERO by order of the owner (2026-12-19): all of it, nothing left out. The order inside is the order of work. A debt closes with a test that runs on the three systems, the manual in both
languages and the line of docs/01 that promised it.

| N | From | What is missing | Status |
|---|---|---|---|
| | | **Silent: accepted or answered wrongly** | |
| 205 | Python, Rust | The precision of a hole, `{x:.2}`, cuts the TEXT: `1.5` gives `1.` and `f64("3.14159")` gives `3.`; it must round to two decimals (`1.50`, `3.14`) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 206 | Hazel | A function whose body is the hole `_` compiles and answers 0; `?` (a typed hole, told with the type it needs) does not exist | done: `?`, `_` and `_name` as a value or a whole body are [A0001] with the type that is wanted; `todo` compiles with [W0100] |
| 207 | all | Two dialects: `lume0`, the first interpreter, runs 8 of the 9 beginner examples (`examples/0*.lume`); the native compiler runs none of the 9 (`use std.io`, blocks, `impl`, named arguments). One language: the native compiler reads all that docs/03 specifies, and the examples run on it | done: the nine examples run natively (`scripts/native_examples_selftest.src`), and ranges as values, parts of a pattern by name, open ranges, `for own`, `list[T]`, labels at the top level, `1.5` as an `f64` where one is asked; what else docs/03 has is in the items below |
| 208 | all | The six programs of `examples/future/` (query, concurrency, training, LLM agent, kernel, many agents) run on nothing | done: the six run on Windows, Linux and macOS, the kernel on QEMU (Acer); `scripts/future_selftest.src` |
| 209 | all | After most parse errors the hint `a match must be the whole body of a function` is printed; it is false (a `match` may be anywhere) and has nothing to do with the error | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| | | **Every day: what a person expects on the first day** | |
| 210 | Python, Haskell | List and map comprehensions, with `if`: `[x * 2 for x in xs if x > 0]`, `{k: v for ..}` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 211 | Python, FORTRAN, Go, Rust | Slices of lists, texts and buffers, `s[a..b]` (docs/03), and a negative index (`xs[-1]` stops the program) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 212 | Python, Kotlin, Swift, Ada | Default arguments, `fn f(x, y = 2)`, and named arguments, `f(b: 1, a: 5)`, `P(x: 1, y: 2)` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 213 | Python, Go, C | A variable number of arguments, `fn f(xs: ...int)` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 214 | Python, Haskell | `print` and holes write a value as it is written: `[1, 2]` (now `Cons(1, Cons(2, Nil))`), `(1, 2)` (now `{_0: 1, _1: 2}`) | done: also a bool inside a structure, out of a closure and through what has no type (a cell of its own, `__lume_bool`) |
| 215 | Python, FORTRAN | `x in xs`, the power `**`, chained comparisons `0 < x < 10` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 216 | Python, C, Rust | Raw texts `r".."`, characters `'a'` and the type `char` | done: `char` is a type: printed as the character, ranges, patterns, `as`, traits |
| 217 | C, Rust, Go, Swift | Numbers of a declared size that can be MADE and computed with: `u8` .. `i32`, `f32`; the names are accepted as types and nothing has them. With them Ada's modular types | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 218 | Clojure, Rust, C | `var n = 0`, `n += 1`, `while`, `break` / `continue`, `step` in a range, in the native compiler | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 219 | Rust, Ruby, Smalltalk, dBase | The short closure `\|x\| x * 2` and the trailing closure `xs.each \|x\| ..` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 220 | Pascal, Python, JavaScript | A function inside a function; `let {a, b} = f()` at the top level | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| | | **Types and patterns** | |
| 221 | ML, Rust, Prolog | `match`: guards (`Some(n) if n > 5`), alternatives (`1 \| 2`), lists (`[a, b]`), records (`{x, y}`), `name @ pattern`, ranges | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 222 | ML, Rust, C++ | Generic functions with declared types and bounds, `fn max[T: Ord](a: T, b: T)`, and numbers in types, `[T; n]` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 223 | Smalltalk, Rust, Haskell, Swift | Traits: default methods, associated types and constants, `dyn Trait` (a list of different types with one trait), operators by trait (`impl Add for V`) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 224 | Zig, Rust, Swift | Errors as types: `fn f() -> T ! E`, `type E = error ..`, the operator `?`, `fail`, `catch` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 225 | Kotlin, Swift, SQL | Optionals: `T?`, `?.`, `??`, `guard`, the type that is known after a check | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 226 | Pascal, Ada | `type Age = int in 0..150` and `set[Color]` | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 227 | Nim, Haskell | `type UserId = distinct int`: the same machine word, another type | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 228 | Delphi, Kotlin, Swift | Properties of a record (`prop balance`: `get`, `set`) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 229 | Rust, Haskell, Kotlin | `@derive(Show, Eq, Hash, Ord)`: accepted, and no `show` exists | done 2026-12-19: `Serde` too (`serde.src`); tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 230 | F# | Units of measure: a mixture is refused already (`f64[m] + f64[s]`), but `f64[m/s]` cannot be written and no unit comes out of a division | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 231 | F#, Zig | Types from a schema (`type Row = schema "orders.sql"`: SQL, JSON, Protobuf, CSV) | done 2026-12-19: `schema.src`, the driver; tests (`schema.src`, `scripts/schema_selftest.src`), manual; the three systems run it in the final test |
| | | **Resources, memory and concurrency** | |
| 232 | Python, C++, Rust | `using h = open(..)` and `Drop`: what is closed at the end of the block by itself | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 233 | Python, Icon, CLU, Lua | Generators (`yield`), coroutines and lazy values (`lazy`) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 234 | Rust, Swift, Nim | `rc`, `arc`, `weak`: `rc(1)` is accepted; that it shares and counts was not shown, and `weak` does not exist | done 2026-12-20 |
| 235 | Erlang, Go, Occam, Java | `select` over channels, typed `chan[T]` in the language, `par for`, millions of light tasks in one process, a race detector (`scope` / `spawn`, `async` / `.await` and `shard` work) | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual. No race to detect: tasks take turns, `par for` and processes share no memory; the three systems run it in the final test |
| 236 | Koka, Eff | `handle expr with {..}` as the manual writes it is refused; handlers that resume | done 2026-12-19: compiler, tests (`tests/language/language_ok.src`), manual; the three systems run it in the final test |
| 237 | Clojure | Persistent vectors and maps with a literal of their own; atomic references | done 2026-12-20 |
| | | **Data** | |
| 238 | SQL, C#, dBase, Progress | `query rows where .. order by .. group by .. join ..` in the native compiler, over lists, `table` and PostgreSQL with the same words | done 2026-12-20: `std/data`, the same query in memory, PostgreSQL 18, SQLite and DuckDB (`tests/language/data_query_ok.src`, `data_database_ok.src`) |
| 239 | dBase, 4GL | `report`, forms, `index`, `seek` and relations as declared things | done 2026-12-20: `index` as a value with `seek`, ranges and a cursor, `relation`, `report` (`std/report`) and `form` (`std/ui`), over rows in memory, SQLite, PostgreSQL 18 and DuckDB (`tests/language/data_index_ok.src`, `report_form_ok.src`, `dbtable_cases.src`); `.dbf` files have theirs in `std/xbase` |
| 240 | Prolog, CLIPS, Datalog | `rule .. when ..` and fixed points over tables | done 2026-12-20 |
| 241 | Perl, awk | `re"(?<year>\d{4})"` checked when it is compiled, with typed captures (the library `regex` exists) | done 2026-12-20 |
| 242 | Bash, Nushell | `run "ls" \| lines \| filter ..`: pipelines of processes as expressions | done 2026-12-20 |
| 243 | FORTRAN, APL, NumPy, Julia | Arrays: `a + b`, `.+`, `@`, axes and slices over `tensor`; a tensor can be named as a type and not made from a list (`[1.0, 2.0]` is refused where a `tensor` is asked) | done 2026-12-20 |
| | | **Below and around** | |
| 244 | Lisp, Nim, Rust | `macro name(x) = quote ..` by the user, `lume expand`, `comptime` blocks with constants, `when` (`quote` / `splice` and `comptime (expr)` work) | done 2026-12-20 |
| 245 | C, Zig | `import c "header.h"`; `unsafe` blocks, `ptr[T]` and `asm` inside a program (`extern "c"` needs `-l`) | done 2026-12-20 |
| 246 | Jax, Zygote, Stan, Pyro, DSPy | `grad(f)` as a function, `vmap`, `sample` / `observe` / `infer`, `extern llm fn` with a checked answer (`grad(f, x)`, `model` and `llm fn` exist) | done 2026-12-20 |
| 247 | Lua | Lume as the scripting language of another program: a library with a C interface that runs source | done: from C and Python on Windows, from a C program on Linux and macOS (`embed_c_ok.src`) |
| 248 | Lisp, Erlang, Smalltalk, Elm, Nim and the others | Not tried yet, to be tried the same way: functions changed in a running program, a debugger that goes back in time, `lume doc`, `lume publish` refusing a wrong version number, @soa / @packed / @bits having an effect, fusion of pipelines, `undefined`, effects `realtime` / `interrupt`, rank-polymorphic operations, FPGA, embedding in a boot sector | done 2026-12-20 |

## W. The LumeDesk developer on 2026.51.18 (2026-12-19)

490 tests on Windows and 487 on Linux, 0 failed. Of 75 contracts that went from proven to `runtime_checked` since .17, 73 came back with `: int` on the parameters.

| # | Request | State |
|---|---|---|
| 249 | Typed and true, not proven: `fn pad(l: int) -> int requires l >= 0 ensures result <= l + 3 = if l % 4 == 0 then l else l + 4 - l % 4` | done (compiler/stage1/prover_kernel_ok.src) |
| 250 | The `-> int` of a function is not used by the prover when the value comes from `seq_fold`: `bit_and(raw(a), 32767)` does not prove `result < 32768` | done (compiler/stage1/prover_kernel_ok.src) |
| 251 | `fn sub_two(a, b) requires a >= 0 and a <= b ensures result >= 0 and result <= b = b - a` is proven alone and not with `use std/opus` | done (compiler/stage1/prover_kernel_ok.src) |
| 252 | The same bool is written `true` or `1` as its type is known or not: `fn via(x) = "x={x}"`, `via(1 == 1)` writes `x=1` (the part left of 214) | done: `via(1 == 1)` writes `x=true`; `str(b)` stays `1` / `0` |

## X. The audit of 2026-12-19 (registered 2026-12-19)

An audit of 16abe4e2 (2026.51.18) made by another agent, read whole; each finding is an item, under the name the report gives it. The place, the
cause and the repair each one proposes are in the report. A finding is closed with a test that failed before the repair, and its line says so.
Batches: 1 security and runtime, 2 proofs and ownership, 3 the new language, 4 targets, qualification and documents. 2026.51.18 does not go to
`stable` while batch 1 or 2 is open. Where the report proposes to take a claim away, the claim is made true instead (the rule of the owner).

| Item | Finding | Batch | What | Status |
|---|---|---|---|---|
| 253 | SEC-C1 | 1 | `[LIVE-CONFIRMED]` Signed 64-bit Integer Overflow in `rtb_rng` -> Arbitrary Relative Memory Read/Write | done on Windows (5136cd2f); Linux and macOS wait for the battery |
| 254 | SEC-C2 | 1 | Unbounded BSS Buffer Overflow in Windows `.Lws_execve` Command-Line Quoting | done 2026-12-20 |
| 255 | SEC-C3 | 1 | Integer Overflow in `crypto_argon2id` Memory-Size Allocation (`mp2 * 1024`) | done on Windows (da16e594); Linux and macOS wait for the battery |
| 256 | SEC-C4 | 1 | Windows Symlink/Junction TOCTOU Defeats SHA-256 Pinning in `lchameleon.src` | done on Windows (f3a9765d); Linux and macOS wait for the battery |
| 257 | SEC-C5 | 1 | Windows Sandbox Permanently Weakens Global Session Window Station & Desktop DACL/SACL (`6b9ac318`) | done on Windows (cefa4da8); Linux and macOS wait for the battery |
| 258 | SEC-C6 | 1 | macOS Sandbox Profile (SBPL) Injection & Denylist Escape in `confine.src` | done on Windows (c8de4889); Linux and macOS wait for the battery |
| 259 | SEC-C7 | 1 | X.509 Chain & Trust Anchor Validation Flaws in `tlspki.src` | done on Windows (95bffedc); Linux and macOS wait for the battery |
| 260 | SEC-H1 | 1 | Signal Masking (Linux/macOS) & Unrestored `PAGE_GUARD` (Windows) Break Recovery After First `try`-Caught Fault | done 2026-12-20 (the agy, 1a2eb8ca): the signal mask, the restorer, re-entrancy, the sigreturn of Darwin and the frozen-arena path of the Windows handler; the regressions are in the gate of 337 |
| 261 | SEC-H2 | 1 | Windows DLL Sideloading, Revocation Bypass, SHA-1 Fallback & Unheld TOCTOU in `lchameleon.src` | done on Windows (f9e8a834); Linux and macOS wait for the battery |
| 262 | SEC-H3 | 1 | Unpinned `DT_NEEDED` Resolution & Constructor-Before-Verify Order in `cabi.src` | done on Windows (f844b5c7); Linux and macOS wait for the battery |
| 263 | SEC-H4 | 1 | Remote OOB Crash / DoS, Non-Constant-Time Finished Check & Missing Nonce Cap in `tls.src` / `tlsd.src` | done on Windows (fa2ed061); Linux and macOS wait for the battery |
| 264 | SEC-H5 | 1 | HTTP Response Header Injection, Duplicate `Content-Length` & Unverified Hot-Reload `os_exec` in `httpd.src` | done on Windows (66e62c24); Linux and macOS wait for the battery |
| 265 | SEC-H6 | 1 | Constant-Time Violations, Unwiped `.bss` Secrets & `SIGILL` on Pre-SSSE3 CPUs in Crypto Runtime | done on Windows (5686c947); Linux and macOS wait for the battery |
| 266 | SEC-H7 | 1 | Conservative GC Stack-Bound Corruption (`gc_library()` / Foreign Threads) & Unchecked Mark-Stack Overflow | done 2026-12-20: the stack top saved and put back by each exported function, a callback in the main thread scans to its top, another thread of a program holds the collector (`tests/runtime/callback_gc_ok.src`; C threads on Linux `tests/chameleon/langs`); the bounded mark stack is the agy's c1179b9e |
| 267 | SEC-H8 | 1 | Windows `lume test` Cross-OS Failure: Unconditional `extern "c" fn dlopen` in `cabi.src` (Ledger #204) | done 2026-12-20 |
| 268 | SEC-M1 | 1 | `win64_layer.s` Ignores `O_NOFOLLOW`, Leaks Inherited Pipe Handles, Leaks >8 `vfork` FDs & Dangling FDT Slots | done 2026-12-20 |
| 269 | SEC-M2 | 1 | Sandbox Resource Limits & Process-Tree Escape Gaps (`confine.src`, `process.src`) | done on Windows (558521c0, 11d03700); Linux and macOS wait for the battery |
| 270 | SEC-M3 | 1 | `[LIVE-CONFIRMED]` `rt_text.src`: Unvalidated `LumeMap`/`LumeSet` Constructor Spoofing -> `SIGSEGV` | done on Windows (cf246c9c, 8d287440); Linux and macOS wait for the battery |
| 271 | SEC-M4 | 1 | `fs_mkdir_private` Symlink/Owner Check Missing on `EEXIST`; `fs_read_dir` Double-Open TOCTOU | done on Windows (36e4424c); Linux and macOS wait for the battery |
| 272 | SEC-M5 | 1 | WASM Runtime Drift (`rt_wasm.src` / `lwebjs.src` vs Native) | done on Windows (1bf3ad44); Linux and macOS wait for the battery |
| 273 | SEC-M6 | 1 | `__rt_show_str` Permanently Locks Stdout Capture (`__rt_cap_on = 1`) on `try`-Caught Error | done 2026-12-20 |
| 274 | SEC-L1 | 1 | (`compiler/stage1/lasm.src:1182-1208`): `blk_next` reads only one line past the 2000-line block boundary, and `bpd_next` does not skip `Skip` (blank/comment) items, omitting 32-byte branch-boundary NOP padding when a comment/blank line sits between `cmpq`/`testq` and `je`. | done on Windows (e0e62e3b); Linux and macOS wait for the battery |
| 275 | SEC-L2 | 1 | (`compiler/stage1/rt/rt_debug.src:740-750`): `rtd_output` opens the user path without `O_NOFOLLOW / O_CLOEXEC` (mode `0644`) and leaks the previous output fd. | done on Windows (d11c6e97); Linux and macOS wait for the battery |
| 276 | SEC-L3 | 1 | (`compiler/stage1/lcrypto_tls.src:1080-1120`, `rt_text.src:410-420`): `lct_tls13_client_config_x509` delegates hostname/SAN checks to callers (documented); `rt_dstr` checks `k > 70` but not `k < 0`. | done on Windows (1ffd1766); Linux and macOS wait for the battery |
| 277 | PRV-C1 | 2 | `lcert --check-source` Forgery Bypass via Unchecked `obligations[].obligation` / `proof_terms[].params` & Non-Terminating Circularity | done on Windows (111e3806); Linux and macOS wait for the battery |
| 278 | PRV-C2 | 2 | `[REFINED & LIVE-CONFIRMED]` IEEE-754 `f64` `NaN == NaN` Break (Runtime Identity Shortcut + Static `vlin_sub`/`lk_ia_ok_l`) | done on Windows (e3681202); Linux and macOS wait for the battery |
| 279 | PRV-C3 | 2 | `[LIVE-CONFIRMED]` Integer-Evidence Bypass via `vty_realp`/`luses_f64_prog` Phase-Order Mismatch + `LUME_PROOF_CACHE` Poisoning | done 2026-12-20 |
| 280 | PRV-C4 | 2 | `[NOT REPRODUCED LIVE — Defense-in-Depth]` `pu_env_ps` Marks Scalar-Annotated Params as Uniquely Owned | done 2026-12-20 |
| 281 | PRV-C5 | 2 | `[LIVE-CONFIRMED]` Ownership (`[O0002]`) & Perceus Bypass Inside Contract Clauses (`VContractSig`) | done 2026-12-20 |
| 282 | PRV-H6 | 2 | (`06b_phase3.src:2513, 2551, 2562`; `rt_text.src:670-674`): `vdf_arith` uses `vdf_isstr(a) == 1 or vdf_isstr(b) == 1` instead of `and` for `+`, allowing trapping `ensures ("a" + x) != "" or true` (for `x = 1`) to be elided. | done 2026-12-20 |
| 283 | PRV-H7 | 2 | `[LIVE-CONFIRMED]` (`lcaas.src:2963-2967, 3310, 3805-3807`): `cs_cert_clean_e1` still inlines top-level functions shadowed by params or `let`, and `cs_kp_one` omits `cs_w14_unclean`. Confirmed live (`p13_shadow_prove`): `fn g(x: int) -> int = 1; law bogus(g, x: int) = g(x) == 1` returned `"status":"proven"`. | done on Windows (89e35760); Linux and macOS wait for the battery |
| 284 | PRV-H8 | 2 | (`own_flow.src:477-495, 504, 532, 546, 570`): Linear `resource type` leaks & duplications: (1) closures capturing `h` satisfy `omust` without `of_res_value` tracking `LambdaE` (leak and double-close); (2) `omust_fld` omits `of_ctor(nm) == 1` (`ignore(r.h)` leaks `r.h`); (3) `OwnE(i) => omentions_var(x, i)` accepts partial .. | done on Windows (5cfd1f8d); Linux and macOS wait for the battery |
| 285 | PRV-H9 | 2 | (`own_flow.src:319-330, 350-370`): `[O0013]` live-borrow bypasses: `ols_carries` omits `LambdaE` and `from`-calls; `ols_scan` omits `LambdaE`, `ShardE`, and `WithHandlerE`. | done on Windows (646bae5b); Linux and macOS wait for the battery |
| 286 | PRV-H10 | 2 | (`lstack.src:209`; `rt_text.src:578, 846`; `05_codegen.src:1177-1200`): `lstack.src` dead-edge rules R5 (`mkint`) and R6 (`eqv`) still match removed asm labels (`.Lrt_mkint_box`, `eqv0`); R2/R3 miss `ifp_fn`'s `.Lgen_`/`.Lo` labels. Any `@no_alloc` function reaching `mkint` or `eqv` is falsely rejected as `unbounded`. | done on Windows (656b626c); Linux and macOS wait for the battery |
| 287 | PRV-H11 | 2 | (`lcaas.src:3805-3807`; `lcert.src:1483`; `06b_phase3.src:2814`): Commit `67e8541f` promotes `requires`-only contracts (no `ensures`) to `"status":"proven"` in `lcaas`/`lcert`, diverging from `lumec` and bypassing caller-obligation/integer checks. | done on Windows (473ae84c); Linux and macOS wait for the battery |
| 288 | PRV-M12 | 2 | (`lcert.src:1314-1334`): `lcert`'s `@bound` cost model (`sb_w_l`) still diverges from `vwcet_e1` (missing `match`, `vwcet_loop`, `Field`, `Rec`, `RecT`, `DeferE`, `WithAllocE`). | done on Windows (8c8e80d2); Linux and macOS wait for the battery |
| 289 | PRV-M13 | 2 | (`02_parser.src:827-887`; `04_parser_decls.src:1656-1665`; `own_flow.src:534, 538`): `nfn_go` lifts loop helpers with `TyAny` non-`own` params, causing false-positive `[O0004]` for any valid `resource type` threaded through `while`/`for`. | done 2026-12-20 |
| 290 | PRV-M14 | 2 | (`ltv_rt.src:738`; `ltv.src:628`): `tvr_line` does not ignore indented `    #...` comments (only works by coincidence because `#p2align` follows `ret`); `tv_scan` stops at the first `    ret` line (fragile for multi-`ret` functions). | done on Windows (50c780ae); Linux and macOS wait for the battery |
| 291 | PRV-L15 | 2 | (`04_parser_decls.src:1876-1970`; `02_parser.src:942`; `06b_phase3.src:2063, 2102`): `_vty_ok` checks integer tagness only (not `u8..u64` refinement range when called from untyped code); `T ! E` `ensures` wrappers remain opaque to `vlin_expr` (`runtime_checked`). | done 2026-12-21: a value of a sized type that comes from untyped code is tested at the entry, [T0608] (measured: `f(xs[0])` with 300 for `x: u8` stops there), so `_vty_ok` and that test together hold what a proof uses; the prover using the range is ledger 342 (done); 2026-12-21: the `ensures` of a `T ! E` or `?T` function is proven path by path, an Err / None path owing nothing and an Ok(v) path the clause of v (06b `vru_split`, the certificate term from the same paths: the kernel certifies it); a value taken with `?` from another `T ! E` function is known by the Ok paths of that function (`vru_open`, four calls deep, its parameters under names of their own) |
| 292 | LNG-C1 | 3 | `[LIVE-CONFIRMED]` `s_asgd` Skips `s_asg1` on `SLet`, Dropping `xs.pop()` and `mut`-Arg Mutations in Loops/Branches | done: s_asgd takes what a `let` changes (tests/language/language_ok.src, test_a_let_that_changes_its_argument_in_a_loop, test_pop_where_it_is_written) |
| 293 | LNG-C2 | 3 | `[LIVE-CONFIRMED]` `opx_bin` Turns Any `<literal> - x` Into `x.neg()`, Overriding `RSub` | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 294 | LNG-C3 | 3 | `[LIVE-CONFIRMED]` `dyn Trait` Erased to `TyAny`; Structural Field-Name Collision; `distinct`/`mod N` Never Match | done 2026-12-20: records by their type, true and false beside numbers, `distinct` and `mod N` by their base, two types of the same value refused ([T0404]); `tests/language/dyn_ok.src` |
| 295 | LNG-C4 | 3 | `[LIVE-CONFIRMED]` Generic Trait Bounds Bypassed When `oany(prog) == 0` and Rubber-Stamped `true` by `gn_has` | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 296 | LNG-C5 | 3 | `[LIVE-CONFIRMED]` `-> T ! E` Erases Both `T` and `E` to `TyAny` | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 297 | LNG-C6 | 3 | Sized Integers Erase to Unchecked `int`; `u64`/`usize` Truncated to 63 Bits | done (4587e5c4; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 298 | LNG-C7 | 3 | `[LIVE-CONFIRMED]` Broken `as` Precedence & `as?` Ignoring `?` / Crashing on Non-Strings | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 299 | LNG-H1 | 3 | (`02_parser.src:630, 720, 848`): `s_vblock` returns `SBlk` for `break`/`continue`, which `t_has` fails to lower inside `ifblock`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 300 | LNG-H2 | 3 | (`02_parser.src:446-467`): `outer: for .. else` with `break outer val` always fails `[P0002]` (`lop_name` resets `hasels = 0`). | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 301 | LNG-H3 | 3 | (`02_parser.src:75-78, 576, 779-789`): `?` in `lo`/`step` of `for i in lo..hi step k` leaks `Call("__try", ...)`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 302 | LNG-H4 | 3 | (`02_parser.src:357-368`): `s_isst` scans `{` and `then` across the entire indented body, breaking imperative `if` blocks containing `{a: 1}` or inline `if .. then`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 303 | LNG-H5 | 3 | (`02_parser.src:907`; `04_parser_decls.src:1554-1565`): `mu_body` passes `keep = Nil` (shadowed `mut` param returns wrong value/type); `mu_mark` rewrites every `name(` token file-wide. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 304 | LNG-H6 | 3 | (`04_parser_decls.src:1309, 1334, 2175`; `06b_phase3.src:4155`): Global `~prop <name>` hijacks unrelated records (`t4_resolve_call` lacks `__pset_` fallback); `kx_props` eats `}` on single-line records. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 305 | LNG-H7 | 3 | (`04_parser_decls.src:1063-1114, 1231-1236`): Non-literal record defaults (`tags: [str] = []`, `Some(1)`) emit undefined `__df_<Type>_<idx>`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 306 | LNG-H8 | 3 | (`04_parser_decls.src:1091-1097, 1207-1230`): Named/default args fail on methods (mangled before `ag_map`), drop trailing positional/duplicate named args, and leak `__spread` on non-variadic calls. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 307 | LNG-H9 | 3 | (`06b_phase3.src:4062-4073, 4223, 4238`; `04_parser_decls.src:2265, 2278`; `02_parser.src:108`): Operator overloading fails on polymorphic `Neg`/`Index`/`RMul` and record fields (`b.u + 1` bypasses `distinct`); `MatMul` (`@`) is unparsed dead code. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 308 | LNG-H10 | 3 | (`04_parser_decls.src:771-792, 1052`; `02_parser.src:46`): `println`/`join`/`to_str` injected after `opx_prog` ignore `impl Show`; `__lume_fmt` ignores `Show` and `bool` formatting (`"{true:>6}"` -> `"     1"`). | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 309 | LNG-H11 | 3 | (`02_parser.src:962`): Single-line `?`/`fail` in non-`Option`/`Result` fn or top-level leaks raw `__try`/`__fail` instead of `[T0605]`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 310 | LNG-M1 | 3 | (`04_parser_decls.src:2251-2263, 1334`; `01_lexer.src:234`): Associated `type` not validated in `impl`; 1-char/mixed-case `const` fails `kx_allcap`; ALL_CAPS fields hijacked by trait `const`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 311 | LNG-M2 | 3 | (`04_parser_decls.src:2166, 2197`): `@derive(Eq, Ord, Clone)` on `distinct`/`mod N` is a no-op; `@derive(Default)` errors; `@derive(Clone)` emits no `ImplDecl`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 312 | LNG-M3 | 3 | (`02_parser.src:501-512`): Mixing bare `break` and `break val` silently yields `0`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 313 | LNG-M4 | 3 | (`02_parser.src:121`): `cmpchain` calls `add` instead of `addas` (`0 < x < y as int` fails). | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 314 | LNG-M5 | 3 | (`01_lexer.src:246-250`; `02_parser.src:5`): Negative index only works for literals; uppercase `const` fails `DATA[1..3]`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 315 | LNG-M6 | 3 | (`04_parser_decls.src:1403`): `oc_maps` misses int-keyed maps `{1: "a"}`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 316 | LNG-M7 | 3 | (`04_parser_decls.src:1410-1413`): `LUME_TELL_BOOLS=on` ignores top-level `print`, `ExprS`, `ConstDecl`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 317 | LNG-M8 | 3 | (`04_parser_decls.src:771-792`; `02_parser.src:17`): `INT64_MIN:x` overflows; `:8`/`:0>8` rejected; `"abc":x` prints `"0"`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 318 | LNG-M9 | 3 | (`02_parser.src:811-817`): `t_stay` strips `__lume_tryq` only from first call arg and skips `Bin`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 319 | LNG-M10 | 3 | (`02_parser.src:96`; `06b_phase3.src:47`): Note: `?` is postfix-only (`fn f() -> int = ?` is `[P0002]`); only `_`/`_hole*` act as typed holes. | done: `?` is a hole anywhere a value goes |
| 320 | LNG-L1 | 3 | (`02_parser.src:859`): Dead variable `m2` in `s_joined`. | done: the dead variable is gone |
| 321 | LNG-L2 | 3 | (`02_parser.src:408`): `guard let x: T = e` fails parse; `guard let x = 5` silently succeeds. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 322 | LNG-L3 | 3 | (`04_parser_decls.src:2170, 950`): `type Bad = mod 0` compiles and traps at runtime; `[7; -3]` silently returns `[]`. | done (286b9566; tests/language/language_ok.src, scripts/refused_selftest.src) |
| 323 | DOC-C1 | 4 | Fabricated / Stub Target Backends & Store/Boot Packagers Marked `"status":"shipped"` | done 2026-12-20 |
| 324 | DOC-C2 | 4 | Qualification Dossier (`PASS`) & `MANIFEST.sha256` Invalidated Against `v1.2.0` | part 2026-12-20 (the agy, afd39df5): the source hashes of MANIFEST.sha256 are new and the v1.1.0 dossier is marked historical; the 41 ELF hashes are checked with the battery on the Acer |
| 325 | DOC-C3 | 4 | `[research]` / Model-Only Domains Marketed Without Maturity Caveats + Hardcoded Narrative JSON in `lsentience.src` | done 2026-12-20 |
| 326 | DOC-H1 | 4 | (`docs/PROJECT_STATE.md`): Frozen around Nov 2026 — contradicts itself (`:208-212` vs `:305-308`), denies native Windows/macOS toolchains (`:70-73, 296`), denies `.so` output (`:220`), denies Dec 2026 stdlib (`:379-380`). | done 2026-12-20 |
| 327 | DOC-H2 | 4 | (`README.md`): Mixes `v1.1.0` (`:29, 151-152, 485`) and `v1.2.0` (`:13, 39, 47`); stale counts (`114`/`226` vs actual `130`/`395` CLI rows/names; `27` vs `38` targets; `24` vs `31` harness gates; `16` vs `18` `examples/apps/`); overstates Windows parity (`:146` vs open ledger `#177`/`#204`). | done 2026-12-20 |
| 328 | DOC-H3 | 4 | (`docs/LUME_MANUAL_PT_BR.md` vs `LUME_REFERENCE_PT_BR.md`): Still says `(v1.2.0 / Onda 10)` (`:2`), `bool` printed as `1`/`0` (`:195, 965`), stale Wave 10 OmniProof counts (`700`/`162`/`99`/`112`), and completely omits Section `2a` (`2026.51.18` language). | done 2026-12-21: the head names no version, the counts of proofs are gone, `bool` says how it is written (EN and PT), and section 2a is in both references |
| 329 | DOC-H4 | 4 | (`tests/docs/claims_gate.src:13-17, 51, 61, 87-102`): Omits `PROJECT_STATE.md`, `LUME_MANUAL_*`, `QUALIFICATION_DOSSIER.md`, `47-request-ledger.md`, `AGENTS.md`, `CLAUDE.md`; self-pollutes haystack with `/tests/docs`; substring/existence checks only. | done 2026-12-20 |
| 330 | DOC-H5 | 4 | (`docs/47-request-ledger.md` & `docs/42-windows-native-toolchain.md`): Ledger `#207` claims 9 examples run natively (`tests/conformance/native/` has 8, missing `08_shell_script.lume`); `#96` and `#45` marked `done` despite untested core criteria; `docs/42` contradicts itself on Part 5 (`:33`), `epoll`/`io_uring`/`shmem` .. | done 2026-12-20 (the agy, a8bebab8): docs/42 agrees with itself; #207 has its ninth conformance test (b9286e6e); #96 and #45 say what was not tried by hand |
| 331 | DOC-M1 | 4 | (`scripts/lume_legacy.sh`, `lume:12-13, 62-117`): `lume_legacy.sh` is still 3,192 lines handling non-x86_64 hosts, `.lume`/`.lbe`/`.intent`/`.a`/`.o`, `pkg audit`, non-`.src` `fmt`, and `LUME_HOME` `self`; `lume` is 240 lines (comment claims 136). | done 2026-12-20 (the agy, c97a4b9b): the comments of `lume` and `lume_legacy.sh` say what they do |
| 332 | DOC-M2 | 4 | (`examples/0*.lume`, `examples/future/*.lume`): `08_shell_script.lume` has no conformance test; all 6 `examples/future/*.lume` run on nothing (ledger `#208`). | done 2026-12-20 (the agy, b9286e6e): `08_shell_script.lume` has a native conformance test; `examples/future` runs on the three systems (#208) |
| 333 | DOC-L1 | 4 | License mismatch (`PROJECT_STATE.md:17` `MIT OR Apache-2.0` vs `README.md:23, 628` `Apache-2.0`). | done: `MIT OR Apache-2.0`, as the owner decided (2026-12-19); every text that named one license names both |
| 334 | DOC-L2 | 4 | Ledger `#149` (`docs/47:256`) says `"Left: HTTP/3. HTTP/3 (2026-12-18...): httpd3_ok.src 10 tests..."`. | done 2026-12-20 |
| 335 | DOC-L3 | 4 | `lume:12-13` line-count comment drift (136 vs 240). | done 2026-12-20 (the agy, c97a4b9b) |
| 336 | DOC-L4 | 4 | Off-by-one default engine filenames in `compiler/stage1/lsentience.src:546-558` (fixed in `lume_driver.src:3013`, still shifted inside `lsentience.src`). | done 2026-12-20 |
| 337 | gate | all | `tests/harness/audit_2026_12_19_gate.src`, part of the battery: the probes p1 to p13 and a test that must fail for each critical finding | done 2026-12-20 (the agy, 1d4ca68c): p1 to p13 and the SEC-H1 / SEC-H7 regressions; it runs with the battery |
| 338 | found while doing 235 | - | `xs[i]`, `xs[i] = v`, `xs.push(v)` and `xs.pop()` in a loop walked or copied the list at every turn (20000 changes took 6 to 14 s) | done for a variable: an array while the loop runs (`tu_*` in 02_parser.src, rt_cell.src). Left: a list that is a field of a record (`r.items.push(x)`), a top-level loop of a program with a `drop` |
| 339 | found while doing 338 | - | generators, tasks and effects with a handler in a WebAssembly module: refused with [T0902], a module cannot set its stack aside | open |
| 340 | LumeDesk 2026-12-20 | - | `lume build --profile release` (or `ship`) of a program with `pub extern "C" fn`, or with `use std/webauthn_plugin`: [L0001] undefined symbol, lprotect renamed the label and left `.globl` with the old name | done 2026-12-20: a `.globl` function keeps its name (`lp_exported`, test `test_protect_keeps_exported_names`); release `.exe` and `.dll` build and run |
| 341 | LumeDesk 2026-12-20 | - | a law on `count("abcd")` stayed `runtime_checked` | done 2026-12-20: the kernel counts the bytes of a written text (`lk_cfold`) and knows `count(p) >= 0` of a parameter (`lk_cnt_key`); `test_lcert_count_of_a_text` |
| 342 | found while doing 291 | - | the prover does not use the range of a sized parameter (`x: u8`): the sized types are `int` by the time the prover reads the signature, so `ensures result <= 255` of `= x` stays runtime_checked (the range itself is tested at the entry of every call, [T0608]); DONE: the range test the compiler writes, `let _ = (let self = x in if 0 <= self <= 255 then 0 else ctfail(..)) in ..`, is a hypothesis of what follows it (06b `vpb_lift`, lcaas `cs_cg_lift`, the hypotheses of the points `cs_vguard`), and a path that ends in ctfail owes no clause (`vpb_trap`, `cs_cg_fail`): `ensures result <= 255` of `= x` is proven and the kernel certifies it; a bound inside the range is refuted (prover_kernel_ok) | done |
| 343 | LumeDesk 2026-12-20 | - | no regression between versions: the whole battery on the three systems before a version is published, and a fixed test for each defect fixed, the minimal programs of the report among them | part 2026-12-20: tests/regress/lumedesk_ok.src (5 tests: `my_cb` in debug, release and ship builds and runs; `four` is certified, a false law on it is not), in the battery list. Open: a version is made before its battery on the three systems ends (the owner's order: install first, test after) |
| 344 | LumeDesk 2026-12-20 | - | every message names the delivery (the hash in C:\Lume\DELIVERY.txt) and, item by item, the delivery each fix is in | done 2026-12-20: the messages to the LumeDesk say it |
| 345 | LumeDesk 2026-12-20 | - | changes that break code together in one delivery a week, the others only fixes; a warning one version before a break, with the replacement; a command that makes the change in the code (`when` became a form of the language at once) | part 2026-12-20: the rule is written at the top of docs/what-may-break.md (a break goes in the first delivery of a week, told one delivery before; the others bring fixes only), and `lume fix --words [--check]` renames a name that became a form of the language (`when`, `macro`, `embed`) in the sources that define it and in those that use it, the holes of texts too. Open: a warning of the compiler one version before a word becomes a form (no word is to come now) |
| 346 | found while doing 343 | - | the place of a range error [T0608] of a written number and of an undefined name in a hole of a text ([R0200], `"{got}"`): past the end of the file, or at a binding of the same name in another module (embed_c_ok said process.src:205) | done 2026-12-20 (2026.51.24): `cs_num_once`, `cs_hole_word` in lcaas, `ld_locate_number` in the driver |
| 347 | found while doing 328 | - | lmanual's own tests expected the fixed count "700 formal obligations" that 328 took out of the manual (failed on the Mac round of 2026.51.23) | done 2026-12-20 (2026.51.24) |
| 348 | LumeDesk 2026-12-21 | 1 | `--profile release` took 351 s and `ship` 379 s against 95 s plain for the whole app | part 2026-12-21: the time was the protection pass (lprotect hashed the whole assembly with an arithmetic SHA-256, about 250 KB a second): it uses the runtime's block function now; lcaas in release 190 s -> 34 s, lprotect 138.9 s -> 4.6 s, same bytes. Open: keep the work between builds (an incremental release) |
| 349 | LumeDesk 2026-12-21 | 1 | stability between deliveries: each fixed defect with its test, the battery on the three systems before each delivery | part: each fix of 2026-12-20 / 21 has its test (lumedesk_ok, prover_kernel_ok, lprotect, httpd_ok, confine); the battery on three systems is 343 |
| 350 | LumeDesk 2026-12-21 | - | `str_find` without `use std/text`, as `count` and `slice` | done 2026-12-21: the driver adds `use std/text` at the end of the entry when a file of the program calls a public function of text it does not define (`ld_pl_*`); in 2026.51.25 |
| 351 | LumeDesk 2026-12-21 | - | a way to print inside a function, at least in `lume test` | done: `emit(text)` writes from anywhere (measured in a function under `lume run` and `lume test`); the manual says it where it speaks of `print` (EN and PT) |
| 352 | LumeDesk 2026-12-21 (owner: priority 0) | 0 | memory safety at the level of Rust: (1) a proof that the collector is right: fuzzing of the collector and the runtime and a fixed battery of memory cases (C callbacks, a DLL loaded and unloaded, `@soa` copies, `buf_*`) on the three systems at each delivery; (2) the compiler refuses use after move and two mutable references to one value, in code with the collector too; (3) a secret is zeroed in every copy, after the collector moved it, with a test; (4) a list of the unsafe code: every `extern "C"`, `buf_*` and chameleon use; (5) how actors and callbacks from another thread stay free of data races | part 2026-12-21 (docs/61): (1) scripts/memory_battery.src (13 cases) and the fuzzer scripts/gc_fuzz_selftest.src, tests dll_unload_ok / so_unload_ok (`cabi_unload`); (2) the rules were there (O0001, O0011, O0013), now with fixtures of values of the collector; (3) the collector zeroes dead slots, a secret arena is zeroed at reset, `heap_copies` and secret_wipe_ok; (4) `lume audit unsafe` lists the chameleon, cmem, buf_shared, load / store, sym_addr, with --json and --deny; (5) answered in docs/61 (no threads in Lume code; the entry lock; buf_shared + atomic_xadd64). A library unloaded gives its memory back: `__gc_lib_fini` (rt_gc.src) is named by DT_FINI in a .so and by a __mod_term_func section in a .dylib (lasm); a .dll did it already (__win_dllmain). The battery on 2026.51.25: Linux 13 of 13, macOS 13 of 13, Windows (the Acer, over ssh) 12 of 13, and the 13th file passes with 353 |
| 353 | the memory battery on the Acer's Windows, 2026-12-21 | - | `os_keychain_available()` answered 1 in a Windows logon session that has no vault (one opened by ssh; a service account without its profile), where every put fails with ERROR_NO_SUCH_LOGON_SESSION | done 2026-12-21, for 2026.51.26: it reads a name too and answers 0 for 1312 and 1385; `keychain_backend()` stays "os" on Windows, so `keychain_set` answers "unavailable" and a secret never goes to a file unasked; keychain_ok 26/0 and builtins_regress_ok 71/0 in both kinds of session |
| 354 | found by the battery on the Acer | 0 | the frozen seed could not compile the compiler of 2026.51.18 to 2026.51.25: a fresh clone did not bootstrap (the installed toolchain was not touched: it is made by lumec itself). Causes: a parameter named `loop`, others named `use` and `from` (words of the seed), a line that begins with `else` deeper than its `if`, one lambda | done 2026-12-21: names changed, the seed's layout (layout.lume) takes an `else` line as the rest of the line above, the lambda is a function (`uf_volp`); the `lume` script takes `use std/NAME` when it puts the driver together; seed_safe_gate runs the seed over lumec.src when it is built. The whole clean build ran on the Acer (seed, lumec by itself, 161 files in build/bin) |

## Y. Memory safety above Rust, and the map of what is open (2026-12-21)

### Y.1 Rules of the owner for this work
- The memory items come first; every other open item waits.
- Corrections are made by the maintainer; the tool agy only audits, on the exact hash of an installed delivery.
- No test on the Acer, the Dell G3 or the Mac before all the items below are finished on the development PC; then one battery on each system.
- A break is an error at once, not a warning, when it closes a hole.
- Phases 2 to 4 of the audit by agy (386 to 389, 391, 399, 412 to 417; and 426 to 436) begin only when phase 1 (M1 to M17 and the eight items) is closed and installed (owner, 2026-12-21).

### Y.2 Items

State on 2026-12-21, night: 2026.51.26 = 2d58656a is INSTALLED in C:\Lume (51 tools, 0 differ, channel `daily`) and, as the package of a user, on the Dell G3 (C:\Lume and its WSL /root/.lume, `lume self verify` passes). In it: the 8 memory items, M1 to M17 of the audit, the global effect and the prover without state, the failures of the battery, 418 to 424 and 437 to 441. The seed built it and the fixpoint closed. Five defects of the join were found before the install and fixed (the seed and `lock`, closures on wasm, std/sharedmem, std/replay, std/embed_c). NOT run: the battery on any system, the Acer, the Mac; what is open is 442 to 456. The two homes of this PC wait for the owner (`_reinstall_homes2.sh`).

| N | Source | P | Item | Status |
|---|---|---|---|---|
| 355 | found while answering the owner, 2026-12-21 | 0 | the prover and the independent kernel accept a false law about a function that changes or reads state: `law same(x: int) = next() == next()` is proven and certified while the program prints false | open, in work 2026-12-21 for 2026.51.26 |
| 356 | owner 2026-12-21 | 0 | the effect `global`: a function that reads or changes a top-level value that can change says so; [E0200] in a `/ pure` function or a row without it (principle P11) | open, in work 2026-12-21 for 2026.51.26 |
| 357 | owner 2026-12-21 | 1 | [R0209] on a top-level `var` teaches the `cell`; `print` inside an expression says what to write; a manual section "Global state" (EN and PT) | open, in work 2026-12-21 for 2026.51.26 |
| 358 | owner 2026-12-21, memory item 1 | 0 | `unsafe` is asked by everything that reads or writes at an address (mmio, sys_call, cmem, functions of C, the C door of the chameleon, buf_shared), as an error; `lume fix --unsafe` writes it | part: 66d3ca8e (compiler, library, `lume fix --unsafe`); left: a function of C named as a word of the language is not refused, the place of the error names the definition and not the call, `pub extern "c" fn` without a body |
| 359 | owner 2026-12-21, memory item 2 | 0 | arenas without a loose address: a reference checked at every use | done for 2026.51.26: 9a942973 and d70ab521 (`arena_take`, `arena_u8` .. `arena_put_*`; 30 tests) (tested on Windows and, in part, on the Linux of the development PC; the battery of the three systems comes at the end) |
| 360 | owner 2026-12-21, memory item 3 | 0 | safe shared memory: only atomic operations or a lock | done for 2026.51.26: 3f830db6, a1661f7a (`shared_words`, `shared_box`, `atomic` without a lock; 22 tests) (tested on Windows and, in part, on the Linux of the development PC; the battery of the three systems comes at the end). On macOS nothing ran yet |
| 361 | owner 2026-12-21, memory item 4 | 0 | `with alloc` that allocates there; a secret arena keeps and erases the values made in it | done for 2026.51.26: 9be333e8, 7641c90c (the body is freed and zeroed when it ends, its budget is the arena's; a secret arena is locked in memory: measured on Windows and Linux, not on macOS) (tested on Windows and, in part, on the Linux of the development PC; the battery of the three systems comes at the end) |
| 362 | owner 2026-12-21, memory item 5 | 0 | buffers with one writer, the rule of Rust | open, in work 2026-12-21 for 2026.51.26 |
| 363 | owner 2026-12-21, memory item 6 | 0 | the collector verified: marking and sweeping | done for 2026.51.26: gc_proof.src (110 obligations, certified) over the source the runtime is compiled from, `LUME_GC_VERIFY`, and a gate of 38 changes, all refused; that the loads and stores follow the model is tested, not proven (tested on Windows and, in part, on the Linux of the development PC; the battery of the three systems comes at the end) |
| 364 | owner 2026-12-21, memory item 7 | 0 | keys erased from the stack and the registers | open, in work 2026-12-21 for 2026.51.26 |
| 365 | owner 2026-12-21, memory item 8 | 0 | each attack of the audits as a fixed test on the three systems | open, in work 2026-12-21 for 2026.51.26 |
| 366 | audit by agy, 2026-12-21, M1 | 0 | `__lume_unpack` makes a buffer out of any bytes | open, in work 2026-12-21 for 2026.51.26 |
| 367 | audit by agy, 2026-12-21, M2 | 0 | `unsafe` turned off with `let __lume_unsafe = 0`; `pub extern "c" fn` not checked | part: the first is refused since 66d3ca8e; the second in work |
| 368 | audit by agy, 2026-12-21, M3 | 0 | signal_set, promise_resolve, weak_downgrade and the others of that tier trust their argument | open, in work 2026-12-21 for 2026.51.26 |
| 369 | audit by agy, 2026-12-21, M4 | 0 | `__lume_arr_new` / `__lume_arr_set`: sizes that overflow, null | open, in work 2026-12-21 for 2026.51.26 |
| 370 | audit by agy, 2026-12-21, M5 | 0 | buf_sad16x16: a stride that overflows the bounds test | open, in work 2026-12-21 for 2026.51.26 |
| 371 | audit by agy, 2026-12-21, M6 | 0 | `__lume_co_*` called by a program | open, in work 2026-12-21 for 2026.51.26 |
| 372 | audit by agy, 2026-12-21, M7 | 0 | two `mut` parameters given the same buffer | open, in work 2026-12-21 for 2026.51.26 |
| 373 | audit by agy, 2026-12-21, M8 | 0 | a buffer of an immutable `let` changed under a borrow, and used after it was moved | open, in work 2026-12-21 for 2026.51.26 |
| 374 | audit by agy, 2026-12-21, M9 | 0 | a borrow of a local leaves its function through a helper or a container | open, in work 2026-12-21 for 2026.51.26 |
| 375 | audit by agy, 2026-12-21, M10 | 0 | a value of a `resource type` lost without an error | open, in work 2026-12-21 for 2026.51.26 |
| 376 | audit by agy, 2026-12-21, M11 | 0 | [S0001] does not see `s.spawn`, lambdas and containers | open, in work 2026-12-21 for 2026.51.26 |
| 377 | audit by agy, 2026-12-21, M12 | 0 | a `weak` keeps the dropped value alive; clone, drop and upgrade of `arc` are not one atomic decision | open, in work 2026-12-21 for 2026.51.26 |
| 378 | audit by agy, 2026-12-21, M13 | 0 | Guard used after close; the lock of sync starves; atomic() never gives its page back | done for 2026.51.26 in 3f830db6: a closed guard stops the program (at run time), no lock that can starve, the memory of atomic goes back |
| 379 | audit by agy, 2026-12-21, M14 | 0 | arenas: alignment and overflow (points 1 to 3), frozen pages in system calls, frozen store not counted, heap_copies (points 4 to 6) | part: points 1 to 3 done in 9a942973; 4 to 6 in work |
| 380 | audit by agy, 2026-12-21, M15 | 0 | libraries and C: callbacks on another thread, thread identity on static Linux, a failure that leaves an exported call, life of a text given to C, unloading on Windows, [R0207] through a helper, null structure, `par for` | open, in work 2026-12-21 for 2026.51.26 |
| 381 | audit by agy, 2026-12-21, M16 | 0 | bare metal: the full heap begins again over live values, mem.settle, the BSS at boot, mem.src | open, in work 2026-12-21 for 2026.51.26 |
| 382 | audit by agy, 2026-12-21, M17 | 1 | no cleanup after a failure caught by `try`; `with alloc`; spawn and shard as expressions; the collector's account and mark stack; lstack; names missing in the list of `unsafe` | open, in work 2026-12-21 for 2026.51.26 |
| 383 | found 2026-12-21 | 1 | with item 1 in place `lume test` and `lumec --raw` refused their own code ([E0201]); gen_runtime left the old runtime in place | part: corrected in 3b008197; gen_runtime that stops with an error is in work |
| 384 | item 2, 2026-12-21 | 1 | a byte loop over an arena takes about 10 times a loop over a buffer: the checked access inline in the code generator, at most 2 times | done for 2026.51.26: d70ab521 (the time of a loop over a buffer; a loop that also calls other functions: about 2 times) |
| 385 | the battery on the Acer (Linux) of 7480805e | 0 | 602 passed, 38 failed: the cause of each one, corrected without making a test weaker | part: 4 done in ad902918 (the seed runs its own form of decimal, table and query); 34 in work |
| 386 | audit by agy, phase 2 | 2 | ordinary programs without the collector: reuse and release of values decided by the compiler (records, any number of fields, branches), the collector only where it is asked for | open: begins after the holes are closed |
| 387 | audit by agy, phase 2 | 2 | a precise collector: maps of the stack written by the compiler, so that a number is never taken for an address (with 88: a known longest pause) | open: after 386 |
| 388 | audit by agy, phase 3 | 2 | a type for secrets: erased in the heap, arenas, stack and registers, pages kept out of the swap file | open: after 364 |
| 389 | audit by agy, phase 3 | 2 | `unsafe`, assembly, functions of C, shared memory and raw memory of a dependency only with a permission in lume.toml | open |
| 390 | audit by agy, phase 3 | 2 | `@stack_bound(N)` checked by the compiler on every target | open: x86-64 in work with M17 |
| 391 | audit by agy, phase 4 | 1 | README, the description on GitHub and docs/61 say what the tests show, with a table Lume and Rust and a test beside each line | open: publishing waits for the owner's order |
| 392 | item 2, 2026-12-21 | 2 | a type declared in a library module makes programs with undeclared constructors fail (`constructor 'Leaf' is not declared`) | open: to decide whether it is the rule or a defect |
| 393 | item 4, 2026-12-21 | 0 | `lume build --incremental`: two modules with a function of one name made a program that prints nothing and ends with 0; in a new tree the cache could not be written | done for 2026.51.26: a430ce12, 795d4a6d, with cases in incremental_gate |
| 394 | owner 2026-12-21 | 1 | an installation for who writes programs in Lume, as any language has it: the tools, the library, the manual and the examples, without the compiler's sources, tests, seed and maintenance scripts; the installer makes it (`--user`, the usual form), the whole one only when asked for | open: made by hand for the Dell G3 on 2026-12-21 (361 files on Windows, 365 on Linux); to be written in scripts/install.src |
| 395 | owner 2026-12-21 | 2 | the backup copy of the project on the Dell G3 (disk D:) is brought up to date when the owner asks; nobody touches it before | open: waits for the owner |
| 412 | audit by agy, phase 2 | 2 | values with the meaning of values: a list, a record or a buffer that two names hold is copied only when one of them changes it; release at once when the last name goes (part of 386, written apart because it changes what a program means) | open: with 386 |
| 413 | audit by agy, phase 2 | 1 | the compiler refuses a value of an arena that leaves its region ([O0020]); today the reference is checked when it is used (359) and `with alloc` keeps alive what is still reached (361), so nothing dangles, but the error comes at run time or not at all | open |
| 414 | audit by agy, phase 2 | 2 | the collector: asked for with `@gc` where a structure has cycles, sweeping outside the pause, work in pieces with a limit in milliseconds, memory given back to Windows without taking it again at once | open: with 387 and 398 (the mark stack kept between collections is done: 363) |
| 415 | audit by agy, phase 3 | 1 | files, sockets, locks, places of a lane, arenas and secrets are linear in the library: one that is lost is an error of the compiler ([O0004]), also when a failure is caught | open: after 375 and 382, which close the ways around the rule |
| 416 | audit by agy, phase 3 | 2 | `@stack_bound(N)` on ARM64, RISC-V and Windows x64 too, and records and arrays of a fixed size on the stack inside `@no_alloc` | open: after 390 (x86-64); with 403 and 404 |
| 417 | audit by agy, phase 4 | 1 | after the battery of the three systems and QEMU: `lume qualify`, QUALIFICATION_DOSSIER.md and MANIFEST.sha256 made again (324), then `stable` (170), then README, the description and the release on GitHub (391) | open: publishing waits for the owner's order |

### Y.3 Map of the open items besides memory
Counted on 2026-12-21 from this file: 354 items before this section, 258 done with 203, 88 open or in part, 7 outside, and 352 (memory).

- Validation and stable channel: 1, 52, 68, 170, 177, 181, 182, 183, 184, 185, 324, 343, 345, 349
- Speed of the generated code: 35, 37, 84, 85, 86, 87, 88, 89, 91, 92, 93, 168, 195, 196
- Speed and memory of the compiler: 29, 73, 74, 75, 76, 80, 81, 82, 190, 191, 193, 348
- Prover and certificates: 30, 31, 32
- Language and errors: 21, 28, 45, 99, 100, 103, 104, 106, 186, 188
- Systems and targets: 47, 48, 51, 53, 339
- Depth, documentation and house rules: 54, 55, 56, 57, 58, 69, 110, 111, 112, 113, 117, 120
- Debugger, editor, profiler: 96, 194, 197, 198, 199, 200, 201
- Web, databases, services: 137, 139, 144, 149, 150, 153, 155, 156, 157, 158, 159
- Outside (a device, an account, a decision of the owner): 8, 13, 14, 61, 123, 124, 189

Order after the memory work: 57 (the `.lume` extension), then the stable channel, then the speed of the compiler, then the domains of 54.

### Y.4 The `.lume` extension (57), how it ends
No `.src` file in the repository, in an installation, or written by a tool. It is one work, made when all branches are joined:
1. A list of the places that write or look for `.src`: the driver, lmod, amalgamate, gen_runtime, the installers, `run.sh`, the seed's list of files, the editors, the packages, the documents.
2. `git mv` of all files, the 570 of compiler/stage1 with the generated `lumec.src` -> `lumec.lume` first; the names inside sources, tests and documents follow. The 190 files that are `.lume` already include
   seed programs and demonstrations: a name that exists twice after the change is resolved by hand, never overwritten.
3. The bootstrap from the frozen seed and the fixpoint give the same compiler bytes as before, except for the names of files.
4. `lume fix --extension` renames the files of a project and the paths in its sources and lume.toml.
5. The tools stop on a `.src` with an error that names that command, and nothing in the repository can add one again (a gate).

## Z. What puts Lume before Rust, Go, C++ and TypeScript (2026-12-21)

Sent through the owner by the developer who starts a program made only of Lume on the Dell G3 (they looked at 36922f4e). Every point of that analysis is
here; the last column says what exists today, because part of it exists already. Order: after the memory work (Y) and the `.lume` extension (57). None of
these is started. A comparison with another language is written in a public document only with a measurement beside it.

| N | Priority | Request | What exists, and what is left |
|---|---|---|---|
| 396 | 1 | Threads of the operating system inside one process, checked for data races ([E0305], [E0306]), so that work on several processors needs no `os_fork` on Windows | open: a program has one thread; `std/lane` and `std/par` use processes. Design to write first: each thread has its own heap and its own collector, a value is moved or copied from one to another, and only `shared_words`, `shared_box`, `atomic` and buffers with one owner are seen by two. The collector, the arenas, `try`, the coroutines and the Windows layer keep their state in global words today: each one becomes a word of the thread |
| 397 | 1 | One way to write concurrent work: `scope`, `s.spawn` and `chan` on every processor, with a scheduler that takes work from the busy ones | open: `s.spawn` takes turns on one processor. After 396; the same program must give the same answers with 1 thread and with 16 |
| 398 | 1 | Short pauses with a large heap: a collector that works in pieces or beside the program, or one heap for each task | open, joined with 88 and 387. The heap of each thread of 396 is the first half: a pause stops one thread only |
| 399 | 1 | An optimizer that uses what is proven: a check of overflow or of an index that is proven unnecessary is not made | part: also asked by agy (phase 3), with a certificate and the overflow check kept in release. a proven `ensures` has no check at run time, and the loops of 168 test an index once for a group. Left: the facts of the prover for each addition, multiplication and index, with the independent kernel checking each one before the check is removed |
| 400 | 1 | `--profile release` as a real optimizer: registers for the whole function, inlining between modules, loops, vectors made by the compiler | part: 85, 86, 87, 91 to 93, 168, 195, 196 have the pieces and their measurements. Left: one middle form of the program (SSA) on which the passes work |
| 401 | 1 | The central modules of the library are stable, with a promise of what does not change | part: each command, builtin and module has a label. Named: winsys, httpd, sqlite, persist, pty, audio, keychain, web, confine, embed. A module becomes stable when its tests pass on the systems it is for and its public names are in the list that `lume channel add` compares (122) |
| 402 | 2 | A public registry of packages, each one verified and signed (Ed25519) | part: `lume pkg` and the signed registry exist. Left: the public service (an address and a machine: the owner decides) and the check that a package is what it proves before it is accepted. With 389 (`unsafe` of a dependency only with permission) |
| 403 | 1 | Every target complete: Linux and macOS on ARM64 and Windows x64, from one command on any system | part: Windows x64 and macOS on Intel have native toolchains; what `lume targets` says of them must agree. ARM64 has the verified subset only: 51 and 53. Needs a machine or an emulator with ARM64 to test on |
| 404 | 1 | Records on the stack and lists of one type of number without a box for each element (`[f32]`, `[u8]`) in generic code | part: whole numbers and texts up to 7 bytes have no box, `@soa` and buffers keep plain numbers, small records in loops need no memory (168). Left: lists and records of `f32` / `f64` anywhere |
| 405 | 2 | Real kernels on the GPU (CUDA, Vulkan) | open: with 53; the generated text has to be run on a card: no result is accepted from the text alone |
| 406 | 1 | `import c "header.h"` and the C door of the chameleon stable on the three systems | part: both exist, with SHA-256 for the library; the label waits for their tests in the battery of the three systems |
| 407 | 0 | One kit for windows on Windows, macOS and Linux: sharp text (DirectWrite, CoreText), text that can be edited and selected, input methods and accents, lists and tables of any length, charts, Markdown, layout with flexbox and grid, a canvas, screen readers | open. Today: `winsys` (Windows), `cocoa` (macOS), `gui` and `web` (the browser). The new application on the Dell G3 is the first user: its screens decide the order of the components |
| 408 | 1 | The same `view(state)` makes the program for the desktop and the page for the browser | open: with 407; the tree and its events are those of `std/web`, and 407 is the second place where it is drawn |
| 409 | 2 | Editor: completion, contracts on hover, rename, and the screen that changes while the program runs, all stable | part: `lume lsp --stdio` exists (116) and `lume run --watch` starts the program again. Left: the label, and a change of the screen that keeps the state |
| 410 | 1 | `MANIFEST.sha256` in what is installed | IN 2026.51.26 (2d58656a) for the package of a user: the tree of the Dell G3 (Windows and WSL) has `MANIFEST.sha256` and `lume self verify` passes there (386 and 385 files). OPEN: the installer of 394 does not write it yet (the package is still made by a script outside the repository) |
| 411 | 1 | The chameleon stable: Python, JVM, .NET, Node, C | part: they run (docs/59 has the catalogue); the label waits for the battery of the three systems |
| 418 | 1 | First request of the developer of the new program on the Dell G3 (2026-12-21): `lume check` of `runtime/providers/stream_parsers.src` takes 40.3 s, the other modules 0.2 to 1.8 s; it joins `std/json`, `ssrf_guard` and `registry`. The time of the check may grow faster than the program | IN 2026.51.26: the prover works by tests, not by paths (stream_parsers: 77 s -> 0.5 s in the prover; prover_paths_ok). Before: in work for 2026.51.26: reproduced (77 s here, all in the proof of the contracts and laws of `ssrf_guard`, not in the imports) |
| 419 | 0 | The developer of the Dell G3, 2026-12-21: `use std/sh` and `use std/http` together do not compile: both have a constructor `Failed` ([T1001], [T1002]). A constructor that two modules define belongs to its module, as functions and types do | IN 2026.51.26 (code and its own tests; the whole battery is not run yet). in work for 2026.51.26 |
| 420 | 0 | The developer of the Dell G3, P0, 2026-12-21 (the owner: with 2026.51.26): the official way to make native windows: declared layout, scroll, text fields with Unicode, selection and clipboard, dark theme, DPI, lists of any length, Markdown, a view of differences, a terminal on ConPTY, drag and drop, and a canvas with 2D drawing on the GPU. The first part of 407 | IN 2026.51.26: std/uikit and its modules, std/uidraw on Windows, Linux (X11) and macOS (AppKit, never run), std/uiraster, examples/ui/gallery; tests run on Windows and, for X11, on WSL. Left: 446. Before: in work for 2026.51.26: `std/uikit` (tree, layout, widgets, the same on every system) and a drawing side for each system |
| 421 | 0 | The same, P0: a stream of HTTP read as it arrives (SSE by event, a body by piece) in place of the whole answer, and one stable way to run many streams, processes, terminals, a server and a window at 60 frames a second without stopping the window | IN 2026.51.26 (code and its own tests; the whole battery is not run yet). in work for 2026.51.26: `http_open` / `http_read` and one loop that waits for sockets, pipes, processes, timers and window events |
| 422 | 1 | The same, P1: `lume check` of modules that import `std/sqlite` and `lchameleon` takes 10 to 14 s and `certify` 13 to 17 s; the answers of a module have to be kept and used again by every file that imports it | PART in 2026.51.26: parser passes and constant-time walks linear (m1 15 s -> 3 s; three sources that never ended now end). OPEN: under 2 s for a second file with the same imports (2.9 s): needs a parsed module kept per set of imports. Before: in work for 2026.51.26, after 418 |
| 423 | 1 | The same, P2: winsys, pty, audio, httpd, websocket, sqlite, keychain and password stable | part of 401: the label changes when the tests of each one pass on the systems it is for and its public names are written down |
| 424 | 0 | The developer of the Dell G3, 2026-12-21: `lume verify` stopped with "this value has no field 'alone'" at any file with a contract left to run time, and told that the system had killed the worker for memory | IN 2026.51.26 (code and its own tests; the whole battery is not run yet). in work for 2026.51.26: a field had two names after `own` became a reserved word; a worker that stops is told with how it ended, and the files after it go to a new one; `scripts/verify_selftest.src` |
| 425 | 1 | The same: `std/observe` calls `sys_call(228)`, said not to run on Windows | not a defect: run on Windows with 2026.51.25 (`obs_count`, `obs_metrics`, `obs_log`): the time and the numbers are right. The layer of Windows answers this call and `buf_shared` |
| 426 | 1 | The developer of LUMECLAW, 2026-12-21, for after 2026.51.26: post-quantum cryptography. ML-KEM-768 / 1024 (FIPS 203), ML-DSA-65 / 87 (FIPS 204), SLH-DSA (FIPS 205, optional), constant-time (`@secret @no_alloc`, [C0011]) and checked in the machine code; `X25519MLKEM768` in TLS 1.3 and QUIC; `Ed25519 + ML-DSA-65` for releases, licences and synchronisation | open. Nothing of it is in the library today. Needs first SHA-3 / SHAKE; tests with the vectors of NIST and against another implementation; the first of the three after phase 1 |
| 427 | 2 | The same: `@realtime(max_us = ..)`: no pause of the collector, no memory asked, bounded stack and a time of the worst case; `popcnt`, `ctz`, `clmul`, matrices over GF(2); decoders (union-find, qLDPC) | open. There are `@no_alloc`, `@bound(cycles: N)`, `@stack_bound`, `lume stack` and the decoder of the repetition code (`quantum_qec.src`). A bound in microseconds needs a processor whose times are known (Cortex-R, a RISC-V core without caches): on x86-64 it is a measure, not a proof |
| 428 | 2 | The same: bare targets ARM Cortex-R and RISC-V, FPGA cores | open; beside 427 |
| 429 | 2 | The same: `std/quantum`: a type `qubit` used exactly once (no copy, no silent end), uncomputation, contracts on qubits, depth of T gates and ancillas | open. `lume` has `own` and the `qasm3` target, which makes a reversible circuit of an integer function and simulates it (`lqasm.src`) |
| 430 | 3 | The same: QIR beside OpenQASM 3.0, a simulator by state vector and by stabilizers in `lume test` | open; after 429 |
| 431 | 1 | The developer of LUMECLAW, 2026-12-21, for a real kernel, piece 1: a bare target with no system and no collector, ELF64 for x86-64, ARM64 and RISC-V, linker script | part. There: `@freestanding` / `@target(freestanding)`, a kernel in Lume that starts from the image `lasm` writes, without a system and without a collector (x86-64, run under QEMU); `larm64` and `lriscv` compile the integer part only. Left: the whole language on ARM64 and RISC-V (53), the choice of the addresses of the sections, a start by UEFI and by Multiboot |
| 432 | 1 | Piece 2: page frames of 4 KiB and 2 MiB with one owner by type, never in two processes | part. There: `cap[Page]` with `own` (`std/os.cap`), `table.install(own page, at)`, arenas, `with alloc`. The frames are those from 1 MiB to 2 MiB only and are not given back. Left: the map of the memory of the machine, frames of 2 MiB, giving back, one owner for each process, proven |
| 433 | 1 | Piece 3: volatile MMIO and the smallest border of assembly: CR3, GDT / IDT, syscall / sysret, APIC, DMA | part. There: `mmio_volatile_*`, `port_*`, CR3, MSR, `invlpg`, IDT with the page fault and the timer, start of a second processor. Left: ring 3 (GDT with user segments, TSS), `syscall` / `sysret`, the other interrupts, x2APIC / IOAPIC, DMA with an owner; all as builtins and Lume, no assembly by hand |
| 434 | 1 | Piece 4: `@interrupt` handlers and a switch of context with a known bound, checked by `lume stack` | part. There: `@interrupt`, `@stack_bound`, `lume stack`, a switch between two tasks as a demonstration (`cpu_run_2tasks`). Left: a scheduler that takes the processor away from any number of tasks, and the bound of the switch (with 427) |
| 435 | 2 | Piece 5: a microkernel with drivers in user space, started again by a supervisor when they stop | open. There: `std/supervise` for programs of a system; the scheduler, messages and capabilities of `examples/apps/lume_os` with their contracts proven, as models. Needs 432, 433, 434 |
| 436 | 2 | Piece 6: five VirtIO drivers (disk, network, GPU, keyboard, serial), one real machine, POSIX / WASM in user space | open. No VirtIO driver yet; `los.src` has the layers of files and network as models. Tested under QEMU first; needs 433, 435 |
| 437 | 2 | LumeOS / LUMECLAW dev (2026-12-21): `lume build x.src -o build/x.exe` stops with "native bundling cannot write cached bundle" (2026.51.25: "cannot copy source") when the folder of `-o` does not exist | done for 2026.51.26: `ld_bundle_grant` makes the folder of the output first (`hio_mkdir_p`), any depth |
| 438 | 2 | LumeOS dev (2026-12-21, 2026.51.25 on Windows): `lume build --target x86_64-none-raw` and `lume package iso` / `uefi` of a `@target(freestanding)` program stop with `[W0064] --win64 needs a hosted program` | IN 2026.51.26: a program with @target(freestanding) is a kernel for every target and command (kernel_targets_gate). Before: open, for 2026.51.26. Confirmed on 36922f4e: the driver on Windows gives `--win64` to lumec also when the target is a bare image; `lume build x.src -o x.kernel` works |
| 439 | 2 | LumeOS dev: `x86_64-uefi-pe` and `x86_64-none-ihex` refuse a text in an expression (`vga_puts(0, 0, 31, "LUMEOS")`): `[T0900] construct '__str_in_expr__'` | IN 2026.51.26 for ihex (the disk image as Intel HEX, texts and loops in it); UEFI of a kernel is refused by name, the real image is 442. Before: open, for 2026.51.26. Confirmed on 36922f4e for both targets |
| 440 | 2 | LumeOS dev: `lume stack` shows `mmio_volatile_read64 -> mkint -> __lume_alloc_a` in an `@interrupt` `@no_alloc` function (the write closes at 24 B); `lume verify` took more than 55 s on a `@no_alloc` function with a conjunction of 8 calls | IN 2026.51.26: no-heap code never makes a cell (lume stack bounds the handler; a value past 63 bits stops with a message); the slow verify is the work of 418. Left: 444. Before: open. Not reproduced here yet (the developer's file is needed for the second); the first is the boxed case of a 64-bit read; the second is the same cost as 418 |
| 441 | 2 | Found by the uikit work (2026-12-21): `lume check` of a program with modules placed the [R0200] of a hole (`"x {a}"`) at a line of a library whose `##` comment holds `{a, b}` | IN 2026.51.26: lcaas `cs_hole_word` leaves out what follows a `#` outside a text (`cs_hole_cmt`); checked: `e.src:2:13` instead of `hm.src:1:23` |
| 442 | 2 | From the kernel work (2026-12-21): a UEFI image of a kernel that really boots (a loader of its own that calls ExitBootServices); 2026.51.26 refuses `x86_64-uefi-pe` and `lume package uefi` of a kernel by name, because the file written before only imported KERNEL32 and could never run | open; needs a firmware (OVMF) to test with |
| 443 | 2 | The same: `lume build --target x86_64-linux-elf` on Windows writes a PE: the driver picks the form of lumec and lasm from the host and the name of the output, not from the target | open (pass the target through `ld_bno`) |
| 444 | 2 | The same: only the text of a no-heap function itself is rewritten; what it calls (a helper, an `@port` read, `atomic_xadd64`, `buf_get_u64le`) still makes cells, and `lume stack` refuses it (sound, not handled). [E0210] does not know the range of `bit_and` with a mask | open |
| 445 | 2 | From the prover work: `LUME_CHECK_STATE=off` with `certify` makes lcaas write files named `off` and `off.1` in the working folder; `tests/language/dbtable_cases.src` line 95 has a [T2001] warning nobody saw while its check did not end | open |
| 446 | 2 | From the uidraw work: on Linux the picture is painted by software (5000 commands at 1000x700: about 234 ms, against 14 to 27 ms on Windows with the GPU): a builtin that blends a row is the next cut; X11 has no input method and no accessibility; colour emoji are a box; the macOS back end has never run | open |
| 447 | 1 | Left by the memory work of 2026.51.26, the rule of one owner of a buffer: it does not see an element chosen by a number nor what an unknown function value answers in code without annotations; places deeper than three names; a function with more than 12 parts; more than 12 rounds; `buf_addr` under `unsafe`; `buf_shared`, signal, cell and arrays are shared by design | open (docs/61 section 2 has them) |
| 448 | 1 | The same work, arenas: a record forged with the key of the moment reads other used bytes of the same arena | open |
| 449 | 2 | The same work, cleanups: a record written in the function and given up whole on one path and by field on another is refused although it is right; `--incremental`: a module with cleanups falls back to the whole build; `ltv` on a function with cleanups was not shown to refuse (ltv was not built there); the assembler of the seed does not know `mfence` (the rc / arc tier: only a program that uses it) | open |
| 450 | 1 | Never run after the join of 2026.51.26, to run with the battery: seed_safe_gate, the fixpoint of the compiler built by the seed, ownership_gate (117 fixtures were not run through lcaas), examples_gate, ref_examples_gate, cert_source_gate (stops at lstd.src, which was not bound before either), prover_fuzz, kernel_memory_gate, stack_bound_gate, kernel_targets_gate (in no runner list), so_unload_ok, adapt_ok, langs_ok, callback_gc_ok, kafka_ok and jobs_ok (only checked), the 133 files m5 did not check, everything on Linux and macOS. `fuzzrun` `test_a_process_that_ends` failed twice with this PC loaded (cause not proven) | open |
| 451 | 2 | Tests that the lists do not hold yet (mem/tests_all.txt, run.sh): sharedmem_ok, arena_ref_ok, with_alloc_ok, gc_verify_ok, buf_owner_ok, key_traces_ok, unwind_cleanup_ok, uncaught_cleanup_ok, unwind_interp_ok, unwind_region_ok, gc_proof, memory_attacks_ok, library_memory_ok, library_unload_ok, runtime_guard_ok, global_state_ok, embed_enum_ok, evloop_ok, http_stream_ok, sse, uidraw_ok, uiraster_ok, uidraw_x11_ok, uidraw_mac_ok, uikit_ok and the tests of each ui module, prover_paths_ok, parser_scale_ok, check_scale_ok, ctorname_selftest, verify_selftest; run.sh must call kernel_memory_gate, stack_bound_gate and kernel_targets_gate | open |
| 452 | 2 | Sources that still stop at [E0201] (they call the system or memory at an address without `unsafe`): langs_ok, lume_os/kernel_qemu, serial_repl, bench_http, optfuzz, webauthn_plugin_selftest, audit_2026_12_19_gate, builtin_edges_ok, dll_unload_ok, secret_wipe_ok, tight_loops_ok, atomic_compactor_ok, the fixtures inside binder_selftest and lsp_selftest; `unsafe fn` inside `when` is [P0002]; `docgen.src` and `apidiff.src` do not know `pub unsafe fn`; `future_selftest.src` fails with [E0200] (io.src:15), in 2026.51.25 too; streaming_chat is outside examples_gate (it needs `test --own`) | open |
| 453 | 2 | The manual of 2026.51.26 states facts taken from the reports and not confirmed in the code: the 64 KiB stack of a kernel, "64 texts" kept for C, `LUME_GC_VERIFY` "about three times as long", `buf_bits_ue` / `buf_bits_se` answering -1 past 32 bits, the -1 of `buf_sad16x16`, the 2^40 places of an array, which values a task and `par for` refuse, "HTTP/1.1 only, an answer in gzip is refused"; `vga_puts`, `vga_fill_row`, `vga_scroll_up` are tagged as asking `unsafe` while one report says they do not; section 11 of the reference, "Changed in this version", is old text; the status `experimental` of the new modules is a choice of the writer. Each one: confirm in the code or by a run, and correct the text or the code | PART, after the install (goes in 2026.51.27, not installed): confirmed in the code: the 64 KiB stack of a kernel (rt_krn), the 64 texts kept for C (`__rt_x_keep`), -1 of `buf_bits_ue` / `buf_bits_se` past 32 bits, -1 of `buf_sad16x16`, the 2^40 places of an array, `vga_puts` / `vga_fill_row` / `vga_scroll_up` under `unsafe` (the table says `uns`); section 11 of the reference written again for 2026.51.26. OPEN: the time of `LUME_GC_VERIFY`, which values a task and `par for` refuse, the limits of the streams, the status of the new modules |
| 454 | 2 | Streams (421): HTTP/1.1 only, an answer in gzip is refused, no real provider was tried, a child on Windows does not see the variables of `os_setenv`, nothing ran on macOS | open |
| 455 | 2 | std/uikit (420), what it lacks: Markdown without reference links and footnotes; the terminal ignores OSC 52, does not reflow lines on a new size, and `ui_term_fit` must be asked by the program; a difference of more than 1000 changes is right but not the smallest, no n / p keys; marked text does not cross virtual rows; the accent colour of the system is not used; a `ui_source` without handles is asked only when the loop wakes; in the gallery only two tabs were opened in a window and none was clicked; on Windows the IME, UIA with a real reader and drag and drop with another program were tried in part. Nothing of uikit ran on Linux or macOS | open |
| 456 | 2 | Small ones seen on the way: `lume verify .` takes a folder for a file; `LUME_GC_VERIFY=""` (empty) is refused; `httpd_run` answering "cannot listen" on the LumeOS developer's PC was not reproduced here (waits for his `netsh` and `netstat` output); `own_flow.src` and `name_flow.src` do not check alone (they are pieces of the compiler); `buf_wipe` got the mark `w0` at the join (it writes its buffer) and the owner rule over it has not met the whole repository yet | open |

Order proposed: 410 with 2026.51.26; then 401, 406 and 411 (tests and labels); 407 and 408 beside the new application; 396, 397 and 398 as one piece of
work; 399 and 400; 404; 403; 402, 405 and 409.
