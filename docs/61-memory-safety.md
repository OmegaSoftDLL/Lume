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

### 1.1 Arenas: a value does not leave its region

A reference into an arena (`arena_take`, `arena_sub`) lives as long as its arena does not end: `arena_reset` and
`arena_destroy` end it. What a `with alloc = a in body` body makes belongs to the body, and its result is the one way out.
Both are safe at run time whatever the program does: every use of a reference is checked (status 12 when its arena ended,
`tests/runtime/arena_ref_ok.src`), and a value of a body that is still reached when the body ends lives on
(`tests/runtime/with_alloc_ok.src`). The compiler (`ax_gate`, own_flow.src, the same code in lumec and in lcaas) refuses
with [O0020], before the program runs, what the text of the program shows:

- a function that answers a reference, or a record, a list, a cell made there or a closure that holds one, after it reset or
  destroyed the arena of that reference, itself or through a function it calls (a `defer arena_destroy(own a)` counts);
- a reference that is read or written through (`arena_u8` .. `arena_put_*`, `arena_text`, `arena_sub` ..) after its arena was
  reset or destroyed; `arena_len` and `arena_alive` are allowed, they do not reach the memory;
- an arena that is reset or destroyed while a reference into it is kept in a cell of who called, in a global or in a task
  that was not awaited;
- a value made inside a `with alloc` body (a record, a list, a closure, a new text or buffer) that is stored in a cell or a
  global older than the body, in the body or in a function the body calls.

The end of an arena counts when it happens on every way the code can come to that place; a function is known by what it
does with its parameters (which arena it ends, which reference it answers or stores, which it reads through), through
records, lists, `let`, `if`, `match` and calls, mutual recursion included. Left to the run time, which checks or keeps the
value alive as before: an arena that ends on one side of an `if` only, a reference that goes through a function value, a
method (`c.set(v)`), a map, an array, a table, a channel or a part more than four names deep, a reference a function takes
from a global, and what another process does. Tests: `tests/runtime/arena_region_ok.src` (the programs refused, the ones
that look alike and are right, and the ones left to the run time), `examples/diagnostics/O0020_arena_reference_escapes.bad`,
`examples/diagnostics/O0020_with_alloc_value_stored.bad`.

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
- [O0014]: a change through a parameter written `&b`, here or in a function it is passed to; since 2026.51.29 also through an
  element of a list written on the spot (`[b]`, `([b])[0]`), in a function value called where it is written, in an arm of
  `with handler`, and by `r[i] = v` on a `borrow` or a `&` of a buffer (ledger 542);
- [O0001]: a use of a buffer that went to an `own` parameter.

The answer of a change is the same owner, not a second one (`let b = buf_set(a, 0, 1)`), and `buf_copy(b, 0, b, 2, 4)` inside
one buffer is defined. Taking the address of a buffer (`buf_addr`) counts as a change of it: anything may be written through
an address.

Where the program chooses the buffer when it runs (an element of a list taken by a number, what a function value answers,
a part more than three names deep in a record) two places may hold one buffer and the compiler cannot know. It then asks
the running program: when each of the two has a name of its own, made by one `let` or one parameter of the function, the
function compares the two when the second name is made and stops with the message `'a' and 'b' of 'f' are the same buffer`
before anything is changed (`bo_all`, `bo_gw`; a value that is no buffer passes). When one of the two has no name, it is
refused with [O0013] or [O0011] where the change is plain to see: a builtin changes the buffer in that function
(`buf_set(xs[i], 0, 1)` while `let b = xs[j]` is used after it), or two such places go to a function that changes its
parameter itself (`cp(xs[i], xs[j])`); a task that changes such a place, and a `&mut` or `own` parameter that gets it, are
refused in every case. What a function value answers is taken to hold the buffers of its arguments and of what the closure
keeps. NOT covered: two places without names, both inside larger values, that go to a function which changes a buffer deep
inside one parameter and uses a buffer deep inside another (the compile-time evaluator of the compiler itself keeps the
buffers of the program it runs inside its values and shares them between its environments on purpose); a name bound more
than once in a function (`var`, a `match` arm that binds it again) cannot carry the look and is refused instead. A function
that changes or answers more than 12 different parts of its parameters is known by the first name of each part: its parts
are then one place: two names that reach it get the look, and places without names fall under the case not covered. Functions that call each other are
worked out together until nothing changes; a circle that is not settled after 200 rounds is refused with [O0013]. A function with a
`b: &mut buf` parameter compares it with its other buffers when it is called and stops with a message when two are the
same. `buf_shared` is made to be shared and is left out, as are `signal`, `cell` and arrays, whose purpose is a value several names change.
Tests: `tests/conformance/stage1/ownership/buf_*.src`, `tests/runtime/buf_owner_ok.src`, `tests/runtime/buf_may_alias_ok.src`.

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
- The type `secret[T]` (T is `buf`, `str` or `int`) holds a secret that cannot leak by accident. `secret_seal(v)` copies v into locked
  memory of a kind of its own; `secret_take(b)` also zeroes the buffer b. The compiler refuses to print it, put it in a text, compare it
  with `==`, compute with it, use it in `if`, `match` or an index, or store it where the type is not `secret[T]` ([C0013]).
  `secret_len`, `secret_eq` (constant time) and `secret_live` read it; `(unsafe secret_reveal(s))` gives the bytes in place and
  `(unsafe secret_declassify(s))` a plain value, and `lume audit unsafe` lists each such place. It is zeroed by `secret_wipe(s)`, at the
  end of the scope that made it, when its last name goes (the collection that finds it) and before the handler of a failure a `try`
  takes. `tests/runtime/secret_type_ok.src`, `tests/runtime/gc_secret_ok.src`. Its limits: a value of unknown type is stopped only when
  the program runs; a `secret[int]` and a text of at most 7 bytes are plain words once revealed; the keys inside std/tls, jwt, session,
  cookie, kms and password are not of this type yet (ledger 459); std/vault keeps its token in it.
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

