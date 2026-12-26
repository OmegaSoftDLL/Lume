# Plugins of others: `use std/wasmrun`

A server that runs code its customers wrote needs that code shut in: a memory of its own, no file and no network, an end to its work and to its time.
`std/wasmrun` runs WebAssembly modules, which Rust, C, Go, Zig, AssemblyScript and others build. The reader, the check, the compiler to a compact form and the
machine are written in Lume; no Node, no library and no process of the outside takes part. A module cannot reach anything but its own memory and the functions
the program gives it.

```lume
use std/wasmrun

let m = wasm_load(b)                     ## b: the bytes of the file. {ok, err, at, mod}
let p = wasm_new(m.mod, [wasm_import("host", "read", wasm_fn("i:i", read_sensor))], {wasm_limits() with fuel: 50000000, ms: 200, pages: 64})
let r = wasm_call(p.inst, "average", [I32(3)])
if r.ok == 1 then use_it(r.vals) else tell(r.kind, r.err)
```

`examples/topics/12_plugins.src` is a whole program. The module is checked once and may be instantiated many times.

## What is run

WebAssembly 2.0 without vectors: all of 1.0, sign extension, float to int that saturates, several results, bulk memory, reference types, mutable globals that
are imported and exported. From what came after 2.0: calls in tail position (`return_call`, `return_call_indirect`), and exceptions of the form Emscripten and clang write (`try`, `catch`,
`throw`, `rethrow`, with tags that carry no value). `wasm_load` refuses the rest and names it: vectors (SIMD), threads, garbage collection and typed references, `try_table`, `delegate` and tags that carry values,
several memories, 64-bit memories, components. A refusal has the message and the byte (`at`).

For compilers with options: Rust `--target wasm32-unknown-unknown` or `wasm32-wasip1`; Go `GOOS=wasip1 GOARCH=wasm`; clang `--target=wasm32` without `-msimd128`.

## Values

`I32(n)` and `I64(n)` are whole numbers with a sign (an I32 is taken up to 4294967295 too), `F32(x)` and `F64(x)` hold an `f64`, `FuncRef(n)` and `ExternRef(n)`
hold a number, -1 for null. `wasm_call_bits(inst, name, [ints])` takes and gives the 32 or 64 bits themselves, in `r.bits`.

## What the program gives a module

`wasm_import(module, name, what)`, where `what` is

| | |
|---|---|
| `wasm_fn("ii:i", fn(m, vals) => [..])` | a function: the letters of what it takes, a colon, those of what it gives (`i` i32, `I` i64, `f` f32, `F` f64, `r` funcref, `e` externref). `m` is the instance that calls |
| `wasm_fn_bits("ii:i", fn(m, ints) => [..])` | the same with bare numbers |
| `wasm_export(inst, name)` | what another instance of the same store exports |
| `wasm_memory(store, min, max)`, `wasm_table(store, "r", min, max)`, `wasm_global(store, value, mutable)` | made by the program; max -1: none of its own |

A function of the host that stops (`ctfail`, a place outside a buffer) or answers what it did not promise ends the call with the kind `host`; the program goes
on. It may call the instance again, up to 8 calls inside each other. `wasm_exit(m, code)` ends the program that runs; `wasm_charge(m, n)` counts its own work.

## The memory, from outside

`wasm_mem_text(inst, at, n)` and `wasm_mem_get(inst, at, n)` answer `[text]` and `[buffer]`, or an empty list when the place is not all inside; `wasm_mem_put_text`,
`wasm_mem_put`, `wasm_mem_set_u32`, `wasm_mem_set_u64` answer 1 or 0, and write nothing when it is not; `wasm_mem_u32` answers -1; `wasm_mem_size` the bytes.
What a module gives as an address is a number somebody else chose: these calls are the check. `wasm_global_get`, `wasm_global_set`, `wasm_table_size`.

## Limits

`{wasm_limits() with ..}`; they hold for each call from the program with everything it starts, and for the start function.

| field | default | what it counts |
|---|---|---|
| `fuel` | 10000000000 | instructions of the module, counted in blocks; a copy or a fill counts one more for each 8 bytes. The same call counts the same: `r.used` |
| `ms` | 10000 | time by the clock, functions of the host included; looked at about each million instructions and after each function of the host. 0: no limit |
| `pages` | 1024 | pages of 64 KB, all memories of the store together. The buffer may be up to twice that for the moment in which it grows |
| `table` | 100000 | places of all tables of the store |
| `depth` | 10000 | calls inside calls; each has 512 bytes of values on average, too |

