# What the chameleon offers

The chameleon is how a Lume program uses what is written in another language. This page lists everything it reaches, the program each entry
needs, and where it was run. `lume chameleon` tells the same for the machine it runs on, under `doors`. How to use each door: `lume manual types`
and the first lines of each module.

Nothing here is bundled with Lume: the library or the runtime must be on the machine. It enters when the system vouches for it (Windows: a valid
signature; Linux and macOS: a file of root in folders of root) or under contract, named by its path and its SHA-256 (the functions ending in
`_pinned`). A refusal says which of the two is missing.

## The doors

| Door | What it is | Module | Systems |
|---|---|---|---|
| C ABI, when building | `extern "c" fn`, `lume build --link` | none | Linux, Windows |
| C ABI, while running | any shared library: numbers, doubles, variadic calls, structs by value, C calling Lume back | `std/cabi`; on Windows `std/lchameleon` | Linux, macOS, Windows |
| Memory of a C caller | the bytes at an address; a bad address is an answer, not a crash | `std/cmem` | Linux, macOS, Windows |
| Isolated, one program | `chameleon_run`: a whole program in its own process, with a time limit | `std/lchameleon` | Linux, macOS, Windows |
| Isolated, one function | `chameleon_call`: arguments and result in JSON | `std/lchameleon` | Linux, macOS, Windows |
| Isolated, kept open | `chameleon_session_open` / `_call` / `_close`: one runtime for many calls | `std/lchameleon` | Linux, macOS, Windows |
| Confined | the isolated forms ending in `_confined`: no network and no file but what is granted | `std/lchameleon`, `std/confine` | Linux (Landlock), macOS, Windows |
| Building a library | `chameleon_build`: rust, c, cpp, go, java, cobol, fortran, pascal, zig, nim, d, lume | `std/lchameleon` | where the compiler is |
| Writing the bindings | `lume adapt <ecosystem> <file>`: C, Rust, Go, Python, Java, JavaScript, TypeScript, .NET, SQL, OpenAPI | none | Linux, macOS, Windows |

## Inside the Lume process

| What | Module | Where it is tested |
|---|---|---|
| CPython, with any installed package | `std/cpython` | `cpython_ok.src`, `cpython_win_ok.src` |
| The Java Virtual Machine, with any `.jar` | `std/jvm` | `tests/chameleon/langs`, `jvm_win_ok.src` |
| .NET 8 or newer, with any assembly | `std/clr` | `clr_ok.src`, `clr_win_ok.src` |
| Lume as an addon of Node.js | `std/napi` | `napi_ok.src` |
| SQLite | `std/sqlite` | `sqlite_ok.src`, `sqlite_win_ok.src` |
| PostgreSQL through libpq (the protocol in pure Lume is `std/pgsql`) | `std/postgres` | `postgres_ok.src`, `tests/chameleon/db` |
| DuckDB | `std/duckdb` | `duckdb_ok.src`, `tests/chameleon/db` |
| The Opus codec, Windows only | `std/opus` | `opus.src` |
| A virtual network adapter through Wintun, Windows only | `std/tun` | without a real adapter |

## The languages of the isolated door

The names are those of `chameleon_languages()`. "Run" is `chameleon_run`; "call" adds `chameleon_call` and sessions. "Run on" names a system where a
program in that language was run by `lchameleon.src`; the same code serves the three systems, and on another one the entry works if the program it
needs is there, but nobody has seen it.

| Name | Needs | Forms | Run on |
|---|---|---|---|
| `python` | python3 | run, call | Linux, macOS, Windows |
| `node` `javascript` | node | run, call | Linux, Windows |
| `typescript` | node 22.6 or newer | run, call | Windows |
| `dotnet` | PowerShell | run, call | Windows |
| `java` | JDK 11 or newer | run, call | Linux, macOS, Windows |
| `perl` | perl | run, call | Linux, macOS |
| `ruby` | ruby | run, call | Linux |
| `php` | php | run, call | Linux |
| `lua` | lua, lua5.4 or luajit | run, call | Linux |
| `r` | Rscript | run, call | Linux |
| `julia` | julia | run, call | macOS |
| `go` | go | run, call (a session names its functions when it opens) | Linux, macOS |
| `wasm` | node | a module's exports, WASI programs | Windows |
| `rust` | rustc | run | Linux |
| `c` `cpp` | cc, gcc or clang | run | Linux |
| `objc` | clang or gcc | run | Linux |
| `cobol` | cobc | run | Linux |
| `fortran` | gfortran | run | Linux |
| `pascal` | fpc | run | Linux |
| `ada` | gnatmake | run | Linux |
| `harbour` `clipper` `xbase` | hbrun | run | Linux |
| `zig` | zig | run | Linux |
| `nim` | nim | run | Linux |
| `d` | ldc2 or dmd | run | Linux |
| `deno` | deno | run | Linux |
| `bun` | bun | run | macOS |
| `swift` | swift | run | macOS |
| `kotlin` | kotlinc | run | macOS |
| `scala` | scala or scala-cli | run | macOS |
| `groovy` | groovy | run | macOS |
| `clojure` | clojure | run | macOS |
| `dart` | dart | run | macOS |
| `racket` | racket | run | macOS |
| `fsharp` | the .NET SDK | run | macOS |
| `octave` `matlab` | octave (`matlab` is another name of it: no MATLAB was used) | run | macOS |
| `elixir` | elixir | run | Linux |
| `erlang` | escript | run | Linux |
| `haskell` | runghc | run | Linux |
| `ocaml` | ocaml | run | Linux |
| `lisp` | sbcl | run | Linux |
| `scheme` | guile | run | Linux |
| `tcl` | tclsh | run | Linux |
| `awk` | gawk, awk or mawk | run | Linux |
| `bash` | bash | run | Linux, Windows |
| `powershell` | pwsh or powershell | run | Windows |

## What it does not do

- A foreign library inside the process can break it: the contracts check what crosses the door, not what the library does. The isolated door is for that.
- What comes back is `unverified`: the program checks it before it uses it.
- Kernel drivers (a virtual game pad, USB redirection) are not libraries and no door opens them.
- The official SDKs of Stripe, Twilio, OpenAI and Anthropic have no example yet (item 144 of the [ledger](47-request-ledger.md)).