A package under `lume_modules` uses unsafe code only when the project grants it. The `[permissions]` section of the project's lume.toml
has one line for each package, `fastbuf = ["unsafe", "raw"]`, with the kinds `unsafe`, `asm`, `c`, `shared`, `raw`, `system` and
`foreign`. `lume build`, `check`, `test` and `pkg install` refuse a package that uses a kind it was not granted ([E0220], with the line to
write), and warn of a permission nothing uses ([W0020]). A package reached through another needs its own line, and a package may not
`use` a file outside its folder. `compiler/stage1/depperm.src`, `scripts/depperm_selftest.src`. Not covered: foreign code named as a
value (`let f = chameleon_run`), and links that lead out of `lume_modules` (ledger 460).

### 5.1 The names of the compiler

A name that begins with two underscores is the compiler's: the marks it leaves between its passes (`__lume_unsafe`, `__uf_F`, `__lay_T`), the
functions it writes (`__lume_fmt`, `__closure_call_N`, `__lambda_N`, `__impl_T_op`, `__tr_op`), the library of the methods (`__lume_p_*`) and the
routines of the runtime (`__rt_*`, `__gc_*`). Several passes take such a name as written by the compiler: a function `__lume_*` is not looked into
for `unsafe`, a helper of the formats may share its name with the runtime, a constant `__uf_F` says that F asks `unsafe`. So no file writes one,
as a function, a constant, a variable, a field, a type or a call, in the code or in the hole of a text ([P0002], `uf_own` in 04_parser_decls,
on the tokens of the file before any pass adds its own), and a `splice` may not build one (`cunq` in 03_comptime: the nodes `quote` makes are
marked, the ones a program builds are not). The rule knows no file that is exempt: the library is written under it too.

The same holds for the four kinds of name the compiler makes where a program said `unsafe`: `c__asm_HEX` (the machine code of an `asm`), `c__out_K`,
`c__adr_F` and `c__va_..`. A file that declared one would have the code without the word.

What a file may write is a short list: the routines the table of builtins opens (`opn` in `compiler/stage1/builtins_table.src`: the tries, the cells,
arrays, arenas, counted values and shared words the library modules are made of, the counters of the collector), four functions a module asks the
library of the compiler for (`__lume_p_tbody`, `__lume_p_vpack`, `__lume_p_vunpack`, `__lume_p_cotop`), `__lume_dotl`, `x.__m_name(..)`, and
`__lay_C_T`, the layout `import c` writes for a record of C (it is read through a pointer, inside `unsafe`). No file is known by where it comes
from: a module of the library and a program are one text when the compiler reads them, so what the library needs is either safe for everyone or asks
`unsafe` of everyone. `__lume_p_vpack`, `__lume_p_vunpack` and `__lume_p_cotop` ask it. So does `__lume_try_begin()`: a function that opens a try and
ends without closing it leaves a place to come back to in a frame that is gone, and the runtime can tell that only while no other call has taken the
same place on the stack. `__lume_p_tbody(f)` is the form that needs no `unsafe`: it runs `f(0)` inside a try it closes itself.
An open routine is called by any program, so it answers for any argument: it takes the number of arguments the table says ([R0202]), looks at what
each one is, and stops with a message when it is not what it needs; or it asks `unsafe` ([E0201]). `compiler/stage1/compiler_words_ok.src` reads the
table: every row that is not open must be refused, every open row that asks `unsafe` must be refused outside it, and one program calls every other
open row with each mix of hostile values (numbers out of range, texts, lists, records, buffers, cells, arrays, arenas alive and destroyed, bytes of a
packed value cut and changed) and must end without an access to memory that is not its own.