A module that grows its memory or table over the limit gets -1, as WebAssembly says; one that begins with more is refused by `wasm_new`.

The time of `wasm_load` and `wasm_new` grows with the size of the file (0.17 s for each megabyte of a Go program on the machine below; the worst module we could
write took between 1 and 3 s for one), and is not under `ms`: look at the size of a file before you load it.

## After a failure

| `r.kind` | what happened | the instance |
|---|---|---|
| `trap` | what WebAssembly forbids: a division by zero, a place outside the memory, `unreachable`, calls too deep | may be called again; its memory is as the failure left it |
| `host` | a function of the host stopped | the same |
| `throw` | an exception of the module that nobody took | the same |
| `exit` | `proc_exit` or `wasm_exit`; the code is in `r.code` | the same |
| `fuel`, `time` | the work was cut in the middle | its store is dead: each later call answers `dead`. Make a new instance |
| `use` | the call was wrong: no such export, other values | nothing ran |
| `link` | `wasm_new`: an import is missing or of another type, or the module begins with more than the limits | there is none |

## Several modules together

`wasm_new` makes a store for one instance, which nothing else reaches. `wasm_store(limits)` and `wasm_new_in(store, mod, imports)` put several in one, so that one can
import what another exports. The limits are of the store. A loaded module and its instances belong to the process that made them (and to those it forks).

## Programs (WASI preview 1)

`wasi_run(mod, {wasi_options() with args: ["name", "x"], env: [{k: "K", v: "v"}], stdin: "..", out: 1048576}, limits)` runs `_start` and answers
`{ok, kind, code, err, out, errs, cut, used}`; `ok` is 1 when it ended by itself, whatever its code. The program sees its arguments, its environment, the clocks, random
bytes, the text of `stdin`, and two streams that keep `out` bytes each (after that a write is refused and `cut` is 1). Every other call of preview 1 is there and
answers ENOSYS (52), or EBADF for a number that is no stream: no file, no folder, no network. A program that Lume built with `--target wasm32-web-dom` runs here too. To give more, add your functions in front of `wasi_imports(wasi_new(options))`:
the first import of a name is the one used.

For a plugin that keeps a state, may be replaced while the program works and is written in Lume, see `std/cellplug` in docs/67.

## How it was tested

- The official tests of WebAssembly 2.0 (`test/core` of the tag `wg-2.0.draft1`, 89 files without vectors), read by `scripts/wasm_spec.src`: 27275 passed, 0 failed.
  546 are left out: they ask that a text is refused, and this module reads bytes.
- `scripts/wasm_fuzz.src` makes random programs and compares with Node 24, bit by bit: results, traps, memory, globals. 12200 modules and 73200 calls, no difference;
  732000 copies with changed bytes, each accepted or refused as Node does, except those that ask for a feature above.
- `compiler/stage1/wasmrun_ok.src`: numbers, flow, host, limits, refusals, modules made to do harm. A program by Go 1.27 (goroutines, JSON, maps, `recover`).

Speed, the same Go program in Node 24.19 (which compiles to machine code) and here, milliseconds, the best of 3, an Intel i7 Mac with other work on it:

| | std/wasmrun | Node | times |
|---|---|---|---|
| fib(32) | 591 | 46 | 13 |
| sieve to 5 million | 363 | 143 | 2.5 |
| matrices of 200 x 200, f64 | 364 | 59 | 6 |
| SHA-256 of 4 MB | 689 | 61 | 11 |
| sort of 500000 numbers | 523 | 89 | 6 |
| JSON, 2000 texts written and read | 909 | 141 | 6 |
| deflate and inflate of 880 KB | 66 | 20 | 3 |

About 1.4 thousand million instructions of WebAssembly a second there.

## What it is not

It is an interpreter in the process of the program: a defect in it would be a defect in the wall. For a second wall run the program that loads plugins under
`std/confine`. It does not hide time: a plugin sees the clocks if it has WASI, and the time of its own calls. It was run on x86-64 only
(Linux, Windows, macOS on Intel); for aarch64 see ledger 721. A program for another target that uses this module is refused when it is built.
