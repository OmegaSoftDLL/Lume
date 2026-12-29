# Changelog

All notable changes to the **Lume** programming language and self-hosted toolchain are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

- 2026.52.9: `lume check` tells one mistake of types once. `lume fmt` reads a function whose parameters have a type declared elsewhere in the file (1146; not in an installed version). Windows: a drawing of std/uidraw nobody sees leaves no handle on a computer without a graphics processor (1145).
- 2026.52.9: std/serial, std/xml, std/jwt, std/smtp, std/redis, std/nats, std/websocket, std/pty, std/confine, std/winsys, std/evloop, std/tls, std/oidc, std/oauth, std/amqp, std/mysql, std/kafka, std/jobs, std/grpc, std/config, std/vault, std/observe, std/deflate, std/saml, std/pgschema, std/tablenet and thirty more modules have the types of what a program gives them written (ledger 1018).
- 2026.52.9: `lume build --target lumb` takes the whole language: a portable file that `lume run X.lumb` runs on every system on a machine written in Lume, with nothing installed (LumeForge 11, ledger 1046). `wasi_run_live` of std/wasmrun gives a program the streams of the process. `lume registry` finds the tools of an installation of Windows (1142); a library of Go is called on a stack of its own (1132); a T0604 is told at its operator.
- 2026.52.9: `std/quantum`, qubits the compiler does not let a program copy or forget, with an exact machine of at most 20 qubits and OpenQASM 3.0; `@realtime(max_us = T, mhz = F)`, a budget of time by the cost model of `@bound` (LumeClaw P4.3, ledger 1006).
- 2026.52.9, Windows: a library written in Go is called on a stack of its own, by the first thread of a program too (1132); `lume registry` finds the tools of an installation (1142). A file with no `use` may write `@shape`.
- 2026.52.9: `lume build X.src -o X.wat` and `lume agent c-export` write the module the program is: `and`, `or` and the operators that wrap came out as an addition, a called function was missing, an overflow did not stop, and `wasm_hex` was the same for every function (ledger 1138).
- 2026.52.9: a decimal is equal to the integer of the same value (`5.00 == 5`), in lists and records too, and a program with an `impl Ord` compares the two rightly: `5.00 <= 5` was false there, with nothing said (ledger 1129).
- 2026.52.9, Windows: `os_kill` ends a child that became another program (1130); `lume run --watch` and `next` of std/httpd change the program of a server (1133); `lume repl`, `lume qualify` and `lume registry publish` run what they build (1134); a library written in Go starts inside a Lume program (1132).
- 2026.52.9: the cryptography runs against Project Wycheproof and ACVP of NIST (`scripts/crypto_vectors.src`, a job of the CI, docs/71). They found that `ecdsa_verify` of std/tlspki took a signature that is not in the one form of DER; it is refused now.
- 2026.52.9: a delivery is signed with ML-DSA-65 (`MANIFEST.sig`): `lume self verify` says by whom, `lume self update` refuses an unsigned package over a signed installation; `lume self new-key`, `lume self sign`, `lume package user --sign`. `lume parts` lists all that goes into a program (CycloneDX 1.5).
- 2026.52.9: a promise that is false for a text, a record, a list or a variant of an enum is refused with the value that shows it ([V0001], status 3), where it was left to the run (LumeForge 53, ledger 1119). `lume fix --types` no longer writes `int` where the code only asks for a number and only the tests give a whole one.
- 2026.52.9: `lume new client .. --target web`, the typed client of a service for a page of std/web, over std/webclient (LumeForge 52, ledger 1118).
- 2026.52.9: std/webtest, a page of std/web in a test without a browser; `lume test --target=wasm32-web-dom` runs the tests that start a page in a browser of the machine (LumeForge 55, ledger 1121). `webauthn_verify_attestation` takes what `web_passkey_create` gives, and the reader of CBOR is a module, std/cbor (LumeForge 54, ledger 1120).
- 2026.52.9: `lume fix --types` writes the types a program already shows in its signatures. The library was gone through with it (ledger 1018, 1044, 1096).
- 2026.52.9: a task has a type of its own, `task[T]`; one that was not awaited is refused where its value is used (ledger 1115). A function of a program called `cell` or `len` no longer changes what the library does.
- 2026.52.9: std/regex: a search is about 8 times faster in a long text (a table of the bytes a match can begin with; a repetition of one character is a loop). `scripts/measures.src`: seven measures for each delivery.
- 2026.52.9: `fn show(x) = print x` on one line (LumeForge 5). `lume check` and `--json` tell the errors of names and of types together (LumeForge 4). [W0023] for a long decimal in a product (LumeClaw P3.3).
- 2026.52.9: std/disktable, a table on the disk with an index: it opens at once and reads one key without loading the rest, over the same file as std/persist (LumeForge 9). std/tablenet lends such a table to programs on other machines, with a lock, a queue of jobs, values that end, and cells that go on from their state when their machine is gone. Programs that change a table at the same time share the flush of the disk. Fixed: the connections of cells_serve end when it is killed; `net_wait` over a pipe on Windows. Fixed: decimals compared with zero in programs that use std/decimal.
- 2026.52.9: `lume channel add <version> --no-notes`; `lume self update` changes each file by itself; `lume run` takes away what a killed run left.
- 2026.52.9: LumeForge 36 to 51. A type error is told at its own file and line, for each function that has one, and a record with a field missing at the place that makes it. The first `lume check` of a program with std/embed_c went from minutes to seconds (the functions of the compiler that have their effects written are read by their first line; `--full` reads every body), and a `print` of a module of the library no longer holds in a program what it names. `lume fuzz` is led through the parts of an `and` / `or`. The kernel of `lume certify` checks a law over two bool parameters. `gunzip_str_try` answers where `gunzip_str_max` stops. SHA-2, SHAKE and random bytes on wasm32-wasi. `confine_run` and `chameleon_run` answer `code` beside `status`. The rows that boxes nobody closed left in the list of a folder are taken away. `lume --version` in a box names the delivery, or says that it cannot read it. `lume manual ai` lists only the modules an installation can use.
- 2026.52.9: std/session, std/persist and what a program calls of std/httpd have their types written (LumeSCADA D1, LumeForge 2; ledger 1018). A value that passes through a function with `any` keeps its type in a function with no name (1127). `lume fix --types` writes the type of a record only when a call shows it; it guessed by the fields, and a guess could stop a program that worked (1128).
- 2026.52.9: `--json` answers what the command does: the warnings are in `diagnostics` (`severity` "warning"), and what [W0006] and the `[check]` of lume.toml refuse is refused there too; `lume test` reads that `[check]`; a mistake in lume.toml is `[E0232]` (ledger 1126). Eleven more diagnostics have an `edit` that a program can apply: R0208, T0601, T0607, T0619, T2002, D0004, O0001, O0002, W0006, W0018, W0023 (LumeSCADA 45-B, ledger 994).
- 2026.52.9: an example for each module of the library (`examples/library/NAME.src`), run by the examples gate against what it says it prints; `lume explain MODULE` and `lume manual ai MODULE` show it (LumeForge observation 7, ledger 1047).
- 2026.52.9: a process made by `loop_aside` of std/evloop knows when the program that made it is no more: a server started aside went on alone, holding its port (ledger 1125).
- 2026.52.9: `lume build --effects` writes its note in a library (`.so`) and in a program that loads libraries too, with a line `loads NAME ..` (LumeOS 35).
- 2026.52.9: `lume tv --image` follows functions that call `mem_copy`, `mem_set` and `krn_slot_*`, and ends with status 2, not 1, when nothing differs and something could not be followed (LumeOS 30).
- 2026.52.9: a cell, a signal, a promise or a list given where a plain value is asked is refused, and so is `c + 1` with a cell (LumeForge 56).
- 2026.52.9: a text given to a parameter whose type is written answers `T2001` in `lume check` again (2026.52.6 to 2026.52.8 answered `[T0604]`, made for a parameter with no type; LumeForge 30). `[W0003]` names only the modules the file of the use sees: a module the file does not import, reached through one it imports, was named among them (LumeSCADA D2, ledger 1075). `[W0006]` (a text with `}}` and no open brace before it) is refused instead of warned; `LUME_W0006=warn` or `braces = "warn"` in lume.toml keeps the old way, a package is only told (LumeForge 22). std/regex does not try again a place where the search failed: `(a+)+$`, `(a*)*b`, `(a|a)*c`, `^(\w+\s?)*$` on 26 letters take 0 to 3 ms (more than 45 s each before), with the same answers (LumeForge 19). For kernels (LumeOS 40 to 44, 35): the arms of a prelude `match` whose constructor the program never makes are cut, so `xs.all(fn ..)` no longer puts `any` and the calls 7, 35, 42, 61, 72 in the note of effects; the note has a line `jumps yes|no` and `checked calls`; `@region(n) type` places each field of a piece of memory (`at N`), with [T0618] for a field that crosses another or passes the size; `x as int` of a 64-bit value makes nothing in the heap (it made 4 cells); `delivery = ".."` in lume.toml refuses another delivery ([E0231]); `lume build --no-lines`; `lume_build()` (LumeSCADA 55); the places of [R0200] are the ones of the program (LumeSCADA 53); `"{5..}"` in a text compiles again. A loop over the bytes of memory through a pointer (`p[i]` of `ptr[u8]`, `ptr[u16]`, `ptr[u32]`, a field of 8 to 32 bits of a layout) is one load a turn: 16 MiB summed in 30 ms (289 ms before); `kernel.buf_in(at, size)` is a buffer over a region with its head inside the region (LumeOS 42). `mem.keep(v)` and `mem.back(bytes)`: the whole state of a kernel as bytes and back, functions too (LumeOS 37). `@syscall_of(os, N, "name")` over a function with no body is a call of the system the compiler writes: no `unsafe` in the program, `checked calls` and a line `names` in the note of effects; the note of a program for Linux no longer has the numbers of the layers of Windows and macOS (LumeOS 35). An operand of `asm` with no register of its own no longer gets a register the text of the `asm` names. `lume tv --image`: the certificate of a call with no argument, a function whose body begins with an `if` on its own line is followed, a handler of `@interrupt` with the twins without heap it calls is followed (LumeOS 30: 13 of the 21 by the first two, 4 by this one, reproduced on small kernels), and `lume build --plain-loops` for the loops over numbers. A kernel runs guests: `kernel.svm_run` (AMD-V), `kernel.vmx_run`, `vmx_read`, `vmx_write` (VT-x), `kernel.fpu_save` / `fpu_load`, `kernel.cpu_data` / `cpu_data_set` (LumeOS 36).
- 2026.52.8: the memory of a kernel with threads (LumeOS 39, ledger 1072): `mem.give_back()` gives back now what nobody holds; a thread born inside a `mem.turns` or a `mem.within` no longer makes what is in the heap stay for ever; a word left of a value that was given back held the whole end of the heap, and the next loop or `mem.within` found the heap full; `mem.heap_size()` is the size of the heap with threads too. `crypto_chacha20_xor`, `crypto_poly1305` and `crypto_sha256_blocks` take a byte buffer (`kernel.buf_at`) as data, and the cipher may write where the data is: a kernel ciphers and sums the memory of a driver and makes no text.
- 2026.52.7: std/persist changes a table inside a box of std/confine on Windows: a private file a confined program makes can be opened again by it (the list of the file has the container of the box too; it had the user alone, and the second change stopped at `cannot write t.tbl.lock`). scripts/confine_private_selftest.src (LumeForge 29, ledger 1077).
- 2026.52.6: `lume certify` checks the term of a law over a truth value and names the terms the kernel did not check (LumeForge 26); `lume prove` says why a law is not decided (21); a hole of a text cut short is told at its own line (22); `LUME_W0006=error`; `lume explain T2001` and `T0001` name each other (3); `app_share` takes a path of MSYS. std/http connects to public addresses only with the policy `"https+public"` (24) and reads an IPv6 address in a URL; [W0021] for a module found outside the project (25); std/confine gives a folder of `write` on Windows (27); `httpd_openapi` describes a service from its routes (23); a call that gives a text to a parameter used in arithmetic is refused, and `[check]` of `lume.toml` asks for written types ([T0617]) (2); an `if` under `or` is proven and certified, the `why` names what stopped the proof (21); `re_check` refuses a least above the most (19). `lume check --json`: the flat `file`, `line`, `col` of a diagnostic are the place of its span, and `fixit` is empty when there is no fix to give (LumeSCADA 45-B). The line `calls` of the note of effects is `any` for bytes written in the code, `int`, `sysenter` and a number that may have changed; the manual says what the line promises and the ranges of numbers of Lume (LumeOS 35).
- 2026.52.5: `lume check` and `lume run` inside a box of `std/confine` with the plain limits on Windows too: an install lets the application containers read the compiler (`std/appshare`, `lume self share`), the installation is shared by every box and written by none (LumeForge 1, ledger 1041). `std/mcp` serves the tools of a program over the Model Context Protocol (the standard input and output, or a route of HTTP). `std/failure`: `failure_take(fn() => work)` takes a failure of the library and the program goes on. `std/regex`: `re_check(p)` tests a pattern, `re_search_max(p, s, steps)` and its sisters leave a search after a limit of work. `lume manual ai for` has rows for stdin, failure, try, mcp. `--outside required` in two words (LumeForge 18, 19, 20, 13; ledger 1057 to 1059).
- 2026.52.4: The cache of the commands has a size, `LUME_CACHE_MAX` (2G when not said): it grew without end, 7 GiB in one installation (ledger 1055). `lume check` and `lume run` work inside a box of `std/confine` with the installation read-only and shared, on Linux and on Windows (LumeForge 1): `read` of `confine_limits` is granted on Windows (the folder is given to the container of that box alone and taken back when the box closes), and an installation the user cannot write in sends the work files to `lume-cache` in the temporary folder. `lume build --effects` writes a fifth line in the note, `calls 1 9 10 .. [any]`: the calls of the system the program can make, by number (LumeOS 38, ledger 1032 a, 1036). `lume prove` follows a function that branches on a truth value it is given (`if was then ..` with `was: bool`, called with `true`, `false` or a parameter of the law; LumeForge 16, ledger 1054). `--outside=required` (certify, verify, verify-cert, verify-binary) makes the command fail when the judges from outside did not run (LumeForge 13). With `LUME_CACHE_DIR` the work files of a command go to that folder too, not to `/tmp`: `lume run` and `lume check` work inside a box of `std/confine` on Linux with the installation read-only (LumeForge 1, first half). A kernel with threads: `mem.within` and `mem.turns` give memory back after `kernel.ctx_new` (the stack was looked at from inside the runtime, whose frames held values of work that was over; LumeOS 39, ledger 1034).
- 2026.52.3: the prover no longer gives up a function with four comparisons of text in a program that has decimals (`use std/table`, `std/decimal`): a condition that unfolds nothing uses none of the three rounds of unfolding; `f(..) == false` and `== true` are proven as `not f(..)` and `f(..)` are (LumeForge 1, 2; ledger 1033, 1050). The wipe of a secret follows a second name of the value a function gives back: a value that a cell still holds is not made zero (found by the judge from outside; ledger 1053). `LUME_CACHE_DIR` names the folder of the cache and of the work files of the commands. `lume explain NAME` shows what the head of the module says about the function, `lume manual ai MODULE` the whole head; `for database`, `for storage` and `for table` list `persist` and `kv`. `fn show(x) = print x` says that `print` is a statement. `lume fmt --help` says what is written; the message of a file that is not in the canonical form names the command that writes it. `lume certify --outside` says on the screen when the judges did not run.
- `lume build --effects` (x86_64-linux, a static program): the effects of all the program reaches, in a note of its ELF (PT_NOTE, name `Lume`, type 1) that the kernel which loads it reads; `unsafe` and `asm` are counted there, and `checked` says whether the checker saw everything. `lume effects PROGRAM` reads the note and prints the digest of the note and of the program (LumeOS 35, ledger 1031).
- 2026.52.1: the cut of the library keeps `pmap_of` and `pset_of`, which the compiler calls for `pmap{..}` and `pset{..}` (2026.52 refused such a program with [R0200]; found by the sweep of every source with the cut on against off). `lume genesis` builds a whole-language target as `lume build --target` does: 8 of 8 again.
- A kernel: the bytes of a file no longer fill the heap inside `mem.turns` (a word of a buffer made before the loop that looked like an address kept the turn); `mem.heap_used()`, `mem.heap_size()`, `mem.heap_kept()`; the message of a full heap has its numbers (ledger 1023).
- A module for kernels is tested and verified on the host: a call of std/kernel there stops with its reason, where it did not link (ledger 1024).
- The cut of the library keeps a function called as `unsafe M.name(..)` (ledger 1025).
- `os_kill_tree(pid)` on Linux ends a shell before the line after its `sleep`: the child is stopped before what it started is ended (it woke up and went on; LumeDesk issue 154, ledger 1026).
- `gc_headroom(bytes)` (std/arena): how far the heap grows past what is alive before the collector runs, set by the program itself. A program that runs for months in little memory calls `gc_headroom(65536)` once (LumeOS 34, ledger 1030).
- `lume prove --replace=OLD_TAKES,OLD_GIVES,NEW_TAKES,NEW_GIVES FILE`: the contracts of a cell and of its next version compared for every value, not over examples (ledger 1028).
- [W0018]: `toint` given a number says so at the build, with `f64_int` as the fix (ledger 1000).
- std/uikit: a command given where a message is expected (`ui_run(fn() => ui_send(m))`) is done as the command; it stopped the program (ledger 1017).
- `lume check --json`: the `edit` of an undefined function is the `use std/NAME` line, or the name Lume has for it (ledger 994).
- A project names the version of Lume that builds it: a file `.lume-version` in its folder, one line, a version or a channel (ledger 1010).
- The product of two decimals that does not fit says so, and how to write a floating number, in the place of "integer overflow" (ledger 1001).
- `lume tv --json`: `finding` tells a function whose code differs from one the validator could not follow (ledger 995).
- Each package of a release carries DELIVERY.txt, the commit it was made from: `lume --version` and `lume manual ai` name the delivery (ledger 974).
- `lume manual --export` writes two Markdown comments around the text, so that a generator of sites (Jekyll) shows its double braces as they are (ledger 975).
- A program of many modules is checked, built and proved in a fraction of the time: the functions and laws of the library that nothing in the program names are left out before any tool reads them (lmod `lp_recs`, ledger 982). A program with std/http, std/httpd, std/sqlite, std/uikit and std/arena: `lume build` 50 s to 11 s, `lume build --cert` 115 s to 14 s, `lume check` to 4.5 s. `LUME_PRUNE=off` keeps everything; tests/harness/prune_names_ok.src keeps the names the compiler calls by itself. A file of the tree of Lume itself is read whole (its `lume test` runs the tests of the modules it imports); `LUME_PRUNE=on` cuts there too.
- A buffer that might be a text was taken for a buffer for certain two calls later, and a correct program was refused with [T0001] (`o.err` of `sqlite_open`; ledger 979).
- A type error inside a method, or one found by the pass of buffers, names the file and the line of the program, not a line of the library, and the names as they were written (`Box.show`, not `__impl_Box_show`; ledger 980).
- `{a, b}` inside a text is text (ledger 981).
- An undefined function with the name another language uses gets the name of Lume: `list_len(x)` and `str_trim(s)` say `x.len(..)`, `x.trim(..)`; `sort`, `to_upper`, `fs_write_bytes` too (ledger 981).
- `lume build --cert` ends with 3 while something is not proven; `--except=NAME,NAME` takes the ones of the library by name (ledger 986).
- A module of research in a build: [W0017], and [E0221] with `--profile release` or `ship` (ledger 985).
- `lume manual ai for <word>` says how far each module of a row can be trusted (ledger 984).
- The guide for AI agents (`skills/lume/SKILL.md`) is one page that sends to the installed `lume`, with one program that was checked, tested, run and proved (ledger 983).
- The middle word of maturity is `tested` (ledger 988).
- The targets: `--target` of a Windows, macOS or Android program compiles the whole language; `wasm32-wasi` has files and arguments; a target that cannot hold a form of the program refuses it with [T0901] (ledger 976 to 978).

## [1.3.0] - 2026-12-26

The public release of the delivery 2026.51.35, with everything the deliveries 2026.51 to 2026.51.35 brought. What may break a program written for 1.2.0 is in
docs/what-may-break.md, version by version.

### 2026.51.35

- The one-line installers put `lume` in the PATH and give the guide of the language (`skills/lume`, in every package now) to the AI agents of the machine;
  install.sh runs in any `sh`, with curl or wget (ledger 972).
- KNOWN LIMIT, not new (nine of these kernels were compared, their machine code is the one of 1.2.0): on AMD Zen 3 and Zen 4 (family 19h) the time of some
  constant-time kernels of `lcrypto_tls` depends a little on the value of the bytes, a few cycles in a call. The code has no branch and no address made of a
  secret; the cause is open. It was not seen on the Intel and AMD Zen 5 machines measured. The gate of the cryptography warns there about a small
  difference, and fails for a larger one and on every other processor (ledger 965).
- A text could be CHANGED in silence, from 2026.51.29 to 2026.51.34: in a program that calls a field or a function parameter named, say, `end`, a text
  with `res.end(` inside braces went out as `res.__rf_end(`. Build again the programs that write JavaScript, C or the like in their texts (ledger 945).
- `lume tv` could accept a jump over the untagging of a number; it asks for a canonical number now (ledger 944).
- A map with several keys that are expressions, and `m[k]` with a name of the top level (ledger 942). `fs_read_file` of a directory is empty on ext4, it
  stopped with "out of memory" (ledger 946). `lume check --full` tells [I0004] at the function (ledger 947); `lume explain` finds generic functions
  (ledger 948). The coverage of the tests leaves `@model` functions out (ledger 951).
- macOS: a confined program may use the tools of an Xcode with another name or in another folder, the one `xcode-select` names (ledger 970).
- A buffer given where a number or a text is written is [T0001]: it was a second owner that nobody saw (ledger 821).
- `lume tv` validates a function that calls itself, also when the call is a jump back and the function has a specialized body beside the general one, and a function that reads or writes the memory of a device or a port: the same operations, on the same places, in the same order (ledger 856). Two calls of a function that is not pure arithmetic are no longer taken for one value.
- `lume tv-rt` proves 23 routines of the runtime on their machine code, it was 18: the sums of code without the heap and the comparison of `>` (ledger 901).
- A large program starts faster: the table of functions and lines is not touched at the start (ledger 840).
- Windows: a program is guarded (Control Flow Guard). A call by address goes only to what may be called; to any other place the system ends the program with 0xC0000409 (ledger 835).
- `aarch64-linux-elf`: the system chooses the place of a program, and nothing in it may be written and run (ledger 836). macOS: the code of a program and of a library can no longer be written (ledger 837).
- `lume adapt /usr/lib/libz.dylib`: a library of macOS itself, by its description of the developer tools (ledger 885).
- std/cells: a program made of cells, parts with a memory of their own that answer messages, with a contract for each; one that ends is started again and takes nothing with it, and one may live in a box the system enforces, on another machine (std/cellnet, over std/noise) or be a WebAssembly plugin (std/cellplug, std/plug) (ledger 888, 890; docs/67).
- `cells_replace` puts another version of a cell in its place while the others work, after `cells_compare` looked at both contracts (ledger 889).
- `lume adapt THING` finds out what a thing is, a library, a `.jar`, a program of .NET, Python or Node, a database, an address, and writes the module of Lume that speaks with it (std/discover, ledger 885). std/membrane holds what comes back to a written contract, and runs a function of Lume beside the foreign one until they agree (ledger 886, 887).
- What an argument is made of is checked: a `Box[str]` where `Box[int]` is written is [T0616], a field read from an option [T0615] (ledger 891, 892, 912).
- std/wasmrun runs exceptions and calls in tail position, and programs that Lume built for the page (ledger 917). std/http takes a server of TLS 1.2 when `tls12` says so (ledger 918), and so do `http_policy` and `api_client` (ledger 925).
- In a module, a parameter with the name of a method of lists is the parameter, also in a function with parameters of type (ledger 915), and a private name after `..` is found (ledger 914).
- The installer takes away the stages of a build and the launcher that an install long ago left beside the tools (ledger 824).
- The seed alone (Linux on aarch64 and riscv64) joins modules and writes the other targets again, and stops at a function it does not have instead of taking 0 for its answer (ledger 935).
- `lume tv` accepts no kernel whose runtime routines are not verified (ledger 938). `lume compile` of a kernel gives a text the assembler takes (ledger 936).
- Kernels (LumeOS): memory is given back with threads alive, and after each call of a user's program (ledger 908); a kernel of some sizes did not start, because its own code lost the right to run while the page tables were made (ledger 909); `lume package slots` makes a disk with two places for a kernel, a count of tries and the way back, by BIOS and by UEFI, and `lume build --boot-lba N` (ledger 894).
- `mem.attempt` of a kernel with threads answers `None` when the heap gets full; it stopped the kernel (ledger 922).
- In a program built with `--protect hardened` or `max`, a comparison of numbers with a fraction could be wrong: `f64(2) > f64(1)` was false. Build such a program again with this version (ledger 927).
- The hidden texts of a protected kernel are opened once, when it starts; each use of one took heap, so a loop that makes nothing filled it (ledger 927).
- `lume tv` reads the handlers of interrupts of a kernel whole: the sums, products and numbers of code without the heap are proven on their own code (ledger 901).
- A contract that does not hold is told at its `ensures`, in the module that has it, as before 2026.51.34, which told a call (ledger 928).
- A name of `for` wins over a function of the compiler where it is called, as a `let` does (ledger 931); `kernel_boot_entry` is looked at by [K0006] again (ledger 930).
- `lume adapt THING` refused every thing it was given (ledger 924). When the assembler refuses a program, no empty output file is left behind (ledger 926).
- A kernel with threads whose heap was nearly full of living values stopped with a triple fault (ledger 923).
- `asm` and lasm know the instructions a kernel asks for that they refused, in all the usual forms (822 forms compared byte for byte with GNU as); numbers in hexadecimal, `.byte`, and more than one name after `clobber` (ledger 902).
- The cartridge of `lume build --target safetensors` carries the certificate of `lume certify`, the same hash (ledger 952). `lume self-prove` passes again: its
  probe of [K0006] asked for something that is right since 2026.51.34 (ledger 954).

### 2026.51.34

- An executable of Linux (x86-64) has its code in memory that cannot be written and its data in memory that cannot be run, and the system chooses where it stands, in each run, on Linux and on Windows. It runs in a service of systemd with `MemoryDenyWriteExecute=yes` (LumeSCADA, ledger 833).
- A comparison with a NaN answers false and the program goes on (LumeSCADA, ledger 829).
- `t[0]` reads the place of a tuple (ledger 828), a line that begins with `{` after a `let` is another line (ledger 831), and a function without a name keeps the type f64 (ledger 832).
- std/web: `h_on_keys` prevents the usual action of the keys it names, so Tab goes on working (ledger 830).
- Security: std/pgsql and the clients on std/wire took a host that only begins with `127.` for this computer and went without TLS (ledger 834).
- On Windows a drawing of std/uidraw reads the tables of the system without a search by name for each (ledger 827).
- The line in a stack trace is the one of the statement also inside a loop, an `if` and a block without `in` (ledger 838).
- Kernels (LumeOS, ledger 842 to 865, 877): std/kernel gives the map of the memory, the screen, threads, processors, programs of a user and page tables; `@exception` and `@syscall`; buffers, std/hash, std/map, `try`, random numbers and the `crypto_*` routines work in a kernel; `mem.within` and `mem.attempt` give heap back; the code cannot be written and the data cannot be run; a disc starts by BIOS and by UEFI with no limit of 61440 bytes. The image carries only what the kernel reaches: a kernel that says hello went from 87040 to 37376 bytes.
- `lume tv --image FILE SRC` validates the code inside the image of a kernel, and `lume tv` reads a shift by a count that is not written in the program (ledger 856, 857).
- An installation has the judges in Lean (`formal/`); Lean itself is installed apart (ledger 855).
- Messages (LumeSCADA 42 to 46, ledger 841, 858, 859, 866 to 875): a function kept in a record is checked against its arguments; `edit` in `lume check --json` is a change a program can apply; [W0014], [W0015], [W0016], [K0028]; `lume explain CODE`; `lume prove --strict` and the count of what is proven.
- `lume` finds its installation when `cmd` or another program starts it as `lume` (ledger 853).

- `f64`, numbers with a fraction, `math_f32bits` and `list.push` work in a kernel; the function of an interrupt or an exception keeps the SSE registers of what it stopped.
- `lume fmt` keeps the line after a comment inside its function, and changes nothing when the program it would write is not the one it read.
- `Cons(x, none)`: `none` is a name there, since the rest of a list is never a `None`.

### 2026.51.33

- [W0013]: a list, a map or a set changed by a call whose answer nothing takes (`xs.push(4)` as a statement on a parameter or a `let`, `m.total.push(3)`): the change is lost (ledger 806, 814).
- The memory that is alive while the compiler works on the largest program of LumeDesk is 633 MB, it was 720. The peak of a build moves with the moment of a collection: from 4 % less to 12 % more in its eight programs (ledger 823).
- `lume build` on Linux tells the warnings of the compiler ([W0100] of a `todo`, [W0013]); only `lume check` did (ledger 826).
- Modules are joined faster in a program with many calls written `module.name` (ledger 825).
- Many loops that fill lists in one function compile faster: 40 loops took 198 s, now 30 s. A name of a function that is also a local name somewhere (`f`) made the check of buffers work every function out again and again (ledger 803, 820).
- A comment `## --- module X ---` or the text of the mark of lmod in a program changes nothing any more: the place of an error is right (ledger 817, 818).
- The compiler needs no more stack for a large program than for a small one while it reads it: a source of 9.4 MB compiles with the 64 MB that macOS gives (ledger 819).

### 2026.51.32

- std/tls: `tls_open_with` and `tls_upgrade_with` take `tls_options()`; `tls_peer` and `tls_peer_chain` give the certificates of the server (LumeSCADA, ledger 808).
- std/crl: lists of revoked certificates (RFC 5280), for the client (`crls`), for std/tlsd (`tlsd_crls`) and for std/httpd (`clients_crl`, read again while it serves) (ledger 809).
- std/ocsp: the answer of the authority that a server brings with its certificate (OCSP stapling), asked for with `staple` and given with `tlsd_staple` and `httpd_cert_stapled` (ledger 810).
- std/tls speaks TLS 1.2 with a server that has nothing newer, only when `tls12: true` asks for it: ECDHE with AES-GCM or ChaCha20-Poly1305 and extended_master_secret (ledger 811).
- `lume verify-binary --except=NAME,NAME` and `lume run-verified --except=NAME,NAME`: who checks accepts obligations by name; the badge is `verified-except` (LumeClaw, ledger 812).
- Eight of the ten open obligations of std/deflate are proven. The kernel tries a law value by value also in a program that has a contract of its own (ledger 812).
- `lume verify-binary --except=..` takes a program that uses std/http: the kernel reads `unsafe` before the two lane intrinsics it has an equation for, recomputes the cycles of a function that answers written texts, and reads a parameter that has the name of a value of the top of the program (ledger 756).
- The dot of a password field is round in std/uisoft (ledger 813).
- `httpd` tells a client why its certificate was refused before it closes, also when the client had sent more (ledger 816).

### 2026.51.31

- [C0009] looks at every read and write of memory at a place that a secret tells, not only at `at` and `slice` (ledger 754).
- `base64_encode`, `base64url_encode`, `base32_encode` and `lcs_hex` read no table, so a secret may be written with them; base64 takes a third of the time.
- [O0013] sees a buffer that a function value changes under one name and that is used by another, through any number of functions (ledger 766).
- `lume test` of a file without tests checks the file (ledger 777).
- std/qr: QR codes (ISO/IEC 18004, versions 1 to 40, levels L, M, Q, H) as squares, as an SVG or as the path of one, also with `--target wasm32-web-dom` (ledger 797).
- std/winsys installs a Windows service with an account of its own (LumeSCADA, ledger 795): `svc_install_with(svc_options(name, exe))` takes the virtual account
  `NT SERVICE\<name>`, LocalService, NetworkService or a named account, and the actions of recovery; `svc_set_account`, `svc_set_recovery`, `svc_config` and
  `svc_recovery` change and read them. `fs_write_service_for`, `fs_mkdir_service_for` and `fs_service_access` open a path to that account and to nobody else.
- `svc_set_status_preshutdown`: `svc_set_status` never told Windows that the service takes the event "preshutdown", so it never came (ledger 795).
- std/saml has the single logout, by redirect and by POST, asked for by this program (`saml_logout`) and by the provider (`saml_slo`, `saml_end`, `saml_ended`, `saml_slo_answer`), with `SingleLogoutService` read from the metadata of the provider and written in ours; the answer to a login has the qualifiers of the NameID (ledger 798, [docs/52](docs/52-login-and-sessions.md)).
- Reported by the LumeSCADA (ledger 748 to 802): `f64("NaN")` and the infinities are read; `parse_f64`, `parse_int`, `less`, `greater` and their `_eq` forms in std/math; `jv_f64` takes
  an `f64`; a list that begins empty and grows is a list for the check; a lambda that may fail works with loops in it; `cell.set` is not taken over by a function named `set`;
  `return` in an arm of a `let`; `main` runs once and may sleep as often as it wants; `module.name` is not the local variable `name`; [W0011] and [W0012].
- Many loops that fill one list compile in seconds, and a build that is stopped names the function it was in (ledger 796).

### 2026.51.30

- The prover does not try other orders for a system that has a solution in the integers, and compares rows without making texts of them (ledger 770).
- The types of a program where no function is held as a value are checked once, not twice (ledger 769).
- A test of std/httpd that checks a time tells the time it measured (ledger 768).

### 2026.51.29

Found by the last sweep before the delivery:

- `buf_len` of a buffer that was given away with `own`, under any of its names, is [O0001], and so is that name given to a function (ledger 373).
- std/sqlite, std/pgsql, std/postgres, std/mysql and std/duckdb take the dates of std/date and do not bring its operators into the program (ledger 736).
- `lume check` knows `law_check(v, c)` as what makes an unverified value a verified one, as the compiler does (ledger 764).
- Two names that may be one buffer, made more than once in a function (in two branches, or by the compiler for the operators of tensors): the program is taken
  and looks when it runs; it was refused with [O0013] (ledger 765).
- `epoll_del` of a number that is no descriptor answers 0 on macOS too (ledger 738).
- `lume check` of a program with a law that does not hold by induction does not take minutes any more (ledger 767).

From LumeSCADA (ledger 587): `--target aarch64-linux-elf` is the whole language and the library, for a Raspberry Pi 4 or 5 with a 64-bit system and for ARM servers. TESTED: run under `qemu-aarch64` (Cortex-A72), never on a board.

- `match`, texts, lists, records, enums, closures, the collector, arenas, files, processes, sockets, epoll, HTTP, HTTP/2, TLS 1.3, gRPC, SQLite files, tasks and lanes. `lumec` writes the assembly it writes for x86-64 Linux and the new tool `la64` (la64.src, in Lume) translates it, with a layer in Lume between the program and the system calls and signals of the machine.
- `lume test FILE [--own] --target aarch64-linux-elf -o tests` writes the test program without starting it, to be run on the machine of the target. `lume test FILE -o PROGRAM` works for this machine and for the other hosted systems too.
- `lume package docker app.src -o app.tar --platform linux/arm64` makes the image of an ARM machine. `when target.os` in an image is Linux on every system now (on Windows and macOS it was the system of the machine that made the image).
- `@stack_bound` is measured on the assembly of the program for this target too.
- Refused with the reason, [T0901]: shared libraries and C headers, `--link` and `extern "c"`, `--protect`, `-g`, `--tv`. `--profile release|ship` builds without the protection and says so.
- Arenas ask the system for the size of its page (Raspberry Pi 5: 16 KiB).
- std/httpd, every system: a process at work for longer than `wait` no longer cuts a client whose bytes had arrived in time (it answered 408), and an answer of HTTP/2 is not ended while a large upload on the same connection is still being read (it was cut with RST_STREAM 8: a short answer) [708].
- std/sharedmem: the lock of a box held by another process is no longer taken for that of a dead one under the emulator of AArch64 (containers of arm64 on a PC).
- std/httpd with `http3: 1` and port 0 takes a number that is free for TCP and for UDP; it could end with "cannot listen".
- std/acme with `tls-alpn-01` (the default): the server gets its certificate again. Since the hardening of 2026-12-19 it refused the certificate of its own proof, so no name was proven that way.
- std/httpd, HTTP/3: a connection the server ended is known for its closing time (RFC 9000, 10.2), so the client reads the reason of the end and not a reset. A body that stops half way is answered 408 and an answer nobody takes is ended after `wait`, as over HTTP/1.1 and HTTP/2: over HTTP/3 neither happened [709].
- `scripts/a64_selftest.src` builds each program for both machines and compares output, exit status and messages; `tests/a64` holds the programs that stop.

From LumeSCADA (ledger 670 to 675), run on Windows:

- `lume morph` translates protocol code in Go, C, Rust, Java and C# (ledger 589): whole numbers of every width with the rules of each language, bytes, arrays and slices, structures, enums, several results, functions without a result, `for`, `switch`, early returns, C macros. What stays out is named with its reason. A Modbus RTU / TCP file in Go: 24 of 25 functions (the other uses a network connection). Go and Rust go further (ledger 741): Go floating point, maps, `defer`, functions kept under a name, pointers as results and `nil`, structures that hold arrays changed through a pointer; Rust `Option`, `Result`, `?`, enums with values, `match` with conditions, `if let`, tuples, `&mut` of a number or a `Vec`, `From`, floating point. The translations were run beside the originals built by the real compilers of the five languages, with no value different (tests/chameleon/morph).
- `lume morph`: five defects of the translation before, each a wrong answer without a word: a variable of an inner block that has the name of an outer one changed the outer one; `b[i] = v` in Go became a new variable `b`; a C `int` was counted with 64 bits; `0xFFFFFFFF` in Java was 4294967295 and not -1; both branches of a C `#if` / `#else` were read (ledger 740).
- Argon2id (`password_hash`, `password_verify`, `crypto_argon2id`) works in vectors where the processor has SSSE3: a verification of the default settings took 600 ms and takes 47 ms. `password_hash_with(pw, m, t)` and `password_needs_rehash_with(stored, m, t)` take other settings.
- XML and SAML 2.0 (ledger 710, [docs/65](docs/65-xml-and-signatures.md), [docs/52](docs/52-login-and-sessions.md)): std/xml (a reader with namespaces that refuses every DTD, a writer, Canonical XML 1.0 and exclusive), std/xmldsig (enveloped signatures, RSA and ECDSA: the answer is the element read again from the signed bytes) and std/saml (log in with the provider of a company). An encrypted assertion is refused.
- `rsa_sign_pkcs1(key, hash, text)` in std/tlspki.
- `base32_encode`, `base32_encode_nopad`, `base32_decode` in std/encoding, and std/totp: the codes of a second factor (RFC 4226, RFC 6238), their verification with a window, and the text of the QR code.
- [C0009] names the secret, says why it is one, and points at the branch. A name of the file is its own when an imported module has it too. `use ../users` from `api/users.src` works. A build over a program that is running says that the file is in use.
- Post-quantum cryptography (ledger 677): std/pq has ML-KEM 512 / 768 / 1024 (FIPS 203), ML-DSA 44 / 65 / 87 (FIPS 204) and SLH-DSA (FIPS 205), with the vectors of NIST. TLS 1.3 (std/tls, std/tlsd, std/httpd) has the groups X25519MLKEM768, SecP256r1MLKEM768 and SecP384r1MLKEM1024, and certificates signed with ML-DSA (RFC 9881) for a server and for a client. std/jwt signs and verifies `ML-DSA-44`, `ML-DSA-65` and `ML-DSA-87` (keys of the kind `AKP`).
- TLS: a client sends a chain of certificates longer than 16 KB in as many records as it needs; it was one record that the other side refused.
- The time to compile doubled with each `?` of a function in a program that uses `cell`: 18 lines took 6.3 s and take 0.07 s (ledger 718). A program that takes more than 20 s to compile says so on stderr, with the function the compiler is in, and again each 30 s (`LUME_NOTES=off`: nothing); the message of a compiler ended by its time names the function too.
- `ctx.record(1, 2)` calls the function in the field `record` of `ctx` (ledger 719); it was read as `record(ctx, 1, 2)`.
- `lume explain reserved` lists the reserved words, `lume explain own` says what that one is, and [P0002] names the command (ledger 720).
- A name error, and an error in the `{..}` of a text, is told with its file and line in every program (ledger 712, 713). The manual has the rule of the holes of a text (ledger 714).

- `use std/wasmrun` (ledger 588): WebAssembly modules of others run inside a program, by a machine written in Lume, with limits of instructions, time, memory, table and depth of calls. WebAssembly 2.0 without vectors; functions of the program as imports, several instances linked, programs of WASI preview 1 (`wasi_run`) with their arguments, clocks, random bytes and three streams. The official tests (89 files): 27275 passed, 0 failed; 12200 random modules give what Node 24 gives. A program by Go runs. docs/66, examples/topics/12_plugins.src.
From LumeClaw (ledger 564, 571, 574 to 581):
- A parameter of a database goes as what it is (ledger 576): std/sqlite bound every one as TEXT, and `n + 0 > ?1` was false for every number. `[18, "Ana", 2.5, true, None, buffer]` is an INTEGER, a TEXT, a REAL, 1, NULL and a BLOB; the same in std/pgsql, std/postgres, std/mysql and std/duckdb (std/dbvalue). `pgsql_query_args`, `_prepared`, `_each`, `_many`, `pgsql_copy_rows` and their `mysql_` forms take plain values beside `pgsql_int(n)` and the like. A text is bound as before.
- std/sqlite opens the SQLite of macOS. A pinned set with a library that needs a framework of macOS (libpq needs LDAP) opens again.
- std/uikit on the test back end (ledger 579): the font of std/uisoft has the dot of a password (U+2022), check marks, crosses, triangles, arrows, dashes and quotes; `ui_soft_missing(text)` names what a font lacks. examples/ui/toolbar: a bar that gives way at 1360, 600 and 360 pixels with `ui_wrap`, `ui_grow`, `ui_shrink`, `ui_basis`, `ui_nowrap` and `ui_scrolls`.
- A program is started by its name (ledger 564, 575): `os_run*`, `os_spawn_capture`, `os_exec`, std/process, std/pty and std/evloop find `git` or `npm` in the folders of PATH on every system (with `.exe`, `.com`, `.bat`, `.cmd` on Windows), the current folder coming last, and take `/c/x/tool` as well as `C:\x\tool`. A `.bat` or `.cmd` in a folder with a blank gets its arguments right, and an argument that cmd.exe would run is refused. `hio_native`, `hio_cmdline` and `hio_found` in std/hostio.
- A key named `secret_key` goes into the digests, HMAC and PBKDF2 of std/hash and into std/totp under [C0009] (ledger 571): they are constant time now, `sha256` and `sha224` by the routine of the runtime. The message of [C0009] names the function the secret was given to and, for a checksum, what to call in its place.
- `"{count()}"` in the header of a `report` was refused with [P0002].
- macOS: `pty_resize` right after `pty_spawn` was lost now and then (ledger 757).
- Windows: the child of `os_fork` ended with status 139 when it used a function of advapi32 or iphlpapi that its parent had used (ledger 755): it loads them again.
- `lume build --cert` always writes the certificate (ledger 578): what is not proven is in it and named, and `verify-binary` refuses it. A program over std/http had none since 2026.51.27, because of laws of std/deflate that the prover leaves open. The kernel reads `bit_and`, `bit_or`, `bit_xor`, `bit_shl`, `bit_shr`, `ct_eq` and `ct_select`, numbers up to 2^63 - 1, and a parameter with the name of a function: these were [K0014].
- An error of a `from_value` written by hand over a derived type tells one place, `$.mother.name`, not `$.mother: $.name`.
- Other services (ledger 581, [docs/50](docs/50-integrations.md), `lume manual services`): std/oauth (PKCE, device code, the token in the keychain, renewed), `lume new client api.yaml client.src` (a typed client from OpenAPI, over std/apiclient), and std/ocr (the text of a picture, Windows).
- `lume test` keeps the test program (ledger 574): a run after which no file of it changed starts it at once (a module on std/http, std/json, std/sqlite and std/uikit: from 13 s to 0.04 s). A changed module, a file that takes the place of a module, `lume.toml`, a new compiler and an embedded file are seen; `--timings` tells the search. The tests of the library are not run for a file outside its tree, since 2026.51.27.

From LumeDesk (ledger 715, 716):

- [O0011] no longer refuses the state of a fold that holds buffers (`seq_fold(xs, state, fn(acc, i) => feed(acc, ..))`), nor a parameter with no type that the function counts with: when such a parameter is a buffer after all, the program stops with a message at the start of the function.
- The rule of one owner took 224 s in one function of LumeDesk; the whole program with that function compiles in 15 s on an Intel Mac, with the same answers.
- `scripts/regression_gate.src OLD NEW LIST` builds and checks real programs with two toolchains and compares refusals, time and memory (ledger 717): no version is installed without it.

What ledger 557 left open, closed. Each line names what was run, on Windows only.

- The child of `os_fork()` begins with no cleanup and no `try` of the parent (`__rt_cu`, `__rt_try_n` made zero in the child; `os_fork` is Lume source in rt_fs.src). A failure in a child ended by running the parent's `defer` / `Drop` again, or by being taken by a `try` of the parent. The workers of `httpd` and the children of std/supervise are such children: `supervise.src` and `httpd_ok.src` have the tests (a child that fails writes nothing the first process wrote), `tests/runtime/may_cross_ok.src` two rows [557b].
- [S0001] follows what a value is through calls of any depth: a summary per function of what it answers, and one per parameter of where it goes (`sx_rkfix`, `sx_pqfix` in 06b_phase3). An rc, or a resource, through six functions with no types is refused; a number or an arc the same way is accepted. Where a value cannot be followed the message names the parameter whose type to write [557a].
- [R0207] sees an address through a function of plain arithmetic and through a helper that stores it (`nf_adr_sums` has a row for every function: what it answers of each parameter, what it stores) [557c].
- A shared library that returns a text exports `lume_text_free` and `lume_texts_free`, behind the lock of the exported functions; the texts held for C are a table by address (`rxt_*` in rt_x.src), so that a free costs the same with ten texts or a million. The C header declares them. `tests/chameleon/langs`: C calls a function of a Lume library 100 000 times and frees each text, the library holds none and its memory is the same at the end; a wrong address and a second free do nothing [557h].
- `lume fix --unsafe` says the rule of the child when it puts a fork under `unsafe`; the [E0201] of `os_fork` carries the fix-it [557g].
- The examples of the manual write `(unsafe os_fork())`; the four `extern_text_*` builtins are in the reference [557d].
- A certificate lists what it rests on after every expansion, and the list is under its hash (ledger 555). `lume certify` takes the names twice: from the text, and from the program the compiler makes of it once `comptime`, `splice`, the sugar and its own library are in; what only the second finds is in `assumed.builtins` with `"by":"expansion"`, and the words of the compiler's library are named in `assumed.expansion`. `"hash_version":2`: `certificate_hash` covers `assumed`; an older certificate is refused by name [K0025]. The kernel checks each row of a builtin against its own table [K0026] and, given the names the compiler derives again (`lume verify-cert --check-source`, `lume verify-binary`), refuses a certificate that leaves one out [K0027]. `assumed.trusted.lume` has the version and the delivery of the Lume that made it. The badge of a certificate with a cycle budget says the budget is counted by a cost model and not proven. `lume certify --tv` and `lume build --cert --tv` run `lume tv` and `lume tv-rt` for the program and write what they rest on in `assumed.translation.facts` (A1 to A4, X1 to X10, W1, P1, M1); a check that refuses makes the certificate refused. What only the command knows of an entry (file, line, text, imported) is in `assumed_where`, outside the hash.
- `--outside` for `lume certify`, `lume verify-cert`, `lume verify-binary` and `lume verify` (ledger 556): the judges of `formal/lean` (Lean 4.14.0: LumeCert over the certificate, LumeSource over the source, LumeAsm and LumeData over the assembly) run as `formal/README.md` step 3 says, in a scratch copy under `build/outside/`, and the reply has `outside`: per judge its status, exit status, counts and the lines it refused. A judge that refuses what Lume accepted makes `ok` false unless a `@finding` line of `tests/EXCEPTIONS.txt` knows it. Lean is `LUME_LEAN` or `lean` on PATH, never downloaded; without it the reply says `not run (no Lean)`, which is never a pass. The part `outside-programs` of the battery calls this command: one implementation. docs/62 says what each judge covers and what it does not.
- Four tests of `tests/harness/audit_2026_12_19_gate.src` and five lines of `tests/docs/claims_gate.src` failed on 2026.51.28 (ledger 644, 610). The documents say what is there: the row 'Functions of C' of the README and of `docs/61-memory-safety.md` names `test_texts_given_to_c_stay_until_given_up` and says that a text given to C stays until the program gives it up; the README counts 31 gates in `tests/harness`; the claims gate reads the variables of the battery (`LUME_BATTERY`, `LUME_TEST_LEAN`) where they are read. `MANIFEST.sha256` is a made file now: `scripts/manifest_refresh.src` writes the hash of every file it names that is there (`@mode check` only tells), and `docs/60-compiler-architecture.md` says when. The audit test of the realtime gate looks for each place the gate changes in what the compiler writes today, and the one of PRV-H11 holds the rule of 2026.51.27: a function with `requires` and no `ensures` has no row, is never counted as proven, and a call that breaks its precondition is a refuted row.
- `assumed.expansion` and the builtins marked `"by":"expansion"` list what can run (ledger 645). The reading of the program after every expansion followed every arm of the compiler's library, so a `for` over a list was said to rest on the scheduler of tasks (`sys_call`, `os_sleep_ms`). An arm for a generator, a channel or another kind of the library is followed only when the code that is read makes such a value; on doubt every arm and every closure is followed (a parameter of a function with an obligation that has no plain written type, a global that holds a cell, a task, bytes of another process read back as a value). A program with a `for`, a `.map` and a sum of decimals: 41 entries before, 10 now. `lume verify-cert --check-source` refuses a certificate with one reached word taken out [K0027], as before.
- `docs/64-unproven-obligations.md` has every row that `lume certify` did not prove in the 87 sources of the repository with a contract or a law, each with its verdict: 171 proven by a step the prover and the kernel lacked, 13 proven after the source said what it needs, 56 outside what the prover decides (the reason of each is written), 25 cases of the external certifier that are false on purpose. Compared row by row with 2026.51.27: nothing that was proven is anything else; 183 rows more are proven; 70 files are `Lume Verified` (55 before).
- The showcases are proven whole and verified: `verified_accounting` 7 of 7, `brasil_public_id` 9 of 9, `dfe_pix_bacen` 11 of 11, `omniroute_guard` 8 of 8, `sovereign_llm_router` 25 of 25, `lume_llm_core` 31 of 31, `examples/topics/06_contracts.src`, `tests/prove/builtin_contracts_ok.src`. The manuals said 20 of 20 and 21 of 21 for the last two modules of the list with a count; they say 25 and 31 now. `agent_desk` went from 158 to 223 of 329: what is left is 97 budgets and 9 rows of `std/deflate` outside the fragment.
- The prover and the kernel, both, each step with a test and a false neighbour in `compiler/stage1/prover_kernel_ok.src`: a clause over a sum whose elimination passed 64 bits; the sign of a product under `/` and `%`; a callee that is a `let` around an `if`; a chain of three calls; parity (each variable of a row with a coefficient above one is tried first); the facts of a written divisor in the test of an `if` of a law; a test that cannot be read (two texts compared) leaves both sides to prove.
- A law kept no written parameter type in a program with an `impl` of an operator: its comparisons were calls of the operator dispatcher and no law of a module was proven in a large program (about 70 laws in each bundle that imports `std/deflate`, `lcrypto_tls`, `lchameleon`).
- The kernel knows the result of `buf_len`, `count`, `buf_get` and `buf_bits_write`: a contract proven from them was proven by the prover and not checked by the kernel (`06_contracts.src` and `builtin_contracts_ok.src` were "3 of 3" and "4 of 4" and not verified).
- `lcert.src` states 28 laws and one contract over its own arithmetic (the guards of the linear forms, the Fourier-Motzkin pair, the rounding of a row, the limbs of its exact integers, the lengths of its lists, and `lk_counts_ok`: a certificate with a row left out or with no row is never verified); `lume certify compiler/stage1/lcert.src` is verified (29 of 29 with these; 45 of 45 with the scanners of 622). `lume check` of the file takes 2.0 s (1.5 to 1.9 s before).
- A clause over the result of a recursion over an index is proven [622]: a measure is looked for without a `terminates` clause (also one read from a test of the body), the function gets a `termination` row, and with that row proven its contract is used at the call of itself and at its callers, in the prover and in the kernel. The scanners of the compiler (`numendn`, `decimalendn`, `numend`, `decimalend`, `findcloseb`) and of the kernel (`lk_skip_ws`, `lk_atom_end`, `lk_text_end`, `lk_find_sub_at`, `sb_idend`, `sb_digend`, `sb_lineend`) state and prove that they never go back; `lume certify compiler/stage1/lcert.src` is `Lume Verified`, 45 of 45. `tri` of `formal/lean/tests/source.src`, which the certifier in Lean proved and Lume did not, is proven.
- A name between two written numbers at most 64 apart is tried value by value [623]: the ranges of `df_lbase` and `df_dbase` of `std/deflate` (`bit_shl` with the count from the argument) are proven in the five bundles that carry them.
- A certificate with no row is `Lume Verified`, and its badge says what that means [621]: `no row: this program has no ensures, law, measure or bound to prove; a requires is checked at run time where the function is called; 0 obligations`. Five files of the repository were "not verified" for stating nothing.
- `track_l_domains_ok.src` is verified [620]: a sum written through the operator of a trait was not differentiated under `lume check` ([N0400] inside lcaas, shown as [K0014]).
- Kernel, soundness [624]: a contract was used for a call written anywhere in a comparison, also on a path where the call does not run (under the `then` / `else` of an `if`, after the first part of an `and` / `or`). It is used only where the call always runs. No certificate of the repository rested on it (87 compared, 0 rows lost).
- Kernel: a written text with a blank or a parenthesis in it is one atom of a term; a `let` of a text binds a name nothing is known of; a test of several parts none of which is read is not taken apart (the atom scanner of the kernel: 71 s, then 4 s, now 1 ms).
- A recursion on a part of a parameter that a pattern bound is a proven `termination` [517, 629 e]: over a list (`Cons(h, t) => .. f(t)`) or any `enum` of the program, and a function that does not call itself too. The term is the one the certificate had, the descent of the sizes `(structural f (measure (size xs)) (call (and (sub t xs)) (size t)))` or `nonrecursive(f)`; the status was `structural_checked`, counted with the budgets, and is `proven`, counted with the proofs. The kernel decides it by the same check, with the source from the patterns again, and still reads a certificate made before. `list_sum`, `bag_len`, `bag_size` are proven.
- `count(s)` of a name is a number the prover reads inside a comparison [629 d]: the same on both sides of a path, zero or more, equal to a `let n = count(s)`. A test `i < count(s)` was a call the model did not read and cost one of its three rounds of lifting: a path with three other unread tests before it lost every fact. The law of a call of a function inside itself is asked with the written types of the function and over the names its path bound. `decscan` of the compiler (typed, `requires past >= 0`, no 7th parameter): its two `call_requires` rows are proven and gone, and it has a proven `termination` with the measure `count(s) - i`. A scanner that tests `i >= count(s)` needs no length parameter for its measure.
- `lume prove`: a test of several parts that is not read whole is tried without it first, then taken apart, as the kernel does [629 c]: the scanner `lk_atom_end` alone took 13 s, 1 s now.
- `docs/64-unproven-obligations.md` is made again from the 87 certificates: 0 rows lost, 183 more proven than with 2026.51.27, 70 files verified (55 before); 56 rows of class d, each with its exact reason; no row waits for another item. Corrected there: the "160 rows that were not there" of the text before were not all `termination` rows of S10; 129 rows are new, 128 of them the rows of the two files that had no certificate before (`levolve.src`, `lneural_cartridge.src`), one of S10. A clause over a `T ! E` result is proven like any other (test).
- Run on the tree rebased on c71c5994, Windows (this PC): `prover_kernel_ok.src` 217 passed, the tests of `lcert.src` 92 passed, `term_bound_ok.src` 113 passed, `tests/cli/empty_contract_ok.src` 13 passed, `track_l_domains_ok.src` 83 passed, the 87 certificates compared row by row with those of 2026.51.27, `lume certify compiler/stage1/lcert.src` (45 of 45, verified), `cert_source_gate`, `pcb_selftest` (8 passed), `wasm_selftest`; WSL: `seed_safe_gate` with a Linux lumec of this tree, and the seed over the whole `lumec.src` (rc 0). Not run [629 a, b]: the same tests on Linux and macOS, and the certifier in Lean over a certificate with a `termination` row of S10, with a `proven` structural row, or with no row (the Acer and the Mac were not to be used).
- `lume test FILE... -- words` gives the words to every test program of the run (`os_arg_at(1)` on), also with `--jobs`, `--together`, `--changed`, `--watch`, `--json`, `--coverage` and `--target wasm32-web-dom`; a result kept by `--changed` is of the words it ran with; `lume debug FILE -- words` gives them to the program, as `lume run FILE -- words` does since 2026.51.27. `--` itself is no argument and the driver reads no word after it (tests/cli/run_args_ok.src; ledger 660).
- `lume debug --replay FILE -- words` gives the words to the program that is replayed (`os_arg_count`, `os_arg_at` answered nothing there: "blocked unless provided by host"); an editor gives them in the `args` of its launch request (`lume debug --dap`, which already did: it has a test now). `lume pkg publish|install [dir] -- words` and `lume evolve apply|grow BUNDLE -- words` give the words to the `lume test` they start for each file (ledger 661, 662).
- `lume fmt` of a file it cannot read as Lume (a bad escape such as `\u001b`, a parse error) says one line `FILE:LINE:COL: CODE: message` on stderr, as `lume check` does, and leaves the file as it is; it printed the reply of the check as JSON, on stdout and on stderr, with the name `module.src`. Status 3 as before (ledger 666).
- The tests of std/confine and the confined tests of std/lchameleon say every reason of the machine as a counted skip with its reason (no confined box and why, a test written for Linux and macOS, no python3, a language whose runtime the box cannot open, the launcher of the Linux subsystem, a language that does not run here without the box either); before, they answered true and were counted as passed (ledger 665).
- tests/cli/test_library_out_ok.src finds the tree of the driver it is given, so it runs against an installation (`LUME_BIN=<prefix>/bin/lume`) as well as in the source tree (ledger 664).
- The battery runs the `_ok` programs that only print on every system (ledger 548, 680): `tests/harness/discover.src` builds such a program with `lume build`, starts it and compares its standard output with `NAME.expected` beside it (exit status 0 asked too). `tests/EXCEPTIONS.txt` has `@expected GLOB | PATH` for a file elsewhere (the 36 programs of `compiler/stage1` keep theirs in `tests/conformance/stage1/NAME_asm.expected`), `@env GLOB | A=B` and `@args GLOB | words` for a program that needs them, and the request `@form output` runs only these. `run.sh` lost the lines of its memory section that built and compared the same programs: no test runs twice. A program with no test function and no expected output fails the battery by name.
- `run.sh check` looks only whether a test is left out (no test runs); `run.sh found` runs what the battery finds by folder without the older sections, and adds its counts the way the whole run does.
- A file that another test runs is `@ran GLOB | RUNNER` in `tests/EXCEPTIONS.txt` (it was `@covered`, which only looked for the name in the runner's text): the runner has to write `  ran PATH` for each one, or `  not run PATH (why)`, which is told and counted; a file it is silent about makes the runner fail (681). `tests/harness/kernel_memory_gate.src`, `scripts/future_selftest.src` and `scripts/web_selftest.src` say them; the kernel of `tests/memory/freestanding_values_ok.src` is started by the memory gate of the kernels, in QEMU, on every system that has it.
- The time limit of a test fires in the self-test of the discovery: a test that sleeps is ended at 5 s, has failed, and the file it was writing to every 200 ms stops changing (682).
- Error codes with a test now (683): `[C0002]` (the name of a type where a value is needed: `examples/diagnostics/C0002_type_name_as_value`), `[C0430]` (`capsule_ok.src`: a changed payload, a capsule sealed again, another coding, another magic), `[W0064]`, `[W0065]` and `[K0015]` (`tests/cli/refusal_codes_ok.src`), `[R0300]` (`examples/diagnostics/R0300_agent_module_not_found`, through `lume agent check`), `[E0001]` and `[E0002]` (the analyser's own tests in `lcaas.src`). `[K0014]` and `[K0016]` had theirs in `lcert.src`. The table of codes in the manual names the examples of C0002, R0300, T0402, T0403, T0609 to T0611, and has the rows T0613 and T0614, which it lacked.
- `tests/docs/examples_gate.src` has 3600 s (it did not end in the 1200 s of a test on a Windows PC), and a second request line `@only PREFIX` runs the diagnostic examples that begin so and says that it is a part (688).
- `tests/harness/discover.src` refuses a line of its request that is no word of it (exit status 2, the line is named): `@list yes`, which is not the word (`@mode list` is), ran the whole battery.
- `tests/harness/discover.src` with `@mode list;@detail yes` names every program the part `outside-programs` takes (`contract<TAB>outside-programs<TAB>PATH`), and the list says how many they are.
- A false [O0020] is gone (ledger 691, 692). In a program with an effect handler or a task, a function value of one argument given a borrow (`let f = fn(x) => buf_get(x, 0) in f(&b)`) was refused: the functions the scheduler gives to itself counted as closures of the program that keep their argument. And one closure that keeps its argument (`fn(x) => set(c, x)`) made every other one of as many arguments look as if it did: a function value called by the name of its `let`, or where it is written, is judged by its own body now. One that does keep the borrow is still refused.
- At the top level, `let c = b` is a second name of the buffer b as it is in a function: reading c after a change through b is [O0013] (ledger 693; it was accepted, and showed the changed byte).
- `lcert` without `--check-source` says of a certificate with no row what it can know, `this certificate states nothing`, and not that the program has no contract (ledger 694).
- One owner of a buffer, ten forms the auditor showed accepted (ledger 542): an element of a list written on the spot (`let xs = [b]`, `([b])[0]`) is a name of b; a function value called where it is written (`(fn(x) => buf_set(x, 0, 9))(b)`) gets its argument as any function does; the arms of `with handler` are function values that run during the body, and what the body answers is what the expression answers; `r[i] = v` through `borrow(g)` of a buffer made at the top level, or through a `&` / a `borrow` of a parameter that is a buffer, is [O0014]; a `mut` parameter borrows its argument mutably whether or not the call writes `mut` ([O0011] for `both(s, t)` with `t` an alias of `s`); two `mut x` in one call are seen inside records, constructors and lists ([O0011]); a function that answers its `mut` parameter answers a mutable borrow of the argument, so `let r = id_mut(mut x)` then `x` while `r` is used is [O0013]; `x = v` while a borrow of x is still used later is [O0013]. The [O0013] of a live borrow names its function, so it gets a file, a line and a column. Fixtures: 19 files in `tests/conformance/stage1/ownership/`.
- Contracts that say nothing, what was left (ledger 563): a contract of a function whose every path calls the function again or stops is refused ([V0006]; it was `runtime_checked`, or `vacuous`); a law that is true by cases of its own tests (`x >= 0 or x < 0`, `not (a < b and b <= a)`) is `vacuous` with [W0008] (a law that needs arithmetic, `x * x >= 0` or `a + b == b + a`, stays a law); the termination and cycle-budget rows of a refused function say `refused_empty`; [V0006] and [W0008] name a method of an `impl` as `op (impl P for T)`, and `lume certify` no longer lists its obligation as one of an imported module.
- `lume verify-cert` without `--check-source` (ledger 563): a contract whose term has `(== 1 1)` on every path (the function never returns, so its `ensures` is stated nowhere) is refused with [K0023]; a certificate with a law whose term begins with a test that can never hold is checked and gets the badge `checked, not verified: what law 'v' assumes may never hold`, not `Lume Verified` (a term cannot tell what the law assumes from a test of the function it speaks of: `--check-source` decides). A `refused_empty` row of any kind is told as [K0023].
- One rule for the answer of a comparison: a function with a name and no result type written (`fn small(q: int) = q < 3`) answers a bool, as the one with `-> bool` written and the one with no name did; arithmetic on it is [T0001], through a call of another function, a `match`, a `let` and two functions that call each other too. A function that answers a whole number on one way out, or only calls itself, is no bool [549].
- `v: fn(..) -> T / row`: the effect row after the type of a parameter that receives a function is read and checked. Inside the function a call of `v` performs that row (a `/ pure` function may call what it receives); at every call what is given has to stay within the row and to be known ([E0200] otherwise), also the default of the parameter. The row is refused with [P0002] where nobody would check it (a method, an operation, a function with no name or inside another, a law, inside another function type) [549].
- A function type in what a `pub extern "c"` function takes or gives is [P0002]: C has no value for it [549].
- A name of the top level keeps the type of its value as a name inside a function does: `let b = small(1)` and then `b + 1`, at the top level or in a function, is [T0001] [650].
- What a function gives is known by the result type written for it, whatever the type (a list, a record, an enum, a tuple, a name of a type, a function), wherever the function is held: received as a parameter (of a function of the program, of a method, of a function with no name or inside another), in a field of a record, under a name bound by a `let` (to a function of the program, to a function written in place, to a call that answers a function, or with the type written), under a name of the top level, or answered by another function (`(mk())(1)`, `(v(1))(2)`). Before, only `int`, `bool` and `str` of a parameter of a function of the program were followed. Where no result type is written the value stays `any` [651].
- A tuple has its type in the checks: it is no number, no text, no bool and no list ([T0001], shown as `(int, str)`), and a name bound to a call keeps the list or the tuple the result type says, so the names of `let (a, b) = f()` have the written types. Before, a tuple fitted everywhere [651].
- A call of what a function answers performs what that answer performs: `(mk(f))(x)`, `let g = mk(f)` then `g(x)`, and `mk(f)` given to a parameter with a row. With a row written for the answer, `fn mk() -> (fn(int) -> int / pure)`, it is that row, and `mk` is checked against it; with none, it is what the body of `mk` shows on every way out. A `/ pure` function may call a pure answer (it was refused: every such call counted as `io`); with an answer that does more, [E0200] says so (`the function that 'mk' answers is called there, and it performs ..`). The row of an answer anywhere but on a function of the program is [P0002] [652].
- `lume check FILE` of a library module named by another spelling of its path (a short Windows name, another case of the drive letter) no longer reads the module twice [653].


What older work left open, closed (ledger 551 to 554, 559, 560, 565 to 567, 569, 570, 730, 760, 761), run on macOS and partly on Windows:

- std/saml reads encrypted assertions, names and attributes with `{o with decrypt: [xmldsig_signer(key, cert)]}`, and gives the encryption certificate in its metadata. New: std/xmlenc, `rsa_encrypt_oaep` and `rsa_decrypt_oaep` in std/tlspki (one answer for every failure), `lcs_aes_cbc_encrypt` / `_decrypt` in std/lcrypto_tls. AES-CBC is read only when the answer that holds it is signed; a key by RSA PKCS #1 v1.5 is refused.
- [W0010], a warning of `lume test` and `lume verify`: a function drops the answer of a call that changes something outside, and no test that reaches it looks at what it did. None of the 1933 sources of the repository has it.
- `lume new app <directory>`: a new small program with a function that writes a file and a test that reads the file.
- `lume manual` and `lume manual ai` begin with the rule of the delivery: its version, that the text wins over the memory of the model, and where the maturity of each thing is told. `lume manual ai short` has only the stable builtins of the common tasks. A builtin or a library function that waits says so there and in `lume explain`: "blocks its caller until ..", from one list (std/waits) that `tests/harness/waits_gate.src` holds to the sources.
- [W0009]: a contract that speaks of files and is not followed says why (`fs_append_sync` in the body, a call inside the clause, a file named by an expression).
- The routines of the runtime that are no builtins have names that begin with two underscores: a function of a program may be called `rx`, `es`, `rt_int` or `slice1`; it was [R0201].
- `--check-passes` covers the releases of `LUME_VS=on`, the line marks and the alignment of code, and says "not checked" for the fast path of numbers.
- A parameter of a law named `on` gave a false [E0201] in a program that imports std/http. A function with no types that answers a number of its parameter through a `match` no longer makes its answer an alias (false [O0001]).
- `lume verify-cert --check-source` finds a structural descent again in a `match` laid out in lines, and with parameters typed `list[T]`, `[T]` or by the name of an enum; it was [K0014].
- A program whose only sugar is `shard` links; a method or a value of the top level inside `splice(quote(..))` is found.
- Each of the 13 files of the library that the sweep of `lume check` refused is a fixture with its reason, a part of the compiler, or corrected; `tests/harness/library_check_gate.src` checks every file. Open: ai_authoring_ok.src (ledger 764).

From the audit of the commands (ledger 550), run on Windows:

- The audit of every command (ledger 550, docs/63-command-maturity-audit.md) and what it found, corrected. 26 research commands printed an answer that did not depend on their input, and 21 had fixed text around one computed field (ledger 631, 632): each now computes every field from its input, measures it on the machine, or shows it as a parameter; what cannot be computed where the command runs is `null` and listed in `unavailable` with what it needs; a check that fails is `"ok":false` and status 3. Groups: morph-ast, awaken, quantum, bio-dna, cosmic-tmr, hologram, chronos, omega-net, llm-forge; recall, laws, memory, consult, hive, saturate-contracts, fuse-mir-neural, triad-orchestrate; self-build, hot-evolve, evolve-all, replicate, daemon-triad, live-cockpit, ui-layout; bios-core, os-control, multimodal, sensory-cortex, file-indexer, web-research; crypto-engine, interface, wireshark, gfx, reverse-engineer; pingora, egm, ncm, opentpu, continuum, quantum-nexus, chameleon, unified-field, qwenputer, genesis, synapse. `scripts/cmdaudit_selftest.src` runs each on two inputs and a wrong one and compares a value of the answer with the same value worked out by another route.
- `lume egm | ncm | opentpu | continuum FILE` run their engine on the file and on a reference input and say which values of the answer differ between the two runs (`fields_that_differ_from_the_reference_run`): the others are parameters and worked examples of the engine.
- `lume neural-kernel` computes the derivative itself (ledger 634): the first `print NAME(integers)` of the program names the function and the point, the compiler's `grad` differentiates it, and a second value the program prints must equal it.
- `lume certify` and `lume synapse` of a program that states nothing pass with `0 obligations` (ledger 633); `synapse` reports what the prover and the certifier answered in the run, and also builds the file, asks lprotect for the symbols of that build and runs its tests, which is what its manual says it coordinates.
- `lume genesis` compiles the generated source for its eight targets and counts them (the web target through lwasm); `lume triad-orchestrate` compiles its targets the same way.
- `lume repl FILE`, `lume patch-fn FILE FN PATCH.src`, `lume safety-envelope` on Windows (the monitor's program is built for the system it runs on) and `lume economy` (the host program) work as the help says (ledger 630).
- The tools of the gate commands are in an installation (ledger 636; run from one on macOS): the installer and `lume package user` carry their tools, the texts of the tools two of them read, and the texts of the repository `lume cli-parity` compares, with the list of its files. The tv, concurrency and smt-cert gates carry the modules they check.
- `lume cli-parity` was at 0 on Windows before this work was put on the join (ledger 607; to be run again) and `scripts/binder_selftest.src` passes on Windows (614).
- Run on macOS (ledger 780 to 788): the self-tests binder, testonce, testkept, client, channel, devloop, wasm, userpkg and cmdaudit pass, and a self-test that fails ends with status 1. `lume tv`, `tv-gate` and `crypto-gate` follow the code the compiler writes now for a comparison with a literal and for a large frame (782). The package of a user carries the current launcher (781). `lume triad-orchestrate` compiles aarch64-linux-elf with lumec and la64 (785). `lume synapse` refuses a source file that is not there (786).
- Small ones (ledger 638): a failed command writes its JSON answer once; the memory vault is never a file shared in `/tmp`; `safety-envelope` says what channel A wrote when it is not one integer. `lume reverse-engineer` reports the SHA-256 of the whole target. A capture text given to `lume wireshark` says how many of its lines are no frame.
- `lume mir` was a fixed line whatever the program (found while writing its test, ledger 637): it lowers the program to an SSA form now (`mir_*` in ltarget.src: blocks, values assigned once, `mir.br` / `mir.phi` for `if`, `mir.trap` for a contract check that stays), prints it, runs it and compares its output with the reference evaluator; the same text for every target.
- `lume heal` never healed (same ledger row): the function it wrote used a name the compiler refuses. It writes `healed`, and says `counterexample_resolved` only when the rewritten source is proven.
- `lume capsule replay` runs the sealed program again and compares its output byte by byte, and makes its certificate again (it compared the sealed output with itself); `seal` takes only a program whose certificate verifies; `open` reads a capsule made by `seal FILE -o OUT`.
- `lume equiv` did not prove (same ledger row): it ran the two functions at nine numbers. It states the law `SPEC(x) == CANDIDATE(x)` under the `requires` of the spec and asks the prover (`cs_eq_*` in lcaas.src); proven, refuted with the prover's counterexample, or undecided and said so with status 3.
- `lume diff-semver` counted contract lines: it asks the prover whether the old `requires` implies the new one and whether the new `ensures` gives the old one (`cs_sv_*`), and reports the counterexample of a breaking change.
- `lume trace` described the functions and ran nothing: it also builds the program with the call counters of the profiler, runs it, and reports the exit status, the output and the calls of each function (`ld_trace_run`).
- Tests (ledger 637): `scripts/cmdaudit_selftest.src` gained 14 cases for the 15 commands that ran right and had no test (mir, symbolize, trace, diff-semver, equiv, morph, capsule, dev, registry, verify-tree, run-verified, expand, heal, evolve, mesh). New test files `compiler/stage1/wire_ok.src` (the address, the numbers, a connection against a server of the test), `tlsrec_ok.src` (RFC 5869 case 1, the first secrets of RFC 8448, records of both suites) and `h2wire_ok.src` (RFC 7541 Appendix C, the table, frames). The audit's list of modules without a test counted only `fn test_` in the module and in `NAME_ok.src`: the other 17 have tests in files of another name, listed in docs/63.

- macOS: `par for` gave zeros (ledger 722): its processes believed that the program that asked for them was gone. A part of a `par` loop that nobody worked now stops the program with a message.
- macOS: the peak memory of a child process (`os_last_child_maxrss_kb`) was in bytes; it is in KB, as on the other systems (ledger 734).
- std/pln on macOS (ledger 723): a file written with `>` or `>>` is created. The flags of `open` were those of macOS, and the system layer translates those of Linux on every system.
- `lume mesh` writes a text with braces or control characters as Lume writes it (ledger 770); before, a program with one was refused by the compiler of the projection.
- The certificate kernel reads a `match` whose arms are each on a line of its own, and the names of types and lists beside a parameter (ledger 772): a law over a list or an enum written that way is bound to its source by `lume verify-cert --check-source` and by `lume build --cert`; before, only the form in braces was, and the certificate was refused with [K0014].
- The certificate kernel refuses a term marked `"checked":false` beside a status that says proven (ledger 773).
- `lume safety-envelope` on Windows (776): `--ltv build/bin/ltv` finds `ltv.exe`, `--split` writes channel A as `channel_a_x86_64.exe` too, and `lume smt-cert-gate` runs there.
- `pub extern "c" fn NAME(..) -> T` without a body is a function of C that other modules see (775); it was built as an export and ended in [L0001].
- std/iapws_if97 has the five regions of IAPWS-IF97 (ledger 54, 522): `if97_props(t_k, p_mpa)` finds the region and answers the volume, the enthalpy, the energy, the entropy, the heat capacity and the speed of sound of water and steam up to 2273.15 K and 100 MPa; `if97_psat` and `if97_tsat` are the saturation line. It had region 1 only.
- `lume build`: a program whose assembly has no `_start` says how much the compiler wrote and where the text is (ledger 686).


### 2026.51.28

- `password_verify` reads a bcrypt hash (`$2a$`, `$2b$`, `$2y$`, cost 04 to 31, the 72-byte rule) and `password_needs_rehash` answers true for it, so that users of another system log in and get an Argon2id hash at the first login; Blowfish and its expensive key schedule are Lume source in `password.src`, checked with the published values of crypt_blowfish and OpenBSD (Windows and Linux). Cost 12 takes 0.35 s since the schedule became the runtime routine `crypto_bcrypt_eks` (rt/rt_bcrypt.src, Lume compiled by `lumec --raw`; 1.6 to 2.2 s as library code, which stays in password.src as the reference the tests compare with); a cost above 16 is refused without being computed (`password_bcrypt_cost()`, `password_verify_max(stored, pw, cost)`, `password_bcrypt_cost_of(stored)`) [584].
- `net_wait(-1, ..)` ended the program with "buf_set needs a byte, 0 to 255": a negative socket number was written byte by byte into the structure of the call. `net_wait` of a socket that is not one (negative, or a closed number) answers `epoll_err()` at once; every 32-bit field std/netctl, std/wire and std/pgsql write takes any integer (`nc_le32`); `net_tcp_accept_now(-1)` answers -9, it answered "no connection now" (-11) on Linux and -22 on Windows [591].
- `net_close(fd)` answers 0 when fd is no open descriptor (a negative number, one closed before); it answered 1 whatever the system said. It is Lume source now (rt_fs.src; its assembly is gone from the code generator). `net_tcp_abort` the same. The poll records of std/ctap, std/lchameleon and std/uidraw_mac take the low 32 bits of a descriptor, and a descriptor that is none is not waited for (ctap, lchameleon); std/dbus and std/uidraw_x11 already wrote it so: a test in each shows it [591].
- The builtins table said `doc -` for `extern_text_keep`, `extern_text_free`, `extern_texts_free` and `extern_texts_held`, which the reference documents since 2026.51.27: the gate reported it at every run. The four rows say `ref`.
- `lume --version` names the delivery: in an installation a second line `delivery 2026.51.27 (41b4e212), channel daily` follows `lume 1.2.0 (edition 2026)`, which stays as it is; `lume version --json` gives the same as fields (`delivery`, `release`, `release_from`, `channels`, `prefix`). A source tree (no DELIVERY.txt) prints the one line [592].
- `std/httpd` serves WebSocket on the port of the API, plain and under TLS: `httpd_websocket(pattern, handler)` (RFC 6455: the handshake after the middlewares, the `Origin` checked, messages in pieces put together up to a limit, ping and pong, an idle limit, the codes of an end, 1002 / 1007 / 1009 for what the protocol forbids, 1001 for every connection when the server stops). `httpd_ws_hub(bytes)` and `httpd_ws_cast(hub, channel, message)` send to the connections of every worker process through a ring of shared memory. Over HTTP/2 and HTTP/3 a WebSocket address answers that HTTP/1.1 is needed (RFC 8441 is not offered; a browser opens an HTTP/1.1 connection by itself). `httpd_ws_ok.src`: 13 tests, each plain and under TLS, with the client of `std/websocket` and the WebSocket of Node; run on Windows and on Linux (WSL). docs/51-http-server.md [590].
- Tasks that wait in `net_tcp_accept` (also `net_recv_str`, `net_udp_recv_from`) for the same socket no longer stop the whole process: all of them were woken by one connection, and the ones that found nothing went into the blocking call of the system. With more connections at once than the listener held, a program on Linux did not end (LumeSCADA: 270 worked, 280 did not). `accept_tasks_ok.src` [593].
- A listener holds 4096 connections the program has not taken yet (128 before): what did not fit was refused by Windows after two seconds and delayed a second by Linux (LumeSCADA: 125 of 5000 exchanges lost on Windows). `net_tcp_listen_backlog(ip, port, n)` in `std/netctl` says how many; the option `backlog` of `std/httpd` [593].
- A private function of one letter (`priv fn c`) made every caller ask `unsafe` ([E0201] naming `priv_r_lib`): its name after the join of modules began with the prefix of a function of C [594, LumeDesk].
- [O0011] took a number for a buffer: a parameter with a written plain type (`now: int`) is no buffer for the rule of one owner, and an `if` with a plain written type is a copy [595, LumeDesk].
- `lume test`: a child process that a test makes fail on purpose is written as `note: a process made by <test> .. ends here`, no longer as a `FAIL` line of that test [596, LumeDesk].
- `net_wait(fd, events, ms)` in a program with tasks answered 0 at once, without waiting, after a socket was closed and another got its number: the row of a wait that ended by its time stayed in the table of the tasks [597, LumeSCADA].
- `std/time`: the hour of the day with parts of a second, `time_unix_ms()`, `time_unix_us()`, `time_unix_ns()`, `time_iso_ms()`, `time_iso_of_ms(ms)`; the card of the module (`lume manual ai time`) has the text of each function and says that `time_ms()` is the clock that never goes back [606, LumeSCADA].
- `fn f() -> dyn D ! E` is `(dyn D) ! E` (it was refused with [T0605]); a `fail` or `?` in a function that cannot fail is told with the name of the function, at its line [608, LumeSCADA].
- `std/serial` (new module, `use std/serial`): serial ports with one interface on Linux, Windows and macOS, written in Lume over the system (termios2 and poll; CreateFileW with overlapped I/O, DCB and WaitCommEvent; termios, IOSSIOSPEED and select). Open by name with any rate, 5 to 8 data bits, parity none / even / odd / mark / space, 1 or 2 stop bits, flow none / RTS-CTS / XON-XOFF; the port is asked again after it was set (`port.line`, `port.took`). `serial_read` with a limit for the whole call and one between bytes; `serial_read_frame` ends a frame by a silence in microseconds measured with the monotonic clock (Modbus RTU: `serial_rtu_silence_us`); write with a time limit, drain, flush, bytes that wait, modem lines, break, error counts, the list of the ports. RS-485: `serial_rs485` lets the driver turn the line around (TIOCSRS485, RTS toggle in the DCB) or moves RTS around each write. In a loop of std/evloop: `loop_fd` with `serial_fd` (Linux, macOS), `loop_window` with the handle of `serial_event` (Windows); in the tasks of the language a wait lets the others go on. Run: 47 tests in `serial_ok.src`, on Windows (the structures, the refusals, the list; a quiet real port for the event, the time limits, RS-485 in the DCB, tasks and a loop) and on Linux, as a program built for it (pseudo-terminals: data both ways, the silence of a frame, tasks, a loop). NOT run: data over a real port on any system, a real UART on Linux, RS-485 on a real line, macOS (written from the headers of the system) [585].
Numbers in brackets are rows of `docs/47-request-ledger.md`.
- `std/rawnet` (new): raw Ethernet frames (layer 2) on a chosen interface, for IEC 61850 GOOSE and Sampled Values and for PTP: `rawnet_open(iface, ethertype, dst)` with a filter by EtherType and destination in the kernel (the EtherType is found behind no tag, one 802.1Q tag or two, QinQ), `rawnet_read(h, ms)` with a time limit and the arrival time of each frame, `rawnet_send`, `rawnet_join` / `rawnet_leave` of a multicast group, `rawnet_promisc`, `rawnet_outgoing`, the interface's MAC, index, MTU and link (`rawnet_interfaces`, `rawnet_ifinfo`), frames built and read as bytes (`rawnet_frame`, `rawnet_vlan`, `rawnet_qinq`, `rawnet_parse`). Linux: a packet socket (CAP_NET_RAW; without it the reason is answered); the tag the kernel takes out of a received frame is put back; the time is the adapter's own clock when it has one and stamps (`rawnet_tsinfo`, SO_TIMESTAMPING), the kernel's otherwise, and `rawnet_clock` and `ts_src` of each frame say which; the descriptor works with `net_wait` and `loop_fd` of std/evloop. Run in WSL as root on `lo` and on a veth pair (55 tests, and the refusal as a user without the right); no adapter with a clock was there, so only the kernel's time ran. Windows: the system has no socket for such frames; the interface list and every refusal run with nothing installed; frames go through the Npcap driver when the machine already has it (Lume never installs it), else `rawnet_open` answers "needs a packet driver: ..."; that Npcap path is written and has NOT run (it needs an elevated session). macOS: written over /dev/bpf, NOT run [586].

### 2026.51.27

Numbers in brackets are rows of `docs/47-request-ledger.md`. No battery has run this version on any system yet; each line names what its
own tests covered. `docs/what-may-break.md` lists what can refuse or change a program that worked.

Found by the tests of the join, fixed in it [572, 573]

- A call of a local name whose type says nothing took the result type of the program's function with that name: with an `impl Drop` in the program (and `use std/arena` brings one), a `fn f` that answers a text or a list was refused with [T0001]. The defect is in 2026.51.26 too.
- The report of the optimizer stopped `lumec --facts-ask` on a function with two checks: the removal of proven checks was off in silence. The driver now says on the error output when a step of that pass stops.
- The regions of an arena ([O0020]) follow the references made by `arena_take` and `arena_sub`; `arena_destroy(own a)` ends the arena on every path.
- A resource given with `own` to a task (`s.spawn f(own h)`) or to a channel (`ch.send(own h)`) is given: both were refused. A record type written in an `own` parameter is followed field by field.
- The ownership check looked at each argument of a call twice, and again at each level of a call inside a call: a large program with a resource type (std/arena brings one) and calls 40 deep did not end its check. Each argument is looked at once [582].
- A value read through a guard with a written plain type (`let v: int = g.get()`) is a copy and may be used after the guard is dropped [582].
- `tests/runtime/with_alloc_ok.src` counts the locked pages of the whole process on Windows, as `VmLck` on Linux.

Memory

- Arenas are regions the compiler follows: a reference answered or used after its arena ended, an arena ended while a cell, a global or a running task keeps a reference into it, and a value of a `with alloc` body stored in an older cell or global are [O0020]; `lume check` says the same. docs/61 section 1.1, tests/runtime/arena_region_ok.src, two examples under examples/diagnostics (413).
- The compiler releases a value held by one name at its last use when a build asks for it with `LUME_VS=on` (off by default; `heap_released()`): loops over lists, trees and records run with no collection. The collector still runs for shared values, closures, cells, globals, large objects and the functions left as written; no reuse in place; run on Windows only (386 and 412, part).
- Arena references are sealed: a record written by hand is not a reference (448). The rule of one owner looks at run time at two buffers a program picks when it runs, refuses the forms it cannot follow, takes `buf_addr(b)` for a change, and refuses a circle of functions not settled after 200 rounds (447). A record given up whole or field by field is accepted (449).
- Arenas, the guards of std/sync and the places of a lane are linear resources with a `Drop`; [O0004] for a resource without `Drop` held over code that may fail in a program that catches failures; `using`, `drop` and `pub resource type` work for resources, `defer drop` drops once, cleanups under a `let` run at a caught failure. Files, sockets, connections, databases and secrets are not resources yet (415, part).
- The type `secret[T]` with nine builtins (`secret_seal`, `secret_take`, `secret_len`, `secret_eq`, `secret_live`, `secret_reveal`, `secret_declassify`, `secret_wipe`, `secrets_live`) and the diagnostic [C0013]; std/vault keeps its token in it; `keychain_get_secret` (388).
- The collector reads cells as values: a number inside a list, record or array never keeps memory alive; a false word of the stack keeps one leaf object at most. Stack maps made by the compiler are not done (387, part).
- Collections in pieces with a time limit: `LUME_GC_PAUSE_MS`, `gc_pause_limit`, `gc_pause_longest`, `gc_pause_total`, `gc_pause_count`; with 95 MB alive the longest pause was 2.2 ms on Windows and 10.8 ms on Linux, against 160 to 195 ms for a whole collection. The step that reads the roots is not cut. Windows gives freed chunks back to the system (398, 414). Not run on macOS.
- `[permissions]` in lume.toml: a package under `lume_modules` uses unsafe code only when the project grants it ([E0220]; [W0020] for a permission nothing uses); `lume audit unsafe` lists the dependencies and their permissions; std/depperm, scripts/depperm_selftest.src (389).
- Checks the certificate kernel proved unnecessary are not made (`LUME_PF`, `--profile release|ship`): overflow tests in integer fast paths and range tests of buffer indexes; the certificate `<out>.facts` is checked again by `lume verify-cert`; `lumec --facts-ask`, lcert `@facts`, scripts/proven_facts_selftest.src. No gain in time was measured (399, part).
- Docs: the memory-safety table Lume and Rust with the test of each row (README, docs/61), held by the claims gate; a text for the GitHub description. Not published (391, 417).

Rules, proofs and certificates (the second half of the audit)

- Names of the compiler are closed to every file: a name that begins with `__` is [P0002] outside the open list; `__lume_try_begin()`, the three `__lume_p_*` words of a module, `os_fork()`, the `cpu_*` instructions of a kernel and `vga_set_cursor` ask `unsafe`; a function named like a label of the runtime is [R0201] at `lume check` (M2, M4, M17f, class A).
- Resources and borrows: `drop` of a type without `Drop`, a resource in an rc, cell, list or map, a copy of a resource, a borrow of a local that leaves through a field, a pattern, an index, a closure or a handler are refused (M9, M10, M13, classes B and C1). Class C2, a borrow or a resource through a function the rule cannot see, is OPEN (542).
- What may cross to a task, a channel, a shard, a lane or a pool is one test; a resource crosses a channel with `own` ([S0001]); texts given to C are held until `extern_text_free` / `extern_texts_free`; [R0207] for an address that leaves without its buffer (M11, M15).
- A contract nobody can call and a law that assumes what never holds are refused ([V0006], [K0023]); an `ensures` that says nothing is [W0008]; a function with `requires` only owes no row.
- `total fn` and `@bound(cycles: N)` refuse what is not shown to end or to have a cost: closures, function values, effect operations, extern functions, loops without a proven number of turns ([A0002], [V0002]); structural certificates name the descent (517).
- A proven law or contract is used in the proofs of the laws after it; the certificate names it in `uses` and lcert derives it again ([K0024]; `LUME_LAW_USE=off`) (485).
- `@model` and `model(x)` ([V0020] to [V0024]); contracts over files with `old(fs_read_file(p))` and the axioms FS1 to FS8; std/deflate states its value with a reference decoder and 21 laws (493, 494).
- `lume certify` lists what its result rests on (`assumed`, `assumed_count`, the badge with the count, `--assumed`), and `verify-cert --check-source` refuses a certificate that hides a function of C, an `unsafe`, a builtin, an obligation or a budget ([K0018] to [K0022]); docs/62 is the page of what is trusted (483, 484).
- A release build says where the optimizer kept a slower form (`--report`, `--report-json`); `--check-passes` checks each pass with a checker that does not use it ([C0014], `--on-refused keep`); `lume tv` validates division and remainder by a literal (501, 491).
- The type of a function is read with any type in what it is given, and a comparison inside a function with no name is a bool (530, 531). A bad escape in a text is [L0002] with its place; `lume run FILE -- args`; `lume test` of a user's file leaves the tests of the library out (527 to 529, 546).
- Fixed at the join: the report of the optimizer stopped the question of proven checks in a release build of a function with two checks, silently (572).

Kernels and code without a heap

- `@stack_bound` on AArch64 and RISC-V (lstackw); lstack accepts the exits that run cleanups; records, tuples and fixed lists live in the frame of `@no_alloc` functions (390, 416).
- `--target` decides the file format on every host (443). Functions called from no-heap code have no-heap twins; [E0210] knows the range of a mask and of a short read (444). The UEFI image of a kernel is written with a loader in Lume, and OVMF under QEMU starts nine kernels from it with the serial output of the boot sector (`scripts/uefi_boot_selftest.src`; 442). Real hardware and Secure Boot were not tried; under UEFI there is no text screen at 0xB8000.
- `lume verify` of a bare-metal kernel no longer fails at the test step with status 127; `lume test` of a kernel runs nothing on the host.

Tools

- `lume package user`, `lume self update --from <package>`, `native_installer --user`, std/userpkg: a package carries MANIFEST.sha256 and VERSION.sha256 and is checked before and after it is put in place; the version before goes to `previous` (394, 410). The package is not signed.
- `lume check` keeps what it read of the imports per set of imports: parsing a second file with the same imports takes half the time (1.7 s to 0.9 s inside lcaas) and its first check looks at its own functions only; certify uses it too (422). A whole check under 2 s was not shown.
- `lume verify <folder>` (456). `unsafe fn` may be written under `when` (452). run.sh runs 46 test files more (451).

Library

- Streams: HTTP/2 by ALPN with flow control, gzip and deflate opened as they arrive with a bound, `inflate_stream`, `inflate_stream_step`, `inflate_stream_done`, `tls_alpn`, `http_protocol`, `sse_protocol`; on Windows a child sees the variables set with `os_setenv`. Tested against the httpd of Lume, Node and, with LUME_TEST_NET=1, public servers; not on macOS (454).
- std/uikit: Markdown reference links and footnotes; shortest differences in linear space with keys n and p; a terminal with OSC 52, reflow and a size that follows its box; marked text across virtual rows; the accent of the system in the default theme; sources with a period; test functions that drive real windows; the gallery tested tab by tab on Windows and Linux (455).
- std/uidraw: the software painter on Linux is 5 times faster and paints only what changed; colour emoji (std/uiemoji); IBus and AT-SPI on X11 (std/dbus); the macOS back end was reviewed and has not run on a Mac; three paint builtins `buf_bgra_fill`, `buf_bgra_cover`, `buf_bgra_over` (446).
- std/winsys: `win_com_start`, one form of COM for every module; drops and drags work after WinRT and audio calls.
- macOS: a confined program starts again (the box may read the folder `/`, the tools of Xcode and the Ruby, Perl and Python libraries of the system); `qt_save_dir` writes its files on macOS; seven tests that 2026.51.26 left wrong are right again.

Fixed

- `lume build --incremental` failed at the link in 2026.51.26; it builds whole, and says so, for a module with cleanups or for function values in two modules.
- `@stack_bound` on a function with `requires` was always [E0211] in 2026.51.26; `@stack_bound` accepts functions that can fail.
- "constructor 'X' is not declared" after `use` of a library module with types (392).
- `lume check` after an edit failed with [R0200] `_tyann_` in a program with a typed `let`; `lume check` of a program with `shard` stopped with E0002; `lume check` and `lume build` disagreed on the effects of a function of std/tensor in a program with an `impl IntoIter` that reads a file.
- An `async fn` with a declared type that makes, resolves and awaits its own promise was refused with [E0200]; a function `/ {net}` may call `http_get`, `http_post` and `http_open` again.
- certify with `LUME_CHECK_STATE=off` wrote files named `off` and `off.1`; a false [T2001] in tests/language/dbtable_cases.src (445).
- A compile-time `buf_copy` inside one buffer gives what the run-time one gives. tests/memory/library_memory_ok.src did not compile ([E0200]); README counted 26 gates of 30.
- std `vex_simd_hardware_add4_sum` is certified again; the lock of examples/apps/lume_os agrees with its sources.
- The manual: 10 sentences that were not true were corrected (453, part).

### Added

- std/uikit: native desktop screens written in Lume, the same on every system: declared views with keyed updates, layout in integers, widgets, text editing, virtual lists and tables, code in colours, Markdown, differences, a terminal, a canvas, charts, a board, themes, an accessibility tree and tests without a window; `uikit_run`; examples/ui/gallery. std/uidraw opens the windows: Direct2D, WARP or GDI on Windows, the X11 protocol written in Lume on Linux, AppKit on macOS (not yet run on a Mac); std/uiraster paints without help of the system (ledger 420).
- Cleanups cost a few writes in the frame of the function (1M calls with a Drop and a defer under a try: 247 ms -> about 18 ms) and run at a failure nobody takes, after the message, with status 3 kept. Ownership follows resources through declared types, `?`, `??`, `catch`, globals and closure calls; an `rc` in an enum or a global is checked for tasks; [E0305] through functions passed as arguments (M9 to M11, M17).
- Kernels: `--target x86_64-none-ihex` writes the disk image as Intel HEX; code that may not use the heap (`@interrupt`, `@no_alloc`, the handlers of a kernel) never makes a heap cell, so `lume stack` bounds a handler that reads `mmio_volatile_read64`; a handler may say `/ {interrupt, unsafe}` (ledger 438 to 440).
- The prover: a contract or law over a chain of tests is proved in work that grows with the number of tests, not of paths (a module of the LUMECLAW: 77 s -> 0.5 s); a clause with a `match` ends. `lume check` of large programs: the parser passes and the constant-time walks grow with the size of the program (three sources of the repository that never ended now end; a module with std/sqlite and std/lchameleon 15 s -> 3 s) (ledger 418, 422 in part, 440).
- `unsafe` is required for every access at an address, for a call of the system and for a function of C, with the error at the call ([E0201]); `lume fix --unsafe` writes the word and
  `lume audit unsafe` lists what the compiler asks it for. In a kernel, `@mmio` and `@port` variables need none. Known memory attacks are fixed tests (memory_attacks_ok.src).
- Buffers: one writer or any number of readers, checked in all code, with and without annotations; `&b`, `&mut b`, `&buf`, `&mut buf`; [O0011], [O0013], and the new [O0014].
- Borrows, resources and what crosses to a task are followed through helpers, closures and containers ([O0004], [O0020], [O0021], [S0001], [E0305], [E0306]); `defer`, `errdefer`,
  `using` and `Drop` run when a `try` takes a failure; `spawn(e)` in a scope is a task and `shard i in a..b => e` the sum over the range, as the specification says.
- Keys do not stay in the stack or in registers: the stack is zeroed after every `crypto_` builtin and after a function with a secret; `secret_` scopes, `buf_wipe`, `text_wipe`,
  `stack_copies`; tls, tlsd, session, kms, password and keychain zero the keys they are done with.
- New effect `global`: a signature tells that a function uses state of the top level. [R0209] for a top-level `var`, and `print` in an expression, say what to write.
- Memory safety: values from another process, counted values, arrays, picture strides and computations set aside are checked before use; the counted values (rc, arc, weak, promise,
  signal) are Lume source, not assembly.
- A program or library with exported functions runs one thread at a time in Lume code; the last 64 texts given to C stay valid.
- Kernels: `mem.turns`, the loop that gives memory back; `@stack_bound(N)` ([E0211], [E0212]); `kernel_memory_gate`, `stack_bound_gate`.
- std/http reads an answer by pieces (`http_open`, `http_read`, `http_close`); new std/sse (streams of events) and std/evloop (one loop for streams, child programs, terminals,
  sockets, lanes, timers and a window); `net_wait`; example `examples/idiomatic/streaming_chat.src`. Not run on macOS.
- A law assumes its `requires` and the `where` of its parameters. `unsafe fn` is known to every tool that reads declarations (docgen, apidiff, lmod, the editor server).
- Constructors belong to their module: `use std/sh` with `use std/http` compiles; `module.Name`, `module.Type.Name` or `use m (Name)` choose one, and a use that sees two and chooses
  none is [W0003]. Messages, printing and JSON show the written name.
- A use of 1 or 8 bytes through an arena reference is checked in place; a loop over an arena that only computes costs the same as one over a buffer.
- `lume build --incremental`: two modules with a function of one name no longer make a program that prints nothing; a new tree builds with modules of std. Secret arenas are locked in memory on Windows and macOS too.
- The collector's decisions are proven and certified (gc_proof.src, 110 obligations) from the same source the runtime is compiled from; LUME_GC_VERIFY checks every collection by a second algorithm; a gate changes the collector in 38 ways and each is refused. Fixed: bytes in use after a collection started by an allocation; mark stack mapped at every collection; repeated reading after a full mark stack; wasm32-web-dom programs refused with [E0201]. The prover and the kernel do induction over constructors with numbers in them and over steps with nested conditions.
- Arenas: references checked at every use, handles that die with their arena, zeroed bytes after a reset. Fixed: a heap value named only from an unaligned arena block could be freed; the capacity check of `arena_new` overflowed on huge sizes; an arena marked secret while frozen stayed compressed.
- std/sync: `shared_words` and `shared_box`, memory that processes change together without a data race and that survives a killed holder; `atomic` without a lock, its memory given back; a closed guard refuses use; `with` and `update` give the lock back on an error. observe: a series made by two processes at once is one.
- `with alloc = arena in body` is real: the body's memory is budgeted, freed and zeroed when it ends; secret arenas use locked chunks on Linux.
- `lume debug --replay`: a program that goes back in time (`step`, `back`, `goto`, `change NAME`), and `std/replay`.
- `std/hotswap`: functions of a running program changed for new ones, and back. `std/embed` and `embed_c`: Lume as the language of scripts of another program, from Lume or from C.
- `lume build FILE --fn=NAME -o NAME.v` (`std/hdl`): a function as a circuit. `lume doc FOLDER` makes the pages of a package and runs the examples in its comments. `lume pkg publish`
  refuses a version number that does not tell the change.
- Bare metal: `@target(freestanding)`, `@port`, `@interrupt(irq: n)`, `std.os.cap`, `std.mem`; images up to 416 KiB. `@soa`, `undefined`, chains of `map` and `filter` in one pass, `nda_rank`.
- `std/task`, `std/actor`, `std/time`, `std/logical`, `std/io`, `std/onnx`, `std/mnist`, `lume audit unsafe`.
- Pointers and the machine: `ptr[T]`, `p[i]`, `p.read()`, `p.write(v)`, fields of a record through a pointer, `@repr(c)`, `@packed`, `@bits`, `@mmio(address) var`, `asm` with operands, all
  inside `unsafe`. Functions of C with any number of parameters, numbers with a point, structs by value and `...`.
- `import c "zlib.h" as z link "z"`: what the program uses of a header of C is declared by reading the header (`std/cimport`, `std/chdr`).
- The effect `env`; `llm` covers what asking a model does. `lume check`: a function is tested by any `test_` function that calls it ([P35]).
- `shard(f)(x, ..)`: the first dimension of tensors and lists divided among the processors. `qty: int in 1..5` where a type is named: a field, a parameter, a result, a `let`.
- `std/ppl`, `std/llmx`, `std/qsql` and `std/tform`: more of probabilistic programs, of language models, of queries made as values and of forms in the terminal.
- `std/prob`: `sample`, `observe .. ~ ..`, `infer .. with mcmc | importance | exact`, fourteen distributions, and what one asks of the answer.
- `std/llm`: `extern llm fn` with its instruction: the answer is read as the declared type, held to `ensures`, asked again with the reason; `llm.local`, `openai`, `claude`, `replay`,
  `recorded`, `custom`, with a budget; `test llm f with "cases/*.txt" expect E` in `lume test`.
- `std/nn`: `SGD`, `Adam` (with `decay`, AdamW), the usual losses and layers, `clip_grad`, `dropout`, for `type M = model`.
- `T.json_schema()` with `@derive(Serde)`. `.field` where a function is asked: `people.map(.name)`, `items.sum(.amount)`; `product(f)`.
- `let i = index t by city, balance desc`: an index as a value, with `seek`, `seek_soft`, `range` and a cursor; `relation placed_by: Order.customer_id -> Customer.id`, also in
  `join .. on placed_by`, over rows in memory and in a database (`std/data`).
- `report name(params)` (`std/report`): titles, pages, groups with their totals and columns, as text, HTML or CSV. `form name for T` (`std/ui`): one declaration that is a page, a dialog in the
  terminal and the check of what was filled in.
- A list as the type of the error: `T ! [E]`, and `fail [a, b]`.
- `char` is a type of its own: written as the character, also in a list or a record; `'a'..='e'`, `97 as char`, `c as int`, patterns, `impl T for char`.
- A range is a value (`let r = 1..5`, `1..10 step 3`, `5..`), parts of a record or a variant by name in a pattern (`Rect(h: 2, ..)`), `for own x in xs`, `list[T]`, labels at the top level,
  and a number with a point is an `f64` where one is asked.
- `?` is a hole anywhere a value goes ([A0001] tells the type that is wanted), and `todo` a part still to be written ([W0100], the program compiles).
- Tasks in one process: `scope s`, `s.spawn ..`, `.await`, `chan[T]()`, `select`; `par for` over the processors, and `par_map`, `par_filter`, `par_reduce`.
- Units of measure: `f64[m/s]`, `int[px]`, `unit px`, `unit knot = km/h`, `fn sq[u: unit](x: f64[u]) -> f64[u^2]`; two different units in a sum, a comparison or a call are [T0610].
- `using h = e` and `using h = e with f` close h at the end of the block; `impl Drop for T` drops each value once where it ends. A `using` that nothing closes is [T0611].
- `fail "text"` and the error types `str` and `int`.
- `@derive(Serde)`: a type goes to JSON and back, and comes from a row of texts; what does not fit is an error that names its place (`std/serde`).
- `type Order = schema "shop.sql"`: a type from a table of SQL, a message of Protocol Buffers, a JSON Schema, an example in JSON or a CSV ([R0211] when the file does not fit).
- `decimal` and `decimal(p, s)` are types of fields, parameters and results; `T ! E` is a type wherever a type goes.
- `text.find(part)` gives the place of a text in a text, `Some(i)` or `None`.
- `re"(?<year>\d{4})"`: a regular expression checked when the program is compiled, with its groups as fields, also as a pattern of `match` ([P0005]).
- `macro name(a, body)` with `quote` and `$a`, `when` and `comptime` blocks, `lume expand` ([P0006]); values and types in brackets (`vec[int, 3]()`), `comptime` parameters, names of types,
  `embed "file"`, `t.0`, defaults that use the parameters before, `where T: Ord`.
- `rule path(x, z) when EDGE(x, y), path(y, z)` (`std/rules`, [P0007]); `pvec[..]`, `pmap{..}`, `pset{..}` and `atom` (`std/persistent`); `for` over `impl Iter` and `impl IntoIter`.
- `run "git ls-files" | lines | filter it.ends_with(".src")` (`std/sh`, [P0008]): pipelines of programs as expressions, with `<`, `<<<`, `>`, `>>`, `catch` and `?`; the programs run at the same
  time and the lines come while they work.
- `rc(v)` and `arc(v)` count by themselves: up where a name is given to another, a list or a record, down where it ends; the last one drops the value. `cell(v)`, and `mutex`, `rwlock`, `atomic` (`std/sync`).
- `query rows where .. join .. group by .. having .. order by .. select .. limit` over a list, a `table[T]`, and a table of PostgreSQL, SQLite or DuckDB with the same words; `index`, `unique index`,
  `read_csv`, and `persist table[T] name at "path"`, a table in a file that a stop in the middle does not break (`std/data`, [P0009], [T0612]).
- `2026-12-20d`, `14:30t` and the other literals of time, with `std/date`.
- A pair inside a pair in a pattern: `let (a, (b, c)) = ..`, `for (k, (v, w)) in ..`, `fn((x, y), z) => ..`.
- `tensor[f32, 2, 3]` is a value as well as a type (`std/tensor`): a list becomes a tensor where one is asked, `tensor[f32]([[1, 2], [3, 4]])`, `tensor[f32, 2, 3].zeros()`; `+ - * /` that spread
  one shape over another, `@`, `.+ .- .* ./ .% .** .== .!= .< .<= .> .>=`, `t[1, 0..2]`, `t[.., -1]`, `t[..., 0]`, `t[a..b step k]`, a tensor of bools as an index, assignment to a place or a
  piece, sums and the others along an axis, `einsum`, `concat`, `stack`, and gradients (`tensor_grad`, `tensor_value_and_grad`). Sizes are numbers or names, of any number of dimensions, checked
  when the program is compiled and again where a value enters ([T0300]).
- The dotted operators work on lists too: `[1, 2, 3] .* 2`. `xs[-1] = v` and `xs[a..b] = ys` change a list from its end and by pieces.
- Libraries `pcoll` (persistent vectors and maps), `rules` (Datalog), `xbase` (indexes, relations and reports over .dbf), `ndarray`, `qtable`, `pln` and `chdr`.

### Fixed

- `lume build --target x86_64-none-raw`, `lume package iso` and `lume package uefi` on Windows answered [W0064] for a kernel: a program with `@target(freestanding)` is a kernel for every target and command (ledger 438).
- `lume check` placed the [R0200] of a hole of a text at a comment of a library module (ledger 441).
- The stage 0 that the seed assembles took the shared words, whose `lock` instructions its assembler does not know: they are a runtime group of their own.
- A weak reference kept its value in memory for ever when the rc or arc went out of scope with no drop, and after the last drop while the weak reference existed. In a kernel,
  `mem.settle` lost the value of an rc, an arc and a signal.
- The prover and the certificate kernel accepted false laws about functions of state (`next() == next()`) and about f64 (`x - x == 0`).
- Callbacks on several threads corrupted the heap; a failure caught across C kept the lock for ever; an unloaded library kept frozen arenas and, on Windows, shared memory; `par for`
  left processes behind; system calls refused memory of a frozen arena.
- The TLS client read for ever, at 100 % of a processor, after a reset connection. On Windows `net_send_str` inside a task sent nothing (every send answered -1). `localhost` asked
  the name server.
- Kernels: the heap was used again while its values were alive; `mem.settle` on cycles and arrays; kernels with `@interrupt` did not compile; `lume check` said [K0006] of functions
  the kernel does not use. `lume stack` on Windows and macOS text. A struct by value without an address in std/cabi.
- Programs build for WebAssembly again (lwasm asked `unsafe` of the runtime itself). A failure after a function returned with its `try` open jumped into a dead frame.
- std/embed, std/replay, std/hdl and std/db work in a program that declares an enum. `grad` / `value_and_grad` work in a program where a type has `impl Add`.
- `lume run X.lumb` runs the bytecode again. `lume build --link X.a`, and `.a` / `.so` libraries that call functions of C, link again on Linux. `lume fmt` keeps the names of the parts
  of a variant. `lume agent eval` evaluates handlers that go on with a value, and shows lists and bools as a program prints them. A whole number for a `decimal(p, s)` parameter takes
  its places without std/decimal. Bindings of `lume agent bind` / `lume adapt c` call the function of C in `unsafe`.
- Release builds (LumeDesk): `lume build --profile release` of a program with `pub extern "C" fn` or `use std/webauthn_plugin` failed with [L0001] undefined symbol; the protection pass renamed the function and left its `.globl`.
- `lume certify` (LumeDesk): the kernel counts the bytes of a written text and knows that `count` of a parameter is never below 0, so laws on fixed prefixes and labels are proven.
- A Linux or macOS program with exported functions read the thread register at its start (2026.51.22) and ended there.
- `dyn Trait` (audit LNG-C3): `distinct` and `mod N` values find their `impl`, `true` is not taken for `1`, and two types that are the same value at run time are refused with [T0404] instead of calling the wrong `impl`.
- Exported functions (audit SEC-H7): the collector's stack top of the caller is kept, a callback in a program's main thread scans up to the top of that thread, and a call from another thread holds the collector; a callback that collected corrupted the caller's data in 2026.51.21.
- A kernel no longer needs `buf_slice`; the C header and Swift files of a macOS `.dylib` are named after the library.
- `@soa` columns are copied when an element is written through `ps[i] = p`: a copy made before keeps its values (audit of 2026-12-20).
- `b"..."`: a slice is a buffer, `b[i] = n` writes the byte, `.bytes()` answers the bytes; they stopped the program.
- `undefined`: a record field of that name, and `p.x` read beside a variable `x` given `undefined`, no longer refused a correct program ([R0200], [T0614]).
- Windows: a `.dll` built by Lume binds its `extern "c"` functions at its first call (`fabs` crashed it) and gives back its heap and argument area at unload (each LoadLibrary / FreeLibrary kept 1 TiB of address space).
- `lume debug --replay`: `-x` after the file, a program with `use`, and the steps of the top level that are not a `let`.
- `lume doc -o=DIR`.
- A library for C ran none of its top level: a constant worked out was not there. `pub extern "c" fn` with its body on lines of its own, without `=`, was refused.
- macOS: `-o x.dylib` made a file with no function in it; a library may be named `.dylib` as well as `.so`.
- `lume debug --replay` and `rpl_back_to_change` told the line of a step inside the statement that gave the value, not of the statement.
- Windows: a library written in Lume left its handlers behind when it was unloaded, and the next error of the program ended it. A process that ended with an open socket cut the connection.
- On macOS, making private a folder that exists (`fs_mkdir_private`) always failed, and the C door refused libraries for two processors.
- A function named `loop` called at the start of a line was read as the statement `loop` (2026.51.18 and 2026.51.19).
- `let p: int = e` inside an arm of a `match` was refused in a program with no other annotation.
- A function of C with an `f64` beside an `int`, or two of them, ended the program (`pow`, `ldexp`).
- `lume tv` refused every program since numbers of two shapes can be equal (3.0 and 3).
- A parameter that holds a function and has the name of a function of the program (`fn apply(f, n: int) = f(n)` beside `fn f(a: W) -> W`) was checked as the other one: [T0001] or [T0500] in a
  correct program, also in a library that the program uses.
- A method whose parameters have values of their own, and an operator of the right side (`impl RAdd`), were not found when the type is seen only while the program runs.
- `m[-1]` of a map is its key -1; it was taken as a place from the end. `let .. in` in a function that answers `T ! E`.
- A `query` only in a `let` at the top level, or with an aggregate inside a text (`"{count()} rows"`), did not compile. An `index` on the line after `table[T]()` made no index.
- A local name that is also the name of a method (`let ask = ..; ask(x)`) called the method. `table[T]` of a type with a list in it did not compile.
- A program with `impl Add` for a type (the dates, for example) did not compile when it also used the constant-time code of TLS: [C0009] or [C0011] in `__tr_add`.
- A function of the program with the name of a method of a library, and a method and a function of one name, are told apart. `|c| c.x += 1` changes what it is given.
- A value inside a list, a record or a variant is written by its `impl Show`. `lume fmt` keeps a `type` that is written over several lines.
- Windows: an argument with a new line, `'`, `*`, `?`, `[`, `{` or a `~` at its beginning reached a program built on MSYS or Cygwin cut, expanded or without its quotes.
- `len`, `count` and `is_empty` of a generator and of a lazy sequence answered 0.
- `1.0 / 3.0` was `0.3`: a quotient of decimals was cut at the places of its operands. It is exact when it ends within 18 digits, and rounded with 6 places more when it does not.
- A method that several types have: the type of its result was taken from the first of them, and another type's method could be called on it. Its arguments no longer take the type that the first one wants.
- The result `Box[T]` of a generic function is accepted where `Box[int]` is declared. A method, an index or a loop of an `rc` works on the value inside.
- A value declared `any` is written by its `impl Show` in a text. `x.concat(y)` of lists works when a type of the program has a method of that name. `.get()` of such a type keeps its own result.
- `lume check` found `io, sys, time` in a `pub fn` with a `for` over a parameter, in a program with generators. `x["name"]` of a type with `impl Index` is its index.
- `lume fmt` of a file that uses a macro, a rule or a literal of another module; `lume build --incremental` builds the whole program when a module does not compile alone.
- A bool is written `true` or `false` wherever it is, also inside a list or a record and through a function without types; it was `1` or `0` there.
- `g[i].push(v)` and `g[i].append(v)` on a variable changed nothing; `pop()` in the subject of a `match`, in a condition or on the right of `x = ..` left the item in the list; a `let` in a loop that changed its argument (`let r = bump(x)`) lost the change after the loop.
- `TAB[i]` with TAB a constant in capitals was [R0200].
- A loop that reads or changes a list by place no longer walks or copies the list at every turn: a sieve of 200000 numbers takes 0.3 s.
- A program that uses `push` on a list builds for WebAssembly again.
- An `f64` and a decimal, or an `f64` and an int, of the same value were never equal: `f64("3.0") == 3.0` answered false, though `<` and `+` worked between them.
- `count` of a map or a set answered 0.
- Two types with the same fields were the same type for `match`, traits and printing: `G(n: 2)` could be shown as `F(n: 2)`.
- Windows: `os_kill` of a child that had already ended by itself and was not waited for yet changed its exit status to that of a signal.
- `lume test --coverage` left an empty file in `build/` when there was nothing to measure.

### Security

- `os_kill_tree(pid)` ends only a child of this process. On Windows it called `os_kill` at the end, which since 2026.51.12 reaches any process: a child already waited for,
  whose number the system had given again, meant the end of somebody else's process. On Linux and macOS a group leader with such a number was reached too.
  It answers 0 and touches nothing then. What a child left running is still ended after the child itself ended, on Windows also after its status was taken.
- Windows: the Job Object of an older child with the same number was found before the one of the new child, and a child of `fork` kept the numbers of the handles of its parent's jobs.

### Added

- The language of docs/03 in the native compiler, with its table in `lume manual ref`, section 2a: blocks of statements (`var`, `while`, `loop`, `for`, labels, `break` with a value, `guard`),
  comprehensions, slices, negative indexes, `in`, `**`, chained comparisons, `|x| ..`, inner functions, defaults, arguments by name and in any number, full patterns, errors as types (`T ! E`, `?`,
  `fail`, `catch`), optionals (`T?`, `?.`, `??`), numbers of a declared size, `as`, `[T; n]`, `distinct`, `mod`, properties, `@derive`, traits with constants and types, operators by trait,
  generic functions with bounds. `tests/language/language_ok.src`.
- `lume help` shows the commands of every day, with the maturity of those that are not stable; `lume help --all` shows every command, as before.
- `lume check --full` generates code only for the functions where the generator could refuse something: that phase of a program of 8401 functions went from 5.2 s to 0.35 s, the whole command from 13.3 s to 7.5 s. [I0004] names the function, and `--full` tells it (it only showed in a build).
- UDP multicast on the three systems, IPv4 and IPv6 (`std/netctl`): `net_udp_group`, `net_udp_join`, `net_udp_leave`, `net_udp_group_out`.
- `os_child_exited(pid)` (`std/process`): says that a child has ended without taking its status, so that `os_kill_tree` still reaches what it left running, on the three systems.
- `lasm` reads the program in blocks of 2000 lines and keeps the encoded bytes seven to a word: assembling the compiler (18 MB of text) takes 394 MB where it took
  1612, and 3.4 s where it took 6.5; a server of 9 MB 123 MB where it took 630. The files are the same, and 0.4 MB of stack is enough (it took 267).
- `scripts/bench_vs.src` has four loops of a video encoder: `sad`, `dct`, `quant`, `deblock`.
- Loops over words of 64 bits (`buf_get_u64le`) that add or multiply them keep plain numbers in registers too, when the words fit 31 bits and a sign (a larger one
  leaves that body, with the same answer); a small function that calls another small one is worked out inside such a loop. `lasm` knows `movslq`.
- The crypto and colour builtins use the instructions of the processor: AES-NI for `crypto_aes_ctr`, the product without carries for `crypto_ghash`, SHA-NI for
  `crypto_sha256_blocks`, four blocks at a time for `crypto_chacha20_xor`, eight pixels at a time for `buf_bgra_to_i420`, `buf_bgra_to_i420_rows` and
  `buf_i420_to_bgra`; `buf_copy` and `buf_slice` take 32 bytes a turn. The processor is asked once; without the instructions the portable code runs, and `LUME_CPU=plain` chooses it. On an i7-6820HQ: AES-128-CTR
  36 to 1200 MiB/s, GHASH 106 to 5300, ChaCha20 25 to 700, SHA-256 without SHA-NI 24 to 116, a 1080p picture to I420 13 to 2.8 ms and back 19 to 2.1 ms. On a Core Ultra 5 135U, which has SHA-NI: SHA-256 1777 MiB/s.
  All of it is Lume source (`rt/rt_xcrypto.src`, `rt/rt_xvideo.src`).
- `lumec --raw`: the words `x_load`, `x_store`, `x_op`, `x_imm`, `x_sh`, `x_set`, `x_get`, `x_cpu`, `rotr32`, `bswap32`, and patterns (`__rt_xm_*`), which are put in place
  of their calls. Loads and stores at a register plus a number are one instruction.
- `lume lsp --stdio` is a whole language server (`llsp.src`): errors and warnings while the text is written, also when it is not saved, hover with the
  signature, the comment and the state of each proof, definition, references and rename through every file of the folder, completion, the signature of a
  call, symbols, folding, formatting, the missing `use` as a quick fix. Before, hover and completion answered fixed texts. The VS Code extension uses it.
- `lume check --diagnostics FILE`: errors, warnings and proofs as JSON, without code generation.
- `lume debug` goes from line to line: breakpoints on any line, `step` and `next` to the next statement or branch, the line of every frame, the source shown at
  each stop (`list` for more), lists, records, constructors, texts and buffers written as in the source, what is inside of a value (`print p.tags[1]`,
  `inside p`). `lume debug --dap` opens values like a tree; the VS Code extension runs it (F5), and it can
  be paused, and takes breakpoints, while the program runs.
- `lume build -g` for every native program and library: the file and the line of each statement, the path of each module. On Windows it writes a `.pdb`
  (WinDbg, Visual Studio) and the table the system walks the stack with; on Linux and macOS DWARF, now in programs with C libraries and in shared libraries too.
- A stack trace names the line of the statement that was running in each function, not the line of the function; a contract that does not hold tells the calls too.
- `lume run --watch FILE [args]`: built again when a source is written and started again; a server of `std/httpd` changes to the new build without a pause.
- A server of `std/httpd` changes its program while it serves (option `next`): the new program takes the socket (that of HTTP/3 too), the old one ends after its answers.
- `lume fmt` no longer reads a piece of text twice with the compiler when the piece is already as it should be.
- `lume run --profile --flame=FILE` and `--flame-memory=FILE`: the exact tree of calls as a flame graph (SVG) or folded stacks, by time or by bytes allocated.
- The battery checks that the documents name only commands, functions, modules, variables, codes and files that exist (`tests/docs/claims_gate.src`).
- Examples: an HTTPS server, settings with a vault, a source faster than the work, a fuzzed parser (`examples/idiomatic`).
- `lume manual ai` and `lume explain` say how far each library module can be trusted (stable, tested, research); the modules that are parts of the
  toolchain itself are no longer in the list.
- `win_window_live_move(hwnd, on)`: a viewer window that goes on drawing while it is dragged or sized.
- `lume check --undecided FILE`: the places where the check could not tell the type of a value that goes to a declared type ([W0007]).
- An installation is never changed under a command that uses it (`inuse.src`): the installer says who does and waits, a command started meanwhile waits too.
  `process_info(pid)` and `fs_real_path(path)` in `sysinfo`.
- The calls (`  at NAME (FILE:LINE)`) also after a stack overflow, an invalid memory access and the heap cap; `LUME_CRASH_FILE=<path>` keeps every stop of a program in a file, with the time and the calls.
- `lume channel add` refuses a version in which a builtin or a function of the manual is gone, or takes other arguments, when docs/what-may-break.md does not name it.
- `lume test --together <file.src>...`: the tests of all the files in one program, so that a module they share is compiled once.
- `for i in 0..n with acc = 0 do acc + i`, `for x in xs with ..`, `with (a, b) = (0, 1)`, and `for i in 0..n do ..` for what it does: a loop that becomes a
  function calling itself at its end, with no list and no closure. `for` stays a legal name.
- `@capability` of an imported module is the module's own: it may `comptime embed`, the program that imports it is not held to it any more, and
  no other module may embed with it ([E0200] names the module). The line in the program itself counts for the whole program, as before.
- `lume fuzz <file.src>`: calls each `fn fuzz_name(data)` with inputs it makes, led by the places of the program they reach; an input that fails
  is shortened, kept and run again with `--replay`. `tests/fuzz/readers_fuzz.src` does it to the readers of the library.
- `std/testing`: `skip_test(why)`, `skip_without(variable)`: a test that cannot run here is told as `skip` with its reason and counted apart; `lume test
  --no-skip` takes it for a failure. The tests of the library that need a server, a runtime or another system use it: they answered `ok` before.
- `lume test --coverage[=<module>,..]`: the functions, branches and arms of `match` that no test runs, with their lines; several test files are added up,
  and what a process made by a test ran counts.
- Loops over bytes keep plain numbers in processor registers, with one limit check for a group of reads (functions that end by calling
  themselves, with buffers and whole numbers as parameters). At 1080p on an i7-7700HQ: a 3x3 filter 4.7 ms (it took 38.5; C with -O2 3.7), a
  gain 3.6 ms (12.5; C 1.95), a sum with a remainder 11.5 ms (13.1; C 7.3). `LUME_TL=off` at build time turns it off. lasm: `cmovCC`.
- Small records and tuples in such loops take no memory of their own: made from bytes, passed through functions, chosen by an `if`, the state
  of the loop, changed with `with`, or a picture `{buffer, width, height}` that reaches the loop through a closure or a list. Over a
  1080p picture of 3 bytes a pixel: a pixel to grey 87 -> 5 ms, a mean of two pixels 345 -> 8 ms, a picture read as a record 68 -> 6.5 ms.
  `tests/runtime/small_records_ok.src` counts the collections: none.
- Large buffers (over 32 KB) begin at 32 different places of a page, one after another. All of them began at the same place before, and a loop
  that reads one and writes another could be up to five times slower, by chance: on Windows a filter over 2 MB took 1.4 to 7.7 ms, now 1.4.
  `tests/runtime/large_place_ok.src`.
- `net_tcp_abort(fd)` (`use std/netctl`): ends a connection at once with a reset, and leaves no port in use.
- Fixed: a correct program was refused with [C0012] when a small function that guards its shift (`if n > 63 then 0 else bit_shr(x, n)`) was called
  with a literal outside 0..63. The literal written in the shift itself is still refused; any other count is looked at when the program runs.
- `acme`: asks the authority when to renew (RFC 9773), and the order says which certificate it replaces.
- `scripts/bench_http.src`: `LUME_BENCH_WORKERS`, the processes of the Lume server.
- `grpcd` (`use std/grpcd`): a gRPC server on `httpd`: the four kinds of calls, metadata, deadlines, compression, the health service; `httpd_talk`: an
  answer over HTTP/2 that goes out while the request comes in.
- `grpc`: calls where both sides speak when they want (`grpc_stream`, `grpc_stream_send`, `grpc_stream_recv`, `grpc_stream_end`).
- `docs/59-chameleon-catalogue.md`: what the chameleon reaches, the program each entry needs and where it was run.
- `httpd`: the connections are shared out among the processes. Who has one more than the mean leaves the next one to the others, for 2 ms at most. Before,
  one process of 14 could have 20 of 64 connections, which waited for each other, while another had one.
- `lume channel` and `lume +NAME <command>` (docs/58): versions of Lume side by side that are never written to again, and channels that name one.
  `stable` moves at most once a week and only with the reports of two whole batteries of that version, Linux and Windows, without a failure,
  and with a text of what may break (docs/what-may-break.md).
- Fixed, Windows: a process of `httpd` could stay for ever inside the call that accepts a connection, when another process took that
  connection first; what it was serving stopped with it. `net_tcp_accept_now(l)` (`use std/netctl`) never waits; use it in a program
  whose processes share a listener that does not block.
- `stack_limit(bytes)` (`use std/sysinfo`): the memory that calls inside calls of a process may take, on Linux, Windows and macOS. `httpd` sets
  it in each of its processes (option `stack`, 256 MiB): a request that calls itself without end took the 4 GiB every program may take
  before its process was started again.
- `lane` (`use std/lane`, docs/57): work on other processors while the program goes on. Places of shared memory change hands without a copy;
  a place is a `resource type`, so the compiler refuses to use it after it was sent. `lane_all` runs computations at the same time.
- `httpd`: HTTP/3, the option `http3: 1` (QUIC on the UDP port of the same number, `Alt-Svc` in every answer), with the same routes, limits and
  middlewares. In Lume without a library: `quicwire` (packets and keys, RFC 9001), `quic` (the connection: streams, loss, congestion, change
  of address, Retry), `h3wire` (frames and QPACK); `tlsd` gives the handshake of TLS without its records (`tlsd_quic`, `tlsd_qin`).
- `acme`: the certificates of Let's Encrypt, or of another authority of ACME (RFC 8555), asked for, proven and renewed by the program itself;
  `httpd` has it as the option `acme` (tls-alpn-01, nothing on port 80), `http-01` and `dns-01` with a function, external account binding.
- `crypto_modexp(b, e, m)`: powers modulo an odd number in the runtime, words of 64 bits, constant time. An RSA-2048 signature takes 6.3 ms
  where it took 24 (i7-7700HQ); `bn_modexp` and the RSA of `tlspki` are written on it. `lumec --raw`: `mac64`; lasm: `adc`, `sbb`.
- `examples/apps/saas`: the official multi-tenant SaaS example (PostgreSQL row level security checked at start, Argon2id sign-in,
  plans counted under a lock, deployment in the README). `pgschema_from`, `pgschema_up_from`, `pgschema_check_from`: migrations
  held by the program as `{name, text}` records.
- `lume new saas <directory>`: a new project from that example; the installer carries examples/apps/saas.
- `password` (`use std/password`): Argon2id hashes in the PHC form, `password_hash`, `password_verify` (constant time, bounded
  settings), `password_needs_rehash`, `password_dummy`; a hash made by Node is checked in the tests.
- TLS with a certificate on both sides: `tlsd_clients(t, roots, required)` and the `httpd` options `clients` / `clients_required`
  (`httpd_client_cert(q)`); a client in Lume gives its certificate with `tls_identity(cert, key)` and `tls_open_id` /
  `tls_upgrade_id`. `tlspki`: `x509_verify_for(chain, anchors, host, now, purpose)` checks the extended key usage, and
  `pki_private_key` reads EC and RSA keys in PEM.
- `tlsd` / `httpd`: RSA keys of a server ("RSA PRIVATE KEY" or PKCS #8, 2048 bits or more), signing with RSA-PSS in constant time
  (fixed windows, the table read whole, the Chinese remainder theorem with products of Montgomery) and checking each signature before it
  is sent. A server may hold an EC and an RSA key for the same names: each client gets the one whose signature it takes. In `tlspki`:
  `rsa_private(der)`, `rsa_sign_pss(key, hash, msg)`; in `bignum`: `bn_modexp_ct`.
- **A client of MySQL and MariaDB** (`use std/mysql`): the protocol in Lume, values apart from the text, transactions that know when
  MySQL ended them, TLS 1.3, pool, `mysql_ok.src`.
- **TLS 25 times faster with AES-GCM, connections opened in a tenth of the time**: AES and GHASH in the runtime, in constant time and
  without tables (`crypto_aes_ctr`, `crypto_ghash`); the arithmetic of RSA and P-384 on a runtime product (`crypto_mont_mul`).
- **`lume check --full` in up to three processes**: the checks, the types with the code generator, and the proofs run side by
  side (a 5.5 MB bundle: 58.7 s to 28.0 s). It does everything again each time, without the answer kept by the last check.
- `std/tls` says what the refusal of a server means (alerts 40, 70, 80, 112, 120). `compiler/stage1/tlscert_ok.src`.
- **Decoding H.264 at the speed of the coder**: `buf_h264_ue`, `buf_h264_cavlc_read`, `buf_h264_cavlc_luma_read`,
  `buf_h264_cavlc_chroma_read`, `buf_h264_add4x4`, `buf_h264_add_luma`, `buf_h264_add_chroma` and `buf_h264_rec_i4` read the
  syntax and the residual of a macroblock and rebuild it in the picture; a hostile stream is refused, never read past.
  Chroma motion compensation works on eight samples at once. `compiler/stage1/h264_dec_ok.src`.
- `lumec --raw`: `bswap64`, `clz64`, `bit_shru`, `load16`, `store16`; lasm: `bsrq` and `movw %cx`.
- **.NET inside the process** (`use std/clr`): the CoreCLR of an installed .NET 8 or newer, any public type of the base
  library or of a .dll, exceptions as text. No SDK, no helper file.
- **Lume inside Node.js** (`use std/napi`): a native addon written in Lume. Node-API, no C++ and no node-gyp.
- `gc_library()` (`use std/arena`): the memory of a library called by C is collected, when the program that calls it keeps
  no pointer into it between calls. It was never collected before.
- **A shared library written in Lume may import functions of other libraries on Linux and macOS** (`extern "c" fn`,
  `## @link`, `use std/cabi`), as on Windows.
- **Foreign programs with the least permissions** (`use std/confine`, `chameleon_run_confined`,
  `chameleon_call_confined`, `chameleon_session_open_confined` and their `_pinned` forms): no file, environment variable, network or process of yours unless it is granted by
  name, and at the time limit everything the program started is killed. Enforced by the system (Linux: Landlock and
  seccomp; macOS: its sandbox; Windows: an application container in a job); the program does not run when a step fails.
- **Signed packages**: `lume pkg keygen`, `publish` signs with Ed25519, `install` refuses a wrong signature or a change of
  key (`lume.lock` keeps it; `[trust]` in `lume.toml` names the key from the first install on).
- [T1003] lists the fields the record has.
- **Each module is tested once in a run over many files**: `lume verify` and `lume test --changed` ran (and compiled)
  the tests of a module again for every file that imports it. They run with the module's own file now; a module that
  is not in the list keeps its tests in the file that uses it, and those of the library come with the toolchain.
  `lume test --own <file>` does the same for the files named. `scripts/testonce_selftest.src`.
- `lume test --timings` shows the time of the tests themselves apart from the build.
- `lume check`: the operators of a function without annotations are checked where the types are known from a literal,
  a builtin or the result of another function (`print 8 / "2"`, `bit_and(b, 255) + "x"`): [T0604].
- A large check uses up to three processes, by the memory that is free (`LUME_CHECK_PROCS=1|2|3` decides instead), and
  keeps the last two programs that passed, so that an edit taken back does not make the next check a full one.

### Fixed

- A text of several lines (`"""`) in a program that uses modules lost its lines that begin with `use`, the word `priv`, and in a module the lines that begin
  with `print`; a word in it equal to a private or shared name was renamed; a `use` line in it was looked for as a module. `lume test` and `--incremental` did the same. The text is
  now as it was written (`multiline.src`), and so is a comment `#[ .. ]#`.
- `lume fmt` changed texts of several lines: `a+b/c` in a certificate became `a + b / c`, spaces at the ends and blank lines went, `{{1}}` became `1`. Such a text
  and a comment `#[ .. ]#` stay byte for byte.
- A `priv fn` called in the hole of a text (`"{f(x)}"`) of a module was [R0200].
- `lume build --target wasm32-web-dom` refused every program, `print 42` too, from 2026.51.9 to 2026.51.15 ([T0902] `frame_ptr`). On Windows `lume run` and `lume test` of
  that target gave Node a path it does not read. `scripts/wasm_selftest.src` compares such programs with the native ones.
- A loop that keeps numbers in registers (from 2026.51 on) lost an error when the value that causes it is used on one path only and the loop took the other one:
  a read outside a buffer or an overflow there stops the program again. Found by random programs; `tight_loops_ok.src`.
- `lume debug --dap`: a read of the commands that the disk refused for a moment (a disk of Windows under WSL) let the program run to its end; it is tried again.
  The folder of a session in `build/` is removed when it ends.
- `lume --help` and the manuals name every command and option again (`lume cli-parity`: 51 differences, now 0).
- `lume mcp`: after `lume_certify`, `lume_check_rot` and `lume_proof_diff` of the same session said that a contract that is the same had changed.
- `lume test --together` ran the files apart when their path went through a link (`/tmp` on macOS).
- The lines that go on with a top-level `print` of an imported module are left out with it.
- Windows: closing a descriptor after `dup2(fd, 1)` in a child of `fork` closed the standard output with it.
- `lume lsp`, `lume debug --dap` and `lume repl` read letters outside of ASCII in a message as they are (each byte was taken for a letter of its own).
- A terminal opened by `pty_run` from a program that ignores Ctrl-C (started with `nohup`, by a service or in the background) has Ctrl-C again.
- Windows: `os_kill` reaches any process of the same user, not only the children of the program, as on Linux and macOS.
- A number, text or truth value read from a declared field of a `resource type` and stored in a record or a list is a copy: using it after the resource was
  consumed is no longer refused ([O0001]).
- `fs_rename_noreplace` of a directory answered 0 on file systems without the no-replace flag (a disk of Windows under WSL): `lume channel add` could not
  make a version in an installation there.
- `http`: a port, a status, a `Content-Length` or the size of a piece with twenty digits, all written by the other side, stopped the program with an
  integer overflow; `http_parse_url` refuses a port past 65535. The same overflow in the numbers of a `regex` pattern, a `TZ` rule, a version.
- `redact`: a token that stands where a name does (`xoxb-..: value`) stayed in the text, and so did a JWT at the end of a sentence.
- `yaml`: a `\u` without four hexadecimal digits stopped the program; the other escapes of a text between double quotes (`\x41`, `\U0001F600`,
  `\0`, `\e` .., and the two `\u` of one character) are read.
- [T2101] (a field a record does not have) was told at the first field of that name in the program, often in a module of the library; it is
  told where the field is read, with the name of the function.
- `lume test --coverage=json` measured nothing when the program imports `std/json`.
- A function that ends by calling itself with more than 6 parameters took a whole number that does not fit 63 bits (from `buf_get_u64le`,
  `bit_shl`) for an address after the first turn: a wrong answer without an error. The turn goes through the check of the numbers again.
- The compiler stopped with an integer overflow on arithmetic between very large constants.
- On Linux and macOS, `lume build app.src -o app.exe` writes the program compiled for Windows. It wrote a fixed window that had nothing of the program.
  The build cache keeps the two forms of one source apart. `scripts/devloop_selftest.src`.
- Ownership: the parameters of a resource type of one function made every function treat those names as resources, so a program that declared a
  `resource type` was refused for code of the library that has nothing to do with it ([O0013]); and a function that makes a resource from a
  parameter declared `int`, `bool`, `str` or `f64` was refused as one that returns what it borrowed ([O0002]).
- `http`: after a 301 or 302 answer to a POST, the next request is a GET without the body, as in a browser; the body went again,
  to wherever the server pointed (a login form sent its password on). `http_ok.src` `test_a_form_is_not_sent_again`.
- macOS: a folder granted to a confined program by the name of a link to it was not granted (Linux followed the link).
- The `qasm3-quantum` target wrote one fixed circuit whatever the program was. It compiles the program's integer functions to
  reversible circuits now (`LUME_QASM_BITS`, [T0901] for what has no circuit).
- `lume build --target`: contract checks were left out of the code when a few sample inputs agreed with them. Now an
  `ensures` is left out only with a proof for every input, a `requires` only when every call is proven to respect it.
- Windows: a Lume library loaded by a program took that program's own memory faults for errors and ended it, and a Lume
  program that hosts Java or .NET ended at a division by zero inside them. The fault handler answers for its own code only.
- Linux: libraries and dynamically linked programs no longer ask for an executable stack (Node and others refused them).
- `lume build -o X.dll` on Linux wrote a file Windows could not load.
- A pinned library opened twice is one library.
- An error about a function that the program never calls was placed at a comment of another module that mentions it.
- `--emit-c-header` on a library, and the header and Swift file of a macOS library build: one prototype per
  `pub extern "c"` function with its declared types (double and float included). A library that returned a text, or
  used anything outside 64-bit integers, got no files and no message; test functions were listed.
- [A0003] names a C function's result as one of its causes.
- `lume build --target`: a `print` of a text is refused ([T0900]) on the targets that print integers only (web, wasi,
  riscv64, PTX, SPIR-V, HDL, microcontrollers); it compiled and printed 0.
- `lume check`: a function whose body goes on in the first column no longer makes every later check a full one, and
  `--timings` says why when everything is checked again.
- Manual: the list of reserved words is the compiler's own.
- `lume verify`: the prove step uses what the check step just proved for the same text (`lume prove --lean`); it proved
  and compiled the whole program a second time.
- Fixed: on Linux a program that had loaded a library with threads of its own (the JVM through `use std/jvm`) did its
  work and never ended, on a normal end, `os_exit` and a runtime error alike: the runtime ended the thread (`exit`), not
  the process (`exit_group`).
- Chameleon: F# (.NET 10) and Octave 10.3 (`octave` = `matlab`) ran for real through the isolated door; DuckDB 2.0.1 and
  PostgreSQL 18.7 through the C ABI door on Linux and Windows too (`tests/chameleon/db/db_windows_ok.src`).
- `lume certify` does not generate the program's code any more; the certificates are the same bytes.
- `--timings`: every phase of the driver is timed and the last line gives the whole command and what no phase accounts
  for, on a refused command too.
- A postcondition that fails ([V0001]) is reported in the file of its function, not at the first `ensures` of the program.
- A real error no longer brings a false [C1001] about `comptime embed` in a module that is right.
- `lume certify` proves linear facts with large weights (`hi * 2147483648 + lo >= 0`): coefficients up to 10^15.

### Also added
- **`lume check` checks what changed**: it keeps the last program that passed (`build/cache/check`) and runs the
  per-function passes and the prover on the functions that changed and on those that reach them, directly or
  through others. A change in a type, a constant, an attribute or any other declaration checks everything. On a
  5.5 MB program of 15134 declarations the checker takes 12.5 to 18 s in full and 4 to 5.8 s after a leaf edit, by
  the load of the machine (33 s before, at its quietest); the answer is the same, byte for byte, as the full one on about 150 seeded edits. `LUME_CHECK_STATE=off` checks everything every time.
  `lume check --full` and `--json` never use it. `scripts/check_delta_selftest.src`.
- **Joining the modules takes half the time** (250 modules, 34501 declarations: 1.0 s to 0.5 s on Linux), with the
  same output.
- **An error is placed inside the function that has it**: an error about an operator was reported at the first such
  operator of the whole program, in a module nobody touched; a missing variant or a moved value could land on another
  function. `scripts/locate_selftest.src`.
- **`lume check` of a large program uses two processors**: the compiler's own checks run in a second process beside the
  tables and the proofs (requests over 400 KB). Same answer; on the program above a check in full goes from 14.4 s to
  9.1 s and one after a leaf edit from 3.8 s to 3.2 s (the checker alone), for about twice the memory.
- **`--watch`** on `lume check`, `test`, `build`, `prove`, `certify` and `verify`: the command runs, then again
  whenever the file or a module it imports is written. The files are the bundle's own module search, made again
  before every run (a new `use` is followed); when the imports do not resolve, every source under the current
  directory and the file's. `scripts/watch_selftest.src`.
- **Text builder** (`use text`): `str_join(xs, sep)`, `strb_new()`, `strb_add(b, s)`, `strb_len(b)`,
  `strb_text(b)`. `acc + piece` in a loop copies the whole text at every step; the builder costs its length.
- **`scripts/bench_vs.src`**: the same seven kernels (calls, buffer loop, integer arithmetic, allocation, text
  building, multiply and remainder, matrices) in Lume, C, Rust and Go, timed inside each program, results
  compared. `chameleon_run_flags(lang, flags, ...)` builds the other languages with optimisation.
- **`fs_mtime_ns(path)`** (`use std/sysinfo`): when a file was last written, nanoseconds since 1970 UTC, on Linux,
  Windows and macOS.

### Fixed
- The proof cache reused a proof after a `requires` was added to a function the proof calls: the key did not say
  which reached functions have a contract.
- The driver wrote its messages by opening `/dev/stderr` / `/dev/stdout`, which cut a redirected file back to
  nothing at every message (`lume check f.src 2> log` kept only the last one). It writes to the descriptors now.
  The verification tools (safety-envelope, qualify, mcdc, smt, stack, tv, tv-rt, x509, registry) did the same with
  their reply on standard output: `lume x509 ... >> log` emptied the log. Fixed the same way.

### Changed
- **A cold `lume check` takes half the time on a large program** (33 s -> 12.5 s on the one above): the program is
  parsed once, the types of a long `else if` chain are asked once, names, signatures, laws and records are looked up
  in maps.
- **`x / k` and `x % k` with a literal power of two (up to 2^30) are generated without a division**: shifts and a
  mask, the same truncating answers (`-7 / 2` is `-3`, `-7 % 2` is `-1`). The Collatz kernel of `bench_vs` went from
  4.1 to 1.9 times the C time. `tests/runtime/divmod_pow2_ok.src` compares every case with the runtime routine.
- **A record handed down a chain of loops is split into its fields in every loop**, not only the first (`rows(m)` ->
  `row(m)` -> `dot(m)`): the inner loops, the hot ones, no longer read fields of a record rebuilt at every call and
  run on the integer fast path. The matmul kernel: 12.5 ms -> 8.4 ms. tests/runtime/record_chain_ok.src.
- **`buf_get_u64le` in a loop that carries its buffer along** keeps only the range check: the loop checks once, on
  entry, that the parameter is a buffer (as `buf_get` already did). The matmul kernel: 8.4 ms -> 5.9 ms. A self tail
  call of a function with more than 6 parameters no longer stores the arguments it passes on unchanged.
  `buf_set(b, i, 1)` with a literal byte in such a loop checks nothing about the value (the sieve kernel: 30 -> 27 ms).
- **A loop of up to 6 parameters that passes some of them on unchanged** writes only the ones that change, straight
  into their slots (before, every parameter was loaded into a register and stored again at every turn).
- **Unix domain sockets.** `use std/netctl`: `net_unix_listen(path)`, `net_unix_connect(path)`,
  `net_unix_connect_timeout(path, ms)`; accept with `net_tcp_accept`, talk with `net_send_str` / `net_recv_str`.
  Written in Lume; on Windows the socket is made by ws2_32 and handed to the layer as a descriptor.
- **`LUME_BP=on`: jumps kept inside one 32-byte window.** The assembler pads with NOPs before a jump, a call or a
  return that would cross a 32-byte boundary or end at one, and before a compare fused with the conditional jump
  after it. Off by default: the program is 4 % larger and the benchmark on the Skylake Mac showed no gain.
- **`lume fix --imports [--check] [<file|dir>...]`.** A `use NAME` that can only mean the standard library is written
  `use std/NAME` (the library has NAME, the search from the file's folder finds no project module NAME, no source
  under the given folders is called NAME). The alias and the selection list of the line stay; a name the project has
  too is kept and listed; `--check` writes nothing and ends with status 1 when a source would change.
- **Every command says its maturity.** `lume <command> --help`, `lume help --json` (field `maturity`) and each
  synopsis of `lume manual commands` carry one of three labels: `stable` (the everyday toolchain, run by the test
  suite on the three systems: 15 commands), `tested` (54) and `research` (55: the sentience commands,
  self-evolution, the agent). The manual index explains them in both languages.
- **The parameters of a loop live in registers.** In the specialized body of a function that loops on itself, up to
  five parameters are also kept in `%rbx`, `%r12` .. `%r15`: a use reads the register, a change writes the slot and
  the register. The registers are saved in the frame and put back wherever the function leaves; a `try` gives them
  back after a caught failure. `LUME_RP=off` turns it off. tests/runtime/loop_regs_ok.src (7 tests).
- **The stack of a run-time error ends at the top level.** An error met by a top-level statement (or by a function
  inlined into it) printed the message alone. The trace now ends with `  at <top level> (file.src:LINE)`, the line
  of the `print` that was running, and names the functions inlined there. scripts/trace_selftest.src (8 cases).
- **The build cache knows the file names.** A program with the same text at another path took the cached executable
  of the first one, whose stack trace named the first file.
- **The closure dispatcher is a search, not a chain.** `__closure_call_N` was one `if` per lambda of N parameters, with
  the body of every small lambda copied into it. It now reads the closure once, finds the id by halving, and jumps
  to the lambda. A program of 2000 lambdas: the dispatcher 714 KB -> 114 KB, 9 million closure calls 22.5 s -> 0.11 s,
  and its frame (32 KB, paid at every closure call) is gone. tests/runtime/closure_dispatch_ok.src.
- **Reading the modules of a large program** was slow because of how each `use` was located, not because of the
  reads: about thirty places were probed per base folder (five bases), all of them before the first was looked at,
  and every import was located twice. The places are tried one at a time, each `use` is located once per folder
  that writes it, and a folder that does not exist is asked about once in the run. A project of 80 modules in three
  folders: 82 186 file probes -> 873; `modules read` 70 s -> 1.1 s through WSL on a Windows drive, 13.1 s -> 0.1 s
  native on Windows.
- **A name used inside the hole of a text** (`"{f(x)}"`) is seen by the import checks: an
  unlisted name of `use m (a, b)` is [R0208] there, a name two visible modules define is [W0003] there. Both
  passed silently before.
- **`+`, `-` and the comparisons take a literal up to 2^30 - 1 as an immediate operand** (it was 1000000: `x + 5000000`
  or `i < 100000000` went through the general path). tests/runtime/imm_range_ok.src.
- **Division by a literal that is not a power of two is a multiplication by a reciprocal** (`x / 7`, `x % 1000000007`;
  divisors 3 to 2^31 - 1), no `idivq`. Same answers as the runtime division for every sign, at the edges of the
  small integers and past them (tests/runtime/divmod_const_ok.src).
  A literal divisor above 1000000 was not taken inline at all: `x % 1000000007` in a loop called the runtime routine
  at every turn. Every divisor from 2 to 2^31 - 1 is inline now (the checksum kernel: 99 ms -> 77 ms).
- **Every command on a large program lost seconds in the driver.** Its cache keys are SHA-256 of the bundle, worked
  out with integer arithmetic at 250 KB a second; they go through the runtime's block routine now (`lc_sha256`,
  `fs_sha256_file`, same digests). Joining a module's lines copied the rest of the text once per line: "modules
  read" for a source that imports a 2.4 MB module went from 6.1 s to 0.3 s.
- **`lume check` on a large program: the record-field pass was quadratic.** It looked every callee up by walking
  every statement of the program. On 250 modules / 20 thousand functions: 28.5 s -> 0.5 s of that pass, the whole
  check 38 s -> 12 s.
- **A build on macOS is faster**: the macOS form of the assembly is made in one pass over its lines instead of
  seven whole-text replacements (the same program: lumec 32 s -> 21 s).
- **`lume build --incremental` on a large program ended** (it did not: 250 modules never left the link step). The
  fragments are joined once, cut by position, hashed with a fast sum, the peephole pass runs when a module is
  compiled and not again at every link, a bundle that passed its check is not checked again, modules that share
  constructors link ([C0001] on `__c_Nil_0`). `--timings` shows its phases. Measured on that program, nothing
  changed since the last build: 68 s against 56 s for a plain build; the assembler, which assembles the whole
  program either way, is half of both.
  Later the same night: 42 s against 43 s (the plain build gained too: 56 s -> 43 s). On Windows a new compiler
  reused the fragments an older one had cached (the cache key hashed a path without `.exe`): fixed.
- **`lume build --incremental` was broken in three ways.** On Windows the program it built died at start (the link
  step never got the Win64 target: the executable had no system layer). A module that imports another module
  failed with [P0003] at its `use` line. Two modules with a `priv fn` of one name were one symbol defined twice
  ([L0010]). All fixed; `tests/cli/incremental_gate.src` passes again and has the private-name case.
- **`lume run --profile` prints the longest GC pause** besides the runs and the total time.
- **A loop with seven to twelve parameters takes the integer fast path** (it stopped at six, and a record parameter
  is split into its fields, so `f(m, i, j, left, acc)` easily passed that). **`buf_get_u64le` is read in place**
  instead of called. `tests/runtime/loop_many_params_ok.src`.
- **`lume check` stops before code generation.** To answer "OK" the check compiled the whole program to assembly,
  printed its AST and its expansion as text and evaluated it. It now runs the compiler's checks and the analyses
  and stops (`@mode check-lean` of lcaas). `--full` and `--json` keep the complete reply. The diagnostics are the
  same except the few only code generation raises, which `lume build` reports.

### Added
- **Dead-function elimination.** A program built by `lume build`, `run` or `test` no longer carries the functions
  nothing reaches: after every check has passed, the compiler leaves them out of code generation, so there is less
  to compile, to assemble and to ship (the formatter, which imports the whole compiler for its parser, went from
  4.74 MB to 478 KB, same output). Reached = the top-level statements, every function with an attribute or an
  `extern` signature, the closures created in reached code. `LUME_DCE=off` keeps every function; `lumec` on its own
  is unchanged. A build still refuses everything it refused before: the checks run on the whole program first.
- **Selective import: `use m (a, b)`.** Only the listed names of the module are visible without a qualifier in
  the file that wrote the list (also `use m as x (a, b)`). A name left out cannot make a use ambiguous; writing it
  unqualified is the new `[R0208]`, at its file and line; `m.name` still reaches it; a listed name the module does
  not define is refused. `scripts/selimport_selftest.src` (8 cases).

### Changed
- **Joining the modules of a large program is 2 to 6 times faster.** The private-name rename copied each line one
  character at a time and searched every line once per shared name, alias and segment; lines are now copied in
  whole pieces and read once against a set of the names. The bundles are the same bytes (31 sources compared, old
  against new).
- **`[W0003]` says where.** The error for a name defined in two visible modules lists the file and line of each
  definition and of the first unqualified use that sees both.
- **`--timings` goes inside the joining.** `modules read (driver)` and `modules joined (lmod)` are separate lines,
  followed by one line per step of lmod and one per module that took 20 ms or more in a step.
- `lume fmt` keeps a text with holes as written, so `f4_core.src` (the canonical form of the front-end unification
  test) carries the interpolated text; the M1 prover test expects the 28 of 28 obligations the kernel now verifies.

### Added
- **`[W0006]`: two closing braces that close nothing.** In a text `}}` writes one `}`, so `"]}}"`, written to end
  two JSON objects, wrote one brace and nothing said so. `lume check` and `lume build` now warn with
  file:line:col (the build goes on). Braces that close an open `{`, four in a row and one alone say nothing; the
  standard library is not scanned; `LUME_W0006=off` silences it.
- **`lume exports <file>`, `lume explain <name>`, `lume manual ai [<module>]`.** The functions another module can
  call in a file (signature and comment); one name (the reference's row for a builtin, the module to `use` and the
  signature for a library function); one sheet with every builtin and one line per library module. All three read
  the sources, so they cannot go stale.
- **`lume test --changed [<file|dir>...]`.** Runs the test files whose bundle is not the one that last passed.
- **`lume build ... --report`.** The bytes of the built file by source file (bytes, share, functions) and its 15
  largest functions, read from the function table of the file itself (ELF and PE).
- **`--timings`** on build / check / run / test (or `LUME_TIMINGS=1`): the wall time of each phase that ran.

### Fixed
- **The fix-it of an undefined function names the module that defines it.** It was guessed from the name's prefix
  (`net_local_port` said `use net`; the function is in `netctl`). The driver now looks the name up in the library.
- **`lume fmt` leaves a text as written.** A text with holes was rewritten as `".." + str(x) + ".."`, which lost a
  format spec's meaning for the reader and could leave a `}}` that closes nothing.
- **A field read on what is not a record.** `r.ok == false.ok` compiled and stopped at run time: it is `[T2101]`
  now. `(f(x)).ok` with `f` declared to answer bool said `record 'bool' has no field 'ok'` with no place: the
  message names `f` and the driver prints file:line:col. `lume check` no longer blames `f` with a false `[T2002]`
  (a comparison is a bool).
- **Git Bash without the native driver** stops with a message instead of running the Stage-0 seed, whose `fmt`
  rewrites what it does not know. `LUME_ALLOW_STAGE0=1` asks for the seed.
- **The call stack names inlined functions.** A small function the compiler inlines leaves no frame, so a run-time
  error inside it named only its caller. The caller's line now says so:
  `at middle (file.src:2) [inlined here: inner]`.
- **`lume check --changed`.** Checks every source (the files named, the `.src` / `.lume` files under the directories,
  the current one by default) whose bundle is not the one that last passed: an edit in a module rechecks the files
  that use it and nothing else. `lume check --if-changed FILE` is the same test for one file.
- **gRPC compressed messages** (`use std/grpc`). `grpc_call_gzip` / `grpc_call_many_gzip` send every request message
  in gzip; every call now accepts answers compressed with `gzip` or `deflate` and opens them, one message never past
  `grpc_max_message()` (64 MiB). A message that cannot be opened is status 13 of that call; the connection goes on.
- **A capitalized binder is a compile error.** A capitalized name is a constructor, so `fn f(Total)`, `fn(Acc, v) => ...`,
  `let Sum = ...` and `let (Left, right) = ...` were patterns or constructors, not variables: the program compiled and
  stopped at run time with "no match arm accepts this value". They are now refused where they are written (`[P0002]`,
  with the lower-case fix-it). A pattern that reads such a name as a variable (`Cons(H, t) => H`, which silently took
  the next arm) is the new `[R0206]`; a declared variant and a name some other code builds stay accepted.
- **`use std/bits`**: `bits_shr_u(x, n)` (the right shift that opens zeros; `bit_shr` is arithmetic), `bits_rotl` /
  `bits_rotr` (64-bit rotations) and `bits_shr_u32`, `bits_rotl32`, `bits_rotr32` for 32-bit words.
- **A function may carry the name of a runtime builtin** (`read`, `flush`, `emit`, `count` ...). In the file that
  defines it and in the files that `use` that file directly the name means the function, also inside the holes of a
  string; every other module keeps the builtin. lmod writes it `name__module` in the bundle (a file without `use`
  goes through lmod when it has such a function). `[R0201]` stays for the runtime's prefixes and for an internal
  routine the program links. Also fixed on the way: a name shared by two modules was not rewritten inside the hole
  of a string (`"{helper(x)}"`). `scripts/shadow_selftest.src`.
- **`buf_addr(f(...))` on a buffer `f` makes is the new `[R0207]`.** Nothing holds that buffer once its address is
  taken, so the collector may free it while the address is in use (measured: 7 of 300000 calls). Refused when `f`
  is `buf_new` / `buf_from_str` / `buf_slice` or a function whose result is a buffer it made; a function answering
  the buffer it was given stays accepted. Fix-it: bind the buffer to a name first.
- `LUME_GC_HEADROOM=<bytes>` (K/M/G suffixes) in a program's environment bounds how far its heap grows past the
  live bytes before the next collection; the first collection limit follows it too. Measured on a program that
  allocates 100 MB and keeps almost nothing: peak 8.7 MB without it, 392 KB with `64K`.
  `scripts/gc_headroom_selftest.src`.
- **A function named like a linked runtime routine is a located compile error.** `fn rt_int(...)` or `fn buf_get(...)`
  used to reach the assembler ("lasm: link error [L0010]: symbol ... is defined twice", no file, no line); the driver
  now reports `[R0201]` at the definition. A name that only collides with a runtime group the program does not link
  keeps building.
- **The column of an error after a qualified call.** `let b = alias.f(a) + g(3)`: the bundle drops the alias, and the
  column reported for `g` was the bundle's (12 too small for a 11-letter alias). The driver finds the word again in
  the line of the file.
- **`priv const` and `priv law`, module-private like `priv fn`.** A `priv const NAME: T = expr` or
  `priv law name(a) = expr` is hidden from other modules and renamed per module, so two modules can each define a
  constant or a law of the same name without a hand rename (previously only `priv fn` existed, so a `const`/`law`
  clash across modules could be resolved only by renaming, and `priv const` itself did not parse — `[P0003]`). Works
  in a single file, across modules, and under `lume fmt`; a record field of the same name stays a field.
- **A trust-root gate (`tests/harness/trust_root_gate.src`).** Turns the self-hosting toolchain into its own
  independently verifiable trust root (the answer to "trusting trust" and to a single-maintainer anchor): on every run
  it proves the toolchain is reproducible (`lumec` compiling itself and `lasm` assembling it are byte-identical across
  builds, so determinism is proven not assumed), self-verifying (assembling the compiler's own source with the shipped
  toolchain reproduces the shipped `lumec` binary byte for byte), and anchored on a small, bounded Stage-0 C seed
  (fails if that audited surface grows past a line bound or gains a file). Diverse double-compilation (self-hosted
  `lumec`, the seed's independent Lume codegen, and `lcaas`) stays covered by `runtime_sync_gate`; external-oracle
  corroboration by `lasm_gate` (GNU as) and `multi_arch_gate` (LLVM). Together: reproduce the bytes, don't trust the
  maintainer. See `docs/43-trust-root-and-reproducibility.md`.
- **A seed-safety gate (`tests/harness/seed_safe_gate.src`).** The frozen Stage-0 seed assembler knows a fixed set of
  instruction forms; one it does not know (an `xchgq`, a port `outb`/`inb` pulled in by a builtin) breaks a whole seed
  bootstrap, which only the full seed battery used to reveal. The gate compiles the compiler itself and checks that
  every instruction mnemonic is one the seed can assemble, so a migration to `lumec --raw`, or a seed-unsafe builtin in
  the compiler, now fails in milliseconds with the exact mnemonic and line instead of surfacing late. Self-test inside.
- **A `ret2(lo, hi)` two-register return for `lumec --raw`.** A runtime glue routine can now yield two values at once
  — `lo` in `%rax`, `hi` in `%rcx` — which plain `--raw` (one value in `%rax`) could not express. This is the
  capability the remaining value-model glue needs to leave hand-written assembly; `__rt_sv` (string-view unbox,
  below) is its first consumer. `ret2` compiles inline to two moves and a return, so it adds nothing to a program that
  does not use it (the committed runtime text is seed-safe — no new instruction reaches the frozen Stage-0 seed).

### Changed
- **The garbage collector is Lume source now, not hand-written assembly.** The mark & lazy-sweep collector — the body
  of `__gc_collect` (clear marks, scan the roots, drain the mark stack, sweep), `__gc_scan` with interior-pointer
  marking for small and large chunks, `__gc_unmark`, `__gc_sweep` and `__gc_flush` — moved from assembly text in
  `runtime_core.lume` (`rt_gc_mark`, `rt_gc_sweep`) to `compiler/stage1/rt/rt_gc.src`, compiled by `lumec --raw`. Same
  heap layout, same chunk table (0 free / 1 small / 2 large head / negative continuation), same chunk-header and class
  offsets and the same behaviour; the reciprocal magic-division of the slot index becomes a plain `/`. `__gc_collect`
  keeps a twelve-line assembly shim that pushes the six callee-saved registers — so the mutator's register roots become
  scannable stack words — then passes `%rsp` to the Lume `__gc_collect_lume`; reading `%rsp` is the one primitive
  `lumec --raw` cannot express yet (RUNTIME QUEUE item 4). The allocator fast path (span-locked by `ltv_rt`) and
  `__gc_sweep_chunk` (the allocator's lazy per-chunk sweep) stay assembly. Validated by the stage 2 == stage 3
  bit-identical fixpoint and the frozen-seed battery (438 / 438).
- **The decimal-arithmetic runtime trampolines are Lume source now, not hand-written assembly.** The five dynamic
  decimal entry points — `__rt_dadd`, `__rt_dsub`, `__rt_dmul`, `__rt_ddiv`, `__rt_dcmp`, which forward a decimal
  `+ - * / <` reached through an operand the compiler could not type (a parameter, a list element) to the program's
  `__lume_dyn_*` functions — moved from assembly text in `runtime_core.lume` to `compiler/stage1/rt/rt_dec.src`,
  compiled by `lumec --raw` into `rt_lume_dec` (linked on demand through `has_dec`, like `rt_f64`/`rt_lume_f64`). The
  decimal-shape detection (`__rt_anyd`) stays in `runtime_core.lume` because the typed-runtime verifier parses its
  span. No behaviour change — identical outputs, one more piece of the runtime is Lume rather than asm (golden rule).
- **The string-view unbox (`__rt_sv0`/`__rt_sv1`) is Lume source now, not hand-written assembly.** These return a
  string's byte address in `%rax` and its length in `%rcx` at once — for the assembly callers that need both (the
  native crypto string API behind `crypto_sha256`/`chacha20`/`poly1305`, and the contract-failure path) — and moved
  from assembly in `runtime_core.lume` to `compiler/stage1/rt/rt_text.src`, compiled by `lumec --raw` through the new
  `ret2` two-register return. No behaviour change — identical outputs, with the scratch-buffer handling and the
  heap/short-string split kept exactly; one more piece of the runtime is Lume rather than asm (golden rule).
- **`lume verify` leads a failing step with its diagnostic, not the code dump.** A `FAIL` line now shows the error
  code and message first (e.g. `[T0604] type error …`, `lume fmt: … is not canonically formatted`, or the kernel's
  `reason` for `certify`), extracted from the step's output, then the previous ~600-character tail for context.
  Before, the line showed only the last ~600 characters — often the expanded-code dump — hiding the diagnostic.

### Fixed
- **`lume tv`, `lume tv-rt`, `lume mcdc --exec`, `lume safety-envelope` and `tv-rt-gate` failed closed on every
  program** since the integer helpers of the runtime became Lume code (2026-11-21): `ltv_rt` still modelled the old
  hand-written assembly and rejected 15 of the 18 helpers. Its symbolic model now follows calls between runtime
  routines, frames, the sign-bit and divide-back overflow tests and the new trap stubs (nothing relaxed: all 18
  helpers verified, three named arithmetic facts W1 / P1 / M1 in the report). `lume tv` executes the `.p2align`
  padding lumec writes under the source map.
- **`lume tv` rejected every function that calls a small function** (the compiler inlines the call, the validator
  expected it): a rejected function is compared again with those callees unfolded from their own source on both
  sides; the report names them (`callees_unfolded`). `lume smt-cert-gate` passes again.
- **`fs_path_exists` answered 0 for a path that exists and cannot be opened** (a file of another account, a
  SYSTEM-only file on Windows, mode 000 on Linux), and `fs_mkdir_private` could not take such a directory back.
  Both ask the file system for the entry now instead of opening it.
- **`lume adapt <ecosystem>` / `lume chameleon` invented a bound symbol** (`rust_crate_compute`, `py_tensor_bridge`
  ...) when no source was given. `bound_symbol` is now what the given text or file declares or `""`, `bound_from`
  says which (`file`, `text`, `none`), `ecosystems_verified` is the number of checks that passed, every flag of
  an ecosystem is the result of its check, and each row names the toolchain found on this machine.
- **`pty_spawn_as` on Windows no longer starts a shell of the calling user.** Asked to run as another user it used to
  fall back to a normal spawn (SYSTEM inside a service). It refuses now (`ok` 0); `pty_run_as_session` on Linux
  refuses without leaving a pty open.
- **`[W0003]` (duplicate name) warns only on a real ambiguity.** It now fires only where a shared name is used
  *unqualified* with two of its definitions visible — the one case that is otherwise an ambiguity error. Fully
  qualified uses (`a.parse(…)`, `b.parse(…)`) and two unrelated modules that merely happen to share a name no longer
  draw a warning. Its fix-it is now kind-agnostic ("make one `priv`"), since `priv` applies to `fn`, `const` and `law`.
- **`--protect` identifies user functions by an explicit runtime boundary, not by position.** The compiler emits a
  `## __lume_rt_boundary` marker at the seam between the user's functions and the runtime tail, and the protector
  treats everything after it as runtime (never renamed). Previously it assumed user code ended at `alloc:`; once a
  routine such as `__rt_on_fpe` moved to `lumec --raw` it sat before `alloc:` and was renamed as if it were a user
  function, but the `leaq` reaching it was not, so `--protect hardened`/`max` failed to link ([L0001] undefined
  `__rt_on_fpe`). The protector also never renames a reserved `__` label. A future runtime reordering can no longer be
  mistaken for user code. Fixes the P33 software-protection gate.

### Changed
- **Runtime 100% Lume: output capture and the signal set-up are Lume** (`__rt_show_str` / `__rt_cap_mem`, the
  capture behind `str` of any value, in rt/rt_buf.src; `__rt_stack_guard`, the alternate stack and the SIGSEGV /
  SIGFPE handlers, and `__rt_on_fpe`, in rt/rt_fail.src). Same output, same stack-overflow stop (exit 12).
- **Runtime 100% Lume: the table of computed constants is Lume** (`__lume_global_set` / `__lume_global_get`, the
  slots of `const` values computed at start-up, in rt/rt_arena.src; same growth, same stops).
- **Runtime 100% Lume: the arenas are Lume now.** rt/rt_arena.src (freeze with LZ compression, thaw, the page
  brought back by the fault handler, the idle tick after each collection, __rt_peak; in every hosted program) and
  rt/rt_mem.src (heap_stats, heap_peak_used, gc_collect, gc_count, arena_new / alloc / reset / destroy / freeze /
  thaw / secret / frozen; a new generated group rt_lume_mem, linked when a program names one, as runtime_mem_tail
  was) replace about 580 lines of runtime_core assembly with the same messages and exit code 12. The fault
  handler passes the page to __rt_az_in in the argument registers (no private register contract any more).
  gen_runtime knows the labels the code generator emits for them (.Lrt_ar_table, __r_hs).

### Added
- **`use sysinfo`: `cpu_cores()` -> `{logical, performance, efficiency}`**: the logical processors of performance
  and efficiency cores (Linux: the kernel's cpu_core / cpu_atom lists; Windows: GetLogicalProcessorInformationEx and
  EfficiencyClass). On the reference laptop (Core Ultra 5 135U) Windows reports 14 = 4 performance + 10 efficiency.
- **lumec --raw: the five callee-saved registers go to the values a routine uses most** (a count of the uses of
  every parameter and let, in the order the code generator numbers them), not to the first five; a parameter
  without a register gets its own frame slot. Stack loads in the generated runtime 3616 -> 3065, stack stores
  575 -> 457.
- **`buf_copy` takes a string as the source** (a 1080p frame that arrives as a string goes into an existing buffer;
  `buf_from_str` made a new 8 MB buffer per frame, ~2.9 ms). LumeDesk request.
- **`buf_bgra_to_i420_rows(src, stride, w, h, dst, r0, r1)`**: only rows r0 .. r1 - 1 (r0 even), written where the
  whole conversion puts them, so each worker of a pool converts its own band into one shared I420 buffer (the bands
  together give the same bytes as `buf_bgra_to_i420`, lumedesk36_ok.src). LumeDesk request.
- **`os_cpu_count()`**: the processors the process may run on (sched_getaffinity on Linux, NUMBER_OF_PROCESSORS on
  Windows). LumeDesk request.
- **lumec --raw register allocation:** the left operand of an operation waits in a free scratch register (r11, r10,
  r9, r8, rsi, rdi: one the right operand's code never names and that holds no parameter or let) instead of the
  stack when the right operand makes no call; a let beyond the five callee-saved registers lives in a free scratch
  register when its scope makes no call; a let whose name is never read is not stored at all and does not count
  against leaf mode. In the generated runtime `popq %rax` 1080 -> 358, stores to stack slots 1318 -> 569, leaf
  routines 611 -> 658. An intrinsic that uses a register a leaf keeps a parameter in (x87 with three arguments,
  vec_satd4 / vec_sad4, the deblocking filters) now keeps the routine out of leaf mode (`#rwu-REG`): it could change
  a parameter before.
- **buf_h264_mb_i4 fast mode decision** (cfg neighbour word + 65536): vertical, horizontal and DC, then only the
  diagonal modes next to the winner; ~20% faster per macroblock, a valid choice that is not always the cheapest
  (h264_mb_ok checks it against a reference written in ordinary Lume).
- **`use par` work queue:** `par_queue()`, `par_reset(q)`, `par_take(q)` hand out item numbers one at a time
  (atomic_xadd64 on a shared word), so workers on faster cores take more items (par_ok: 4 workers, 1000 items, each
  taken exactly once).

### Changed
- The reference row of `mem_crc64` still described the old 31-bit hash; it is the 64-bit FNV-1a hash since commit 5888416.
- The driver's copy of `ldp_line_end` is `ldn_line_end` (it was also defined in ldapdbg: warning W0003 on every build).
- **CAVLC 28% faster** (whole macroblock 6.6 -> 4.75 us on the reference laptop, same bitstream byte for byte): a
  block with room for any code (1344 bits left) goes through a fast coder that writes each code (a level's prefix and
  suffix together) in one sequential store of up to 5 bytes, finds the levels by index and checks the end once per
  block; near the end of the buffer the checked coder runs as before. The bits after the stream's end in its last byte
  are now 0. h264_cavlc_ok compares both coders on the vectors and 3000 random blocks at odd bit positions.
- **lumec --raw: a call inside a leaf routine saves only the registers the leaf holds values in** (its parameters and
  the lets allocated so far), not all seven argument registers; the stack alignment at the call is kept.
- **gen_runtime refuses a name two runtime sources define** (it used to surface as the assembler's "symbol
  .Lrw_NAME_top defined twice" at link time).
- **Small records and short lists stay out of the heap in loops and helpers.** The record pass (rxq_) also inlines
  helpers that return a list literal or an `if` of literals, gives a tuple `let t = [a, b]` read only at literal indices
  one local per element, splits `let r = if c then A else B` over the branches, and inlines inside `match` arms; the new
  rsr_ pass clones a function whose record / tuple parameters are only read field by field (`__rsr_f`, its fields as
  parameters), with a guard on the exact shape for calls from elsewhere. Record loops 11 -> 1 ns per iteration, a tuple
  from a helper 60 -> 3 ns, allocations per iteration gone; stack traces and --profile name the original function;
  output byte-identical on 102 test files and 198 programs; LUME_RSR=off keeps parameters whole (rsr_ok.src).
- **The SSE2 runtime intrinsics never need an aligned address:** every memory operand of a packed operation is loaded
  with movdqu first (the deblocking filters faulted on Windows when the codec scratch was not 16-byte aligned; lasm
  keeps laying out .bss exactly as the frozen seed assembler does).
- **`buf_h264_deblock_edge` without per-edge list work; `buf_h264_deblock_edge_packed`; CAVLC Baseline by default (LumeDesk).**
  The wrapper packs bS / tC0 unrolled (it recursed over the lists with a recursive power: about 1 us of each edge);
  `buf_h264_deblock_edge_packed(buf, q0, across, along, lines, bstc, alpha, beta, chroma)` takes the word that
  `h264_bs_pack(bs0, bs1, bs2, bs3, tc0, tc1, tc2, tc3)` builds once. `buf_h264_cavlc4x4` (and the macroblock CAVLC)
  keep the stream valid for Baseline / Main / Extended: a level that would need level_prefix above 15 answers pos -1;
  nc + 4096 allows those escapes (High profiles).
- **Every public builtin is in the factual reference** (151 more entries, EN and PT, with runnable examples; status
  per builtin incl. kernel-only); builtins_regress_ok.src calls each documented builtin (54 tests).

### Changed
- **H.264 deblocking in SSE2 (item 15).** The edge filter (`buf_h264_dbk5`, behind `buf_h264_deblock_edge`) runs a
  whole edge (16 luma or 8 chroma lines) at once with new `--raw` vector intrinsics: `vec_dbk16` (a horizontal edge in
  place), `vec_dbkv` (a vertical edge: two 8x8 transposes in, the filter, the changed columns back) and `vec_dbkh2` (a
  chroma edge of two planes side by side) for the bS 1..3 segments (p0 / q0 in bytes without widening), and
  `vec_dbk16s` / `vec_dbkvs` / `vec_dbkh2s` for the bS 4 ones (8.7.2.4 sums in words); partial edges and overlapping
  lines keep the scalar routines, now one loop per segment with the arithmetic inline (no call per sample). lasm
  encodes the SSE2 byte operations they need (pminub, pmaxub, psubusb, paddusb, pcmpeqb, pcmpgtb, pand, pandn, por,
  pminsw, pmaxsw, psubb, paddb, punpckhbw; byte-identical to GNU as, added to the lasm gate's packed family). The
  runtime routine on a 16-line luma edge with bS 2: 634..777 -> about 90 ns (horizontal 75, chroma 90, bS 4 about
  120 instead of 690); through the list wrapper of `use h264` 1137 -> about 370 ns.
- **Integer loops run 30-40 % faster in ordinary code.** A function that loops by calling itself in tail position
  (literals, variables, operators, if, let and calls only; at most 6 parameters) is emitted twice: a specialized body
  entered when its integer parameters are small ints and its buffer parameters are buffers (one test), with no tag
  tests on values known small, plain compares instead of cmpv / eqv, buf_get / buf_set without the index tag and
  header checks, slow paths placed after the epilogue; and the ordinary body. Any operation that leaves the small-int
  range (a boxed result, a float, a string) calls the same runtime routine and continues in the ordinary body at the
  same point, so results and stops (overflow past 64 bits, bad index) are unchanged. Sum to 1e8: 1.75 -> 1.23 ns per
  iteration; a buf_get sum 3.75 -> 2.31 ns per byte; a SAD loop 6.98 -> 4.17 ns per byte.
- **`lumec --raw` (the compiler of the runtime written in Lume) is easier to write correctly.** Operands are computed left
  to right, as in ordinary Lume (the right one went first); functions and calls take more than 6 parameters /
  arguments (the 7th on in the caller's stack words, System V; such routines are never leaf routines); gen_runtime
  refuses a runtime whose code names a symbol nothing in the runtime defines (a typo, or a builtin the code generator
  emits only on demand), naming it, instead of a link error in the compiler's next generation. Every runtime source
  (compiler/stage1/rt/*.src) is laid out by `lume fmt`, one `let` per line; the generated runtime is byte-identical.
  Gate tests/harness/raw_abi_gate.src (left-to-right order, 8 and 9 parameters in a leaf, a framed routine and a loop).

### Fixed
- **Captured output lost on Windows while another process reads it.** The Win64 layer emulated flock with a
  mandatory byte-range lock over the whole file, so a child's writes into its capture file failed while a reader
  (fs_read_file takes LOCK_SH) held it; flock now locks one byte at offset 2^62, beyond any data, so it stays
  advisory as on Linux. And on every system os_run_capture / os_spawn_capture (and the timeout / input forms) with
  the same path for out and err opened it twice, the two streams overwriting each other; the child now duplicates
  the one descriptor. Test tests/runtime/spawn_capture_concurrent_ok.src.
- **Builtin edges found by probing every builtin (Linux and Windows alike; test tests/runtime/builtin_edges_ok.src,
  calls in builtins_regress_ok.src, semantics in the reference):** `printval` answers the value it printed (it answered
  a raw word: `str` of it crashed); `utf8_chr` of a bad code point is a runtime stop on stderr, catchable by try (it
  wrote to stdout and exited); `krn_slot_read` / `krn_slot_write` have a table of their own (sleep, process, network,
  epoll, io_uring, maxrss and SIMD wrote raw words into the shared scratch area) and are Lume now
  (compiler/stage1/rt/rt_sys.src), with `mem_crc64`, which is the real 64-bit FNV-1a (offset basis
  14695981039346656037; it had a basis one digit short and kept 31 bits) answered as a signed 64-bit int; the wait
  status, `os_last_timed_out`, the pipe descriptors and the pipe integers left the number-printing buffer (printing a
  9-digit number or `os_pipe_new` changed `os_last_timed_out()`); `os_pipe_new` answers -1 when pipe fails or a
  descriptor reaches 10000, `os_pipe_write_int` -1 when the 8 bytes are not written, `os_pipe_read_int` -1 at the end
  of the data or on a bad descriptor (it answered a stale word); a negative `os_sleep_ms` returns at once (it hung on
  Linux); on Windows `os_setenv` / `os_unsetenv` find a name without regard to case, as `os_getenv` does;
  `net_recv_str(fd, max)` reads at most max bytes (1..65536; it always read up to 4095; on Windows a datagram longer
  than max gave "" (WSAEMSGSIZE): the layer answers the truncated length as Linux does); the port-only forms refuse a
  port outside 0..65535 (`net_udp_bind(70000)` bound 4464) and close the socket when bind, listen or connect fails;
  `net_udp_sendto` checks socket(); `net_shutdown_write` answers -1 on failure; `epoll_wait_one` answers -1 on a
  timeout and -2 on an error (0 is a legal data value); a UDP socket takes no SO_REUSEADDR, so a second bind of a
  port in use is refused on Linux as on Windows; the Win64 layer answers EBADF (-9) for a socket call on a closed
  descriptor (it answered -88) and for close of a negative descriptor (it answered 0); `crypto_chacha20_xor` with a
  short output buffer names the output buffer; `mmio_volatile_read16` / `write16` make one 16-bit access (lasm gained
  `movw` and `movzwq` / `movzwl`); `simd_add4_i64` / `simd_sub4_i64` / `simd_xor4_i64` use SSE2 (lasm gained `psubq`)
  instead of AVX2, so a CPU without AVX2 no longer stops with SIGILL, with the documented wrap modulo 2^64.
- **Kernel-only builtins in a hosted program:** port I/O, MSRs, cli / sti / hlt, CR3, invlpg, the IDT, interrupts,
  AP boot, task switch and the `vga_*` builtins are refused at compile time with [K0007] (the process died of
  SIGSEGV, exit 139); examples/diagnostics/K0007_kernel_builtin_in_hosted. [K0005] is checked at top level too (a
  top-level `let` with a constant address is followed). Probes in tests/cli/driver_gate.src.
- **`lume build --target` of a program with a name error answered 0 and printed nothing** (x86_64-windows-pe,
  wasm32 and the other ltarget back ends resolved the callee by name and wrote an artifact calling nowhere): ltarget
  refuses a call to an undefined function with [R0200], and a failed build removes the artifact a previous build
  left at the output path. Probe in tests/cli/driver_gate.src (dg_target_undefined).

### Added
- **`buf_h264_deblock_mb(y, u, v, cfg)`: the deblocking of a whole macroblock (item 15).** Luma and both chroma
  planes in the order of 8.7 (vertical edges left to right, then horizontal top to bottom), bS of every 4-sample
  segment derived from the per-4x4 intra / coefficient / reference / vector information of the macroblock and its
  left and top neighbours (8.7.2.1), qPav, indexA / indexB with FilterOffsetA / B and chroma QPc (tables 8-15,
  8-16, 8-17), picture and (disable_deblocking_filter_idc 2) slice borders skipped. Every edge goes through the vector
  filters (the strong one for intra macroblock edges), Cb and Cr in one call; the tables are read once per QP change.
  About 1.7 us per macroblock over a 1080p frame (14 ms), inter or intra content alike.
  compiler/stage1/h264_dbkmb_ok.src compares it byte for byte with the standard's procedure written in ordinary Lume
  over whole pictures (inter, intra, QP differences, references, vectors, single-partition macroblocks, slices,
  borders, offsets and strides) and checks the edge filter's vector and scalar paths on 240 random edges.
- **`lume dev selfbuild` and `lume dev sync-check`: the toolchain's self-rebuild as a Lume command.** selfbuild
  (compiler/stage1/ldev.src) replaces the shell scripts that rebuilt the compiler by hand: it regenerates
  runtime_lume.lume, amalgamates the compiler and builds lumec generation after generation until two successive
  generations emit byte-identical assembly from the same runtime text; every generation must compile, assemble and
  run a smoke program before it may replace build/bin/lumec (a generation whose embedded runtime is incomplete never
  does). The tools (`--tools`, default lume_driver lcli lmanual lcaas lcert lmod lprotect ldapdbg lasm) are built
  aside and moved in only when all of them were built; on any failure the compiler, runtime_lume.lume and the
  amalgamated source are put back byte for byte and no tool is moved. `--check` stops at the fixpoint and reports
  whether the tree was current; `--root`, `--verbose`; an interrupted run is recovered by the next one. sync-check
  lists the files of compiler/ and tests/ that differ from another tree (the stale-tree trap). Tests:
  compiler/stage1/ldev_ok.src.
- **Compression at zlib level, and Zstandard (LumeDesk item 19), in Lume.** `use std/deflate`: `deflate_level(b, off,
  n, level)`, `zlib_compress_level` and `gzip_level` follow zlib's algorithm for levels 1-9 (level 0: stored blocks):
  hash chains over the 32 KiB window, zlib's good / lazy / nice / chain table, greedy matching with short-match
  insertion for levels 1-3 and lazy evaluation from level 4 (a length-3 match farther than 4096 is dropped, as zlib
  does), a block every 16383 symbols, each written in the smallest of stored / fixed / dynamic Huffman; the zlib header
  names the level (FLEVEL) and gzip's XFL marks levels 1 and 9. `deflate_buf` / `zlib_compress` / `gzip` are level 6.
  Measured against Python's zlib on 1 MB of text, 1 MB of Lume source, an ELF binary and skewed bytes: within 0.1 % of
  zlib at levels 1, 3, 4, 6 and 9 (smaller on 19 of the 20 level / input pairs, 0.01 % larger on the other), and
  Python's zlib decompresses every output. The
  Huffman code lengths are now built by the two-queue method over the sorted frequencies with the Kraft sum repaired
  after clamping (was a quadratic merge and frequency halving). `inflate_buf` decodes through 10-bit first-level tables
  and refuses what zlib refuses: more than 286 / 30 codes, over-subscribed or incomplete codes (except a single one-bit
  code), a missing end-of-block code, distances before the output, truncated data. About 1.5 MB/s compressing at level
  6 (5 MB/s at level 1) and 12-20 MB/s decompressing (were 0.34 and 1.5 MB/s).
  `use std/zstd` (new): `zstd_decompress` reads every RFC 8878 frame the zstd tool writes (raw, RLE and compressed
  blocks; raw, RLE, Huffman 1- and 4-stream and treeless literals; predefined, RLE, FSE-compressed and repeated
  sequence tables; repeat offsets; skippable and concatenated frames; the content size and the XXH64 checksum checked;
  frames that need a dictionary are refused), checked byte for byte against zstd 1.5.7 output at levels 1-19 and
  `--ultra -22`, `--long`, streamed input and corrupted frames (refused, never a crash). `zstd_compress_level(b, n,
  level)` (`zstd_compress`: level 3) writes one frame with the content size and the checksum, blocks of up to 128 KiB
  each raw, RLE or compressed (Huffman literals with direct or FSE-compressed weights, FSE sequences with the predefined
  or the block's own tables, repeat offsets), matched through hash chains over a 1 MiB window with lazy evaluation and a
  cost rule for short far matches; `zstd -d` decompresses every output. Level 3 is smaller than `zstd -3` on text,
  source, binary and skewed data, and level 9 is within 0.5 % of `zstd -9` on text, source and binary (1 MB/s compressing, about 10 MB/s decompressing).
  `xxh64_buf` / `xxh64` / `xxh64_hex` (XXH64, checked against xxh64sum). Tests: deflate_ok.src (20), zstd_ok.src (13).
- **Remote package registries (item 19, part C).** `lume pkg install|resolve --registry=https://host/path` (or
  `[registry] url = "..."` in lume.toml, or `LUME_PKG_REGISTRY`) reads an index registry: `lume-index.toml` holds one
  `[[package]]` table per version (name, version, archive, the archive's sha256, the package hash, deps). The index
  and the archives come through `std/http` (HTTPS with TLS 1.3 and certificate checks; plain http only to a loopback
  host unless `--allow-http`); a directory path works the same way. Archives are ustar `.tar.gz` files written
  reproducibly by Lume (`tar` reads them) and holding only lume.toml and NAME.src files; each is checked against the
  index's SHA-256 before anything is extracted, kept in a content-addressed cache (`--cache=DIR`, `LUME_PKG_CACHE`,
  default ~/.lume/pkg-cache), then staged, tested, proved and installed like a store package. lume.lock lines gained
  a source word (`URL#sha256=HEX`, `git+URL#COMMIT`), and a published version whose archive changed since the lock is
  refused. `--registry=git+URL` reads an index registry kept in a git repository (its commit pinned in lume.lock); a
  dependency `name = { git = "URL", rev = "REV" }` (`lume pkg add NAME --git=URL [--rev=REV]`) is fetched with the
  system git through os_run (no shell) and pinned to its commit until `--update`. `--offline` installs from a complete
  lume.lock and the cache without the network. `lume pkg publish [dir] --registry=DIR` writes
  DIR/NAME/NAME-VERSION.tar.gz and updates DIR/lume-index.toml (static hosting). The code is
  `compiler/stage1/lpkgreg.src`; tests `tests/registry/pkg_remote_ok.src` (index parser, archive round trip and
  refusals, `tar` interoperability, a tampered archive refused before extraction, a changed published version refused,
  an install over HTTP from a Lume server on 127.0.0.1, offline reinstalls, git pins and a git registry).
- **Package resolver and a lock that is honoured (item 19, part A).** The versions, the resolver and the lock format
  moved into `compiler/stage1/lpkg.src` (pure, tested by `tests/registry/pkg_resolve_ok.src`). `lume pkg install`
  now resolves the dependencies of dependencies too: each round picks, for every package named by the manifest or by
  a package picked before, the version lume.lock names while it still meets every requirement, else the highest
  stored version that meets all of them, until the picks settle; a conflict names each requirement and who made it
  (there is no search over older versions of a package whose own dependencies conflict). Requirements gained `>=`,
  `>`, `<=`, `<`, `=` and comma-joined lists (`">=1.2, <2"`); `lume pkg add` refuses a malformed one. Installs are
  reproducible: a later install keeps the locked versions, `--update` takes the newest, `--locked` refuses any change
  to lume.lock (CI), and a copy whose hash differs from lume.lock's is refused. Each picked package is staged under
  build/ and its own checks run there (`lume test` on every file with `fn test_`, now also `lume prove` on every file
  with contracts); a failure refuses the install and changes nothing (no lume_modules/ or lume.lock change) unless
  `--allow-failing`. Packages no longer required leave lume_modules/. `lume pkg resolve` prints the plan without
  changing anything. `lume pkg publish` runs the proofs too and checks a package with dependencies beside them,
  resolved from the same store.
- **`use par` and `buf_shared(n)`: data-parallel work on all cores (item 15).** buf_shared(n) is a buffer of n zero
  bytes in memory shared with the processes os_fork starts afterwards (outside the heap: never moved or freed).
  compiler/stage1/par.src starts a pool of worker processes once (`par_pool(n, fn(k, job) => ...)`); `par_run(pool,
  job)` runs the function in every worker at the same time and returns the sum of their answers once all are done, so
  their writes into shared buffers are visible; `par_slice(k, n, total)` cuts work into runs; `par_close` stops and
  waits for the workers. A video frame cut into slices (one per worker) encodes on every core. Test par_ok.src.
- **A larger standard library (item 19, part B), in Lume with tests next to each module:**
  `use std/json` (new, tested): a strict RFC 8259 parser (number grammar, every escape, `\u` surrogate pairs,
  lone surrogates and ill-formed UTF-8 refused, `\u0000` kept as a NUL byte, depth limit 512, errors with line and
  column), values that keep each number's exact text, accessors, RFC 6901 JSON Pointer, builders, and compact /
  ASCII-only / pretty writers (json_ok.src, 32 tests). `use std/tz` (new, tested): IANA zones from tzdata TZif
  files (RFC 8536 v1-v4 with the footer rule; `$TZDIR`, `/usr/share/zoneinfo`, ...), POSIX TZ rules (Jn / n / Mm.w.d,
  quoted names, times up to 167 h), fixed offsets, abbreviations, DST flag, and wall-clock to instant with gaps and
  overlaps resolved; checked against the system tzdata and against std/datetime's own rules over 20 years
  (tz_ok.src). `use std/encoding` (new, tested): hex, base64 and base64url (RFC 4648 vectors, strict padding and
  trailing bits, MIME white space). `hash` gains SHA-224, SHA-384, SHA-512, HMAC (MD5 / SHA-1 / SHA-2), PBKDF2,
  CRC-32C and FNV-1a 32/64, checked against the FIPS 180-4 and RFC 4231 / 2202 / 2104 / 7914 / 6070 vectors. `deflate_buf`
  now writes the smallest of a dynamic Huffman block (length-limited codes, run-length coded header), the fixed code
  or stored blocks; Python's zlib reads its output, and random data grows by only 5 bytes per 64 KiB. `datetime` gains
  `dt_parse` (extended and basic ISO 8601 / RFC 3339, nanoseconds, the written offset), `dt_format` (strftime
  subset), `dt_yday`, `dt_iso_week`. `regex` gains `\b \B`, backreferences, lookahead, named groups, `(?i)`, `\xHH`,
  `re_named`, `re_group_names`, `re_find_all_groups`. `utf8` gains `utf8_next` / `utf8_fold` (walking by code point
  without a list), `utf8_check`, `utf8_sanitize`, `utf8_offset`, `utf8_encode_cp`, UTF-16 conversion, and case mapping
  for Latin Extended-A, Greek and Cyrillic. `csv` gains the strict `csv_parse_checked` and `csv_index` / `csv_get`;
  quoted fields are sliced instead of copied byte by byte.
- **Machine-readable diagnostics, one shape for every command.** `--json` on `lume check`, `prove`, `build`, `run`,
  `test` and `verify` prints `{"ok":bool,"diagnostics":[{"code","severity","file","line","col","message","fix"}],
  ...}` plus the command's own fields (build: source, output, exit, ms, log; run: exit, ms, stdout, stderr; test:
  tests with name, status, ms, message, output; verify: files with status, cached, detail). The compiler front end
  (lcaas) writes the flat fields itself next to its span and fixit; `fix` is the concrete fix-it of the message
  (`(fix-it: ...)`), and the driver maps bundle lines back to the user's files. A failure only lumec or lasm sees
  becomes one diagnostic from the located error text (the build runs in a forked child that captures it).
  `lume check --json` now prints the JSON on success too.
- **`lume test --filter <text>` and `--jobs <n>`.** The harness ltest generates selects its tests at run time
  (environment set by the driver): `--filter` runs only the tests whose name contains the text (one that matches
  nothing is an error); `--jobs n` runs one file's tests in n processes (test i in process i % n) or several files
  in n forked workers, and prints the report in source order, byte-identical to a serial run. Measured on Linux,
  warm cache: 8 test files 4.7 s -> 1.85 s with `--jobs 4`; tests/cli/json_and_test_ok.src 5.2 s -> 2.0 s (Windows
  145 s -> 48 s). `lume verify` also accepts `--jobs N` besides `--jobs=N`.
- **`lume query`: definitions, callers, callees and outlines for AI agents (compiler/stage1/lquery.src).** On large
  Lume code (the compiler's one-line functions run to thousands of characters) a grep hit is a whole function; `lume
  query defs NAME [PATH]` answers file:line, the signature (parameters, annotated types, requires / ensures) and the
  `##` doc comment; `lume query callers NAME [PATH]` every definition whose body calls NAME, with the line and column
  of each call and about 80 characters around it; `lume query calls NAME [PATH]` the names its body calls, each with
  where it is defined (the caller's file first); `lume query outline FILE` one line per definition (line, kind,
  name(params), first doc line). `--json` gives an array of objects (file, line, name, kind, signature, excerpt; doc,
  call_line / call_col, count, defined_at where they apply). PATH is a .src / .lume file with the modules it `use`s,
  or a directory (recursive; the amalgamated lumec.src next to lume/ is skipped); the default is the current one. The
  tokens come from the compiler's own lexer, so a name in a string, a comment, a """...""" string or a #[ ]# block
  never matches, and the calls inside string interpolation holes count. Only the items whose text holds the name are
  lexed (a file is cut at the declarations that lie outside strings and comments): `callers rt_int` over the 345
  files of compiler/stage1 in about 0.2 s, `outline` of 05_codegen.src (705 definitions) in 45 ms. Tests:
  compiler/stage1/lquery_ok.src.
- **One table of the builtins, and a gate that holds the compiler to it.** `compiler/stage1/builtins_table.src` lists
  every builtin once (name, arity, effect, name_flow lists, where its code is defined, reference and regression
  status). `tests/harness/builtins_gate.src` (run by the battery) reports every disagreement between the table and
  name_flow.src (arity lists and runtime groups), the effect lists of 06b_phase3.src and lcaas.src, the runtime text
  (runtime_core.lume, rt/*.src and runtime_lume.lume, 05_codegen.src), the factual reference in both languages and
  builtins_regress_ok.src; `@mode gen` rewrites those name_flow, 06b_phase3 and lcaas list functions from the table
  (plain `==`/`or` chains, the form the frozen seed compiles), so a new builtin is one table row plus its code, docs
  and test. Tests: tests/harness/builtins_sync_ok.src (reader, checker and generator on hand-made inputs, and the
  compiler on the defects below).
- **`lume debug --dap`: the real debugger over the Debug Adapter Protocol (item 21).** A DAP server on stdin / stdout
  (Content-Length framing or one JSON object per line) for editors and AI agents: launch (program, args, stopOnEntry)
  builds the program with the debugger's hooks and runs it under a monitor process; setBreakpoints (by line: the
  reply gives the line where it stops), setFunctionBreakpoints, configurationDone, stackTrace (each frame with its
  arguments, file and line), scopes, variables, evaluate, continue, next, stepIn, stepOut, disconnect / terminate;
  events stopped (breakpoint, step, entry, exception with the run-time error's message), output (the program's stdout
  and stderr), exited (its exit code) and terminated. The run-time debugger gained a followed command file (a path
  starting with `+`: at its end it waits for more lines) and the `mark` command that ends an answer. In the battery
  (compiler/stage1/ldapdbg.src).
- **The H.264 block pipeline in SSE2 (item 15, step 2 of 2):** residual, quantization, dequantization, inverse
  transform and reconstruction of every block builtin and macroblock builtin now run through `vec_res4`,
  `vec_quant4`, `vec_dequant4`, `vec_idct4` and `vec_rec4`: residual 136 -> 57 ns, dequantization 272 -> 65 ns, inverse
  transform 217 -> 46 ns, reconstruction 147 -> 59 ns, quantization 175 -> 127 ns per block; a chroma plane of a
  macroblock 4.2 -> 2.0 us. compiler/stage1/h264_blocks_ok.src now compares them with the formulas over the whole
  int16 range (-32768, saturation, 16-bit wrap). The scalar routines they replace are gone.
- **`lume verify` times every step:** each report line ends with the wall time of check, test, prove, the format check
  and certify for that file (also in the cached line), so the slow step of a slow file stands out; "1 file" in the
  summary. In the battery now (a passing file, a refuted contract, the cache).
- **lasm and `--raw`: the SSE2 the block pipeline needs (item 15, step 1 of 2).** lasm encodes `punpckldq`,
  `punpckhdq`, `punpckhqdq`, `pcmpgtw`, `pcmpeqw`, `pmulhuw`, `paddsw` and `psraw` / `psrad` / `psllw` / `pslld` with
  the count in an xmm register (byte-identical to GNU as, in the lasm gate's packed family). `--raw` gains
  `vec_res4`, `vec_rec4`, `vec_idct4`, `vec_quant4` and `vec_dequant4` (residual, reconstruction with saturation, inverse
  transform in 32-bit lanes, quantization with exact 32-bit products, dequantization), each equal to the scalar routine
  including the 16-bit wrap. The runtime starts using them in the next commit (a primitive must reach the installed
  lumec before the runtime can name it).
- **`buf_h264_cavlc_luma` / `buf_h264_cavlc_chroma(lev, ctx, out, pos)`: CAVLC of a whole macroblock (item 15).**
  From the levels as the macroblock builtins leave them: nC of each block by 9.2.1 (inside the macroblock from the
  blocks already written, at the edges from the neighbours' TotalCoeff passed in ctx), the coded_block_pattern and the
  order of 7.3.5.3 (Intra16x16 DC then AC; chroma DC of Cb and Cr with nC -1, then the AC blocks); each block's
  TotalCoeff comes back as the next macroblocks' context. Equal to the blocks coded one by one with
  `buf_h264_cavlc6` (compiler/stage1/h264_cavlcmb_ok.src).
- **Faster chroma motion compensation and DC-only blocks:** a chroma window inside the plane is interpolated from
  direct reads with the four weights computed once per block (no clamping per tap); a chroma or Intra16x16 block
  without AC levels is reconstructed as prediction + (d0 + 32) >> 6, its exact inverse transform, without the
  dequantization and inverse transform passes. Same results (all macroblock tests).
- **`buf_h264_mb_ic(srcu, srcv, recu, recv, cfg)`: intra chroma of a macroblock (item 15).** One
  intra_chroma_pred_mode for Cb and Cr (DC with the per-4x4 rules of 8.3.4, horizontal, vertical, plane) chosen by
  SATD over both planes, then each plane coded as `buf_h264_mb_pc` does with the intra rounding (the inter chroma and
  the intra chroma now share one plane coder). Checked against the predictions and the DC path written from the
  standard (compiler/stage1/h264_mbic_ok.src). With it a keyframe is complete in macroblock calls: luma by
  `buf_h264_mb_i16` / `buf_h264_mb_i4`, chroma by this one.
- **`buf_h264_mb_i16(src, si, ss, rec, ri, cfg)`: a whole Intra16x16 macroblock (item 15).** The mode of least SATD
  among those the neighbours allow, then the 16 residual blocks with the luma DC through the 4x4 Hadamard and its
  quantization, the AC levels, and the decoding of 8.5.10 (both sides of the qp 36 rule) into rec; a decide-only flag
  answers the cost without touching rec, so an encoder compares it with `buf_h264_mb_i4` before coding either. Checked
  against `buf_h264_intra16x16`, the block builtins and the DC formulas (compiler/stage1/h264_mbi16_ok.src). On a
  1080p screen keyframe 40% of the macroblocks choose it (the flat areas, far fewer bits).
- **`buf_h264_me16(src, si, ss, ref, cfg)`: motion search of a 16x16 macroblock (item 15).** (0, 0) and the
  predicted vector, a small diamond on SAD (SSE2) + lambda x vector bits within the range, then optionally the 8 half
  and quarter neighbours on the SATD of the interpolated prediction; deterministic, ties keep the earlier candidate, and
  a ring is skipped when no candidate can be cheaper (same result). Equal to the same search written with
  `buf_sad16x16`, `buf_h264_luma_mc` and `buf_satd16x16` (compiler/stage1/h264_me_ok.src). 1080p scroll with the right
  predicted vector: ~8 ms per frame at whole samples, ~19 ms with quarter refinement; a 320x200 window ~0.3 ms.
- **`buf_h264_mb_pc(src, si, ss, ref, rec, cfg)`: one chroma plane of an inter macroblock (item 15).** Eighth-sample
  prediction, the 2x2 DC Hadamard with the chroma DC quantization and scaling (8.5.11), the AC levels, qPc from table
  8-15 with chroma_qp_index_offset, and the reconstruction; DC levels, zigzag AC levels, counts and the plane's part of
  the coded_block_pattern come back in cfg. Checked against the standard's formulas (compiler/stage1/h264_mbpc_ok.src).
  ~4 us per plane and macroblock.
- **`buf_h264_mb_p(src, si, ss, ref, rec, cfg)`: a whole inter 16x16 macroblock in one call (item 15).** The
  quarter-sample luma prediction for one motion vector (as `buf_h264_luma_mc`), then the 16 blocks are subtracted,
  transformed, quantized with the inter rounding and reconstructed into rec; nonzero counts, zigzag levels and the
  luma coded_block_pattern come back in cfg, and the answer 0 marks a P_Skip candidate. Exactly the result of
  `buf_h264_luma_mc` plus the block builtins (compiler/stage1/h264_mbp_ok.src: integer and every quarter position,
  vectors pointing outside the picture, QP 0 and 51, a static block). About 8 us per macroblock with residual in
  every block: a 320x200 changed window (260 macroblocks) in ~2.2 ms.
- **`buf_h264_mb_i4(src, si, ss, rec, ri, cfg)`: a whole Intra4x4 macroblock in one call (item 15).** For each of
  the 16 blocks in decoding order it makes the predictions the neighbours allow, costs each with SATD + lambda x the
  mode bits (1 predicted, 4 otherwise), transforms, quantizes and reconstructs the cheapest into rec, and writes the
  modes, nonzero counts, zigzag levels (ready for `buf_h264_cavlc6`) and mode codes into cfg. It gives exactly the
  result of the block builtins called one by one (compiler/stage1/h264_mb_ok.src checks modes, levels, codes and the
  reconstruction on interior, edge and corner macroblocks and at QP 0 and 51) and replaces 16 x 9 calls and their
  glue. The diagonal modes are filled from one edge line per block through an offset table, a block without nonzero
  levels is reconstructed by copying its prediction, and the mode search stops when no remaining mode can win (same
  decisions). A 1080p luma frame, Intra4x4 everywhere: ~120 ms on screen content, ~230 ms on textured content
  (keyframe today: ~2 s in the encoder).
- **Diagnostic codes, all of them, with examples (item 20):** the reference (section 3a, EN and PT, also in
  `lume manual ref`) lists every code the tools report: what it means, which tool reports it and its example.
  `examples/diagnostics/` grew from 14 to 68 codes (`.bad` gives the code, `.fixed.src` is the corrected program);
  `tests/docs/examples_gate.src` runs all of them on every release and accepts `## command: lume agent kernel`.
- **`lume debug [--commands FILE] [-x CMD]... f.src [args]` (item 21):** the program is built with a call of the
  debugger at the start and at the return of each function (nothing inlined, variables start unset) and run. Text
  commands from the file, from each `-x` or from standard input: `break NAME` / `break FILE:LINE`, `delete [NAME]`,
  `continue`, `step`, `next`, `finish`, `bt` (each frame with its arguments), `args`, `locals` (parameters and every
  `let`, a record kept as fields shown as `r.f`), `print NAME`, `frame N`, `up`, `down`, `quit`, `help`. A run-time
  error stops in the debugger on the function where it happened, before the call stack is printed. Output on stderr,
  the program's own output unchanged; when the commands run out the program runs to its end, so an AI drives a whole
  session with `-x`. The run-time half is Lume (compiler/stage1/rt/rt_debug.src, in the optional runtime part); the
  code generator writes a table per function (start, name, file, line, each variable's name and frame slot).
- **Builds under `--profile` or `lume debug` skip the build cache:** its key did not include LUME_PROFILE, so a
  profiled binary could be reused by a plain `lume run` of the same source (and the other way round).
- **H.264 CAVLC (item 15):** `buf_h264_cavlc4x4(coef, ci, nc, maxc, out, pos)` in `use h264` codes one residual block
  (16, 15 or 4 int16 coefficients in zigzag order, nC 0..1 / 2..3 / 4..7 / 8+ / -1 chroma DC) into bits and answers
  {pos, total}; level escapes with level_prefix 15 and 16+, all coeff_token / total_zeros / run_before tables. The
  core is the runtime routine `buf_h264_cavlc6` (a 16-bit nonzero mask instead of coefficient scans): about 320 ns
  for a typical block and 60 ns for an empty one. Checked against the LumeDesk encoder's 12 vectors, whose streams
  ffmpeg decodes (h264_cavlc_ok.src).
- **H.264 luma motion compensation in SSE2 (item 15):** `buf_h264_luma_mc` computes the half-sample planes (b, h, j)
  8 pixels at a time and every quarter position as one plane or the rounded average of two. A 16x16 block now takes
  about 0.6-0.8 us instead of 3.6-6.6 us (8x8 centre 1.8 -> 0.36 us, 4x4 0.7 -> 0.2 us), with the same results
  (every fraction and every w, h in 4 / 8 / 16, inside and across the picture edges: h264_mc_ok.src). New `--raw`
  vector intrinsics `vec_hp6h`, `vec_hp6v`, `vec_hp6c`, `vec_avg8`, `vec_avg4`; lasm encodes `psubd` and `pslld`.
- **Standard library (item 19), in Lume with tests:** `use std/hash` (CRC-32, Adler-32, MD5, SHA-1, SHA-256 against the
  published vectors), `csv` (RFC 4180), `utf8` (characters over byte strings), `datetime` (civil dates, ISO 8601,
  US / EU / Sydney daylight rules), `regex` (backtracking: groups, alternation, lazy quantifiers, replace with $1),
  `deflate` (inflate of stored / fixed / dynamic blocks, LZ77 deflate, zlib and gzip with checked trailers; zlib and
  Python read what it writes), `http` (HTTP/1.1 client: chunked, gzip, redirects, deadlines) and HTTPS through `tls`:
  a TLS 1.3 client (X25519, AES-128-GCM / ChaCha20-Poly1305) whose server certificates are checked by `tlspki` (RSA
  PKCS #1 v1.5 and PSS, ECDSA P-256 / P-384, SHA-384 / SHA-512, X.509 chains, host names with wildcards) against the
  system roots: SSL_CERT_FILE, the Linux bundle, or the Windows ROOT / AuthRoot stores read through `lchameleon`
  (when a root is not there yet, Windows is asked to fetch it and the chain is checked again in Lume). `bignum`:
  integers of any size with Montgomery arithmetic. Checked against example.org, google.com and github.com on Linux and
  Windows, and against local TLS 1.3 servers: a wrong host and an untrusted root are refused.
- **Package versions (item 19):** `lume pkg publish [dir] --store=DIR` runs the package's tests and stores
  NAME/VERSION immutably with the SHA-256 of its files; `lume pkg add NAME[@REQ]` writes the dependency into
  lume.toml (REQ `1.2.3`, `^1.2`, `~1.2.3` or `*`); `lume pkg install --store=DIR` resolves each dependency to the
  highest stored version it allows, copies it to lume_modules/, checks its hash, runs its tests there and adds a
  `[packages]` block (name, version, hash) to lume.lock, which `lume pkg verify` checks; `use NAME` finds an installed
  package. The store can also be named by LUME_PKG_STORE (tests/registry/pkgver).
- **`lume verify [--jobs=N] <file.src>...`:** check, test, prove, fmt --check and certify for many files in N worker
  processes (os_fork, default 2). Each file's result is cached under build/cache/verify by the SHA-256 of its whole
  bundle (the file and every module it imports) and of the tools, so an unchanged file never runs again and a change
  re-verifies only the changed module and the files that import it (LumeDesk: 130 files, 1 h 16 per full run).
- **Call stack on run-time errors:** after the message, one `  at NAME (file.src:LINE)` line per frame, innermost
  first. The code generator emits a table of the program's functions (address, name, file and line from the bundle
  markers and the map the driver names in LUME_SRC_MAP); `rt_trace` (compiler/stage1/rt/rt_trace.src, Lume) walks the
  frame chain with every frame checked before it is read. Inlined functions and tail calls leave no line.
- **Codec builtins without allocation:** `buf_h264_luma_mc`, `buf_h264_deblock_edge`, `buf_h264_intra4x4` and
  `buf_h264_idct4x4` use a static 4 KiB scratch block of the runtime instead of an allocation per call.
- **Builtin contracts in the prover:** `lume prove` knows that `buf_bits_write(b, p, v, n)` answers `p + n` or `-1`,
  `buf_get` 0..255, `buf_len` / `count` >= 0, `buf_sad*` / `buf_satd*` >= -1 and `buf_h264_quant4x4` -1..16, when the
  call's result is named with `let` or is the function's result (each `let` gets a variable of its own; a disjunctive
  contract is proved case by case). `tests/prove/builtin_contracts_ok.src`.
- **Official examples:** `examples/topics/` (basics, lists, records, types, strings, contracts, buffers, floats,
  modules, files; each passes `lume test`) and `examples/diagnostics/` (for 14 diagnostic codes the failing program
  `CODE_name.bad` and the corrected `CODE_name.fixed.src`); `tests/docs/examples_gate.src` runs them in the battery.
- **`buf_sad4x4` in SSE2** (`vec_sad4`, one psadbw per row) instead of a byte loop.

- **Screen, capture, input and windows on Windows (`use winsys`):** `win_displays()` (rectangle, effective DPI, scale,
  rotation, primary, refresh; the process becomes Per-Monitor-V2 aware), `win_virtual_screen()`; Desktop Duplication
  capture through Direct3D 11 written in Lume over COM vtables (`win_capture_open/frame/frame_into/close`: BGRA frames,
  dirty rectangles, pointer position, "lost" on a desktop switch), GDI BitBlt fallback and `win_capture_gdi`;
  `win_cursor()` and `win_cursor_shape()`; SendInput (`win_send_key` with Set-1 scancodes, `win_send_vk`,
  `win_send_text`, absolute mouse moves on the virtual desktop, buttons, wheel in 1/120), `win_key_state`,
  `win_async_key_down`, `win_send_sas`; a viewer window without callbacks (`win_window_open`, `win_window_events`,
  `win_window_draw` with StretchDIBits); the WH_KEYBOARD_LL hook (`win_kbhook_*`, layer pseudo call 1016).
- **Video colour conversion:** `buf_bgra_to_i420` and `buf_i420_to_bgra` (BT.601 limited range), runtime routines
  written in Lume (`compiler/stage1/rt/rt_video.src`).
- **TUN interfaces (`use tun`):** layer-3 virtual interfaces for VPNs, written in Lume: Linux `/dev/net/tun`
  (TUNSETIFF, address / netmask / MTU / up through socket ioctls, epoll-able descriptor) and Windows Wintun
  (wintun.dll over the generic Win32 call, address through the IP Helper API). `compiler/stage1/tun_ok.src` sends a UDP
  datagram into the interface and reads it back as an IPv4 packet (Linux as root); without the privilege the open fails
  with its reason.
- **Block distortion for encoders:** `buf_sad16x16`, `buf_sad8x8`, `buf_sad4x4`, `buf_satd4x4`, `buf_satd16x16`
  (SAD and 4x4 Hadamard SATD between two blocks of byte buffers with their own strides), runtime routines written
  in Lume, checked against a reference in `compiler/stage1/video_sad_ok.src`. SAD uses SSE2 `psadbw`: the sixteen-by-
  sixteen SAD of every macroblock of a 1080p frame takes 1.3 ms (25 ms without the vector instruction).
- **SSE2 in lasm and --raw:** `movdqu`, `psadbw`, `paddq`, `paddd`, `paddw`, `psubw`, `pxor`, `psrldq` (byte-identical
  to GNU as) and the --raw vector intrinsics `vec_sad16(p, q)` / `vec_sad8(p, q)`. Routines that use them
  (`rt/rt_simd.src`) are linked only into programs that name them, so the frozen seed assembler never meets them.

- **SSE2 forward transform:** `buf_h264_fdct4x4` runs in SSE2 through the --raw intrinsic `vec_fdct4` (butterflies
  and word transposes, exact mod 2^16): 375 -> 36 ns per block on Linux, 29 ns on Windows, same results (random
  blocks in h264_blocks_ok.src).
- **Bit writing for entropy coders:** `buf_bits_write(b, pos, v, n)`, `buf_bits_read(b, pos, n)`, `buf_bits_ue` /
  `buf_bits_se` (Exp-Golomb), runtime routines in Lume (bits_ok.src checks them against a bit-by-bit reference).
- **lasm:** packuswb, packssdw, pavgb, pmullw, psrad and psllw by an immediate; the assembler gate gained the family
  `packed` (25 families byte-identical to GNU as).
- **Version stability:** docs/STABILITY.md states the 1.x promise (a stable item is never removed or changed in
  1.x), the deprecation period (at least one whole MINOR release), the per-release checks on Linux and Windows and
  the 1.2 long-term-support line. A comment `## Deprecated: <message>` directly above a function marks it; every
  call from another module warns [W0005] with the message (the bundler reads the comment, so no tool changes).
- **Floating point in the language:** a parameter declared `: f64` converts its argument with `f64(x)` (a
  decimal literal such as `3.0` is accepted there by both checkers); f64 arithmetic and comparisons pass `lume check`;
  `use math` adds sqrt, exp, log, log10, pow, sin, cos, tan, atan2, floor, ceil, round, abs_f, fmin, fmax, tofloat,
  is_nan, is_inf, f32 (single-precision rounding, ties to even) and buf_f32_get / buf_f32_set; warning [W0004] where
  an int meets an f64; `lume prove` gives the reason when a contract over f64 is runtime_checked.
- **H.264 motion compensation and deblocking** (`use h264`, runtime routines in Lume): `buf_h264_luma_mc` (quarter-
  sample 6-tap luma, 8.4.2.2.1), `buf_h264_chroma_mc` (eighth-sample bilinear chroma, 8.4.2.2.2) and
  `buf_h264_deblock_edge` (weak and strong filters of one edge, 8.7.2.3 / 8.7.2.4), checked against a reference
  written from the standard's formulas (`compiler/stage1/h264_mc_ok.src`).
- **Profiler:** `lume run --profile f.src [args]` compiles the program with counters (rdtsc at each function entry
  and after each return to a caller) and prints on stderr at exit, also after a trap or `os_exit`: per function the
  self and total time, calls and allocations, plus the GC runs and time, sorted by self time. Same numbers on Linux
  and Windows.
- **Factual reference manual:** `lume manual ref` (`lume manual --pt referencia`) and `docs/LUME_REFERENCE_{EN,PT_BR}.md`
  list only what works today, with a status per builtin and module (stable / linux / windows / tested /
  privileged), known limits and a "changed in this version" section; every example in it is run by
  `tests/docs/ref_examples_gate.src` with the exact output written under it. `lume manual vision` marks the design
  and research material of chapters 1-10 as such.
- **Builtins regression test:** `compiler/stage1/builtins_regress_ok.src` calls every documented builtin family; a
  builtin missing from a release fails to compile there. It runs on Linux and Windows.
- **H.264 building blocks** (runtime routines in Lume, `rt/rt_codec.src`): `buf_h264_fdct4x4` / `idct4x4`,
  `quant4x4` / `dequant4x4`, `sub4x4`, `recon4x4`, `intra4x4` (9 modes), `intra16x16` (4 modes), checked against a
  reference written from the standard's formulas (`compiler/stage1/h264_blocks_ok.src`).
- **Module-private functions:** `priv fn` is renamed per module by the bundler, so other modules cannot call it and
  it never collides with their names; one name defined in two modules gives warning [W0003].
- **The chameleon's C ABI door on Windows:** `chameleon_c_open(path)` loads a DLL only from an absolute path inside
  System32 or Program Files with a valid Authenticode signature (WinVerifyTrust), dependencies resolved from its
  folder and System32; `chameleon_c_sym` / `chameleon_c_call` answer `unverified[int]`; `chameleon_verify_boundary`
  (documented before, now real) promotes a value. `use tun` on Windows loads Wintun only through it.
- **Record flattening:** small functions (builtins only) and functions returning a record literal are inlined, and
  a record whose fields only are read lives in locals: `consome(produz(z))` 1.3 s -> 64 ms. `LUME_FL=off` turns it
  off (it is part of the driver's cache key).

### Changed
- **Standard library behaviour (item 19, part B):** `dt_parse_iso` refuses text after the zone; `utf8_encode` writes
  U+FFFD for a surrogate or an out-of-range code point and a NUL byte for 0 (it stopped before); lenient `csv_parse`
  keeps text after a closing quote in the field (`"a"b` gives `ab`; it started a new row before); regex class ranges
  work across UTF-8 lengths (`[a-ž]`), and `re_find_all` no longer stops on an empty match at the end of the text.
- **Runtime in Lume: try / fail and the runtime stops** (new compiler/stage1/rt/rt_fail.src, ordinary programs only):
  __lume_try_begin / end / msg, __rt_try_fail, ctfail, __rt_die3, __rt_die_now and the error stops (__rt_not_str,
  __rt_not_int, __rt_need_int, __rt_ovf, __rt_div0 ...), over the frame_ptr / long_jump intrinsics. Same messages,
  stack traces, nesting limit and recovery on 18 more cases (176 in all).
- **Code alignment is on** under `lume run` / `build` / `test`: every runtime routine, every function and its tail-call
  loop head start on a 32-byte boundary (lasm learned the directives in the previous step). The runtime text carries
  a comment as the mark (`#p2align`), turned into `.p2align 5` only then: plain `lumec < file` stays byte-identical to
  the seed's oracle and assembles to the same ELF with the frozen seed assembler (the gate that caught it).
- **Fixed: `--protect hardened` / `max` missed conditional jumps** to renamed routines (`js __rt_goob` in the runtime's
  assembly reaching a stop now written in Lume: "undefined symbol"): lprotect renames the target of every jump
  (jmp and jcc); unit test.
- **Record field lookup, the match / heap-cap / out-of-memory stops in Lume** (rt_text.src __rt_recfind; rt_fail.src
  __rt_no_match, __rt_env_cap reading LUME_HEAP_CAP, __rt_cap_oom, __rt_alloc_oom). The groups rt_fail, rt_records,
  rt_die, rt_env and rt_cstr hold no assembly any more; three unreachable routines (__rt_mc1, .Lrt_rg_miss,
  .Lrt_rup_miss) were removed. Same messages and exit codes as before.
- **The whole f64 runtime is Lume** (rt/rt_f64.src; rt_f64 is now only its generated group, 1061 lines of assembly
  gone): f64(x) with the text reader (sign, nan / inf, 18 significant digits, e / E exponent), f64_sin / cos / tan /
  log / log10 / exp / atan2 / pow (x87 extended precision, the same 2^t path and special cases), f64_sqrt / abs /
  floor / ceil / round / int / is_nan / bits / from_bits and f64_str(v, k); identical results on 13 more cases, math_ok
  passes.
- **f64 runtime in Lume: __rt_fstr** (str and print of an f64: the shortest text that reads back to the same double,
  x87 extended precision through the raw intrinsics, the same search and layout as the assembly); identical digits
  from subnormals to inf, -0.0, nan and 140 values in scientific notation.
- **f64 runtime in Lume, first part** (new compiler/stage1/rt/rt_f64.src, the rt_lume_f64 group that only programs
  using f64 get): + - * / with an f64 on either side (SSE2 on the bits), the comparison (NaN stops as before), equality,
  and an int or decimal turned into a double (a decimal through x87 extended precision, the same powers of ten);
  identical on 7 more cases, math_ok passes. rebuild_core cuts what rt_f64.src defines only inside rt_f64 (rt_f64_stub
  keeps the same labels), and a cut no longer drops a local routine that the part of the segment it keeps still uses.
- **`lumec --raw` floating-point intrinsics** (for f64 in Lume, the next step): IEEE doubles as their 64 bits in
  general registers (fp_add / sub / mul / div / sqrt, fp_of_int, fp_trunc, fp_cmp with 2 for unordered) and x87 values
  of extended precision in 16-byte memory slots (x87_ldi / ldd / std / sti, x87_add / sub / mul / div, x87_rnd, x87_yl2x,
  x87_f2xm1, x87_scale, x87_sin / cos / tan / atan2, x87_const, x87_getcw / setcw): each one loads, works and stores, so
  no x87 register is held across Lume code. 27 checks in a standalone raw program. lasm encodes fldt / fstpt
  (identical to GNU as).
- **The stop on a run-time error starts at the user function again:** runtime routines now written in Lume keep frames
  of their own on the way to a stop (__rt_div, rt_divi, __rt_div0), so __rt_die_now walks up to the first frame whose
  return address is in the program's code (__rt_fntab) before the trace and `lume debug`'s stop on the error (the
  battery's debugger tests caught it).
- **Runtime in Lume: mkstr, __rt_mkstrn, __rt_stralloc, mklist** (short strings packed in the value, longer ones in a
  string cell). Fixed: the assembly mklist wrote r13 without saving it.
- **Runtime in Lume: mkint** (the most used routine: a leaf whose ordinary path touches only %rax and takes no jump;
  the boxed case is __rt_mkbox); crypto, H.264 and all 264 runtime cases unchanged.
- **Runtime in Lume: __lume_rec_update** ({r with k: v}); 5 more cases, 261 in all.
- **Runtime in Lume: recget and lidx** (r.k, xs[i], s[i] on arrays, strings and Cons lists, with the same stops);
  14 more cases, 256 in all.
- **Runtime in Lume: addv, addvs, __rt_sub / mul / div / mod, +% -% *%, __rt_qnext**: overflow found without the
  flag (signs of a sum, a product divided back), division by zero and MIN / -1 stop as before, f64 / decimal hooks
  through global names; 21 more cases, 242 in all. Fixed: the assembly addvs (string +) wrote r12-r14 without saving
  them.
- **Runtime in Lume: eqv** (equality of strings, boxed ints, lists, records, constructors, decimals, f64): nested
  values recurse and the last field goes on as a loop of leaf routines (jumps), so a Cons list of any length keeps the
  stack flat and no work-list cell is allocated any more; the decimal check moved out of the assembly (.Lrt_deqv is
  gone); 11 more cases, 221 in all.
- **Runtime in Lume: cmpv and cmpvi** (comparisons of strings, boxed ints, decimals, f64): the f64 and decimal
  hooks got global names (__rt_anyf, __rt_fcmp, __rt_anyd, __rt_dcmp) next to their local ones; 10 more cases.
- **Runtime in Lume: __rt_memcpy, wstr, __rt_write and __rt_decstr** (decimals as text: 1.20, -0.125, 0.05; the
  string is sized first and filled from the end, no temporary buffer); 12 more cases, 200 in all. The dead
  __rt_chr_bad went with chr.
- **Runtime in Lume: the LZ compressor and decompressor, the pack checksum, `mem_pack` / `mem_unpack`** (new
  compiler/stage1/rt/rt_pack.src). Packed bytes identical to the assembly's (compared byte by byte), damaged packs
  stop the same way; packing is faster than the assembly (match ends compared eight bytes at a time). Each loop is one
  routine calling itself in tail position (a jump), so the stack never grows with the data.
- **`lumec --raw`: a loop's tail self-call leaves alone the arguments that pass a parameter on unchanged** (no push /
  pop for them).
- **`lumec --raw` intrinsics `frame_ptr()` and `long_jump(sp, fp, addr, v)`** for the try / fail runtime: the
  routine's own %rbp (a routine that reads it keeps its frame), and a jump that sets %rsp / %rbp / %rax (written
  as `pushq; ret`, which the frozen seed assembler also knows).
- **Runtime in Lume: showval and printval** (rt_text.src): every value print shows (ints, strings, lists, records,
  constructors, decimals, f64, nested values, opaque ones) comes out the same on 18 more cases.
- **Runtime in Lume: wch, wint, print_int, emit, flush and __rt_write_fd1** (compiler/stage1/rt/rt_buf.src, the
  part of the runtime that only ordinary programs get, never a `@freestanding` kernel; the buffer builtins and
  utf8_chr moved there too, where their assembly lived). Same output on 11 more cases (emit buffering, direct string
  writes, flush, big outputs). Fixed: the assembly print_int wrote %rbx without saving it.
- **Fixed: `--protect hardened` / `max` broke a tail call between two runtime routines** (`jmp rt_fs_put` kept the
  old name after the routines were renamed; "undefined symbol"): lprotect renames the target of a `jmp` to a
  renamed function like a `call`'s; unit test in lprotect.src.
- **Runtime in Lume: str, strni and utf8_chr** (rt_text.src), same results on 17 more cases (both ends of the int
  range, boxed ints, f64, values shown by __rt_show_str, every UTF-8 length and the invalid code points).
- **Runtime in Lume: slice, slicen and toint** (rt_text.src), same results and errors on 31 more cases (ranges out of
  bounds, boxed indexes, toint at both ends of the int range and past them).
- **Fixed: the assembly `slice` overwrote r12, r13 and r14** without saving them (registers its caller may keep values
  in); the Lume version keeps the calling convention.
- **Runtime in Lume: ord, ord_at, at, chr and count** are Lume source now (rt_text.src); same results and errors on
  81 cases against the assembly; `at` is faster than the assembly, ord_at/count on par in loops.
- **`lumec --raw` code quality** (every runtime routine written in Lume): a leaf routine may make up to three calls
  (a call in tail position is a jump, any other saves the leaf registers around itself); in a leaf's tail position
  each branch ends in its own `ret` and a branch that only calls a runtime stop (`__rt_*`) is laid out after the
  ordinary path, so the ordinary path takes no jump; `bit_and(x, m) == 0` is one `testq`; a comparison or a load
  uses a value where its register holds it; `load8(b + d + x)` uses the `d(b,x)` addressing form; a right operand
  waits in %rcx instead of the stack when the left one leaves %rcx alone.
- **Code alignment:** lasm accepts `.balign N` and `.p2align K` in code (filled with the recommended multi-byte NOPs,
  aligned to the real load address of each output format) and the `nop` instruction. The compiler starts using them
  in the next step (a toolchain built before this one could not assemble them): every raw runtime routine, and under
  `lume run` / `build` / `test` every function and its tail-call loop head, on a 32-byte boundary. A small hot loop
  ran at half or full speed depending on where the code before it ended (the same ord_at loop: 32 or 65 ms per 10
  million calls).
- **Runtime in Lume: buf_new, buf_copy, buf_slice, buf_from_str and buf_to_str** are Lume source now (rt_text.src),
  same results and errors on 44 cases (overlapping copies too); copies go eight bytes at a time, so buf_copy of 4 KiB
  is 1.7x and buf_slice 1.5x faster than the assembly. rt_slen, rt_sptr and rt_copyn moved from rt_fs to rt_text.
- **Runtime in Lume: buf_len, buf_get and buf_set** are Lume source now (compiler/stage1/rt/rt_text.src), cut from
  the runtime's assembly text. Same messages and exit codes on every error path; buf_len through the runtime routine
  went from 2.0 to 1.6 ns per call.
- **`lumec --raw`: `a and b` / `a or b` in a condition compile to jumps only** (no boolean is built and tested
  again); every runtime routine written in Lume gains from it.
- **English only, as the language always was:** the Portuguese alias `lume guia` is gone (`lume manual --pt`,
  `manual-pt` and `man-pt` stay); the English manual header says "Lume builds Lume"; every message, page and reply
  `lsentience` writes (the cockpit page, the consult / talk / replicate / self-build texts, the approval words it
  recognizes: approve / disapprove) is English, and `voice_language` is `en-US`. The manual and help stay bilingual.
- **Faster buffer and arithmetic loops:** `buf_get` / `buf_set` compile to inline machine code on the common path
  (the runtime routine only for a boxed index, a wrong value or an out-of-range index, with the same diagnostics);
  `x % k` and `x / k` by a literal k >= 2 divide in place. A 1080p-sized buffer copy loop: 51 -> 10 ms on Linux,
  20 -> 7 ms on Windows.
- **Faster allocation:** the collector keeps the whole chunks a collection frees mapped and zeroed for reuse, up to
  the collection limit, instead of returning each to the OS and faulting it in again (peak RSS unchanged; everything
  is still returned under `LUME_HEAP_CAP`). Steady allocation: 20 -> 8 ns per object, system time 0.16 -> 0.02 s on a
  5-million-record loop.
- **Faster field reads:** `r.name` checks a per-field cache inline (record shape -> field offset) and calls the
  runtime only for another shape; misses still go through the full checks. A record build-and-read loop: 31 -> 19 ms
  per million, closures 16 -> 8 ms.
- **Runtime split:** the file-system part of the Lume runtime (`rt_fs`, `rt_io`) is no longer linked into
  `@freestanding` kernels; text and video routines stay shared.

- **Constant literals allocate nothing:** a list literal of constants (`[10, 11, 13]`) and a record literal of constants
  are static cells in .rodata, shared by every evaluation (2 million `seq_nth([...], i)`: 154 -> 24 ms; a constant
  `if` chain takes 15 ms). `compiler/stage1/const_list_ok.src` checks equality, strings, shared tails, `with` copies
  and that a million evaluations leave the heap unchanged.
- **Collector pacing:** the next collection comes after `max(8 MiB, 3 x live)` bytes instead of `max(64 MiB, 3 x
  live)`: a small service stays near 9 MB of RSS (68 MB before) at the same allocation speed.

### Fixed
- **Builtin lists that disagreed (found by the first run of the builtins table gate):** `ord_at`, `mem_crc64`,
  `vga_puts`, `vga_fill_row`, `vga_scroll_up`, `vga_set_cursor` and `bv_add_u8` / `bv_sub_u8` / `bv_mul_u8` had no
  arity, so a call with the wrong argument count compiled and read stale registers (now [R0202]); 14 names of runtime
  routines that no longer exist (`std`, `stl`, `stp`, `stro`, `strcmpv`, `cnts`, `mkctor`, `mkrec`, `alloc_grow`,
  `cmpvgt`, `cmpvlt`, `eqvc`, `eqvi`, `eqvs`) were still reserved, so a program's own `fn std(...)` was refused with
  [R0201]; `vga_*` and `mem_crc64` drive or read hardware memory but had no effect, so a `/ pure` function could call
  them (now `sys`, like the MMIO and port builtins); the lcaas oracle had no effect for 62 builtins the compiler gives
  one (ports, MMIO, CPU, `sys_call`, io_uring, pipes, `printval`, `fs_write_hex_file`, `gc_collect`, ...) and a
  different one for `epoll_*`, `os_exit`, `os_sleep_ms` and `fs_sha256_file`, so it reported those effect errors only
  through the compiler's fallback message, without a span; its stale `os_wall_sec` entry is gone. The reference names
  `buf_sad8x8`, `buf_sad4x4`, `buf_satd16x16`, `buf_h264_idct4x4` and `buf_h264_intra16x16` in full, and
  builtins_regress_ok.src now calls every documented builtin but `os_exit` (`buf_slice`, `buf_bits_se`, `emit`,
  `flush`, `fs_mkdir`, `net_last_peer_ip` and `os_arg_at` were missing).
- **buf_get / buf_set with a boxed (huge) index crashed** with "invalid memory access" (exit 139): the assembly
  read it as a small int. Now the runtime's own out-of-bounds error (exit 3); battery test.
- **A build with the debugger could come back from the build cache as a normal build:** `lume build` (the path
  with options) cached a binary built under LUME_DEBUG, keyed only by the source and the tools, so the next plain
  build of the same source (after `lume debug --dap` or `LUME_DEBUG=... lume build`) got the debugger and its command
  file. Builds under LUME_DEBUG are never cached now (the other path already excluded them), and the key moved to build-v7 so
  entries cached before are not served; battery test.
- **CI (Native CLI driver job), found by running the CI jobs locally while the GitHub account is locked:** the seed's
  `len()` change (a2e014b) did not update `bootstrap/lume0/SEED_FREEZE.sha256`, so the audit gate's diverse double
  compilation refused to rebuild the frozen seed; the hash of interp.c is updated (seed-maintenance change, same
  output). The driver gate's LSP fixture `fn broken(` now expects [P0001], the code of a delimiter still open at the
  end of the file since a2e014b.
- **The standard library passes `lume verify`:** bignum, csv, datetime, deflate, h264, hash, http, regex, tls,
  tlspki, utf8 and math were not in canonical `lume fmt` form, so `lume verify` on them failed at the format step;
  they are formatted now (no change of meaning; every module's tests pass) and all 13 modules pass verify.
- **`lume verify` no longer fails a file that has no contracts:** with 0 obligations `certify` answers
  "unverified", and verify took that as the file failing; a file with nothing to certify passes that step.
- **CI: the seed's `len()` of a string built a list of its characters on every call** (bootstrap/lume0/interp.c):
  `len()` of a 2 MiB source allocated 128 MiB, so on macOS (where the cross-platform checks run the compiler in the
  seed interpreter) each such check took about 40 minutes and the job hit the 6-hour limit. The count is now taken in
  place and cached in the string (strings are immutable), with a one-to-one index for all-ASCII text: 1589 -> 6 ms
  for 30 calls on a 2 MiB string.
- **CI: `lume cli-parity` (Native CLI driver job):** both manuals are again exactly what `lume manual --export`
  writes; they mention `lume pkg ... [--store=DIR]` and `lume pkg audit`; "fmt --check" in the text of `lume verify`
  (read as an option of verify) became "the format check"; the gate knows that only `lume pkg audit` and
  `pkg publish --store DIR` go to the legacy script now.
- **`crc32` of `std/hash` no longer builds its 1 KiB table on every call:** messages under 2048 bytes are computed
  bit by bit (no table), longer ones keep the table; a test checks both paths agree around the switch.
- **[E0305] no longer moves an immediate:** an int literal or a bool put into a record sent with
  `chan_send_linear`, or read out of it before the send, is a copy and stays usable by the sender (it was rejected
  as a use of the moved value). A heap part, an alias or a computed int (it may be a boxed cell) still moves with the
  record. tests/runtime/linear_imm_ok.src.
- **A delimiter still open at the end of the file is [P0001]** (`expected ')' at end of input`), as the code was
  documented; it was reported as [P0002], so P0001 could never appear.
- **`lume check` named the bundle's line in a lex error's text:** the message said "(started at line 11, col 7)" for
  what the span correctly gave as `main.src:4:7` (the bundle puts imported modules first). A diagnostic with a span
  no longer repeats the compiler's own place in its text.
- **Intra prediction on the picture edge:** `buf_h264_intra4x4` and `buf_h264_intra16x16` answered -1 for every block of
  the first row, even when the mask did not declare the neighbours above. Only the neighbours the mask declares must
  lie inside the buffer now (an undeclared one outside reads as 128, a declared one outside is still -1); interior
  blocks are unchanged (8640 predictions compared byte for byte). LumeDesk report.
- **A call through a parameter checked against a global function:** `fn name_of(env) = env("A")` was typed against
  another module's `fn env(n: int, body)` ([T0500]); a call through a parameter or a let-bound name is now the local
  value's call (tests/namespaces/localcall/localcall_ok.src).
- **Item 15, faster codec blocks:** `buf_h264_quant4x4` computes qbits, f and the multipliers once per block and
  handles two levels per 32-bit read and write (488 -> 288 ns per block); `buf_h264_intra4x4` vertical, horizontal and
  DC write four 32-bit rows straight from the frame (250 / 236 / 136 -> 66 / 86 / 68 ns).
- **Item 15, inverse transform and diagonal intra modes:** `buf_h264_idct4x4` works a row at a time from 32-bit reads
  (513 -> 238 ns); the six diagonal Intra4x4 modes read every sample from one edge line and its 2- and 3-tap filters,
  computed once per block (674 -> 375 ns); `h264_blocks_ok.src` checks all six with and without the top-right samples.
- **macOS Stage-0 job (6 hours, 9 time-outs):** the frozen interpreter computed `len()` of a string by building a list
  of its characters (64 bytes each); once the bundled checker source passed 2 MiB every `len` of it allocated 128 MiB
  and forced a full collection. `len` and string indexing now count in place with a cached codepoint count (an
  all-ASCII string indexes in O(1)): the interpreted `lume agent check` takes 55 s instead of more than 1000 s. The
  generated runtime text is also split into functions of at most 400 lines, and lmod's deprecation scan skips lines
  that cannot hold a marker.
- **W0004** never fired on parameters typed `f64`: the checker did not type `f64(...)`, the parameter wrapper.
- **`lume fmt` and `priv fn`:** the syntax check before formatting refused `priv fn` ([P0003]); it is accepted, and
  the formatter keeps the `priv` of every private function.
- **buf_h264_luma_mc and the collector:** the luma window and the b1 table were separate allocations reached only
  through a block the collector does not scan; a collection inside the call could free them, and the same call gave
  different blocks. One allocation now holds all three (h264_mc_ok.src keeps the reproduction).
- **`use std/NAME`:** a project module called h264.src hid the standard library's `use h264`; `use std/NAME` always
  names the library module.
- **W0003 and `priv fn`:** a name the entry file declares `priv fn` no longer counts as defined in two modules.
- **Nested constant literals:** a list of constant lists (`[[10, 16, 13], [11, 18, 14]]`) and a record holding
  records or lists were rebuilt on every call (6 million allocations per million calls); they are static data now,
  like flat ones.
- **Windows launcher at the prefix:** `C:\Lume\lume.exe` (next to `bin\`) found its tools one folder too high
  ("native driver tool failed: lcli status 32512").
- **Git Bash:** the POSIX `lume` runs the native `lume.exe` when it is there; on the Stage-0 fallback `lume fmt`
  refuses instead of rewriting a file wrongly (it dropped `+%` and contracts).
- **Bootstrap guard:** the stage-0 compiler built by the seed must pass a smoke program before anything is built with
  it (shim, `lume bootstrap`, Zero-C); a miscompiling seed stops the bootstrap with the cause.
- **Manuals:** the reserved-names table (2.1.1) and loops with `seq_loop` in both languages; `use tun` describes the
  chameleon rule (the old text suggested a DLL next to the program).
- **Field reads, two record shapes:** the inline field cache is one per read site, no longer one per field name. A
  producer reading its input and a consumer reading the producer's output (different shapes, same field names)
  evicted each other on every read: `consome(produz(z))` took 1.3 s for 500 000 rounds, now 148 ms, the sum of its
  parts (LumeDesk report).
- **C0009 and the `ct_` prefix:** a C0009 inside a function named `ct_*` now says that the prefix made its
  parameters secrets (all of them, or only those named `secret` / `secret_*`), and the manuals (EN / PT) document the
  convention with an example.
- **Types:** a value typed `any` (a `-> any` result) is accepted by any parameter, and a parameter typed `any`
  accepts any value; both were refused once the checker had seen another type.
- **Shared libraries:** `lasm --shared` writes section headers (`.dynsym`, `.dynstr`, `.dynamic`, ...), so GNU ld
  and lld can link a C host against a `.so` built by Lume; static `.a` builds go through the archive path again.
- **Driver:** a tool that fails without printing anything (or is missing) is reported with its path and status, never
  as an empty error.
- **hostio:** `env -C DIR program` runs the program in DIR (the capstone gate's health check used it).
- **hostio / fs_copy:** a bare program name (`env PATH=dir cc`) is looked up through `$PATH`, as execvp does, and
  `fs_copy` gives a new file the permission bits of its source, as `cp` does (a copied program stays executable);
  the Zero-C gate's toolchain blockers were not found, then not executable.
- **Runtime:** `os_getenv` of an unset variable returned the next string of the runtime's data when the runtime was
  assembled by the seed (`.byte 0` was dropped); the empty string is written as `.asciz ""`.
- **Formatter:** `compiler/stage1/f4_core.src` and `lfmt.src` are in canonical form again after the line-breaking
  formatter; incremental link mode records the f64 / decimal / crypto runtime flags.
- **Windows:** programs run by `lume run` / `lume test` that create a Direct3D device no longer die at exit
  (0xC0000005 in the graphics driver, reported as status 139): scratch binaries are named `.exe`.
- **CI:** the frozen seed (`lume0`) compiles the compiler again (a parameter was named `as`); the release workflow
  checks the version of the tag instead of a fixed 1.1.0.

## [1.2.0] - 2026-11-17

Native Windows toolchain (`lumec --win64`, `lasm --pe`, the Win64 runtime layer) with results identical to Linux on
the full test universe, and the requests of the first production application (LumeDesk).

### Added
- **Native Windows x86-64 toolchain:** every tool built as a PE executable by Lume itself; Win64 layer with fd table,
  lazy memory, VEH, real fork, Winsock, epoll and io_uring emulation, C FFI with the Win64 ABI, DLLs written by Lume
  (`lasm --pe --shared`), a native installer. Test files and programs give the same results on Linux and Windows.
- **Runtime in Lume:** strlen/streq, 31 `fs_*`/`os_*`/`io_*` builtins, `read`/`readall`, X25519 and Ed25519 point
  math are Lume source (`compiler/stage1/rt/*.src`, `lumec --raw` with register allocation and leaf routines).
- **Files:** `fs_read_range(path, offset, n)`, `fs_truncate(path, size)`, `fs_rename_noreplace(from, to)`.
- **Processes (`use process`):** `os_spawn_pipes`, `os_fd_read_some`, `os_wait_nohang`, `os_kill_tree`,
  `os_run_capture_limit` (bounded output, the tree killed at the deadline); `os_run_capture_timeout` kills the whole
  tree (a new process group on Linux, a Job Object created suspended on Windows).
- **Inventory (`use sysinfo`):** `fs_statvfs(path)` and `net_interfaces()` (name, MAC, addresses with prefix).
- **Windows system (`use winsys`):** registry reads (`reg_get_string`, `reg_get_dword`, `reg_key_exists`,
  `reg_value_exists`), sessions (`wts_active_console_session`, `wts_sessions`, `wts_session_user`,
  `process_session_id`), `services_running`; service management and the service dispatcher (events through an
  epoll-able descriptor), processes in a user's session (`win_spawn_as_session`), local named pipes (non-blocking,
  epoll-able, SDDL DACL, client pid), input desktop and the capture-excluded privacy window.
- **Crypto (`use lcrypto_tls`):** AES-128/256 and AES-GCM, ECDSA P-256 (RFC 6979), X25519/Ed25519 over strs,
  incremental `lcs_sha256_init/update/final` and `lcs_hmac_sha256_init/update/final`.
- **Network:** IPv4/IPv6 interfaces, socket local address, non-blocking `net_tcp_connect_start/result`.
- **`map`:** HalfSipHash-2-4 keyed per map with splitting buckets (collision-resistant), `map_keys`, `map_fold`.
- **`lume fmt`:** long lines broken to the end of the expression (one `let` per line, `if` branches indented),
  lambdas, `{r with ...}`, contracts and match arms included; idempotent and compiler-checked.
- **`lume check --lex`**, record update `{r with f: v}`, module aliases and relative module resolution.

### Changed
- **Prover:** bounded products (McCormick, bounds up to 2^62, from `requires` or from the path, inside `let`/`if`),
  booleans used as values proved as 1/0, laws that use the callee's proven `ensures`.
- **Certificate kernel (`lcert`):** the four McCormick inequalities, linear-expression factors, division by a variable
  with a positive lower bound, boolean equality, let/if lifted out of comparisons.
- **Checks:** `[T2101]` follows records through functions and both branches of an `if`; `+` with a list is `[T0604]`
  with the `seq_concat` fix-it; reserved words are refused as names at the declaration.
- **Keychain error contract:** `not_found` only when the entry does not exist (`access_denied`, `unavailable`,
  `corrupt`, `not_private`); the Win64 layer reports `ENOTDIR` like Linux.


### Added (Wave 14 -- clean-room verification, `[C0011]` constant-time crypto kernels, `2oo2D` split envelope, cross-module synergy & qualification `PASS`)
- **`OmniProof-v4` & signed Tool Qualification Dossier `PASS` (`compiler/stage1/lqualify.src`, `compiler/stage1/lume_driver.src`):**
  `lume self-prove` runs `16` self-hosted proof batteries discharging `1,682` formal obligations (`0` runtime-checked or
  refuted), `372` unit tests, `122` sovereign evolution domains (`#0..#121`), and `134` verified `MANIFEST.sha256`
  files. `lume qualify` achieves `PASS` across `106/106` diagnostic/adversarial probes, `21/21` end-to-end verification
  gates, and `10` HLR + `44/44` LLR (`VERIFIED`), emitting `docs/certification/QUALIFICATION_DOSSIER.md` signed with
  Ed25519 and X.509v3 (`docs/certification/QUALIFICATION_SIGNING_CERT.der`, verified by `lume qualify --verify`) alongside
  `docs/RELATORIO_AUDITORIA_E_CERTIFICACAO_CLAUDE_PT_BR.md`.
- **Translation-validation hub, runtime helper verification & clean-room SMT checker (`compiler/stage1/ltv.src`, `compiler/stage1/ltv_rt.src`, `compiler/stage1/lsmt.src`):**
  `lume tv` validates `694` functions from `.src` down to emitted x86-64 (`0` rejected, `7,846` native boundary vectors,
  `687/687` 1-to-1 AST-to-object branch correlation). `lume tv-rt` (`tv_rt_gate` / `lume tv-rt-gate`) symbolically
  verifies all `18/18` integer runtime helpers across `268` paths / `462` obligations. `lume smt-check`
  (`smt_cert_gate` / `lume smt-cert-gate`) checks `100%` of `.smt2` proof obligations with a self-contained clean-room
  `QF_LIA`/`QF_BV` solver in full `unsat` agreement with external `z3` (`94` certificates, `3,820` mutants rejected).
- **Complete native MC/DC closure & static stack byte analyzer (`compiler/stage1/lmcdc.src`, `compiler/stage1/lstack.src`):**
  `lume mcdc` reaches `0/9,618` uncovered MC/DC conditions on compiled native binaries across all four certified modules
  (`compiler/stage1/lstd.src` `0/980`, `examples/safety_envelope/critical_kernels.src` `0/112`,
  `compiler/stage1/lchameleon.src` `0/2,392`, and `compiler/stage1/lsentience.src` `0/6,134`). `lume stack` statically
  bounds worst-case stack bytes on emitted x86-64 for `@no_alloc` `[E0210]` kernels (`K0010..K0013` diagnostics on frame
  overflow, indirect calls, stack cycles, or dynamic `rsp`), paired with p99.99 jitter measurement in
  `tests/harness/realtime_gate.src`.
- **`118` `[C0011]` constant-time crypto kernels, `Ed25519 X.509v3` & NIST SP 800-90B OS entropy (`compiler/stage1/lcrypto_tls.src`, `compiler/stage1/lx509.src`):**
  `118/118` `@secret @no_alloc` `[C0011]` branch-free cryptographic kernels in `compiler/stage1/lcrypto_tls.src` pass
  transitive `[C0010]` machine-code constant-time validation and `lstack` stack bounding (max `536 B`), backed by a
  `24`-target `dudect` Welch $t$-test harness (`|t| <= 2.690 < 4.5`). `lume x509 verify` and `lume x509 show` enforce
  Ed25519 X.509v3 DER/PEM path validation (`6,000/6,000` tampered certificate chains rejected) and X.509v3 TLS 1.3 peer
  authentication; `lume entropy` wraps OS CSPRNG reads behind NIST SP 800-90B repetition-count and adaptive-proportion
  health checks.
- **`2oo2D` clean-room RV32IM Channel B & multi-board split bundle (`compiler/stage1/lsafety_envelope.src`, `compiler/stage1/lrv32_lowered.src`):**
  Channel B executes on a clean-room RV32IM image sharing `0/3,169` compiler functions in the gate bundle (`87,224`
  injected faults -> `0` false negatives) and supports multi-board cross-architecture bundle generation, hash/signature
  verification, and split frame execution (`--split`, `--split-verify`, `--split-run`, documented in
  `docs/41-safety-envelope-split-bundle.md`).
- **Cross-module synergy gate, scale gate & CLI parity (`tests/harness/synergy_gate.src`, `tests/harness/lcaas_scale_gate.src`, `tests/cli/driver_gate.src`):**
  `lume synergy-gate` (`synergy_gate`) executes `17/17` chained cross-module stages on
  `examples/synergy/critical_pipeline.src` (`lcaas` -> `lcert` -> `lproof_cache` -> `lumec --critical` -> `ltv` ->
  `ltv_rt` -> `lsmt` -> `lstack` -> `lmcdc` -> `lx509` + `lcrypto_tls` -> `lsafety_envelope` -> `ltv_multiarch`) and
  rejects `36/36` cross-tamper scenarios (`0` undetected). `lume lcaas-scale-gate` (`lcaas_scale_gate`) verifies deep
  `lcaas` scaling, and `lume cli-parity` (`native_driver_gate`) checks `114` dispatch-table rows (`226` command/alias
  names) across `9` documentation and CLI surfaces with `0` mismatches.

### Security (Wave 14 hostile audit, round 3 -- `[C0011]` precedence, interprocedural `@secret` taint, JSON brace escapes, source-tree hygiene & `lcert` integration)
- **`R3-1` (`[C0011]` vs `[C0009]` precedence on `@secret @no_alloc` kernels):** Both `compiler/stage1/lume/06b_phase3.src`
  and `compiler/stage1/lcaas.src` delegate `@secret @no_alloc` functions directly to `ctk_chk_fn` rather than running the
  generic `@secret` branch check first, ensuring secret-dependent `if` / `match` / `&&` / `||` inside constant-time
  kernels deterministically emit `[C0011]` (aligned with `synergy_gate` tamper probes `T-E2` and `T-E3`).
- **`R3-2` & `R3-2b` (interprocedural `@secret` taint & branch-free primitives):** Added cycle-guarded interprocedural
  `@secret` taint propagation (`[C0009]`) through unannotated helper callees in `compiler/stage1/lume/06b_phase3.src` and
  `compiler/stage1/lcaas.src`, `secret_*` / `ct_*` taint roots on `@asm` kernels in `compiler/stage1/ltv.src`,
  branch-free `bit_and` / `bit_xor` / `bit_or` MBA helpers in `compiler/stage1/protect.src`, and promoted
  `ct_tag_xor_diff` in `compiler/stage1/lume_crypto_blockchain_engine.src` to a branch-free `@secret @no_alloc` kernel
  validated by `ltv` `[C0010]`.
- **`R3-3`..`R3-5` (JSON string-interpolation brace escapes & structural validation):** Fixed depth-0 `"}}"` brace
  collapses in `tests/harness/safety_envelope_gate.src`, `compiler/stage1/lchameleon.src` (`lume chameleon --json`),
  `compiler/stage1/lsentience.src` (`lume crypto-engine --json`), and `tests/cli/driver_gate.src` (`dg_mcp_call`),
  enforced end-to-end by tail-recursive `json_well_formed` parsers in `compiler/stage1/lqualify.src`,
  `tests/harness/safety_envelope_gate.src`, and `tests/cli/driver_gate.src`.
- **`R3-6` (clean-tree invariant under `--json` domain commands):** `lume quantum-nexus --json` writes its temporary
  pulse artifact to `/tmp/lume_quantum_pulse.qbin` rather than leaving untracked artifacts in `compiler/stage1/`.
- **Real `lcert` kernel invocation & driver soundness:** `lume certify` invokes the standalone `compiler/stage1/lcert.src`
  kernel for its `"kernel_verified"` verdict (never hardcoded), `compiler/stage1/lcert.src` supports disequality
  splitting alongside `06b_phase3.src` and `lcaas.src`, `compiler/stage1/ltv.src` enforces mandatory JSON report fields,
  bundle-cache digests hash transitive imports, `lume test` isolates concurrent temp binaries by PID, and
  `build` / `check` / `prove` / `certify` / `test` / `run` never write to `$HOME`.

### Security (Wave 14 hostile audit, round 1 -- prover, termination, effects, `@bound`)
Each item is a reproducible unsound verdict of the released toolchain, with its reproducer among the fixed cases of
`tests/harness/prover_fuzz.src` (`pf6_fixed_a` / `pf6_fixed_b`, run by `prover_fuzz_gate` and `claude_audit_gate`) and in
`bootstrap/lume0/tests/run_native.src` (`w14_*`).
- **The prover took every parameter for an integer.** `fn cat(a, b) ensures result == b + a = a + b` was `proven` and
  its check elided; `cat("x", "y")` returned `"xy"`. `a + b` concatenates when an operand is a string, `<` orders two
  strings, and a declared `: int` is not checked on a dynamically typed call path (`f(hd(xs))`). A name is now an
  integer of the linear model only on EVIDENCE: an evaluated use that traps on every non-integer (`- * / %`, the
  wrapping and bit operators, an ordering against an integer), on the path where that evaluation happened. Until then
  it is a handle: it can be passed, projected, compared with itself and ORDERED against another handle (so
  `imax(a, b)` is still proven, for strings too), and no arithmetic is built from it. A declared `int` parameter is a
  second attempt only, and the compiler then guards the parameter on entry (`let _vty_ok = p - 0`).
- **`total fn` over untyped values.** `total fn lp(a, b) terminates (b - a) = if a < b then lp(a + 1, b) else 0` was
  accepted; `lp("a", "b")` never returns. Same rule as above, with the evidence of the path to each recursive call.
- **`total fn` recursing through its own contract.** `total fn f(n) requires f(n) > 0 = 1` was "not recursive" and
  overflowed the stack. A clause that reaches the function again is refused (`[A0002]`); a callee's clauses count as
  part of that callee.
- **`simd_add4_i64` / `simd_sub4_i64` were modelled as `4 * (a + b)` with no range.** The lanes wrap:
  `requires a >= 0 ... ensures result >= 0` was proven and `f(2^61, 0)` returned `-2^63` with exit status 0. The model
  now needs `-2^61 <= a + b < 2^61` entailed.
- **Effects under `/ pure`.** (1) A callee defined ABOVE its caller's callee was invisible to the inference (the callee
  body was inferred against the tail of the function list): `fn w() = <effect>`, `fn k() = w()`,
  `fn top() / pure = k()` was accepted. (2) Nothing was seen more than 24 calls down. (3) A parameter or `let` named like
  a pure program function hid an effectful closure (`fn h(g, x) / pure = g(x)`). (4) `with handler panic { ... }`
  discharged the builtin effect of `os_exit`. (5) 72 runtime builtins that act on the world carried no effect at all
  (`fs_write_hex_file`, `os_fork`, `os_monotonic_ns`, `printval`, `port_out8`, ...). All five are fixed; a declared row is
  now checked against the primitive effects of everything the function can reach. Consequence, stated plainly: the
  compiler's own passes were declared `/ pure` and are not (`lumec_check` reads the command line, `lumec_expand` reads
  the files of `comptime embed`); `07_driver.src` now declares `/ {io}` and `/ {io, fs}`.
- **`@bound(cycles: N)` did not count a `match` arm or a record field.** A 300000-step function passed
  `@bound(cycles: 20)`. (A call through a parameter was already charged 100000 cycles; that path is only made explicit.)
- **The compiler aborted with `integer overflow`** on `requires x - 9223372036854775807 - 1 >= 0` (the prover negated
  the minimum integer).
- **Lexer:** `12abc`, `1e3`, `0x1G`, `0b12`, `1_` lexed as a number followed by another token. Where that token was a
  defined name or a digit the statement grammar accepted the pair (`print 12abc` printed 12, `print 0b12` printed 1);
  otherwise the program died on an unrelated name error. `[L0003]` now.

### Security (Wave 14 hostile audit, round 2 -- operand keys, `@secret`, the sampling refuter)
Reproducers: `pf6_fixed_c`, `pf6_kernel` and `pf6_wide_check` in `tests/harness/prover_fuzz.src`; the compiler mutant
`bv_key` of `claude_audit_gate`.
- **One prover variable named two different bit operations.** The opaque term of `bit_and` / `bit_or` / `bit_xor`
  joined the keys of its operands with `*`, the separator of a product, so `bit_and(a, b * c)` and
  `bit_and(a * b, c)` were both the variable `bv_and(a*b*c)`:
  `fn g(a: int, b: int, c: int) -> int ensures result == bit_and(a * b, c) = bit_and(a, b * c)` was `proven` by
  `lumec` (check elided, `g(1, 2, 3)` returned 0 where the clause wants 2), by `lcaas`, and its proof term was
  re-derived by the `lcert` kernel ("Lume Verified"). The operands are now separated by a comma in all three engines
  (`vbv_key`, `lk_bv_key`).
- **`@secret fn` returned a promise.** `ois_async` tested bit 128 of the function flags, which is `@secret`; `async fn`
  is bit 256. `@secret fn f(a: int) -> int = a` printed `<opaque>` and `f(1) + 1` died with a type error, while an
  `async fn` returned its plain value. Behaviour change to note: the value of a call of an `async fn` that is not
  awaited is now a promise (`print s(3)` prints `<opaque>`; `block_on` / `.await` are unchanged).
- **The sampling refuter built 16^n environments.** A function of eight parameters bounded 0..100 took `lumec` 4.9 s
  with no `ensures` and more than 100 s with one; `lume prove` ran out of memory. Both engines now
  keep the full product only up to 65536 environments and otherwise sample the diagonals (every parameter at its c-th
  smallest / largest point, so the corners of a box of bounds are always tried) and a bounded sub-product. Measured
  after the fix: 0.12 s for 8, 12 and 16 parameters; the false bound `result <= 100` is still refuted with `[V0001]`
  at the corner `p1 = ... = p8 = 100`. The refuter only finds counterexamples: sampling less never proves anything.
- **`lcaas` reported `proven` where `lumec` kept the check**, for a contract over `simd_add4_i64` / `simd_sub4_i64`
  without a range and for a callee whose name is a parameter: its second attempt proves the cleaned certificate term,
  which reads the intrinsic as `4 * (a + b)` and inlines the program function of that name. Where a contract can reach
  either, only the verdict of the compiler's engine counts now (`cs_w14_unclean`).
- `vnia_split_star` split an opaque key at a `*` inside its parentheses. Examined: that was incomplete, not unsound
  (the two halves are unbalanced strings that no row mentions, so their lemmas constrain fresh variables only); it now
  splits at depth 0.

### Security (Red Team Round 4 — prover, certificate kernel and assembler soundness)
Each item below was a reproducible FALSE theorem reported as `proven` (the compiler elided the runtime check and the
program printed a wrong answer), found by an oracle-checked fuzzer and by adversarial review. Every fix ships a
regression in `tests/harness/claude_audit_gate.src` (`cag_check_redteam_r4`) and, where a guard was added, a compiler
mutant that the gate must kill (`cag_check_compiler_mutants`).
- **`ensures` read a body-level `let` that shadowed a parameter** (`fn f(x, y) ensures result == x = let x = y in x` was
  proven). Postconditions are now resolved in the parameter scope only; certificate terms rename body binders apart.
- **`requires` was no longer checked at run time once `ensures` was proven.** A proof of `requires => ensures`
  discharges the postcondition check only; the precondition check stays (callers are not all verified).
- **`bit_shl` was modelled as multiplication without a range guard** (it wraps at 64 bits) and **`bit_shr` of a negative
  constant was folded with truncation** (it is an arithmetic shift: `bit_shr(-9, 1) == -5`); the sampler had the same bug.
- **Quantifiers:** the prover's internal symbol `_q<d>_<name>` could be spelled by a parameter; an `exists_range`
  witness was substituted under a `forall_range` that rebinds the witness's variable. Quantified symbols are now
  unspellable and substitution is capture-avoiding and binder-aware (compiler and kernel).
- **Name-based models:** a program function called `clone`, `verify`, `dec_add`, ... was verified as the builtin of that
  name while the generated code called the user's function; `old`, `forall_range`, `exists_range` could be redefined
  (`[R0201]` now). The array / separation-logic theories apply only when the definitions present are the canonical model.
- **`lcaas` carried a second, diverging copy of the decision procedure.** Its `proven` verdict now comes from the
  compiler's prover (`use lumec`), so there is one engine to audit.
- **`lcert` kernel:** accepted two false proof terms (witness capture, quantifier-symbol collision); fixed, with
  regression tests in `compiler/stage1/lcert.src` and in-process fuzzing of the kernel.
- **Fourier–Motzkin** now eliminates the cheapest variable first and drops trivially true / duplicate rows (sound: it only
  weakens the system), which restores the bounded non-linear proofs of `self-prove`.
- New `tests/harness/prover_fuzz.src` / `prover_fuzz_gate.src`: random expressions over a box, brute-force oracle, false
  contracts one past the true extrema; lumec must keep the check, lcaas and the kernel must not prove.
- **Kept `requires` checks found two real precondition violations in shipped code:** the OpenTPU pipeline called
  `otpu_qact_dequant_subblock` with shift 4 (specified for 0..3; callers now saturate through `otpu_qact_da_sat`), and
  `lumeputer_stack_pop_frame_sp` rejected the stack pointer its own `push` produces (precondition restated as
  `sp_bytes + frame_words * 4 <= 32768`).
- **`lasm` (differential against GNU as, `tests/harness/lasm_gate.src`):** five instructions were encoded with different
  bytes than GNU as (`movzbl %sil/%dil`, `testq`/`testb` and `xchgq` with a memory source, `vmovdqu` from `%ymm8-15` to
  `%ymm0-7`, `int $3`), and a large class of input was accepted and silently mis-assembled (operands on zero-operand
  instructions, `pushq $imm`/`pushq mem`, unknown suffixes such as `addw` encoded as 64-bit, immediates and displacements
  that do not fit, `%rsp` as index, invalid scales, hex/octal literals, unknown directives dropped with their data, ...).
  All of it is now a hard `[L0001]` error with no output bytes. The gate generates 39,968 instruction lines in 21
  families and compares them byte for byte with GNU as on every run, checks 1,467 documented alternate encodings by
  disassembly, and requires 176 invalid lines to be rejected. Compiler output is byte-identical before and after.
- `compiler/stage1/m1_prover_ok.src`: `bv_shift_scale` claimed `bv_shl(x, 3) == x * 8` for every `x >= 0`, which is false
  past 2^60; it now carries the bound that makes it true.

### Added (Wave 11 — certification tools, Domains `#112..#115`)
- **`ltv`** (`compiler/stage1/ltv.src`, `lume tv`): translation validation of the x86-64 text `lumec` emits, per integer
  function, against the lowered AST (trap equivalence, value in `%rax`, division / modulo / call effects, frame
  discipline). `tests/harness/tv_gate.src` mutates every instruction of a fixture and requires every
  behaviour-changing mutant to be rejected.
- **`lmcdc`** (`lume mcdc`): decision and masking MC/DC obligations of the lowered AST, every witness run on the real
  binary; obligations without a witness are reported as theorem-false, infeasible (proved by the `lcert` kernel) or
  uncovered.
- **`lsafety_envelope`** (`lume safety-envelope`): 2oo2 lockstep of the native x86-64 channel against the LumePuter
  RV32IM monitor under a cycle budget and a valid `ltv` certificate; any other outcome latches `SAFE_STATE_TRIP`.
  `examples/safety_envelope/critical_kernels.src` holds the kernels, `safety_envelope_gate` the fault injections.
- **`soak_battle_gate`** (`lume soak`): collector stress, OS fault injection, concurrent determinism, and a
  hash-chained telemetry ledger.
- **`lqualify`** (`lume qualify`): probes, module batteries and gates behind a bidirectional traceability matrix; writes
  the TOR, TQP, RTM, evidence and dossier to `build/certification/`. It is developer evidence, not a qualification.

### Added (Wave 12 — industrial tools, Domains `#116..#121`)
- **`@no_alloc`** (`[E0210]`, transitive over the call graph), **`--keep-proven-checks` / `--critical`**, linear
  channels (`[E0305]`) and lock-rank / wait-cycle checks (`[E0306]`) in `06b_phase3.src`; `lconcurrency.src` and
  `tests/harness/concurrency_gate.src`.
- **DWARF v4** from `lumec --dwarf` and `lasm` (`.debug_abbrev`, `.debug_info`, `.debug_line`, `.symtab`, `.strtab`)
  and the **incremental proof cache** `lproof_cache.src` (`[PC0001]`..`[PC0005]`); `dwarf_cache_gate`.
- **`lcrypto_tls.src`** + `stdlib/crypto.lume`: SHA-256/512, HMAC, HKDF, ChaCha20-Poly1305, Ed25519, the TLS 1.3 key
  schedule and record layer, checked against the official vectors by `crypto_tls_gate`.
- **AArch64 / RV64 / RV32 kernel back ends** (`larm64.src`, `lriscv.src`, `lkir.src`) with their own translation
  validator (`ltv_multiarch.src`); `multi_arch_gate` compares encodings with LLVM's assembler and executions on
  `qemu-aarch64`, `qemu-riscv64` and the LumePuter.
- **Neural cartridges** (`lneural_cartridge.src`, `--target safetensors`): a `/ pure` integer function as RV32IM words
  and integer SwiGLU weights in a `.safetensors` file; `safetensors_gate`.

### Added (Wave 13 — closure audit)
- **X25519 (RFC 7748) and the TLS 1.3 handshake state machine** in `lcrypto_tls.src`, with their vectors and
  fail-closed negatives in `crypto_tls_gate`.
- **`lcert --check-source <file.src>`** (`lume verify-cert --check-source`): the certificate kernel reads the contracts
  of the source itself and refuses a certificate whose obligations are not those of that file;
  `tests/harness/cert_source_gate.src` forges re-hashed certificates that the plain kernel accepts and the binding
  check must refuse.
- **`[C0010]` in `tv_gate`**: a branch-free `@secret` function is validated, the same `+` that is validated in a
  public function is rejected in a secret one, and three injected leaks (branch, memory access, division) are each
  rejected with their reason.
- **`lumec` front end before the multi-ISA lowering**: `ltarget` releases no AArch64 / RISC-V image for a kernel that
  `lumec` rejects (`[T0902]`; `[T0903]` when `lumec` cannot be found); `multi_arch_gate` checks it on three triples.
- **`tests/harness/realtime_gate.src`**: `@no_alloc` and `--keep-proven-checks` had no test. Seven `[E0210]`
  rejections, zero allocations measured with `heap_stats()` over the accepted kernels, and the kept `ensures` check.
- **`lqualify`**: seven more gates (`G-DWARF-CACHE`, `G-CONC`, `G-CRYPTO`, `G-MARCH`, `G-SAFETENSORS`, `G-REALTIME`,
  `G-CERTSRC`; 16 gates, 70 probes, 31 low-level requirements in all),
  their requirements and positive / negative probes, a ninth high-level requirement (traceability and binding of
  records), a SHA-256 chain over the sections of `QUALIFICATION_EVIDENCE.json`, a detached Ed25519 signature
  (`QUALIFICATION_EVIDENCE.sig.json`, developer key outside the repository) and `@verify <dir>` to re-check a package.
- **Driver**: `lume build --dwarf|-g`, `--keep-proven-checks|--critical`, `--target safetensors [--entry <fn>]`,
  `lume proof-cache`, `lume qualify --verify`, and the Wave 12 gates as commands. The help text listed these options
  before the driver implemented them.
- **Installer** (`scripts/install.src`): the Wave 11-12 binaries, their sources and `stdlib/` are installed and hashed
  in `MANIFEST.sha256`.
- `docs/certification/`: the generated TOR, TQP, RTM and dossier of the qualification run, with the public signing key.

### Fixed (Wave 13 — closure audit)
- `lsentience.src` called seven Wave 12 domain kernels with the wrong number of arguments, so `lsentience` and
  `lume_driver` no longer compiled (`[R0202]`).
- `lcaas.src` had lost `@mode bind-raw` / `bind-raw-source` (`lume adapt c --preprocess`), so `c_adapter_gate` failed;
  restored.
- Help and domain texts named `[E0300]` / `[E0301]` for `@no_alloc`; the compiler emits `[E0210]`.
- **`lcaas` effect inference was exponential in call depth**: it re-inferred the body of every callee without a
  declared effect row at every call site. `lume prove compiler/stage1/lcrypto_tls.src` took 180 s (past the driver's
  120 s budget) against 3 s in `lumec`; with a per-program memo it takes 4 s. Output is byte-identical on eight
  modules compared before and after.
- **`lcaas` certificate terms could capture a variable**: flattening `let y = (let t = v in b1) in b` moved `b` and
  the postcondition under the callee's binder `t`, so a caller parameter called `t` was captured. The verdict was
  never affected (the prover binds through environments, `06b_phase3.src` has no such rewriting), but the term in
  the certificate stated something about the wrong variable. The binder is now renamed; `cert_source_gate` and the
  `lqualify` probes `P-CAP-POS` / `P-CAP-NEG` hold the regression.
- `lcert --check-source` reads the SIMD intrinsics `simd_add4_i64` / `simd_sub4_i64` as `lcaas` lowers them, so
  `compiler/stage1/lstd.src` binds 117 of 117 obligations.

### Added
- **Compact values.** A value is one word: an integer of 63 bits and a string of at most 7 bytes live in it and never touch the heap, and `int` keeps its full 64-bit range through a 16-byte cell used only past 63 bits. A constructor without fields is one static cell, a string literal is a static cell, `at` and `chr` never allocate. A constructor costs 8 bytes plus its fields (`Cons` went from 56 to 24), a record 8 bytes plus its values with one static shape (3 fields went from 88 to 32). `match` compares one word and field access compares interned keys.
- **Direct code.** The code generator keeps the value in `%rax`, loads literals and locals straight into registers, does tagged arithmetic inline with one overflow test, and turns a comparison inside `if` into a compare-and-jump.
- **The compactor.** `mem_pack`/`mem_unpack` (LZ4 block format, bounds-checked decoder, corrupt input stops) and `arena_freeze`/`arena_thaw`: an arena is compressed page by page, its memory goes back to the OS, pointers stay valid and a frozen page returns on first touch. `LUME_ARENA_COLD=<n>` freezes an arena unused for `n` collections. `.lcaps` and `.lumb` are stored packed when that is smaller, `lume pack` and `lume unpack` work on any file.
- **`@secret fn`** and **`arena_mark_secret`:** a secret never reaches the compactor, because decompression time depends on the bytes (`[C0009]`, secret arenas stop at run time). The compactor also has no place under `@bound` (`[V0002]`).
- `tests/memory/atomic_compactor_ok.src` holds the cell sizes, the zero-allocation paths and the compactor to measured numbers.
- `tests/memory/value_matrix_ok.src` runs every operation over the boundary values of the word and pins one digest per group to the answers of the cell representation. `value_edges_ok.src` holds the cases where an earlier answer was wrong, and `freestanding_values_ok.src` runs `xs[i]`, `s[i]` and `count` on the kernel runtime in QEMU.
- **`[R0201]` covers the prefixes of the runtime** (`__rt_`, `__gc_`, `__lume_`, `__c_`, `__k_`, `__r_`, `__isr_`, `__cpu_`, `__krn_`, `__net_`), and the runtime's internal labels are `.Lrt_*`, which no Lume name can spell. A probe with one function per runtime label found 396 of 450 labels free to be replaced by a user function, silently.
- **`[L0010]`:** `lasm` rejects a symbol defined twice. It used to keep one of them, which is how a stale routine could survive a merge.
- **Native memory reclamation.** The hosted runtime now collects garbage: a non-moving mark-sweep collector with lazy sweeping that returns memory to the OS. `LUME_GC=on|off`, `LUME_GC_STRESS=<n>`, and `gc_collect()`/`gc_count()` in `use arena`. Limits are stated in `docs/38-memory-management.md`.
- **`[O0004]`:** a `resource type` value held by a `let` must be consumed on every path.
- **`[O0013]`:** a move, mutable borrow, or use that conflicts with a borrow used later is rejected. Borrows end at their last use.
- **`lume: stack overflow (recursion too deep)`, exit 12,** instead of a silent SIGSEGV. The stack limit is capped at 4 GiB.
- `tests/harness/ownership_gate.src`, `runtime_sync_gate.src` and `gc_gate.src`, also run in CI. The ownership gate also holds every fail-closed fixture and every `compiler/stage1/*_ok.src` to the same verdict from `lumec` and `lcaas`.
- **`lcaas` runs the real compiler.** It imports `lumec.src` and compiles every request in process, so the oracle can no longer accept what `lumec` rejects. Its own parser only recovers an AST from a broken program. Over the 547 programs in the repository the two now agree on every verdict and every error code; before this change they disagreed on 115.
- **`ctfail` and the runtime's own stops can be caught in process** with `__lume_try_begin()`, `__lume_try_end()` and `__lume_try_msg()`, nested up to 16 deep, which is how a compile error becomes a diagnostic instead of ending the oracle.
- **`compiler/stage1/name_flow.src`:** name resolution shared by `lumec` and `lcaas`. The oracle lists every undefined name at once, and `[R0201]` rejects a function named after a runtime routine.
- **`lume agent` resolves `use`.** A program with imports is compiled as the bundle the build would use, while analyses and spans stay on your file. A module that cannot be found is `[R0300]`, in JSON.
- **Integer overflow stops the program** (`lume: integer overflow`, exit 3) for `+`, `-` and `*`. `+%`, `-%` and `*%` wrap on request. This is what makes contract proofs over the integers hold on real machine integers.
- **`xs[i]` in native code,** on any value on the same line (`f()[0]`, `"s"[1]`, `[1, 2][0]`), for lists and strings. Past the end stops the program.
- **First-class functions:** a named function can be passed, stored and returned as a value, in a list, a record or a constructor, and closures work at any arity. A call result can be called (`mk(1)(2)`), an immediately called lambda works with no arguments, a higher-order function needs no closure elsewhere in the program, a top-level `let` can hold a function, and functions with `own` or `mut` parameters can be used as values. Before, only arities 1 and 2 were dispatched, and any other answered 0.
- **`[R0202]` covers builtins,** so `slice("abc", 1)` is rejected instead of reading a garbage register. **`[R0203]`** rejects a call to an internal routine of the runtime, such as `strlen`. **`[C0002]`** stops the build on a name with no storage, which used to read an arbitrary stack slot.
- **A program that passes `lume check` links.** A call that lowering left unresolved is rejected before code is generated: a routine from a module the program did not import (`[R0200]`, naming the `use` to add), a form of a compiler intrinsic that has no meaning, and `f[i]` on a function (`[R0204]`). These used to stop at link time.
- **`[R0205]`** rejects a call whose name is both a local and a builtin or intrinsic. `fn f(get) = get(1)` used to ignore its parameter and return 1.
- **Comparisons do not chain.** `3 > 2 > 1` compared a boolean with 1 and printed 0. It is now `[P0002]`.
- **`[R0202]` covers `Cons` and `Nil`,** in expressions and in patterns, unless the program declares its own. A `Cons(a)` arm used to match nothing, silently.
- **Comptime arithmetic reports overflow** as `[C1001]`, in `lumec` and in the oracle, including `min / -1`. It used to stop the compiler with no code.
- **`true` and `false` are values.** `print true` used to crash, and `fn f() -> bool = true` printed nothing.
- **`type Name = str`** names a base type. It used to declare an enum with a variant called `str`.
- **`[R0202]`** rejects a call with the wrong number of arguments. It found three such calls in `lcaas`, each of which read garbage from a register.
- **`[D0002]`, `[D0003]` and `[D0004]`** reject a name or a type defined twice in a bundle, which used to let one silently replace the other, and a record field given twice.
- **`[T1002]`** rejects a `match` that names variants of a declared enum, has no catch-all, and leaves one out.
- **Declared types are checked on every branch.** `-> int` is enforced on each `if` and `match` arm, where one fitting branch used to excuse another, and a typed record literal has to give every field.
- **`[L0003]`** rejects an integer literal that does not fit in 64 bits, which used to wrap.
- `tests/memory/`: `values_ok`, `list_index_ok`, `list_index_fail`, `list_index_type_fail`, `int_wrap_ok`, `type_error_fail`, `div_zero_fail`, `dyn_type_fail`, `closures_ok`, `closure_arity_fail`, `fn_values_ok`.

### Fixed
- **`exists_range` and `forall_range` ending at the top of `int`** stepped past it, wrapped, and answered with the wrong value. They now stop at the last integer of the range.
- **Strings with a NUL byte** compared as C strings: `<=` and `>=` could both hold while `==` did not, and a `match` on `"a"` took `"a" + chr(0)`. Equality, order and patterns now compare the whole string, length included.
- **Five generators emitted JSON one closing brace short:** the report of `lume economy`, the registry errors, `model_export_onnx` and the traces of the EGM and NCM engines. Each closed an object opened by an earlier piece of a concatenation with `}}`, and a literal outside an open `{` reads that pair as one brace. They now write `\}\}`.
- **`chr(n)` outside 0..255** kept the low byte. It now stops the program.
- **`bit_and`, `bit_or`, `bit_xor`, `bit_shl`, `bit_shr`, `bit_not`, `os_arg_at`, `fs_read_file`, `fs_read_dir` and `fs_path_exists` read a value of the wrong kind** as if it were the right one and answered anyway. They now stop with a type error. `xs[i]` and `at` check the kind of the value before the position, so a wrong kind reads the same whatever the index.
- **`"abc"[3]` printed nothing and went on.** `xs[i]` on a string now stops past the end, as it does on a list, and `at(s, i)` keeps its `""` for scanners.
- **`toint("-42")` was 0.** `toint` now reads a sign, and reaches the most negative integer.
- **An index or a position that is not an integer** used to read the object as if it were one. `xs[i]`, `at`, `slice`, `slicen` and `chr` now stop with a type error.
- **Value corruption through Perceus reuse:** `let b = a in let c = f(own a) in b` could observe the cell overwritten in place. Reuse now requires every call site to pass a provably unique value, and otherwise allocates.
- **Ownership holes:** moves now reach aliases, containers, parts and closures; moving out of a borrowed value is caught through aliases and match patterns; borrows can no longer escape through records, constructors or match results.
- **Heap corruption with C code:** the runtime no longer uses `brk`, which `malloc` shares. The same fix makes a Lume `.so` safe to load next to another Lume runtime.
- **`cell[T]` aliasing:** cells lived in a 240-entry ring and silently overwrote each other. Each cell is now its own heap slot, and holds any value.
- **String interpolation overflow in the seed:** an interpolated value longer than the literal wrote past its buffer.
- **`fs_read_dir` overflow:** a directory growing between the two passes overran the listing buffer. The listing is now truncated to what was counted.
- **`lcaas` nested patterns:** `Cons(a, Cons(b, t))` produced a corrupted AST and reported success. The oracle now parses nested patterns and shares the ownership analysis with `lumec`.
- **`lume fmt` corrupted source files.** Its own parser knows only part of the language: of 234 valid programs, 96 stopped compiling or changed meaning, and the file was rewritten with exit 0. A statement is now replaced only when the compiler's parser reads the same program from both texts and it holds no comment. Everything else stays as written.
- **`fn f(x: int) -> bool = x > 0` compiled to an error.** A comparison, `and`, `or` and `not` now have type `bool`, which is still accepted where an `int` is expected.
- **`{ r with a: 1 }` on a value of unknown shape lost fields.** The compiler guessed a record with that key, so `{a, b, c}` came back as `{a, b}`, or as `{a}` when it found none. The update now happens at run time and keeps every field.
- **Integer patterns past 32 bits matched the wrong value.** `4294967297 => ...` was truncated, so it matched `1`, and never matched itself.
- **A local now shadows a top-level function when called.** The call used to go to the top-level function, so `fn g(f) = f(1)` ignored its parameter whenever a function `f` existed.
- **`with handler` and `with alloc` bodies skipped lowering.** Constants, `xs[i]`, record updates, generics, closures and function values inside them read garbage or failed at link. They now go through every pass, and type checks reach handler bodies.
- **`slicen` trusted its length argument** and could read past the end of the string. The length now comes from the string.
- **`INT64_MIN / -1` and `% -1`** report `lume: integer overflow`, and division by zero reports `lume: division by zero`. Neither depends on SIGFPE any more, so the oracle survives them.
- **`[T1002]` no longer rejects a `match` whose tags are in two enums** when it covers one of them.
- **Untyped code fails closed.** These used to continue with a made-up value and now stop with a message and exit 3: a `match` with no arm for the value (was 0), a missing record field (was 0), arithmetic or `<` on a non-integer (read the object's length), a condition that is not a boolean, `toint` past 64 bits.
- **Field access on a non-record** read the value's bytes as pointers, so `x.b` on a string dereferenced its text. It now reports a missing field.
- **`print` of a tag-4 list** printed `<opaque>` after the closing bracket and crashed, on the seed path.
- **Records at compile time:** `comptime({a: 1, b: 2} == {b: 2, a: 1})` was false while the same expression is true at run time.
- **`lcaas` `result`:** a `print` the evaluator could not compute was dropped silently, and `str()` of a compound value or a record comparison could give a wrong line. A line it cannot compute now reads `<runtime>`.
- **`str()` of a list, record or constructor** returned a fragment of the value. It now gives the text `print` shows.
- **Top-level `let`** with a side effect ran at every use. It now runs once, in source order. Pure constants stay inlined.
- **String builtins given a non-string** read the wrong object. They now stop with `lume: type error: this operation needs a string`, exit 3.
- **Division by zero** died with a bare SIGFPE. It now reports `lume: division by zero or integer overflow`, exit 3.
- **`print` of a string with a NUL byte** stopped at the NUL.
- **Perceus uniqueness:** exemptions in the use count let a value reach two owners. A use now counts exactly once on each path, with no exemptions.

### Changed
- **Runtime source:** the hosted runtime moved out of two diverging copies into `compiler/stage1/runtime_core.lume`, one instruction per line.
- **Arenas no longer pin the heap.** Each is its own mapping and `arena_destroy` returns it to the OS. The `heap ceiling pinned` error is gone.
- **Perceus reuse narrowed:** the compiler's own AST passes now allocate, because the parser's output is not provably unique.
- **Bootstrap and tool builds pay for the embedded compiler:** every tool that imports `lcaas` also carries `lumec`, so building them takes longer. See `docs/PROJECT_STATE.md` for the measured cost.
- **`lume agent check` on a `.lume` Stage-0 file** used to answer `ok:true` from a garbage parse. It now reports what the self-hosted front end sees, usually `[R0300]` for `use io`. Use `lume check` for Stage-0 files.
- **Seed:** 64-byte values and a collected heap. `SEED_FREEZE.sha256` updated; output on `lumec.src` is byte-identical to the previous seed.
- `lume: out of memory (heap exhausted)` replaces the `brk failed` wording.
- **Stricter `.src` parsing (may reject code that previously compiled):** `let` requires `=`; a `let` body on the same line requires `in` or `;` (a new line still works); duplicate binders are rejected in function and lambda parameters, tuple/record `let` and patterns; `match` arms require a pattern (`=> 1` is `[P0002]`); decimal patterns are `[P0002]` in every arm position and in Stage-0; stray top-level tokens are `[P0002]`.
- **`[L0002]` for unsupported string escapes:** `\q`-style escapes no longer silently drop the backslash. `\0` is rejected natively because native strings are NUL-terminated. `\b` and `\f` now decode to the real control bytes (they previously became the letters `b` and `f`).
- **`not` precedence:** `not` binds looser than comparison and tighter than `and`, so `not 1 == 2` is `1`, in both native and Stage-0.
- **`\$` escape:** `"\${x}"` is a literal `$` in front of a hole. `${x}` itself stays an alias of the hole `{x}`.

### Added
- **List literals in `.src`:** `[]`, `[a]` and `[a, b, c]` lower to `Nil`/`Cons` chains; `count` measures a `Cons` chain.
- **Stage-0 parity:** next-line function and branch bodies parse in `data_parser.lume` (they silently evaluated to `0` before); unknown atoms are errors rather than `0`; `data_asmgen.lume` lowers `forall_range`/`exists_range` and preserves lexical shadowing for `let`, `match` and quantifier binders.
- **Gates:** `semantic_ergonomics_native_ok`, `tests/conformance/stage1/fail_closed/<code>_*.src` (each fixture must be rejected with `<code>`), and `docs/install.sh` in `scripts/check-version-coherence.sh`.

### Fixed
- **String braces:** interpolation now scans the raw token, so `\{` and `\}` can never open or close a hole (`"{\{x}"` is `{{x}`, `"{x\}"` is `{x}`), and `}}` is an escape only outside an open literal `{`, so `"{\"a\":{\"b\":1}}"` keeps both braces. This also repairs JSON constants in the toolchain that were losing a closing brace. The `[P0002]` hole diagnostic prints the `{{`/`}}` escape correctly.
- **Structural equality** (`==` on constructors, records and lists) runs in constant native stack on any shape, in all three runtimes.
- **`./lume` fresh-clone bootstrap** reports compiler errors and stops instead of exiting silently with an empty `lume_driver.s`.
- **Stale binaries after a compiler change:** the `lume build` and `lume test` caches are keyed on the `lumec`, `lasm` and `ltest` binary hashes as well as the source, so an upgraded compiler can no longer return a binary built by the previous one.
- **Protected builds are never served from the binary cache,** so `--profile=release` always emits its `.lsym` sidecar.
- **`.gitattributes`:** restored the Linguist and binary rules alongside the repo-wide LF default. **`docs/install.sh`** defaults to `v1.1.0`.

## [1.1.0] - 2026-11-08

### Added
- **Sovereign Cyber-Physical Unified Field & Subsea Engine (`lume unified-field` / `lume ufe` / `lume subsea` in `compiler/stage1/gfx.src`, `77/77` proofs, `15/15` tests), 2nd-Order Dynamical Transition Engine, Singularity Boundary $\Omega$ & Bayesian SPC / PAVA (`lume singularity` / `lume ote` / `lume transition-engine` in `compiler/stage1/lchameleon.src`, `68/68` proofs, `12/12` tests), and NetSentinel IEC 62443, Conduite HA/GOOSE/Storm & Omega-Mesh P2P (`lume net-sentinel` / `lume iec62443` / `lume conduite` / `lume omega-mesh` in `compiler/stage1/net.src`, `68/68` proofs, `27/27` tests):**
  - **Unified Field & Subsea Engine (`std.gfx`):** 7-DOF singularity-free Damped Least-Squares (`ufe_dls_lambda_sq_milli`, `ufe_dls_safe_denom_milli`), 3D Harmonic Laplace Red-Black SOR solver & maximum principle (`ufe_laplace_sor_step_milli`, `ufe_harmonic_maximum_principle_law`), GNRON swirl attenuation (`ufe_gnron_swirl_scale_milli`), link-capsule self-collision (`ufe_self_collision_capsule_ok`), hardware IEEE-754 finite register guard (`ufe_ieee754_f32_finite_guard`), dual-state actuator EKF with $5\sigma$ Mahalanobis gate + Joseph covariance positivity + valve stiction + RUL (`ufe_ekf_mahalanobis_5sigma_ok`, `ufe_ekf_joseph_cov_pos_milli`, `ufe_actuator_stiction_detect`, `ufe_actuator_rul_hours`), multi-robot swarm separation (`ufe_swarm_separation_ok`), IAPWS-IF97 steam regions & wet-steam guard + Carnot bound (`ufe_if97_region_select`, `ufe_turbine_wet_steam_guard`, `ufe_carnot_efficiency_bound_ok`), deterministic 1 kHz `LatencyMonitor` (`ufe_latency_shedder_step`), Subsea Catenary & API RP 1111 / DNV-OS-F101 stress (`subsea_catenary_top_tension_n`, `subsea_catenary_tdp_bend_ok`, `subsea_combined_longitudinal_stress_ok`), Free-Span VIV & Palmgren-Miner fatigue (`subsea_viv_screening_ok`, `subsea_miner_fatigue_safe_ok`), Offshore Heavy-Lift DAF floor (`marine_dnv_daf_floor_milli`, `marine_heavy_lift_feasible_ok`), Hyperbaric Bühlmann ZH-L16C decompression (`subsea_hyperbaric_decompression_safe_ok`), Wait & Weight Well-Kill (`subsea_well_kill_icp_kpa`, `subsea_well_kill_mud_sg_milli`), and ASME B31G corroded pipeline burst guard (`subsea_b31g_corroded_pipe_safe_ok`).
  - **Singularity Transition Engine & Bayesian SPC / PAVA (`lchameleon.src`):** Underdamped ($0 < \zeta < 1$) and critically/overdamped ($1 \le \zeta \le 100$ via $t_{80}/t_{20}$ ratio) step identification & quantitative $\zeta$ estimator (`ote_select_damping_regime`, `ote_estimate_zeta_milli`), Operational Power Triangle ($S, P, Q, \cos\Phi$) & phase coherence (`ote_power_factor_milli`, `ote_reactive_waste_ratio_milli`, `ote_phase_coherence_ok`), Singularity Boundary $\Omega$ ($\tau_{\max} = T_m/4$, `ote_singularity_tau_max_ms`, `ote_omega_boundary_crossed`, `ote_singularity_margin_zone`), Nyquist guard (`ote_nyquist_status_code`), cascade bandwidth decoupling (`ote_cascade_bandwidth_decoupled_ok`), quantitative gain retuning (`ote_retune_kp_scale_milli`), 9 normative prescriptions ordered by physical leverage (`ote_diagnose_primary_code`), Bayesian Beta-Binomial conjugate SPC (`spc_beta_binomial_posterior_num`), Page's tabular upper CUSUM (`spc_cusum_upper_step_milli`), CPM total float (`ops_cpm_total_float_hours`), and $k$-anonymous monotonic PAVA (`analytics_k_anonymity_release_ok`, `analytics_pava_monotonic_pair_hi`).
  - **NetSentinel IEC 62443, Conduite & Omega-Mesh P2P (`std.net`):** Purdue Model (`L0..L4`) & DMZ (`L3.5`) conduit isolation guard (`iec62443_purdue_conduit_ok`), OT firewall policy audit (`netsentinel_fw_policy_audit_ok`), structural read-only DCS guard (`ot_readonly_dcs_guard`), tri-state quality (`ot_tristate_quality_code`), finite `1e12` sentinel (`ot_finite_sentinel_clamp`), Conduite admin timeout, HA failover parity, severity escalation, IEC 61850 GOOSE state transition, posture traffic confirmation & broadcast storm mitigation (`conduit_admin_timeout_ok`, `conduit_ha_failover_parity_ok`, `conduit_severity_escalate_rank`, `ot_goose_state_transition_code`, `netsentinel_posture_traffic_confirmed`, `netsentinel_broadcast_storm_code`), and Omega-Mesh P2P frame bounds, atomic NAT dual-bucket rate deduction, Kademlia DHT healing rank, Raft quorum & log backtrack, TOFU verification & channel mux quota (`mesh_frame_bounds_ok`, `mesh_atomic_dual_rate_deduct`, `mesh_dht_healing_rank`, `mesh_raft_quorum_ok`, `mesh_raft_backtrack_index`, `mesh_tofu_verify_code`, `mesh_channel_mux_quota_ok`).
- **Universal Chameleon Polyglot Interop Engine, Wave 4 Zero-Limitation Tensor/Quire/Assimilator & Waves 5–10 `LumePuter`/`LumePU` Weight-Compiled RV32IM_Zba/VX NPU, Trap/CSR & In-Weights `lcert` Verifier, Octagon/Farkas/Bit-Shift/Horner-Bernstein/Inductive-Graph/AST-Quadratic Prover, Incremental Cache v2, `#334` FFI Callback Arena Epoch Guard, `#407` Fuzzy Symbol/Arity Repair, Deep SSA/Chaitin RegAlloc/AVX2-VEX & AVX-512-EVEX Hardware SIMD, Automated OS/Socket/CUDA + Real Linux Kernel `io_uring` Syscalls, Industrial C Header Preprocessor/Auto-Parser, Structural Compiler Pass Self-Evolution Engine & Critical Production-Assurance Suite (`compiler/stage1/lchameleon.src`, `200/200` proven obligations, `19/19` unit tests including Singularity $\Omega$, Bayesian SPC/PAVA, Wave 4, Wave 5, Wave 6, Wave 7, Wave 8, Wave 9 & Wave 10 across `17` modules & `112` autonomous domains `#0..#111`, `Lume Verified ✓`):**
  - Native self-hosted polyglot bridge (`lume chameleon [eco]`, `lume camaleao`, `lume polyglot`, `lume ffi-bridge`, `lume adapt <c|c-raw|rust|python|js|go|java|dotnet|sql|openapi> [file]`, `lume adapt c --preprocess <header.h>`, and `lume morph <file>`) across 9 verified ecosystems (`c_abi`, `rust_cdylib`, `python_capi` with DLPack zero-copy tensors, `node_napi_wasm`, `go_cshared`, `java_jni`, `dotnet_pinvoke`, `sql_relational`, and `openapi_rpc`) enforcing Principle P30 and `[I0003]` fail-closed `QF_LIA` boundary contracts (`unverified[T] -> verified[T]` under capability `/ {ffi}`).
  - **Wave 4 Zero-Limitation Tensor/Quire, `QF_FP_Interval` & Autonomous Ecosystem Assimilator (`lchameleon.src` & `lsentience.src`):** Added `fp_bf16_is_finite_ok`, `fp_fp16_is_finite_ok` (`fp_bf16_nan_inf_rejection_law`), `fp_quire_exact_dot_accum` (`fp_quire_associativity_law`), `fp_interval_add_lo`/`fp_interval_add_hi` (`fp_interval_soundness_enclosure_law`), `fp_tensor_core_mma_m16n8k16_waves` & `fp_flash_attention_o1_sram_tiles` (PTX/SPIR-V GPU Tensor Cores), `pkg_assimilate_purity_gate_ok` (`pkg_assimilate_supply_chain_backdoor_rejected_law`), `pkg_omni_stdlib_btree_split_mid`, and `pkg_omni_stdlib_mvcc_visibility_ok` (`pkg_mvcc_uncommitted_invisible_law`).
  - **Wave 5 `LumePuter` & `LumePU` Weight-Compiled `RV32IM_Zba` + Bignum + Vector/Matrix NPU (`VDOT`/`SMAQA`/`VX VMAT`) & Zero-Drift Gated-DeltaNet RAM Engine (`lchameleon.src`, `lsentience.src`, `ltarget.src` `--target lumeputer-rv32im-weights`, and 17 integrated modules):** Added `lumeputer_swiglu_exact_relu_unit`, `lumeputer_ballast_rmsnorm_guard_ok`, `lumeputer_deltanet_ram_step_exact`, `lumeputer_rv32im_pc_step`, `lumeputer_bmac_digit_file_step`, `lumepu_vdot_int8_int4_mac`, `lumepu_vx_vmat_row_mac_exact`, and `lumeputer_compile_rv32_vx_to_weights_layers`, plus 112-domain 24/7 autonomous self-evolution (`#0..#111` in `lume_autonomous_24x7_evolver.src`).
  - **Wave 6 `LumePuter` Recursive Stack `.lweights` Compiler, Relational Octagon/Interval Loop Prover & Incremental Interface Cache v2 (`lchameleon.src` & `lsentience.src`):** Added `lumeputer_stack_push_frame_sp`, `lumeputer_compile_src_bundle_lweights`, `prover_octagon_transitive_upper`, `prover_loop_ranking_steps_remaining`, `incremental_module_iface_digest`, and `incremental_can_reuse_downstream_mod`.
  - **Wave 7 `LumePuter` Trap/CSR (`ecall`/`mret`) & In-Weights `lcert` Proof Certificate Verifier, `G5_PROVER_THEORIES v2` Farkas Lemma Linear Dual Certificate & Exact Bit-Shift (`shl`) Linear Bounds, `#334` Fail-Closed FFI Callback Arena Epoch Guard & `#407` AI-First Fuzzy Symbol/Arity Repair (`Section 1o` in `lchameleon.src`, `ltarget.src`, `lsentience.src`, `lstd.src`, `stdlib/std.lume`):**
    1. **Front 7A — `LumePuter` Trap/CSR (`ecall`/`mret`) & In-Weights `lcert` Proof Certificate Verifier:** `lumeputer_ecall_save_mepc`, `lumeputer_mret_restore_pc`, `lumeputer_ecall_mret_roundtrip_law`, `lumeputer_inweights_lcert_check`, and `lumeputer_inweights_lcert_soundness_law`.
    2. **Front 7B — `G5_PROVER_THEORIES v2` — Farkas Lemma Linear Dual Certificate & Exact Bit-Shift (`shl`) Linear Bounds:** `prover_farkas_dual_rhs_sum`, `prover_farkas_unsat_witness_ok`, `prover_farkas_contradiction_soundness_law`, `prover_bitshift_shl_exact_bound`, and `prover_bitshift_shl_monotonic_law`.
    3. **Front 7C — `#334` Fail-Closed FFI Callback Arena Epoch Guard & `#407` AI-First Fuzzy Symbol/Arity Repair:** `ffi_callback_arena_epoch_safe`, `ffi_callback_stale_epoch_rejected_law`, `diag_fuzzy_repair_distance_score`, `diag_fuzzy_repair_suggest_ok`, and `diag_fuzzy_exact_match_zero_score_law`.
  - **Wave 8 Industrial-Scale SSA/Register/AVX-512 Optimizer, Automated OS/Socket/CUDA `io_uring` FFI Bridge, Non-Linear Horner/Inductive Graph Prover & Structural Compiler Pass Self-Evolution (`lchameleon.src`, `lsentience.src`, `lstd.src`, `stdlib/std.lume`, and 108-Domain Evolver `#0..#107`):**
    1. **Front 8A — Deep SSA, Chaitin Register Allocation, Interprocedural Inlining & AVX-512 Auto-Vectorizer (`#100` `SSA_Chaitin_RegAlloc_Interprocedural_Inline_AVX512`):** `ssa_chaitin_register_spill_cost`, `ssa_zero_spill_when_k_colorable_law`, `ssa_interprocedural_inline_gain`, `ssa_inline_nonnegative_gain_law`, `avx512_autovec_loop_speedup_lanes`, and `avx512_vectorized_strictly_faster_law`.
    2. **Front 8B — Automated Native OS/Socket/CUDA FFI Bindings & Zero-Copy `io_uring` Kernel I/O Bridge (`#101` `Automated_OS_POSIX_CUDA_FFI_ZeroCopy_IoUring_Bridge`):** `ffi_auto_header_abi_layout_ok`, `ffi_auto_abi_size_mismatch_rejected_law`, `io_uring_zero_copy_ring_submit`, and `io_uring_backpressure_no_overflow_law`.
    3. **Front 8C — Non-Linear Polynomial Horner/Bernstein Envelope & Inductive Graph DAG Rank Prover (`#102` `NonLinear_Horner_Bernstein_Inductive_Graph_Prover`):** `prover_nonlinear_horner_lower_bound`, `prover_nonlinear_horner_monotonic_law`, `prover_inductive_graph_dag_rank_ok`, and `prover_inductive_cycle_rejected_law`.
    4. **Front 8D — Structural Compiler Pass & Prover Rule Self-Evolution Gate (`#103` `Structural_Compiler_Pass_EGraph_WCET_Self_Evolver`):** `compiler_pass_evolve_verified_promote` and `compiler_pass_unverified_or_slower_rejected_law`.
  - **Wave 9 Real Hardware VEX/EVEX SIMD Codegen, Linux Kernel `io_uring` Syscalls (`425..427`), Native AST `x * x` Quadratic Horner Square-Completion Prover & Industrial C Header Preprocessor/Auto-Parser (`lasm.src`, `runtime_core.lume`, `06b_phase3.src`, `lcaas.src`, `lchameleon.src`, `lsentience.src`, `lume_driver.src`, and 108-Domain Evolver `#0..#107`):**
    1. **Front 9A — Real x86-64 VEX (`AVX2` `%ymm0..%ymm15`) & EVEX (`AVX-512` `%zmm0..%zmm15`) Machine-Code Encoding (`#104`):** Hardware VEX (`0xC4`/`0xC5`) and EVEX (`0x62`) encoder in `lasm.src` + hardware SIMD intrinsics (`simd_add4_i64`, `simd_sub4_i64`, `simd_xor4_i64`, `vex_simd_hardware_add4_sum`).
    2. **Front 9B — Real Linux Kernel `io_uring` Syscalls (`#105`):** Direct kernel syscall wrappers (`os_io_uring_setup` = 425, `os_io_uring_enter` = 426, `os_io_uring_register` = 427) and `io_uring_kernel_syscall_sqe_batch_safe`.
    3. **Front 9C — Native AST `x * x` Quadratic Horner Square-Completion Prover (`#106`):** AST-level quadratic square-completion in `06b_phase3.src` and `lcaas.src` (`ast_native_horner_quadratic_eval`, `ast_native_quadratic_square_completion_law`).
    4. **Front 9D — Industrial C Header Preprocessor & Auto-Parser (`#107`):** Macro/comment/typedef stripping in `lume adapt c --preprocess <header.h>` and `lume adapt c-raw <header.h>` (`c_header_preprocessor_macro_strip_ok`).
  - **Wave 10 Critical Production-Assurance & Independent Verification Suite (`lasm_gate.src`, `claude_audit_gate.src`, `lasm.src`, `lchameleon.src`, `lstd.src`, `stdlib/std.lume`, `lsentience.src`, and 112-Domain Evolver `#0..#111`):**
    1. **Front 10A — Byte-for-Byte Differential Assembler Oracle vs GNU `/usr/bin/as` (`#108` `LASM_Differential_Assembler_Oracle`):** Differential verification of `lasm` scalar x86-64, AVX2 VEX (`0xC5`/`0xC4`), and AVX-512 EVEX (`0x62` compressed `disp8*N` & `disp32`) machine-code bytes against GNU `/usr/bin/as` + `objcopy -O binary` (`lasm_vs_gnu_as_differential_byte_eq`, `lasm_differential_Mismatch_rejected_law`).
    2. **Front 10B — Adversarial False-Theorem Prover Soundness Fuzzer (`#109` `Adversarial_Prover_False_Theorem_Fuzzer`):** Deterministic PRNG & 25+ adversarial false-theorem families across `QF_LIA`, negative modulo, bit-shifts, wrapping `+%`/`-%`/`*%`, non-linear `x*x`, and shadowed quantifiers under `let`, proving 0 false positives accepted across `lumec` and `lcaas` (`prover_adversarial_false_theorem_rejected`, `prover_unsound_acceptance_rejected_law`).
    3. **Front 10C — Active Semantic Gate Mutation-Kill Verifier (`#110` `Gate_Mutation_Testing_Kill_Verifier`):** Active mutation-testing harness injecting contract, ownership, `@secret`, `/ pure`, SIMD register, C header `void*`, and ISO boot-sector mutants and verifying a 100% mutation kill ratio (`mutation_testing_kill_ratio_verified`, `mutation_surviving_mutant_rejected_law`).
    4. **Front 10D — David A. Wheeler Diverse Double-Compilation (`#111` `Wheeler_Diverse_Double_Compilation_DDC`):** Verifies that the independent C11 `lume0` bootstrap chain (`GCC -> lume0 -> stage1 -> stage2`) produces a bit-for-bit identical compiler binary to the self-hosted `lumec -> stage3` chain (`ddc_diverse_double_compilation_bit_identical`, `ddc_bootstrap_divergence_rejected_law`).
- **Clean Generic Win64 Native GUI Backend & Declarative `@ui-layout` Lowering (`--target x86_64-windows-gui` in `compiler/stage1/ltarget.src` & `compiler/stage1/gui.src`):**
  - Emits 33,792-byte native PE32+ GUI (`Subsystem 2`) with zero hardcoded Notepad++ strings, `hMenu=0` (`wgui_rsp_imm(72, 0)`), `Segoe UI -12` font (`4220992`), `1400x780` window (`1366px` full-width bottom console & status bar), wide buttons (`116px-142px`), and 4 resizable/scrollable `WS_CLIPSIBLINGS | WS_THICKFRAME | WS_HSCROLL | WS_VSCROLL` panes (`1412694337` / `0x54340141` with `LBS_NOTIFY | LBS_HASSTRINGS` mouse selection and `1412698308` / `0x543410C4` multiline Edit panes) with `LB_SETHORIZONTALEXTENT = 680`, 14-line scrollable telemetry log, and declarative `lume ui-layout` / `@ui-layout` split-pane geometry conservation (`ui_split_conservation_law`).
- **Formally Verified Generic Collection Invariants & Wave 10 Self-Evolution Commands (`vec.src`, `decimal.src`, `stdlib/std.lume`, `lsentience.src`):**
  - Added machine-checked `QF_LIA` collection and numeric helpers (`vec_clamp_index`, `vec_checked_slice_len`, `map_checked_slot`, and `decimal_clamp`) alongside Wave 10 self-evolution commands (`lume daemon-triad`, `lume hot-evolve`, and `lume live-cockpit`).
- **Hardened String Interpolation & $O(1)$ Plain-Chunk Scanner (`02_parser.src`, `lcaas.src`, `lfmt.src`, `compiler/stage1/win64_gui_and_interp_regression_ok.src`, `8/8` tests):**
  - Rejects `;`, `'`, `#`, `$`, `@`, and `` ` `` in `isbadholech`, rejects JS blocks (`return `, `var `, `const `, `function`, `if(`, `for(`, `while(`) in `isjsblock`, treats `/ {ffi}` effect annotations inside strings as literal `{`, supports format specifiers (`{x:04x}`), and scans plain string chunks via `strplainchunk`/`cs_strplainchunk` in $O(1)$ without per-character `Cons` heap pressure.
- **Expanded `lume self-prove` & Red Team Round 3 (`compiler/stage1/lume_driver.src`, `tests/harness/claude_audit_gate.src`):**
  - `LumeCompiler-Embedded-OmniProof-v3` expanded to `15` Sovereign Proof Batteries (`700` formal obligations, `+287` across Waves 1–10, `162` unit tests, `99` verified manifest files, `112` autonomous evolution domains `#0..#111`, `17` `LumePuter`/`LumePU` integrated modules) and Round 3 + Waves 4–10 verification (`win64_gui_and_interp_regression_ok.src` + `lchameleon.src`) in `tests/harness/claude_audit_gate.src`.
- **Sovereign Local LLM Hybrid Router & Liquid Audio Voice Engine (`compiler/stage1/lume_llm_core.src`, `7/7` tests, `QF_LIA` proven):**
  - Native 1.58-bit Ternary (`{-1, 0, +1}`) matrix-vector inference (`llm_ternary_matvec_dot`, `llm_bonsai_1bit_profile`), zero-copy MoE SSD page-cache expert streaming (`llm_moe_ssd_bandwidth_audit`, flagging `12.6 GB/tok` bandwidth traps on 8 GB edge nodes), deterministic `QF_LIA` Financial Scraping Guard (`llm_verify_scraped_offer`, rejecting `Q3` comma-shift price corruption and unavailable items), and Liquid AI `LFM3-Audio-2B` (`LiquidCodec` 12 tokens/80 ms @ 24 kHz, 50 ms TTFT, `pt-BR` ASR/TTS prompt locking, `<|mixed_start|>` spoken `<tool_call>` dispatch).
- **COSMIC 1.11 Wayland Compositor & Reactive Desktop (`compiler/stage1/gui.src`, `compiler/stage1/los.src`, `9/9` + `11/11` tests):**
  - Native Wayland binary wire protocol (`wl_display`, `wl_registry`, `xdg_wm_base`, `xdg_surface`, `xdg_toplevel`), `COSMIC 1.11` Iced-inspired Elm `Model -> Message -> update -> view` reactive compositor (`cosmic_desktop_session_loopback`), multi-monitor auto-tiling layout solver (`cosmic_tile_windows`), and `lume-os` desktop session orchestration.
- **Sovereign Forensics, OmniRoute & OpenIDEA Engines (`compiler/stage1/lume_forensics_engine.src`, `compiler/stage1/lume_omniroute_engine.src`, `compiler/stage1/lume_openidea_engine.src`):**
  - Zero-Breach spyware forensics (`Pegasus`/`Predator`/`Candiru` iOS Shutdown.log, DataUsage.sqlite, and Android APK package/certificate hunting with `QF_LIA` risk proofs), resilience-scored LLM API gateway routing (`OmniRoute` circuit-breaker + token-bucket + fallback routing), and multi-agent literature-grounded scientific hypothesis synthesis (`OpenIDEA`).
- **Official GitHub Packages OCI Container Distribution (`ghcr.io/omegasoftdll/lume`) & Cross-Platform Installers (`install.sh`, `install.ps1`):**
  - Published verified OCI packages (`ghcr.io/omegasoftdll/lume:1.1.0`, `ghcr.io/omegasoftdll/lume:1.0.0`, `ghcr.io/omegasoftdll/lume:latest`) linked to `OmegaSoftDLL/lume` alongside all 6 platform `.tar.gz` archives (`linux-x86_64`, `linux-aarch64`, `linux-riscv64`, `macos-aarch64`, `macos-x86_64`, `windows-x86_64`), raw bootstrap binaries (`lumec-linux-x86_64`, `lasm-linux-x86_64`, `lume0-linux-x86_64`, `lume0-windows-x86_64.exe`), `install.sh`, `install.ps1`, and `SHA256SUMS`.

### Fixed
- **4-Axis Claude Opus 5.5 (`claude-fable-5-1`) Bit-by-Bit Security, Soundness & Verification Audit (`docs/CLAUDE_OPUS_AUDIT.md`, `9a846d3`..`abcc4fe`):**
  - **Axis 1 (Stage-0 C11 Seed `bootstrap/lume0/`):** Replaced dynamic `alloca()` stack allocations with checked heap allocations in `main.c`, added bounds checks to `asmgen.c`, `elf.c`, `interp.c`, `lexer.c`, `parser.c`, and `resolve.c`, and hardened `lbe.c` cryptographic helpers.
  - **Axis 2 (Stage-1 Self-Hosted Compiler `compiler/stage1/lume/01..07` & `lasm.src`):** Enforced `mmap` return check (`jb alloc_oom` -> `exit(137)`) in `05_codegen.src` and `data_asmgen.lume`, eliminated command injection in `07_driver.src` (`lumec_quote_sh`), bounded lexer/parser recursion depth (`[P0099]`), enforced strict `QF_LIA` division-by-constant semantics in `06b_phase3.src`, and hardened `lasm.src` against negative alignment arguments.
  - **Axis 3 (Proof Kernel `lcert.src`, `lcaas.src`, `levolve.src`, `lprotect.src`, `formal/lean/LumeCore.lean`):** Eliminated vacuous certificate acceptance (`cert_has_obligations`, `ev_proofs_ok` requiring `"obligations_total":0` only when no obligations exist), enforced mandatory Ed25519 signature checks (`lc_ed25519_verify`), replaced constant seeds in `lprotect.src` with entropy-mixed `lp_prng_seed`, and proved `eval_binop_add_comm`, `progress_pure_expr`, and `preservation_val` in `formal/lean/LumeCore.lean` with zero `sorry`/`admit`.
  - **Axis 4 (Standard Library & Domain Engines):** Hardened path traversal checks in `fs.src` (`fs_is_safe_relpath`), `EAGAIN`/`EINTR` socket loops and TLS 1.3 constant-time tag comparison (`tls13_ct_eq`) in `net.src`, overflow-checked tensor element counts (`tensor_safe_numel`) in `tensor.src` and `nn.src`, SQL identifier sanitization in `db.src`, and 128-bit intermediate multiplication (`dec_CheckedMul`) in `decimal.src`.

## [1.0.0] - 2026-11-05

### Added
- **Official `v1.0.0` Production Release (`Edition 2026 — 10/10`):**
  - 6-platform official release tarballs (`linux-x86_64`, `linux-aarch64`, `linux-riscv64`, `macos-aarch64`, `macos-x86_64`, `windows-x86_64`) with native Apple Silicon Mach-O 64 (`aarch64-macos-macho`) and Intel macOS Mach-O 64 (`x86_64-macos-macho`) `lume-target-check` / `lume-target-trap` binaries.
  - **27Universal Compilation Targets (`compiler/stage1/ltarget.src`, `16/16` tests):** Added `qasm3-quantum`, `qir-llvm`, `quil-rigetti`, `iqm-json`, `stim-qec`, and `dna-quaternary`, plus native `lume quantum-nexus` (`compiler/stage1/lume_quantum_nexus_engine.src`, `15/15` tests, `13/13` `QF_LIA` proofs) with stabilizer QEC, QAOA/VQE, Clifford+T ZX-calculus synthesis, and neutral-atom FPQA AOD routing.
  - **Scalar Replacement of Aggregates (`SRA`) & Zero-Allocation Fast Paths (`compiler/stage1/lume/05_codegen.src`):** Stack-slot field promotion for non-escaping records (`mk_pair`), inlined 16-byte string equality (`s_eq`), `[-4096..4096]` static small-int table, and $O(1)$ dynamic string builder (`compiler/stage1/bytes.src`).
  - **waves 1–10 Line-by-Line Engineering Audits, Fixes & Upgrades (`docs/WAVE_01_AUDIT.md` .. `docs/WAVE_10_AUDIT.md`):**
  - **Wave 1 (`docs/WAVE_01_AUDIT.md`, `543dac7`):** Full line-by-line audit and live execution proof across all 7 Wave 1 subsystems plus full non-mock implementation of `compiler/stage1/lume_crypto_blockchain_engine.src` (`9/9` tests passing, `8/8` `QF_LIA` obligations proven by `lcert`).
  - **Wave 2 (`docs/WAVE_02_AUDIT.md`, `8ae6618`):** Full line-by-line audit and live execution proof across `capsule.src` (`2/2`), `capsule_ok.src` (`5/5`), `arena_ok.src` (`8/8`), `lume build/run --memory`, `small_ints` cache, self-tail-call lowering (`100,000` depth in $O(1)$ stack), and `[E0200]` rejection of `__lume_arena_new` in `/ pure`.
  - **Wave 3 (`docs/WAVE_03_AUDIT.md`, `af4a532`):** Full line-by-line audit and fix in `compiler/stage1/lprotect.src` (`lp_scan_lsym` and `lp_collect_ufns` stopping at `alloc:` and `_start:` so runtime labels like `alloc_done:` are not obfuscated during `lume build --protect standard --lsym`), verified end-to-end with `lume symbolize` and `scripts/llm_gen_eval.src` (`124/250` tokens, `100%` proof coverage).
  - **Wave 4 (`docs/WAVE_04_AUDIT.md`, `8835f9c`):** Full line-by-line audit across `scripts/amalgamate.src` (`1/1`), `scripts/zero_c.src` (`15/15`), `comptime embed("path")` (`[E0200]`/`[C0271]`), `comptime table_schema(RecordType)` (`[D0273]`), `compiler/stage1/p35_ok.src` (`6/6`), and `compiler/stage1/lprotect.src` (`[W0002]` `2/2`), plus upgrade of `wasm_sandbox_verify` in `compiler/stage1/ltarget.src` (`11/11`) to decode binary WebAssembly Section 2 (Import Section) and Section 5 (Memory Section `1..16` pages) via ULEB128 (`[I0275]`).
  - **Wave 5 (`docs/WAVE_05_AUDIT.md`, `2f4737d`):** Full line-by-line audit across `async_rt.src` (`6/6`), `db.src` (`8/8`), `nn.src` (`11/11`), `net.src` (`7/7`), `gui.src` (`6/6`), `media.src` (`5/5`), `levidence.src` (`7/7`), `scripts/install.src` (`5/5`), `acceptance/matrix_assertions.src` (`14/14`), `scripts/docs_ci.src` (`17/17`), and `track_l_domains_ok.src` (`0 diff`), plus fixes in `scripts/docs_ci.src` (`fs_mkdir("build")` before writing `"build/docs-ci-empty-required"`) and `compiler/stage1/ltest.src` (single-evaluation test harness accumulating pass counts in `hw_scratch_addr() + 4096` instead of evaluating each `test_*()` function 3 times).
  - **Wave 6 (`docs/WAVE_06_AUDIT.md`, `e055fab`):** Full line-by-line audit and upgrades across `compiler/stage1/net.src` (`7/7`, binary RFC 8446 `ClientHello`/`ServerHello` + client-side AEAD socket verification), `compiler/stage1/gui.src` (`6/6`, binary X11 Core Wire Protocol `ConnectionSetup`/`CreateWindow`/`MapWindow`/`Expose`/`ButtonPress` + WASM DOM reconciler), `compiler/stage1/interop.src` (`6/6`), `compiler/stage1/db.src` (`8/8`, FIPS 180-4 SHA-256 `SNAP_SHA256` snapshot header + tamper rejection), `compiler/stage1/los.src` (`7/7`), `acceptance/matrix_assertions.src` (`14/14`), short-circuit `and`/`or`, and `compiler/stage1/lcaas.src` (`lume agent skeleton` `param_count` + `body_sha256` and `lume agent cegis` candidate search + counterexample pruning).
  - **Wave 7 (`docs/WAVE_07_AUDIT.md`, `c1de3cf`):** Full line-by-line audit and upgrades across `compiler/stage1/map.src` (`3/3`), `compiler/stage1/capsule.src` (`2/2`) & `capsule_ok.src` (`5/5`), `compiler/stage1/lprotect.src` (`2/2` + `lume build --protect max`), `compiler/stage1/ltarget.src` (`11/11`, `mir_compile_or_lower`, `mir_build_ssa_text`, and full PKZIP Local/Central-Directory/EOCD `pkg_zip_wrap`), `>6` parameter stack spilling + inline braced `match x { ... }`, and `compiler/stage1/lcaas.src` (`cs_skip_indented_lines` for multi-line `lume patch-fn`, `lume trace`, and `lume diff-semver`).
  - **Wave 8 (`docs/WAVE_08_AUDIT.md`, `68cc450`):** Full line-by-line audit and upgrades across `compiler/stage1/lgenesis.src` (`4/4`, domain-parameterized SQL/GUI + E-Capsule V2 sealing), `compiler/stage1/lcaas.src` (generalized constant/symbolic bound extraction `cs_extract_ens_bound` + column-0 `= <rhs>` flattening for `lume heal`, multi-parameter symbolic binding `cs_equiv_bind_ps` + superoptimization telemetry for `lume equiv`, and input-driven SQL/Python/C identifier extraction `cs_morph_ident_after` for `lume morph`), and `compiler/stage1/ltarget.src` (`11/11`, dynamic user kernel compilation + 3-way GPU/FPGA output parsing for `lume neural-kernel`).
  - **Wave 9 (`docs/WAVE_09_AUDIT.md`, `e5685a4`):** Full line-by-line audit, bug fix, and upgrades across `compiler/stage1/lsentience.src` (`21/21` tests: fixed missing `dl_dw` field in `deq_infinite_forward_and_grad`, added 2-qubit gate matrix simulator `qsim_h_q0`/`qsim_cx_01`/`qsim_cz_01`/`qsim_grover_diffuse`, added large-input prefix rewriting in `morph_egraph_saturate`, and wired `hdc_bundle3` + input-parameterized `cosmic-tmr`/`chronos`) and `compiler/stage1/ltarget.src` (`11/11` tests: real `lumb`-bytecode-to-DNA codon encoder `tg_dna_encode_bytes` for `--target dna-quaternary`).
  - **Wave 10 (`docs/WAVE_10_AUDIT.md`, `40a9716`):** Full line-by-line audit, fixes, and upgrades across all 14 Wave 10 capabilities (`compiler/stage1/lsentience.src` `31/31` tests) and all 5 synthesized Lume modules (`lume_crypto_blockchain_engine.src` `9/9`, `lume_sensory_cortex.src` `4/4`, `lume_universal_file_indexer.src` `4/4`, `lume_interface_portal.src` `2/2`, `staged_self_build.src` `4/4`, all 5 proven via `lume prove`): binary 44-byte RIFF/WAVE 16-bit 22050 Hz PCM audio synthesis (`mm_synthesize_lume_wav`), sanctuary full-source preservation (`sanctuary_resolve_full_src`), ELF64/PE64 header parsing + 2048-byte `.text` opcode disassembly (`rev_parse_headers`, `rev_scan_opcodes`), PCM `RMS`/`ZCR` & formant distance in `lume sensory-cortex`, and live directory enumeration + 16-format magic-byte classification + 128-bit HDC recall in `lume file-indexer`.
  - **Built-In Human & AI Programmer's Manual (`compiler/stage1/lmanual.src`, `docs/LUME_MANUAL_PT_BR.md`, `docs/LUME_MANUAL_EN.md`):** Added 10-chapter bilingual (**Portuguese `pt-BR`** and **English `en`**) internal programmer's manual and interactive help (`lume manual [--pt|--json|--export <file.md>] [chapter]`, `lume help [chapter]`, `3/3` unit tests passing in `compiler/stage1/lmanual.src`).
- **Waves 2–6 native consolidation (`v0.3.0-alpha.2` through `v0.3.0-alpha.6`, #433):**
  - **Wave 2 (Memory, Arenas, E-Capsules & Runtime Telemetry — #404, #432, #436, #450–#456):** Added `compiler/stage1/capsule.src` (`use std.capsule`, tamper-evident e-capsules with `capsule_seal`/`capsule_verify`/`capsule_open`) and `compiler/stage1/arena.src` (`use std.arena`, scoped bump arenas `arena_new`/`arena_enter`/`arena_leave`/`arena_reset`/`arena_destroy`, `__lume_heap_stats`, `LUME_HEAP_CAP` fail-closed diagnostics), rejected `__lume_arena_new`/`__lume_arena_alloc` inside `/ pure` functions with `[E0200]`, added `lume build --memory` and `lume run --memory` (`os_self_maxrss_kb`, `os_last_child_maxrss_kb`), pre-allocated small integer cache `[-1024..1024]`, and lowered self-tail-recursive functions to constant-stack `jmp`.
  - **Wave 3 (Compiler-as-Oracle, `lume symbolize`, Native `llm_gen_eval` & Hardware Oracle Equivalence):** Added `lume symbolize <file.lsym> <addr>` (`lsym_symbolize` in `lprotect.src`) resolving crash instruction pointers and `E#N` trap codes against `.lsym` sidecars, wired `scripts/llm_gen_eval.src` and `lume symbolize` into `nt_wave3_gates` (`bootstrap/lume0/tests/run_native.src`), and verified bit-for-bit equivalence across `lume0` (C11 seed), `lumec` (self-hosted native compiler), and `gcc -O2`.
  - **Wave 4 (P35 Hardware/Freestanding Verification, Software Protection, Zero-C Gate, `comptime embed`/`table_schema` & Full Manifest — #188, #205):** Added `comptime embed("path")` (requiring `@capability fs` or `{fs}` effect row, rejecting missing capability with `[E0200]` and missing files with `[C0010]`) and `comptime table_schema(RecordType)` (emitting `"TypeName(f1:t1,...)"` and rejecting undeclared record types with `[D0273]`) across `03_comptime.src`, `06_typecheck.src`, and `06b_phase3.src`, wired `p35_ok.src`, `lprotect.src`, `scripts/zero_c.src`, and comptime reflection into `nt_wave4_gates`, and expanded `scripts/install.src` (`MANIFEST.sha256`) to cryptographically track all 54 core compiler, driver, and standard library `.src` modules plus `levidence`.
  - **Wave 5 (Track L Domain Completeness & Acceptance Matrix — #257, #336):** Added concurrent multi-worker OS process execution with work-stealing over kernel pipes (`async_run_workers_os` in `compiler/stage1/async_rt.src`), arbitrary-height recursive multi-way B+Tree internal-node splitting (`BMLeaf`/`BMInner` in `compiler/stage1/db.src` reaching height 4 with verified leaf-depth balance) and file-backed `fsync` ACID WAL crash recovery across child process termination (`db_wal_recover_file`, `db_crash_recovery_probe`), binary `.safetensors` and binary Protobuf `.onnx` wire-format writers and independent byte-level parsers (`safetensors_write_bin`, `safetensors_parse_bin_file`, `onnx_write_bin`, `onnx_parse_bin_file` in `compiler/stage1/nn.src`), and full RFC 793 / RFC 1071 16-bit one's-complement TCP checksum generation and verification over the 12-byte IPv4 pseudo-header, 20-byte TCP header, odd-byte zero-padded payload, and multi-carry folding (`tcp_rfc793_build`, `tcp_rfc793_verify` in `compiler/stage1/net.src`). Promoted the 6 corresponding Track L claims in `acceptance/matrix.json` and `docs/acceptance-matrix.md` to `PASS` and wired all suites into `nt_wave5_gates`.
  - **Wave 6 (24/24 Acceptance Matrix `PASS`, Product Maturity Increments & AI-First Superpowers — #241, #332, #333, #334, #336):** Added RFC 8446 TLS 1.3 binary record framing (`tls13_wire_encode_aead`, `tls13_wire_decode_aead`) and Linux TCP loopback handshake + encrypted application-data exchange (`tls13_loopback_handshake_exchange` in `compiler/stage1/net.src`, promoting `L.NET.TLS13_INTEROP` to `PASS`), native X11 Core Wire Protocol loopback window session (`x11_window_session_loopback`) and WASM DOM virtual-tree diffing & reactive patch bridge (`wasm_dom_vnode`, `wasm_dom_diff_nodes`, `wasm_dom_encode_patches` in `compiler/stage1/gui.src`, promoting `L.GUI.NATIVE_WINDOWING` to `PASS` so `acceptance/matrix.json` reaches **24/24 `PASS`, `0 UNKNOWN`, `0 FAIL`**), mutable C buffer/callback/OpenAPI adapters (`adapt_c_mutable_buffer`, `adapt_c_callback_stub`, `adapt_http_openapi_endpoint` in `compiler/stage1/interop.src`), SaaS schema migration, snapshot backup/restore, and Prometheus metrics (`db_migrate_schema_v2`, `db_backup_snapshot_file`, `db_restore_snapshot_file`, `db_metrics_prometheus` in `compiler/stage1/db.src`), `lume-os` VFS disk image persistence and multi-command script runner (`los_persist_image`, `los_restore_image`, `los_exec_script` in `compiler/stage1/los.src`), short-circuit `and`/`or` evaluation across `03_comptime.src`, `05_codegen.src`, and `data_asmgen.lume`, and AI-first `lume agent skeleton` (`caas_module_skeleton`) and `lume agent cegis` (`caas_cegis_synthesize`) in `compiler/stage1/lcaas.src` and `compiler/stage1/lume_driver.src`.

### Fixed
- **Toolchain soundness: fail closed instead of silent wrong-code (#428).** Three classes of
  "garbage in, crash later" now produce named compile-time errors: (1) `lasm --strict` (invoked by
  the native driver and the bootstrap shims; default mode keeps byte-compatible address-0
  resolution) fails the build with `[L0001]` naming the first unresolved jump/call/`%rip` symbol —
  no more call-to-address-0 segfaults from a typo'd callee (#417, #420); (2) the `lumec` gradual
  checker performs real name resolution for the first time (`orscheck` in `06b_phase3.src`):
  an undefined variable — including a string-interpolation hole naming an unbound name (#423) — is
  `[R0200]`, and a call with no visible definition in the bundle (user function, declared
  signature, effect operation, trait operation, impl method, runtime builtin, or lowering
  intrinsic) is `[R0200]`, both before any code is emitted; (3) the parser rejects duplicated or
  misplaced branch keywords — `else else`, `else elif`, `else then`, `then then` — with `[P0002]`
  instead of silently parsing the second keyword as a variable (the #417-merge `lume_driver`
  port bug). The driver also stops killing slow compiles with an empty stderr: the hardcoded 120 s
  build timeout defaults to 10 min for known-large inputs and is configurable with
  `lume build --build-timeout-ms <n>`, and a timed-out child reports
  "killed by timeout after Ns" naming the tool. Regression negatives live in
  `bootstrap/lume0/tests/run_native.src` (`nt_negative_soundness`, `nt_lasm_strict`),
  `tests/harness/lasm_gate.src` (`la_strict_undefined`), and a CI step in
  `.github/workflows/ci.yml`; `stage2 == stage3` stays byte-identical.

### Added
- **Incremental module compile cache (#310, wave 1):** Opt-in `lume build --incremental` compiles
  self-contained bundle modules separately (new `lumec --ast-hash` / `--module` / `--link` modes),
  caches content-addressed module fragments under `build/cache/` keyed by parsed-AST SHA-256 +
  module name + lumec binary hash, and reuses unchanged modules on rebuild (formatting-only edits
  hit; a semantic change recompiles exactly the changed module). Not self-contained bundles fall
  back to the whole-bundle build; fragments are SHA-256 integrity-checked at link with one
  self-healing recompile; byte-identical output within the mode; `tests/cli/incremental_gate.src`.
  See `docs/38-incremental-compilation.md`.

### Changed
- Replaced the self-hosted assembler's linear symbol scan with 256 hash buckets while preserving
  byte-identical ELF output, colliding-label behavior, native execution, and the assembler fixpoint.

### Added
- **Safe stdlib byte buffers `std.bytes` (#406 / #407-adjacent):** Added `compiler/stage1/bytes.src` (`use std.bytes`) — a NUL-safe byte-buffer record `{data, len, cap}` holding bytes as lowercase hex (the runtime str is strlen-sized, so raw bytes with embedded NUL cannot live in it), with `bnew`/`bpush`/`bextend`/`bget`/`blen`/`bslice`/`bto_str` returning structured `{ok, ..., err}` records (`bad_byte`/`out_of_bounds`/`not_ascii`/`not_found`/`write_failed`, never silent), deterministic doubling growth with observable `cap` (amortized O(1) appends, no unbounded copy chains), exact `bget`/`blen` for every byte value including 0 and 255, ASCII-only `bslice`/`bto_str` decode that fails closed on byte 0 or >= 128 (utf8_chr cannot carry them faithfully), and NUL-safe binary persistence `bload_file`/`bwrite_file` composing `fs_read_byte`/`fs_write_hex_file`. No new runtime builtins — the `stage2 == stage3` fixpoint is untouched. Ships inline `fn test_*()` tests plus native conformance `bytes_ok.src` diffed against `tests/conformance/stage1/bytes_ok_asm.expected` in `bootstrap/lume0/tests/run.sh`, and dogfoods as the driver gate's artifact string scan (`tests/cli/driver_gate.src` `dg_binary_contains`), replacing per-byte `fs_read_byte` syscall chains with one buffer load plus in-memory scans.
- **Safe stdlib I/O modules `std.fs` / `std.process` (#406):** Added `compiler/stage1/fs.src` (`use std.fs`) — structured file errors (`sfile_read`/`sfile_write`/`sfile_append`/`sfile_size` fail closed with `not_found`/`write_failed`/… instead of a silent `""`), and `sfile_with(path, mode, body)` guaranteeing the close transition on success and error values (the explicit `defer` lowering, closed handle returned for audit) with use-after-close rejected; and `compiler/stage1/process.src` (`use std.process`) — `sprc_run_collect` / `sprc_run_input` composing `os_run_capture` / `os_run_input_capture_timeout` into `{status, stdout, stderr, timed_out, err}` records, fail-closed on missing binaries (`not_found`, never spawned) with `sprc_exit_code` wait-status decoding. Both ship inline `fn test_*()` tests plus native conformance `fs_ok.src` / `process_ok.src` (with the `process_probe` child fixture) diffed against `tests/conformance/stage1/fs_ok_asm.expected` / `process_ok_asm.expected` in `bootstrap/lume0/tests/run.sh`. Documented limits: text-oriented (`fs_write_sync` sizes by `strlen`; NUL-safe bytes stay with `fs_write_hex_file`/`fs_read_byte`), no `fs_remove` builtin yet (cleanup is deterministic scratch reuse), and close-on-panic is not claimed until a native `panic` statement exists.
- **Verified component registry (#337):** Added local `lume registry publish|resolve|discover` with CIDs bound to real adapter/source/proof/test artifacts, independent `lcert` verification, native test re-execution, AST-derived capability/contract discovery, and fail-closed stale, tamper, malicious-recompute, and target/toolchain checks on `x86_64-linux-elf`.
- **Stage 5 (Phase 5 — `docs/25-phase5-plan.md`, `docs/20-interop.md`, `docs/22-adoption.md`, `docs/23-horizon.md`): Systems, Interop, Realtime, Proof Certificates & `lume-os` Microkernel:**
  - **Verifiable C adapters (#334):** Added `lume adapt c` with strict fail-closed prototype parsing, source/ownership/capability/provenance metadata, and real read-only `const char *name, int64_t name_len` buffer adapters whose lengths are derived with `count(name)`. Added adversarial CLI tests and real shared-library execution; mutable buffers, general pointers, callbacks, HTTP/OpenAPI, and adaptive MMIO remain open.
  - **Track M5 / Interop (`04_parser_decls.src`, `06b_phase3.src`, `lcaas.src`, `interop.src`):** Added `@repr(c)`, `@packed`, `@bits`, `@mmio`, `@export("C")`, `extern "c" fn` (requiring `"ffi"` effect `[E0200]` and enforcing foreign provenance taint `[A0003]` until verified via `verify(...)` or `ensures`), `pub extern "c" fn` reverse C-ABI & WAT export (`ffi_export_c_header`, `wasm_export_wat`), `lume agent bind <header.h>` AI C-header binding generator, and `std.wasm` reference sandbox model (`wasm_module_new`, `wasm_grant_cap`, `wasm_call_add`, `wasm_store32`, `wasm_load32`, `wasm_call_host_fs` requiring both `"wasm"` and `"fs"` capabilities `[E0200]`).
  - **Track K5 — Realtime, Interrupts, Structural Cycle-Budget Checker (`@bound`) & Linear Hardware Capabilities (`06b_phase3.src`, `lcaas.src`, `interop.src`, `phase5_sys_ok.src`):** Added `@interrupt(irq: N)` (`[E0200]` rejecting heap allocation or blocking I/O inside ISRs), `@bound(cycles: N)` static structural cycle-budget analyzer (`WcetSig`, emitting `"kind":"wcet"` obligations with `"status":"budget_checked"` in `lume prove` and failing with `[V0002]` when `est_cycles > bound`), and linear hardware capabilities `cap[Page]`, `cap[Port]`, `cap[Irq]` (`[O0001]` on double consumption of `cap_page_map`).
  - **Track G1/G3/H3 — Standalone Independent Proof Certificate Kernel & MCP (`lcert.src`, `./lume`, `#183`):** Added `lume certify`, `lume verify-cert` (standalone zero-dependency proof-certificate verifier in `lcert.src` with cryptographic FIPS 180-4 SHA-256 tamper verification, its own S-expression parser + Fourier–Motzkin `QF_LIA` solver over $\mathbb{Z}$ independently re-deriving every obligation's formula, and `wcet` budget verification issuing `"badge":"Lume Verified ✓"`), and `lume mcp <file.src>` Model Context Protocol server.
  - **P33 Software Protection & Anti-Reverse-Engineering (`docs/06-software-protection.md`, `#188` — Bricks W1–W5):** Added `compiler/stage1/protect.src` (`use protect`), `compiler/stage1/lprotect.src`, `.byte` directive in `lasm.src`/`elf.c`, `@protect` attribute, `[W0001]` secret-hygiene diagnostic in `06b_phase3.src` and `lcaas.src`, `protect = "none" | "standard" | "hardened" | "max"` in `lume.toml` (`lmod.src`), and `lume build --protect <standard|hardened|max> [--profile <debug|release|ship>] [--lsym <file.lsym>]` providing `.lsym` crash-symbolication sidecars, panic message stripping, `.rodata` string/constant stream encryption with in-memory decrypt-on-use (`mkstr_enc`), `std.secret`, `std.protect.guard`, `@protect model` weight & prompt encryption, Mixed Boolean-Arithmetic (MBA), control-flow flattening (`cff_run_flat`), per-seed randomised bytecode virtualisation (`protect.vm`), FIPS 180-4 SHA-256 tamper seals, enclave capability (`std.protect.enclave`), and white-box PRF tables.
  - **Stage 5 Capstone (`examples/apps/lume_os/`):** Capability-based microkernel (`caps.src`, `scheduler.src`, `ipc.src`, `main.src`) with `QF_LIA`-verified page allocation, `@bound` budget-checked scheduler & `@interrupt` timer ISR, reference WASM driver, and the Stage-4 neuro-symbolic agent running in user space over capability-badged IPC.
- **Stage 4 (Phase 4 — `docs/24-phase4-plan.md`): AI, Tensors, Autodiff, Kernels, Probabilistic Programming, Datalog Rules, `extern llm fn` & Spiking Neuro:**
  - **Track N1 — Shape-Typed Tensors & `std.tensor` (`04_parser_decls.src`, `06_typecheck.src`, `06b_phase3.src`, `lcaas.src`, `tensor.src`):** Added `tensor[DType, D1, ...]` with compile-time symbolic shape unification (`[T0300]` diagnostics on mismatched `matmul`, `einsum`, `tensor_add_bias`, elementwise ops, and `if` branches) and native `std.tensor` kernels (`matmul`, `tensor_add_bias`, `tensor_relu`, `tensor_relu_backward`, `tensor_transpose`, `einsum_ij_jk`, `einsum_ij_j`).
  - **Track N2 — Differentiable Programming (`grad`, `value_and_grad`, `jvp`, `vjp`, `jit`), `QF_LIA` Gradient Verification, `kernel fn` & `std.nn` (`06b_phase3.src`, `lcaas.src`, `nn.src`):** Added `type Name = model { ... }`, compile-time symbolic/reverse-mode autodiff (`grad`, `value_and_grad`, `jvp`, `vjp`, `jit`) over the polynomial fragment (`+`, `-`, `*`, `if`, `let`, `relu`, `sq`) emitting `[N0400]` on non-polynomial ops/calls and integrated directly into `QF_LIA` (`lume prove` proves postconditions over `grad(f, x)` and elides runtime guards with `call ctfail == 0`), accelerator `kernel fn` (`@schedule`, `@autotune`, PTX/SPIR-V codegen, `[E0200]` host/heap effect rejection), and `std.nn` (`mlp2_*`, `sgd_step_mlp2`, `adam_step_mlp2`, cryptographic FIPS 180-4 SHA-256 `model_content_hash` for `safetensors` and `onnx` export).
  - **Track N3 — `std.prob`, Semi-Naive Datalog (`rule`), `extern llm fn` (`std.llm`) & Spiking `std.neuro` (`04_parser_decls.src`, `06b_phase3.src`, `lcaas.src`, `ai_runtime.src`):** Added `prob` effect (`dist_beta`, `dist_bernoulli`, `dist_normal`, `infer_mcmc`, `infer_svi`, `infer_smc`), declarative `rule` items and semi-naive Datalog fixpoint engine (`datalog_closure`), `extern llm fn` with `ensures` provenance discharge and BAML-style contract repair loop (`llm_extract_invoice_repaired`), and deterministic LIF spiking neural networks (`lif_neuron_new`, `lif_step`, `lif_run_Currents`).
  - **Stage 4 Capstones (`examples/apps/mnist/` & `examples/apps/agent/`):** Added end-to-end 2-layer MLP trainer reaching 100% accuracy (`loss 120 -> 0`) with `safetensors`/`onnx` export, and a neuro-symbolic agent combining LLM extraction + contract repair, Datalog policy reachability, Bayesian MCMC reliability, and a spiking LIF anomaly watchdog.
- **Inflection Plan (`docs/21-inflection-plan.md` — P0 & Stages A–D):** Dogfooded Phase-3 capabilities directly into the self-hosted compiler (`compiler/stage1/lume/*.src`) while preserving the `stage2 == stage3` fixpoint and Zero-C steady state:
  - **P0 (#167 / PR #171):** Root-caused and fixed inter-procedural algebraic effect handler lowering (`olowercall_fn`, `kuses_hop`, `ksubst_e`, `kbind_hop_args`, `klower_eff_ops`) across effect-polymorphic function boundaries, covered by cross-platform conformance tests.
  - **Stage A (PR #172):** Dogfooded 9 V1 `requires` / `ensures` contracts across Lexer (`numend`, `decimalend`, `decscan`), Parser (`findcloseb`, `parsevariantend`, `parsetypedecimal2`), and Typecheck (`tifn3`, `henv0`, `hbind`) passes (`compiler/stage1/compiler_contracts_ok.src`).
  - **Stage B (#173 / PR #174):** Replaced bounded sampling with a sound `QF_LIA` decision procedure over $\mathbb{Z}$ via Fourier–Motzkin variable elimination (`vqflia_prove_fn`, `vqflia_prove_law`) and constraint-driven counterexample extraction (`vpts_from_hyps`, `vfm_trace_hyps`). Only obligations genuinely decided by `QF_LIA` are marked `proven` and elide runtime guards (including `imax` dogfooded in `05_codegen.src`); nonlinear obligations remain `runtime_checked` (`compiler/stage1/qflia_ok.src`).
  - **Stage C (PR #175):** Modeled the compiler CLI I/O boundary (`07_driver.src`) as `effect CompilerIO { fn read_source() -> str }` with `lumec_drive() / {CompilerIO}` handled at the CLI entry point, while marking all 5 core passes (`lumec_lex`, `lumec_parse`, `lumec_check`, `lumec_expand`, `lumec_compile`) explicitly `/ pure` (`compiler/stage1/compiler_effects_ok.src`).
  - **Stage D (PR #176):** Annotated hot compiler data structures with `own` (`joinall`/`pairs`/`pairs2` in `05_codegen.src` and `gerase`/`gestmts`/`gestmt`/`geexpr`/`geargs`/`gerec`/`gearms` + `cfold`/`cfoldstmts`/`cfoldstmt` in `03_comptime.src`) so `lumec` exercises Perceus in-place constructor reuse (`__perceus_reuse_1` / `__perceus_reuse_2`) with zero `call alloc` in `gestmts`, `geargs`, and `cfoldstmts` (`compiler/stage1/compiler_perceus_ok.src`).
- **Compiler-as-Oracle, Intent-as-Source Synthesis Loop & Autonomous `lume evolve` (`docs/19-intent-as-source.md`, `#178`, `#194`, `#195`, `#203`, `#204`, `#205`):**
  - Upgraded hole-guided synthesis (`06b_phase3.src`, `lcaas.src`, `levolve.src`) to generate linear and conditional AST candidates, prune refuted candidates via counterexample search, rank `QF_LIA`-proven candidates (`proven_candidates`) against `requires`/`ensures` contracts and `law` (`P34`) declarations, elide runtime contract guards on proven synthesized bodies (`compiler/stage1/intent_oracle_ok.src`), and auto-repair `A0001` holes in `lume evolve` (`evolve/proposals/0002_intent_oracle/proposal.bundle`).
  - Added `lume agent witness`, `lume agent repair`, and `lume agent impact` (`caas_witness_json`, `caas_repair_json`, `caas_impact_json` in `lcaas.src` + `lume_witness`/`lume_repair`/`lume_impact` in `lume mcp`, `#195`) returning refuted contract counterexample witnesses, `QF_LIA`-proven contract-body repairs (`"kind":"contract_body_repair"`, `"proven":true`), and per-symbol `"direct_callers"` + `"affected_proofs"` impact sets.
  - Upgraded `lume evolve` governance and autonomous self-evolution loop (`levolve.src`, `./lume`, `evolve/maintainers.pub`, `#194`, `#203`): replaced the forgeable SHA-256 digest and removed the `approved:<name>` bypass in favor of full RFC 8032 Ed25519 + RFC 6234 SHA-512 asymmetric signature verification (`ed25519_verify` over `proposal_id + ":" + sha256_hex(candidate_src)` against public keys committed in `evolve/maintainers.pub`), added `lume evolve apply <proposal>` to apply verified and Ed25519-signed proposals directly to `@target` in the source tree and run the target's test suite, and evolved `compiler/stage1/decimal.src` (`decimal_clamp` + unit test) via `evolve/proposals/0003_decimal_clamp/proposal.bundle`.
  - Ported the Lume CLI control plane (`version`, `help`, `describe`, `compile --json`, `pkg init`, `pkg lock`, `pkg tree`, `evolve propose`, and surface `check`/`test`) to self-hosted Lume in `compiler/stage1/lcli.src` (`#204`), verified in the `stage2 == stage3` bootstrap fixpoint (`lcli2 == lcli3`), and froze the Stage-0 C seed via `bootstrap/lume0/SEED_FREEZE.sha256` enforced by the Lume-native `scripts/zero_c.src` gate (`#205`).
- **Release Engineering & Security Automation (Lotes 1–3):**
  - Added `.github/CODEOWNERS`, `.github/pull_request_template.md`, `.github/dependabot.yml`, `.github/workflows/codeql.yml`, and `.github/workflows/release.yml` (automated self-hosted release artifacts + `SHA256SUMS`).
  - Enforced `make zero-c` and dynamic `find`-based `./lume fmt --check` inside required CI gates.

## [0.3.0] - 2026-10-26 — Stage 3: Ownership, AI-Native Authoring, Effects, Concurrency & Verification

### Added
- **Track O — Ownership, Borrow Checker, `from` Regions & Memory Tiers (`06b_phase3.src`, `ownership.src`, `own_ok.src`):**
  - Single-owner move semantics (`O0001` use-after-move, `O0002` move out of borrow) and deterministic LIFO `defer` / `errdefer`.
  - Borrow modes (`shared` default, `mut` exclusive borrow with `O0010`/`O0011`, `own` transfer with `O0012`).
  - Intra-module region inference and `pub fn ... from <param>` return-origin clauses (`O0020`, `O0021`).
  - Explicit shared/region tiers (`rc[T]`, `arc[T]`, `weak[T]`, `cell[T]`, `arena_new`/`arena_alloc`, `@gc`, `@freestanding` + `with alloc` `O0030`).
- **Track A — AI-Native Authoring (`06b_phase3.src`, `lcaas.src`, `ai_authoring_ok.src`):**
  - Typed holes (`_`, `_hole*`) with expected-type & scope inference, `lume agent fill` candidate synthesis, and `[A0001]` rejection in `pub fn`.
  - `total fn` / `pub total fn` structural and arithmetic measure termination checking (`[A0002]`).
  - Provenance & uncertainty tracking (`unverified[T]`, `llm fn`, `prob_sample`) enforcing `[A0003]` at `pub fn` returns and effectful sinks until discharged via `verify`, contract guards, `law_check`, or `evolve_approve`.
- **Track K — Effect System, Algebraic Handlers & Perceus Reuse (`06b_phase3.src`, `effects_ok.src`, `perceus_ok.src`):**
  - Effect rows (`/ {pure, io, fs, net, alloc, async, fail, panic, rand, time}` + user effects), `pub fn` effect enforcement (`[E0200]`), and `@capability` module checking.
  - Algebraic `effect Name { fn op(...) -> R }` and `with handler Name { ... } in <body>` tail-resumptive lowering.
  - Perceus in-place constructor reuse (`__perceus_reuse_1` / `__perceus_reuse_2`) mutating `own`-matched cells in place with zero heap allocation.
- **Track S — Structured Concurrency, Channels & Supervised Actors (`concurrency.src`, `actor.src`, `concurrency_ok.src`):**
  - Lexical `scope` / `spawn` and static `Send`/`Sync` checking (`[S0001]`).
  - Typed channels (`chan[T]`), deterministic seeded `select`, and data-parallel combinators (`par_for_sum_range`, `par_map_scale`, `par_sum`).
  - `std.actor` mailbox state machines, Erlang/OTP-style `supervisor` (`one_for_one`, `one_for_all`), and `std.time.logical` virtual clock.
- **Track V — Contract Verification, `lume prove` & `LAWS` (`06b_phase3.src`, `lcaas.src`, `contracts_ok.src`):**
  - First-class `requires`, `ensures`, `invariant`, `old(...)`, and `law` declarations (`P34`), static refutation with concrete counterexamples (`[V0001]`), and `lume prove` / `lume agent prove`.
- **Stage 3 Capstone (`examples/apps/job_server/`):** Multi-module concurrent job processing server exercising Tracks O, A, K, S, and V with zero `unsafe`.

## [0.2.0] - 2026-10-26 — Stage 2: Comptime, Hygienic Macros, Data/Query, One-Tool CLI, Self-Evolution & HM Types

### Added
- **Track C — Comptime (`03_comptime.src`):** Compile-time expression folding (`C1`), pure recursive user functions (`C2`), generics via `comptime T: type` (`C3`), `comptime assert` (`C4a`), and precomputed lookup tables (`C4b`).
- **Track M — Macros & Metaprogramming (`ast_meta.src`, `macro_hygiene.src`):** First-class comptime AST (`quote`, `match` over AST, `splice` — `M1`) and hygienic quasiquote (`unquote` with automatic `_hyg_` lexical alpha-renaming — `M2`).
- **Track D — Data & Queries (`decimal.src`, `table.src`, `query.src`):** Exact `decimal(p, s)` arithmetic (`D1`), typed `table[T]` & CSV ingestion (`D2`), and compile-time checked relational queries (`query_where`, `query_order`, `query_join`, `query_group` — `D3`).
- **Track T — One Tool (`./lume`, `lfmt.src`, `ldoc.src`, `ltest.src`, `lmod.src`):** Unified `./lume` CLI (`build`, `run`, `fmt`, `test`, `doc`, `check`, `pkg`, `describe`), canonical AST formatter, and SHA-256 lockfile + `P26` capability auditing.
- **Track E — Self-Evolution (`lcaas.src`, `levolve.src`):** Triple self-build (`stage2 == stage3`) + Zero-C gate (`E2`), `lume compile --json` (`E1a`), in-process compiler library API `use lcaas` + `lume agent` (`E1b`), and 6-gate governed `lume evolve` loop (`E3`).
- **Track F — Hindley–Milner Inference & Front-End Unification (`06_typecheck.src`, `f4_*.src`):** Gradual typing, exhaustiveness checking, full Hindley–Milner constraint unification (`F3c`), and unified grammar across layout, explicit-brace, and Lume-Core (`F4`).
- **Stage 2 Capstone (`examples/apps/inventory/`):** Multi-module inventory, pricing, query, and reporting application (25 `lume test` assertions).

## [0.1.0] - 2026-10-25 — Stage 1: Toolchain-Free Native Self-Hosting (`lumec` + `lasm`)

### Added
- Self-hosted compiler (`compiler/stage1/lume/01_lexer.src`–`07_driver.src`) and native x86-64 assembler + ELF64 writer (`compiler/stage1/lasm.src`) producing static Linux x86-64 binaries with zero C compiler, assembler, linker, or libc dependency.
- Disposable C11 bootstrap seed (`bootstrap/lume0`) with lexer, parser, interpreter, LBE binary AST, semantic checker (`resolve.c`), and seed x86-64/ELF64 backend.