A function of a program becomes a label of the assembly under its own name, and so does every routine of the runtime. `gen_runtime` writes the list
of the labels of the runtime a program could spell (`rt_lume_labels`, from the assembly of the runtime itself and from `runtime_core.lume`), and a
function with one of those names is [R0201] (`nf_labs` in name_flow), in `lume check` as in `lume build`: before, it passed the check and stopped at
the assembler, and only when the program got that part of the runtime. `_start` is where a program begins: only a kernel writes it.

What a `splice` puts in the program is checked when it is there (`ug_code`): the functions that ask `unsafe` are still known then, and so are the
methods that say `/ {unsafe}` (`ug_kimp` keeps their names).

### 5.2 Which builtins ask `unsafe`, and why `buf_addr` does not

A builtin asks `unsafe` when it reads or writes at an address, calls the system or a function of C, gives memory that others change, or is an
instruction only a kernel gives (the ports, the registers of the processor, `cpu_cli`, `cpu_sti`, `cpu_hlt`, `cpu_read_cr3`, `cpu_trigger_irq32`,
`cpu_wait_timer_irq`, `vga_set_cursor`: in a program of an operating system they are [K0007] as before). `buf_addr(b)`, `hw_scratch_addr()`,
`static_arena_addr()` and `cpu_pf14_addr()` do not: each answers a number, and a number does nothing to memory. Every builtin that takes an address
asks `unsafe` (`sys_call`, `mem_copy`, `mem_set`, `mem_crc64`, `mmio_volatile_*`, the ports, `cmem_*`, a function of C), so the line that can go
wrong carries the word, and `lume audit unsafe` lists `buf_addr` too. What `buf_addr` does change is kept by other rules: the buffer counts as
changed (section 2), and the address of a buffer nothing holds is [R0207]. Asking `unsafe` at `buf_addr` would add the word to about a thousand
lines of the library (975 calls in 102 files) that already have it at the call that uses the address, and take nothing away from what safe code can do.

## 6. Arenas

- `arena_take(a, n)` gives a reference to n zero bytes of the arena a; `arena_u8` .. `arena_i64`, `arena_put_*`, `arena_fill`, `arena_sub` read
  and write through it. Every use is checked when it runs: past an end, or after `arena_reset` / `arena_destroy`, the program stops with a
  message and status 12. The handle of a destroyed arena never names the arena made after it. `arena_alloc`, which answers a raw address, is
  called inside `unsafe` (`tests/runtime/arena_ref_ok.src`).
- `with alloc = a` puts what its body allocates in the arena a. The result of the body is its way out; a value stored in a cell or a global
  older than the body is refused when it compiles, and what leaves by a way the text does not show and is still reached is kept; the
  rest is given back, and ten thousand bodies do not grow the program (`tests/runtime/with_alloc_ok.src`).
- The compiler refuses with [O0020] a value of an arena that leaves its region where the text of the program shows it (section 1.1); what
  the text does not show is checked when the program runs.
- An arena is a resource (`Arena`, section 7): one that is never destroyed is [O0004]. The key of a reference is a seal that only the
  arena makes, so a record written by hand is no reference (`tests/runtime/arena_ref_ok.src`, `test_a_forged_record_reaches_no_byte`).

## 7. Resources and cleanups

- A value of a `resource type` must be released on every path. One that is forgotten, moved to `_`, given to a parameter that only looks,
  or put in an rc, a cell, a list that is given away, a global or a closure is [O0004]
  (`tests/conformance/stage1/ownership/resource_*.src`). In the library, arenas (`Arena`), the guards of `std/sync` (`Guard`, `ReadGuard`) and the places of a lane (`LaneSlot`) are resource
  types with a `Drop`: `using g = m.lock()`, `arena_destroy(own a)`, `drop(x)` (`scripts/linear_selftest.src`). A resource type without
  `Drop`, in a program that catches failures, held over code that may fail is [O0004] too. Files, sockets, pipes, connections and
  databases are still plain numbers (ledger 415, part): a file that is never closed is not an error of the compiler.
- `defer`, `errdefer`, `using` and `drop` run on every way out of their block, the last one first and each once: the normal end, a failure
  that a `try` takes, and a failure that ends the program (`tests/runtime/unwind_cleanup_ok.src`, `tests/runtime/uncaught_cleanup_ok.src`,
  `tests/runtime/unwind_region_ok.src`). `os_exit` runs none.
