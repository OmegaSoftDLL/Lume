# 61. Memory safety: what Lume guarantees, how, and the test of each

This answers the LumeDesk's request of 2026-12-21 (ledger 352): a program that runs as SYSTEM and holds keys and
passwords wants its memory safety to come from the compiler and the runtime, and wants a test for each guarantee,
run on Linux, Windows and macOS before each delivery (`lume run scripts/memory_battery.src`).

## 1. Values: no dangling pointer, no use after free, no out-of-bounds access

- Every value of an ordinary program lives in the collector's heap or in an arena. No Lume expression frees memory and no
  pointer arithmetic exists outside `unsafe`: a value is reachable or it is not, and the collector frees only what is
  not. Lists, records, texts and closures are immutable, so an alias can never see a change it did not make.
- Buffers are the one mutable value. Every `buf_get`, `buf_set`, `buf_copy` and `buf_slice` tests its bounds and its
  byte range; a failure stops the program with a message ([tests/runtime/builtin_edges_ok.src]).
- The collector is checked three ways:
  - `tests/harness/gc_gate.src`: the compiler compiles itself with collections forced and freed objects poisoned, and the
    assembly must be the same byte for byte as without;
  - `scripts/gc_fuzz_selftest.src`: random heaps of every kind of value (numbers past 63 bits, lists, records, buffers,
    texts, closures, lists of records) changed at random from a seed; every seed gives the same checksum without the
    collector (`LUME_GC=off`) and with collections at every allocation, every third and every seventeenth
    (`LUME_GC_STRESS`);
  - `tests/memory/gc_stress_ok.src` under `LUME_GC_STRESS=3`.
- The three defects named in the request each have their test in the battery: a C callback that allocates while C holds
  the program's frames (`tests/runtime/callback_gc_ok.src`, `compiler/stage1/cabi.src`), a copy of an `@soa` value
  (`tests/language/layout_ok.src`, `test_audit_cases`), a Lume library loaded and unloaded 200 times that must give back
  its 1 TiB reservation each time (`tests/runtime/dll_unload_ok.src` on Windows, `tests/runtime/so_unload_ok.src` with
  `cabi_unload` on Linux and macOS: with the old defect the process ran out of addresses after about 120 loads).

## 2. Moves and exclusive borrows

`own`, `mut` (or `&mut`) and `&` are checked by the compiler (lumec) and by the checker (lcaas), and the two must agree
(`tests/harness/ownership_gate.src`). A value used after it was moved is [O0001], a value borrowed `mut` while it is
borrowed again in the same call is [O0011], a move while borrowed is [O0013], a borrow that escapes is [O0020]. The
rules hold for values of the collector too: `tests/conformance/stage1/ownership/gc_*.src` are a buffer, a list and a
record used after a move and a buffer borrowed `mut` twice or `mut` and read, all refused.

Buffers are the one value a program changes in place, so they have the rule of one owner in all code, annotated or not: at
any time one writer or any number of readers. The compiler works out for every function which of its parameters it
changes, which it reads and which it answers (`bo_*`, own_flow.src; the builtins say theirs with the tags `w0` .. `w5` and
`r0` .. `r3` of builtins_table.src), through records, lists, `let`, `if`, `match`, closures and globals, and refuses:

- [O0011]: one buffer given to a call under two parameters when the call changes it through one of them; a buffer a task
  or a turn of a `par for` changes while something else uses it;
- [O0013]: a change through a second name (`let b = a`) while the first one is still used after it;
- [O0014]: a change through a parameter written `&b`, here or in a function it is passed to;
- [O0001]: a use of a buffer that went to an `own` parameter.

The answer of a change is the same owner, not a second one (`let b = buf_set(a, 0, 1)`), and `buf_copy(b, 0, b, 2, 4)` inside
one buffer is defined. Where the program chooses the buffer when it runs (an element of a list taken by a number, what a
function value answers), or where the buffer is a part more than three names deep in a record, code without annotations is
accepted as it is: such an alias is not reported. A function that changes or answers more than 12 different parts of its
parameters is known by the first name of each part, and its parts are then not told apart either. A function with a
`b: &mut buf` parameter compares it with its other buffers when it is called and stops with a message when two are the
same. `buf_shared` is made to be shared and is left out, as are `signal`, `cell` and arrays, whose purpose is a value several names change.
Tests: `tests/conformance/stage1/ownership/buf_*.src`, `tests/runtime/buf_owner_ok.src`.

## 3. Data races

Lume code never runs on two threads at once:

- the language has no threads; work runs in parallel in processes (`os_fork`, the workers of `httpd`, `jobs`,
  `supervise`), each with its own heap;
- a C thread that calls an exported Lume function takes the program's entry lock first (re-entrant for the thread that
  holds it), and holds the collector while it runs (`tests/chameleon/langs`: four C threads at once);
- the memory two processes share is one of these (`use std/sync`), and none of them can be read or written another way:
  `shared_words(n)`, integers read and changed at once by the locked instructions of the processor, by index, the index
  checked; `atomic(n)`, one of them; `shared_box(bytes, value)`, a value that one process at a time changes. The memory
  inside is a cell of a kind of its own (23, rt_shared.src): every `buf_*` refuses it, and it cannot be sent to
  another process, where it would be at another address.
- a `shared_box` survives the death of who has it. The lock is a word with the number of the holder and the time it
  began (a number used again by another process is not taken for it); who waits looks whether that process is
  there, and takes the lock when it is not (`lost()` counts them). The value has two places: the new one is written in
  the place that is not in use, and one store of the processor makes it the value. So a process killed at any point leaves
  the value from before or the new one, whole. An error in the function given to `update` or `with` gives the lock back.
- `buf_shared(n)` is a plain buffer in shared memory: only inside `unsafe`, and `lume audit unsafe` lists each one. The
  library has it where one process at a time writes a place (`lane`, `jobs`, `httpd`, the names and the records of
  `observe`), with the reason next to it.

## 4. Secrets

- A slot the collector finds dead is zeroed at the collection that finds it (`__gc_wipe_dead`, rt_gc.src); chunks that
  die whole are zeroed or given back to the system (Linux and macOS zero pages, Windows decommits them). The heap never
  moves a value: a copy of a key exists only where an operation made one (`+`, `slice`, `buf_to_str`), and each copy is
  zeroed once it is dead and a collection ran.
- A secret arena (`arena_mark_secret`) is never compressed ([C0009]) and is zeroed by `arena_reset`; `arena_destroy` gives
  its pages back.
- `heap_copies(b)` (`use std/arena`) counts the places of the heap and of the arenas that hold the bytes of the buffer b
  besides b itself. `tests/runtime/secret_wipe_ok.src` shows four copies while the key is in use and none after its
  last use and a collection, and none in a secret arena after a reset.
- The stack and the registers. After every `crypto_` builtin, after the outermost function that handles a secret (a
  parameter `secret` or `secret_*`, a name `ct_*`, or `@secret`) and where a caught error comes back in such a program,
  the compiler calls `__rt_wipe_keep` (`rt/rt_wipe.src`): it zeroes the stack under the caller down to the end of what
  was used (2 KiB in a row that are zero already; big frames get marks so that they have no such hole), then the
  registers a caller may not count on. A call from one such function to another wipes nothing: the outermost does.
- `let secret_x = ..` inside a function: when the value is a new text or buffer that nothing keeps, its bytes are zeroed
  at the end of the scope, before a call that ends the function too. In doubt the collector zeroes it, later.
- `buf_wipe(b)` zeroes a buffer, `text_wipe(s)` (unsafe) the bytes of a text for every name it has. `stack_copies(b)`
  (`use std/arena`) counts what the registers, the stack below and the work areas of the runtime hold of b.
  `tests/runtime/key_traces_ok.src` sends a key through every crypto builtin and finds nothing, and shows that an
  ordinary function does leave copies. `LUME_WIPE=off` at the compilation leaves all of this out.
- Not covered: bare-metal programs and wasm; the frames of C code called by the program; xmm6 to xmm15 on Windows, which
  belong to the caller there (the crypto routines put them back); a key kept in a record or a list that the program
  still reaches; copies made by `+` and `slice` in the program's own code, which wait for the collector.
- Names of parameters (`secret`, `secret_*`) and functions (`ct_*`) make the compiler refuse branches, divisions and
  table indices on the secret ([C0009]), so the time of a computation does not depend on it.

## 5. The unsafe code of a program

`lume audit unsafe <file> [--all] [--json] [--deny]` lists every line of the program, and with `--all` of the library
modules it uses, that is unsafe: `unsafe`, `asm`, `extern "c"` (functions of C and the callbacks C calls), `import c`,
system calls, `buf_addr`, the chameleon (`chameleon_*`, `cabi_*`), memory shared with other processes (`buf_shared`),
memory at an address (`cmem_*`, `mmio_*`, `load*` / `store*`) and `sym_addr`. `--json` gives the rows, `--deny` ends
with status 1 when the program itself has one: a CI step that keeps unsafe code inside the modules meant for it.