- After the last `drop` of an rc its value is released, also while a weak reference exists; a use of a dropped rc stops the program.

## 8. The stack, and kernels

- A recursion that is too deep stops the program with the message `stack overflow`; it is never a write below the stack. The wiping of secrets still
  runs (`tests/runtime/key_traces_ok.src`, `test_after_a_stack_overflow`).
- `@stack_bound(N)` on a function makes the compiler measure, in the instructions it wrote, the deepest stack the function and what it calls
  can use, and refuse the program when it is more than N bytes, or when the depth cannot be told ([E0211]). It is measured on x86-64 (Linux and Windows), AArch64 and RISC-V (`lstack`, `lstackw`); another machine, or `--protect`, is [E0212].
  `tests/harness/stack_bound_gate.src` is its gate: 62 cases passed on Windows on the joined tree of 2026.51.27 and 54 on Linux before the
  join (in 2026.51.26 a function with a contract was always refused: the exits that run cleanups were missing from the table of routines
  that never return). `compiler/stage1/stack_isa_ok.src` has the AArch64 and RISC-V cases. A recursive function has no bound on those two
  machines, and the frames of the Windows layer on the path of a trap are not measured (ledger 458).
- Code that may not use the heap (`@no_alloc`, an interrupt handler) keeps records, tuples and fixed lists in its frame
  (`tests/runtime/frame_records_ok.src`), and the functions it calls are compiled a second time as no-heap code.
- A kernel (`@freestanding`) has no collector. Its heap stops the kernel with a message when it is full, and `mem.turns` / `mem.settle` give
  memory back between turns. The programs in tests/kernel show it when they are started in QEMU by `tests/harness/kernel_memory_gate.src`;
  on a machine without QEMU the gate builds and checks the images and starts none.

## 9. What is decided when the program runs, and what is not there

What keeps the values of a Lume program correct is the collector and the checks of the runtime: an index, the kind of a value, a reference
into an arena, an addition that does not fit 64 bits. They stop the program with a message; they do not refuse it when it is compiled. The
rules of `own`, `&` and `mut` are errors of the compiler that find mistakes early, and for buffers and resources they are the guarantee
itself; for the other values, which do not change, a rule the checker missed is not a memory error.

Not there today, each with its number in [the ledger](47-request-ledger.md):

- ordinary programs without the collector (386, 412): the compiler releases a value held by one name at its last use, and the collector
  still runs for every value two names hold, for closures, cells, globals and large objects;
- maps of the stack written by the compiler (387): inside the heap a number is never taken for an address (the cells are read as
  values, `tests/runtime/gc_precise_ok.src`), but the stack is read word by word, and a word there that looks like an address keeps one
  object without what it points to;
- a pause with a proven bound (398, 414): `LUME_GC_PAUSE_MS` and `gc_pause_limit` make the collector work in pieces (95 MB alive: 2.2 ms
  on Windows and 10.8 ms on Linux against 162 to 195 ms whole, `tests/runtime/gc_pause_ok.src`), but the step that reads the roots is
  not cut and the limit can be passed;
- a measured gain from the checks removed because they are proven (399): with `LUME_PF=on` or `--profile release|ship` an overflow test
  or a range test of a buffer index that the certificate kernel proves unnecessary is left out
  (`scripts/proven_facts_selftest.src`); 27 of 98 places were proven in the bench and its time did not change;
- files, sockets, connections and databases as linear values (415); arenas, lock guards and lane places are;
- the keys of the library's own modules in `secret[T]` (459);
- a UEFI image of a kernel started by a firmware (442): it is written and checked as a file only.

Done since 2026.51.26, and so gone from this list: the type for secrets (388), the permission for the unsafe code of a dependency
(389), the refusal at compile time of a value that leaves its arena (413), `@stack_bound` on AArch64, RISC-V and Windows x64 (416).

### 9.1 Who checks the proofs, and what the certifier from outside does not cover

Two certifiers check what Lume proves. `lcert`, written in Lume, is the kernel that checks every proof again, and it is the one in use.
The other is from outside, on purpose: Lean 4, in `formal/`, the only piece of the repository that is not Lume. It only checks; no
build, installation or program needs it. `formal/lean/LumeCert.lean` reads the certificate of `lume certify` and has Lean prove each
term again; `LumeRules.lean` states the rules `lcert` uses; `LumeCore.lean`, `LumeLang.lean` and `LumeMem.lean` are models of the core,
of the language and of memory without a collector (owners, moves, borrows, arenas). It runs by hand, with Lean 4.14.0, on a machine
outside this project's battery: it is not in the CI and not in the battery, and no machine of the project has Lean installed (ledger
502). What it does not cover, as `formal/README.md` lists it:

- the certificates of `lchameleon.src`, `lcrypto_tls.src` and `lsentience.src`, over 200 kB, not tried (516);
- the tie between a term and its source: only `lcert --check-source` checks it, inside Lume (519);
- the tie between the models and the compiler: the models are written by hand, and no proof says that `lumec` follows them (520). So
  the rules of this document are checked by the compiler and its tests, not by the model;
- the code of `lcert`: its rules are proven right, that `lcert.src` follows them is only tested (503);
- contracts that stay `runtime_checked`, and a cycle budget beyond its comparison (521);
- in the models: text beyond `LumeCore`, floats, closures, overflow, calls that take owners, owners inside records and lists, a
  borrow that writes, tasks, the collector as a program (505);
- the machine code that is generated (490).

A contract whose `requires` can never hold is still certified by `lume certify` (482); `LumeCert.lean` reports such a contract as
EMPTY, by its own page.

What is always trusted, every hole known today and every false statement the tools once accepted, with the version that had it and
the test that guards the correction: [docs/62](62-trust-and-false-statements.md). What one program rests on is in its certificate
(`assumed`), and `lume certify --assumed FILE` prints it.

## 10. Lume and Rust, property by property

Each row names what shows the Lume side in this repository: a file and, for a file of tests, the functions in it. The tests named were run
one by one on Windows 11 x64 with the tools of 2026.51.26 (2d58656a) on 2026-12-21 and passed; the tests of the rows changed for 2026.51.27 (arena regions, the owner rule, resources, secrets, permissions, the stack bound, the collector) were run on Windows by the work that made them, each in its own tree, and not again on the joined tree; the fixtures of
`tests/conformance/stage1/ownership/` were given to `lumec` and refused with the code of the row. The battery of the three systems is
another run. "Not shown" means that no test of this repository was run for it here. The column of Rust is about safe Rust, stable, as
its reference describes it; no Rust program was run for this table. `tests/docs/claims_gate.src` holds the table to the files: every file
and function named is there.

<!-- memory-table -->
| Property | How Lume holds it, and when | Shown by | Lume and Rust |
|---|---|---|---|
| Use after free: values of the heap | When it runs, by construction: no operation frees a value, and the collector frees only what nothing reaches. | `tests/runtime/gc_verify_ok.src` `test_every_kind_of_object_with_the_second_look`, `test_a_collection_every_few_allocations`; `compiler/stage1/memory_attacks_ok.src` `test_what_is_live_stays_and_what_is_dead_goes` | Same result. Rust decides it when it compiles, with no collector and no pause: Rust is stronger in cost and in knowing when memory is released. |
| Use after free: memory of an arena | When it compiles, [O0020], where the text shows it: a reference answered or used after its arena was reset or destroyed, an arena ended under a kept reference. When it runs, for the rest: a reference is checked at every use and a dead one stops the program with status 12. | `tests/runtime/arena_region_ok.src` `test_a_dead_reference_is_not_used`, `test_an_arena_does_not_end_under_a_kept_reference`; `tests/runtime/arena_ref_ok.src` `test_a_reference_after_a_reset_or_a_destroy_stops`, `test_every_operation_refuses_a_dead_reference` | Rust is stronger: a lifetime refuses every such use when it compiles. Lume refuses what the text shows and stops the rest when it runs. |
| Double free | By construction and when it runs: nothing frees by hand; an rc dropped twice stops; the handle of a destroyed arena never names the next one; a value given away is dropped once. | `compiler/stage1/memory_attacks_ok.src` `test_a_shared_cell_is_what_it_is`; `tests/runtime/arena_ref_ok.src` `test_the_handle_of_a_destroyed_arena_never_reaches_the_next_one`; `tests/runtime/unwind_cleanup_ok.src` `test_a_value_given_away_is_dropped_once` | Same result. In Rust it cannot be written; in Lume the rc and the arena are checked when the program runs. |
| Use after move | When it compiles, [O0001]: a value given to an `own` parameter, a resource, a buffer. A value without `own` is shared and does not change. | `compiler/stage1/memory_attacks_ok.src` `test_what_was_given_away_is_not_used`; `tests/conformance/stage1/ownership/gc_buffer_used_after_move.src` ([O0001]) | Equal where the rule is asked for. Rust applies it to every value; in Lume it is asked for with `own`. |
| A reference that outlives its value | When it compiles, [O0020], for a borrow that a function keeps, answers or stores. When it runs, the collector keeps the value while anything reaches it, so a borrow the checker missed is not a dangling pointer. | `tests/conformance/stage1/ownership/borrow_escapes_by_helper.src` and `tests/conformance/stage1/ownership/borrow_kept_in_rc.src` ([O0020]); `compiler/stage1/memory_attacks_ok.src` `test_the_audit_what_the_checker_must_refuse` | Rust is stronger: every reference has a lifetime the compiler proves. In Lume the check finds mistakes; the collector is the guarantee. |
| One writer or many readers | When it compiles, for buffers, with or without annotations: [O0011], [O0013], [O0014]. Two buffers the program picks when it runs and holds under names are compared when it runs, before anything is changed; picks without names are refused where the change is plain to see. Not covered: two places without names, both inside larger values, given to a function that changes a buffer deep in one parameter (447). Two `&mut buf` parameters are compared when the call runs. | `tests/runtime/buf_owner_ok.src` `test_a_mut_loan_ends_with_the_call`, `test_the_same_buffer_is_found_when_it_runs`; `tests/runtime/buf_may_alias_ok.src` `test_one_element_under_two_names_stops`, `test_the_look_is_taken_before_the_change`; `tests/conformance/stage1/ownership/buf_given_twice.src` ([O0011]), `tests/conformance/stage1/ownership/buf_two_names_change.src` ([O0013]), `tests/conformance/stage1/ownership/buf_ref_changed.src` ([O0014]) | Rust is stronger: its rule has no such exception and is decided when it compiles. In Lume a second writer that is not reported is a surprise and not a memory error, because every access is checked. |
| Data race | By construction: one thread at a time runs Lume code, work in parallel runs in processes, and memory shared between them is reached only through the types of `std/sync`. An rc that a task takes is [S0001]. | `compiler/stage1/sharedmem_ok.src` `test_three_processes_add_200000_each`, `test_the_memory_is_not_a_buffer`, `test_shared_memory_is_not_sent`; `tests/runtime/library_memory_ok.src` `test_callbacks_of_other_threads_while_the_main_thread_runs`; `tests/conformance/stage1/ownership/task_takes_rc.src` ([S0001]) | No race in either. Rust has threads in one memory, checked when it compiles (`Send`, `Sync`); Lume has none: Rust is stronger in what it lets a program do. |
| Read of memory that was never written | By construction: every name has a value; a new buffer, a block of an arena and memory the heap uses again are zero. | `compiler/stage1/buf_ok.src` `test_new_is_zeroed_with_its_length`; `compiler/stage1/gc_ok.src` `test_reused_memory_is_zero`; `tests/runtime/arena_ref_ok.src` `test_what_is_taken_is_zero_after_a_reset_too` | Equal. |
| Out of bounds | When it runs: every index of a buffer, a list, a text and an arena reference is checked, and the program stops with a message. With `--profile release|ship` the range test of a buffer index that the certificate kernel proves unnecessary is left out (399). | `compiler/stage1/memory_attacks_ok.src` `test_a_buffer_ends_where_it_ends`, `test_a_text_and_a_list_end_where_they_end`; `tests/runtime/arena_ref_ok.src` `test_off_by_one_at_both_ends` | Equal: Rust checks an index when the program runs too, and leaves a check out where its optimizer sees it is not needed. No gain in time was measured for the checks Lume leaves out. |
| Integer overflow | When it runs, in every build: `+`, `-` and `*` that do not fit 64 bits stop the program. | `compiler/stage1/memory_attacks_ok.src` `test_a_text_and_a_list_end_where_they_end` | Lume is stronger as each is delivered: a release build of Rust wraps unless `overflow-checks` is turned on. |
| An address that the program invents | When it compiles: the words of the compiler are refused to programs ([P0002]) and an address asks `unsafe` ([E0201]). When it runs: the routines for signals, promises, weak references and arrays check what they are given. There is no null. | `compiler/stage1/memory_attacks_ok.src` `test_the_words_of_the_compiler_are_not_for_programs`, `test_the_audit_what_the_machine_is_asked` | Equal. |
| A value taken for another kind | When it runs: every value says its kind, and a wrong one stops the program with a message. Types are checked when it compiles where they are written or inferred. | `compiler/stage1/memory_attacks_ok.src` `test_a_shared_cell_is_what_it_is`; `tests/runtime/gc_verify_ok.src` `test_a_value_that_means_nothing_stops_the_program`; `tests/runtime/arena_ref_ok.src` `test_a_forged_record_reaches_no_byte` | Rust is stronger: every value has its type when it compiles. |
| A resource that is never released | When it compiles, [O0004], for a `resource type`: forgotten on a path, moved to `_`, hidden in an rc, a cell, a list, a global or a closure. Arenas, the guards of `std/sync` and the places of a lane are resource types. Files, sockets, connections and databases of the library are not yet (415). | `tests/conformance/stage1/ownership/resource_dropped_silently.src`, `tests/conformance/stage1/ownership/resource_consumed_on_one_path.src` and `tests/conformance/stage1/ownership/resource_in_rc.src` ([O0004]); `compiler/stage1/memory_attacks_ok.src` `test_the_audit_what_the_checker_must_refuse` | Lume is stronger for a `resource type`: safe Rust may forget any value (`mem::forget`, a cycle of `Rc`). For files and sockets Rust is stronger today: it closes them when they go out of scope. |
| Cleanup when a failure passes | When it runs: `defer`, `errdefer`, `using` and `drop` run on every way out, the last first, each once, also when the failure ends the program. | `tests/runtime/unwind_cleanup_ok.src` `test_defers_run_last_first`, `test_every_way_out_once`, `test_drop`; `tests/runtime/uncaught_cleanup_ok.src` `test_defers_and_drops_run_after_the_message`; `tests/runtime/unwind_region_ok.src` `test_the_arena_goes_last` | Equal: Rust runs `Drop` when a panic unwinds. |
| Memory that is never given back | When it runs: the collector frees cycles; a weak reference holds nothing after the last drop; the memory of a `with alloc` body goes back at its end. A number inside a list, a record or an array never keeps memory alive; a word of the stack that looks like an address may keep one object (387). | `compiler/stage1/memory_attacks_ok.src` `test_the_audit_what_must_be_given_back`; `tests/runtime/with_alloc_ok.src` `test_ten_thousand_bodies_do_not_grow`; `tests/runtime/gc_precise_ok.src` `test_numbers_that_look_like_addresses_keep_nothing`; `tests/runtime/gc_giveback_ok.src` `test_freed_memory_goes_back_to_the_system` | Mixed. A cycle of `Rc` leaks in safe Rust and is freed in Lume. Rust releases at a known point; Lume at the next collection. |
| Secrets left in memory | When it compiles, [C0013]: a `secret[T]` cannot be printed, compared with `==`, computed with or stored as a plain value. When it runs, placed by the compiler: a secret is zeroed at the end of its scope, when its last name goes and before the handler of a caught failure; dead slots of the heap are zeroed; the stack and the registers are wiped after every `crypto_` builtin and every function with a secret; a secret arena is zeroed and kept out of the swap file. What is not covered is in section 4. | `tests/runtime/secret_type_ok.src` `test_a_secret_ends_with_its_scope`, `test_a_failure_caught_by_try_leaves_no_secret`, `test_untyped_code_gets_no_byte`; `tests/runtime/key_traces_ok.src` `test_a_function_with_a_secret_leaves_none`, `test_after_a_stack_overflow`, `test_x25519`; `tests/runtime/secret_wipe_ok.src` `test_no_copy_of_a_key_after_its_last_use_and_a_collection`; `tests/runtime/with_alloc_ok.src` `test_secret_leaves_no_copy`, `test_secret_memory_is_locked` | Lume is stronger: the Rust language has nothing for it (the crates `zeroize` and `secrecy` zero a value, not the stack or the registers). |
| Time that depends on a secret | When it compiles, [C0009]: a branch, a division or an index of a table on a secret is refused. | `compiler/stage1/check_scale_ok.src` `test_the_branch_on_a_secret_is_found` | Lume is stronger: Rust has no such rule in the language. |
| The line around unsafe code | When it compiles, [E0201]: an address, a system call, a function of C, shared raw memory and the ports are refused outside `unsafe`, through an alias, a record, a closure or a text too. | `compiler/stage1/memory_attacks_ok.src` `test_an_address_needs_unsafe` | Equal. |
| The audit of unsafe code | `lume audit unsafe` lists every unsafe line of a program and, with `--all`, of the modules it uses; `lume fix --unsafe` writes the marks. A package under `lume_modules` that uses unsafe code the project's lume.toml does not grant is refused ([E0220]). Foreign code named as a value is not covered (460). | `compiler/stage1/lunsafe.src` `test_what_asks_unsafe_is_listed`, `test_a_call_of_a_raw_builtin_gets_unsafe`; `compiler/stage1/depperm.src` `test_the_permissions_of_a_project_are_read`, `test_a_line_that_cannot_be_read_grants_nothing`, `test_a_permission_nothing_uses_is_told` | Lume is stronger: the listing is in the toolchain (Rust has it in a tool apart, `cargo geiger`), and Cargo has no rule that refuses the unsafe code of a dependency. |
| Functions of C | Unsafe by rule ([E0201]). When it runs: a C thread takes the entry lock before Lume code; a failure that leaves a call of C gives the lock back; a text an exported function returns to C stays valid until the program gives it up (`extern_text_free`, `extern_texts_free`), and `extern_texts_held` counts the ones held; the address of a buffer that a helper made is [R0207]. | `tests/runtime/library_memory_ok.src` `test_a_failure_that_leaves_a_call_of_c_gives_the_lock_back`, `test_texts_given_to_c_stay_until_given_up`, `test_a_text_kept_for_c`; `tests/runtime/callback_gc_ok.src` `test_a_callback_collects_and_the_caller_keeps_its_list` | Equal on the line itself: what C does with memory is outside both. Rust is stronger on what crosses it: the compiler checks how long a value given to C lives, and C may call from several threads at once. |
| A library loaded and unloaded | When it runs: a Lume library with callbacks of other threads, frozen arenas and shared memory is loaded and unloaded 60 times and the process ends as large as it was; one loaded 200 times gives its reservation of addresses back each time. | `tests/runtime/library_unload_ok.src` `test_an_unloaded_library_gives_back_all_it_took`; `tests/runtime/dll_unload_ok.src` `test_a_lume_library_loaded_and_unloaded_200_times` | Equal. |
| A value that leaves its arena | When it compiles, [O0020]: a value made in a `with alloc = a` body and stored in a cell or a global older than the body. When it runs, for what the text does not show: the body keeps what is still reached at its end and gives the rest back; the body is held to the capacity of the arena. | `tests/runtime/arena_region_ok.src` `test_a_value_of_a_body_is_not_stored_outside`, `test_the_run_time_answers_for_the_rest`; `tests/runtime/with_alloc_ok.src` `test_result_lives_and_its_neighbours_do_not`, `test_budget` | Rust is stronger: it refuses every escape when it compiles. Lume refuses what the text shows; for the rest nothing dangles, and the cost is paid when the body ends. |
| Memory shared between processes | When it runs: `shared_words`, `atomic` and `shared_box` are the only ways in; an index is checked; a holder killed in the middle leaves the old value or the new one, whole; a closed guard stops. | `compiler/stage1/sharedmem_ok.src` `test_a_holder_killed_in_the_middle`, `test_a_reader_has_a_whole_value`, `test_a_place_outside_is_refused`, `test_a_closed_guard` | Lume is stronger: the standard library of Rust has no memory shared between processes, and the crates for it are unsafe code. |
| Stack overflow | When it runs: the program stops with a message, and a million levels of plain recursion run. When it compiles, where asked for: `@stack_bound(N)` measures the deepest stack of a function in the instructions written for x86-64, AArch64 and RISC-V and refuses more than N bytes ([E0211]). | `compiler/stage1/memory_attacks_ok.src` `test_a_text_and_a_list_end_where_they_end`; `tests/runtime/deep_recursion_ok.src` `test_a_million_levels_of_plain_recursion`; `compiler/stage1/stack_isa_ok.src` `test_a64_leaf_and_caller`, `test_rv64_and_rv32`; `tests/harness/stack_bound_gate.src` | Equal when it runs: both stop. Rust has no bound of the stack in the language. |
| The collector itself | A second program looks at every collection: marks, free lists, wiping, sums, also with a mark stack that runs full and across a fork. | `tests/runtime/gc_verify_ok.src` `test_a_mark_stack_that_runs_full`, `test_parent_and_child_of_a_fork`, `test_the_bytes_in_use_hold_the_allocation_that_collected` | Rust is stronger: it has no collector that could be wrong. |
| Kernels on the bare machine | The images of the programs in tests/kernel are built and checked by the gate; started in QEMU they show a full heap that stops, `mem.settle` under interrupts and the bound of the stack. No QEMU on the machine of this run: no kernel was started. | not shown: `tests/harness/kernel_memory_gate.src` built the images here and started none | Not compared. |
| Programs for WebAssembly | The checks of the runtime are compiled in; the wiping of secrets is not. | not shown | Not compared. |
| Programs without a collector | In part: a list, a record, a constructor or a buffer held by one name is released at its last use with no collection; every other value is the collector's, and every ordinary program still has the collector (386, 412). | not shown | Rust is stronger. |
<!-- /memory-table -->

Counted over the 25 rows that are shown: Rust is stronger in 9 (where Lume decides when the program runs what Rust decides when it
compiles, where Lume has a collector, and in what crosses to C), the two are equal in 9, Lume is stronger in 6 (overflow in every
build, resources that cannot be forgotten, secrets, time on a secret, the unsafe code of a dependency, memory shared between
processes), and one is mixed.
