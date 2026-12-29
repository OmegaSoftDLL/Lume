# The numbers of the messages

A program built with `--protect` (or a profile that turns it on) does not carry the texts of its messages: it writes a number, `E#107370`. The number comes from the words of
the message and from nothing else, so it is the same in every program and in every version that says it with the same words.

- `lume explain E#107370` tells the message; `lume explain E#` writes this list again.
- A message of the program itself (a `requires`, an `assert`, a text it stops with) is not here: the `.lsym` written beside the program at the build has it
  (`lume symbolize app.lsym E#..`).
- What stands in the place of `%s` or after a colon is put there when the program runs, and is not a part of the number.

240 messages of the runtime and of the library:

| Number | Message |
|---|---|
| `E#105257` | `lume: buf_set needs a byte, 0 to 255` |
| `E#105835` | `lume: a kernel has no integers wider than 64 bits` |
| `E#107370` | `lume: the constant data of the program ends here` |
| `E#112229` | `lume: the firmware keeps memory where this kernel goes, or the machine has too little` |
| `E#116063` | `lume: not written yet` |
| `E#118811` | `lume: provenance error [A0003]: unverified value (from a C function, an llm fn or a probabilistic one) cannot be returned from trusted 'pub fn ` |
| `E#123749` | `lume: resolve error [R0201]: the exported function '` |
| `E#126947` | `lume: stack overflow (recursion too deep)` |
| `E#128594` | `lume: hole error [A0001]: in '` |
| `E#148553` | `lume: LUME_GC_VERIFY: ` |
| `E#160604` | `lume: invalid LUME_HEAP_CAP (expected a byte count, optionally K/M/G-suffixed)` |
| `E#162710` | `lume: concurrency error [S0001]: unstructured 'spawn_task' in '` |
| `E#165783` | `lume: type error: this needs a byte buffer (buf_new)` |
| `E#166661` | `lume: effect error [E0200]: interrupt handler '@interrupt fn ` |
| `E#168204` | `lume: tensor shape error [T0300]: elementwise tensor operation '` |
| `E#171094` | `lume: an array needs a size from 0 to 2^40` |
| `E#172749` | `lume: trait error [T0401]: '` |
| `E#175599` | `lume: arena error: arena capacity exceeded (arena_new cap_hint is a hard budget)` |
| `E#178752` | `lume: concurrency error [S0001]: cannot capture mutable borrow 'mut' across 'spawn' in '` |
| `E#179706` | `lume: arena error: no live arena at this handle (arena_new first)` |
| `E#181974` | `lume: ffi error [I0004]: '` |
| `E#183629` | `lume: concurrency error [S0001]: cannot capture non-Send value '` |
| `E#190100` | `lume: this value is not a function of that many arguments: the call gives ` |
| `E#201971` | `lume: secret hygiene error [W0001]: hardcoded credential literal in '` |
| `E#202482` | `lume: type error: a weak reference is made of an rc or an arc` |
| `E#205458` | `lume: codegen error [C0002]: '` |
| `E#212294` | `lume: runtime contract violation (ensures) in '` |
| `E#218672` | `lume: constant-time error [C0011]: ` |
| `E#219219` | `lume: global index out of bounds` |
| `E#222142` | `lume: contract error [` |
| `E#225626` | `lume: chr needs a byte, 0 to 255` |
| `E#226505` | `lume: type error [T0604]: operator '+' joins two strs or adds two numbers; nothing converts implicitly (fix-it: str(x) turns a value into a str)` |
| `E#226849` | `lume: ownership error [O0002]: a contract only reads: ` |
| `E#234335` | `lume: incremental error: link request has no modules` |
| `E#243997` | `lume: exception ` |
| `E#246679` | `lume: invalid path with NUL byte` |
| `E#253589` | `lume: arena error: too many live arenas (the runtime supports 4)` |
| `E#256632` | `lume: ownership error [E0305]: use of moved linear value across channel — data-race prevention: '` |
| `E#257934` | `lume: effect error [E0200]: what is given to parameter '` |
| `E#260040` | `lume: arena error: a secret arena is never compressed (decompression timing leaks it, [C0009])` |
| `E#260092` | `lume: division by zero` |
| `E#260929` | `lume: incremental error: malformed module fragment` |
| `E#261147` | `lume: incremental error: malformed module fragment flags` |
| `E#264133` | `lume: totality error [A0002]: cannot prove termination of '` |
| `E#264338` | `lume: type error: only a promise can be resolved` |
| `E#267706` | `lume: effect error [E0200]: unknown effect '` |
| `E#268492` | `lume: ownership error [O0012]: ` |
| `E#270722` | `lume: kernel memory error [K0005]: physical write via '` |
| `E#273555` | `lume: shift count outside 0..63` |
| `E#276611` | `lume: arena error: this reference was not made by arena_take or arena_sub (its numbers were changed)` |
| `E#277966` | `lume: effect error [E0200]: accelerator 'kernel fn ` |
| `E#283529` | `lume: top-level value read before its definition ran` |
| `E#292118` | `lume: this value has no field '` |
| `E#293284` | `lume: runtime contract violation (requires) in '` |
| `E#295144` | `lume: borrow error [O0010]: cannot pass immutable binding '` |
| `E#300212` | `lume: codegen error [C0001]: two rodata entries share the label ` |
| `E#300445` | `lume: incremental error: unhashable type node (module is not incrementally compilable)` |
| `E#304064` | `lume: trait error [T0401]: type '` |
| `E#306749` | `lume: out of memory (heap ceiling pinned by a live arena region; reset or destroy arenas to grow the heap)` |
| `E#310678` | `lume: autodiff error [N0400]: cannot differentiate non-polynomial operator '` |
| `E#310741` | `lume: codegen error [C0001]: a leaf operand was expected` |
| `E#316654` | `lume: tensor shape error [T0300]: ` |
| `E#318233` | `lume: timing:   functions compiled: ` |
| `E#322951` | `lume: type error: this is not a place that holds a value` |
| `E#324391` | `lume: this number is not a thread that kernel.ctx_new or kernel.ctx_main made` |
| `E#337103` | `lume: utf8_chr requires a non-zero Unicode scalar <= U+10FFFF` |
| `E#338509` | `lume: out of memory (cannot map the collector mark stack)` |
| `E#338629` | `lume: borrow error [O0011]: conflicting borrow of '` |
| `E#366068` | `lume: secret error [C0013]: ` |
| `E#368309` | `lume: kernel stack error [K0006]: mutual recursion between '` |
| `E#371847` | `lume: division by zero or integer overflow` |
| `E#376805` | `lume: kernel error [K0028]: '__lume_try_begin' in '` |
| `E#379790` | `lume: trait error [T0400]: cannot implement undeclared trait '` |
| `E#380397` | `lume: wcet budget error [V0002]: the cycle cost of function '` |
| `E#384926` | `lume: byte buffer index or range out of bounds` |
| `E#386545` | `lume: incremental error: unhashable statement node (module is not incrementally compilable)` |
| `E#387853` | `lume: this program was not started: ` |
| `E#389676` | `lume: type error: only a signal can be given another value` |
| `E#392088` | `lume: effect error [E0200]: data-parallel 'shard' function in '` |
| `E#393799` | `lume: integer overflow` |
| `E#396979` | `lume: constant-time error [C0009]: secret-dependent memory/table index in '` |
| `E#408637` | `lume: arena error: access outside of the reference` |
| `E#409300` | `lume: wcet budget error [V0002]: function '` |
| `E#412098` | `lume: contract verification error [V0001]: law '` |
| `E#412646` | `lume: out of memory (heap exhausted)` |
| `E#418110` | `lume: effect error [E0200]: what '` |
| `E#420584` | `lume: + - * on a value that is not a number (a text, an f64, a decimal, a list) in code that may not use the heap ('@interrupt', '@no_alloc', the handlers of a kernel): its result would be a heap cell` |
| `E#424526` | `lume: stack error [E0212]: '` |
| `E#427211` | `lume: tensor shape error [T0300]: bias addition in '` |
| `E#430435` | `lume: name error [R0200]: call to undefined function '` |
| `E#434415` | `lume: [K0005] a write into the program itself was refused: the address is in the memory of its code and its constants` |
| `E#442102` | `lume: arena error: invalid arena handle` |
| `E#442199` | `lume: buf_shared could not map shared memory (out of shared-memory slots -- up to 1024 per process -- or out of memory)` |
| `E#446356` | `lume: invalid LUME_GC_PAUSE_MS or LUME_GC_PIECE (expected a whole number: milliseconds from 1 to 60000, steps from 1 to 1000000)` |
| `E#449548` | `lume: kernel error [K0028]: '` |
| `E#455902` | `lume: the firmware loaded this image, or put its stack, where the memory of this kernel goes: ask for a smaller heap` |
| `E#459589` | `lume: concurrency error [S0001]: cannot capture mutable borrow 'borrow_mut' across 'spawn' in '` |
| `E#461669` | `lume: type error: indexing needs a list or a string` |
| `E#465013` | `lume: crypto_chacha20_xor: the output buffer is shorter than the data` |
| `E#470023` | `lume: 64 mem.within are open, one inside the other: that is the most a kernel has` |
| `E#471855` | `lume: codegen error [C0001]: unsupported AST expression node in native x86-64 codegen` |
| `E#473147` | `lume: autodiff error [N0400]: cannot differentiate unhandled call '` |
| `E#481396` | `lume: mem.settle moves every value, and what another processor of this kernel holds is not known` |
| `E#482118` | `lume: buf_new needs a length from 0 to 2^40` |
| `E#482905` | `lume: arena error: no live arena at this handle (it was destroyed)` |
| `E#486923` | `lume: borrow error [O0010]: cannot borrow field of immutable binding '` |
| `E#500473` | `lume: contract verification error [V0001]: cannot prove 'ensures' postcondition of '` |
| `E#502191` | `lume: incremental error: unhashable expression node (module is not incrementally compilable)` |
| `E#502383` | `lume: trait error [T0400]: '` |
| `E#503321` | `lume: contract verification error [V0001]: record construction of '` |
| `E#508755` | `lume: kernel error [K0007]: '` |
| `E#509520` | `lume: garbage collector stack bounds invalid (foreign thread or uninitialized stack top)` |
| `E#509894` | `lume: an address that no memory is at was read or written` |
| `E#510735` | `lume: provenance error [A0003]: unverified value (from a C function, an llm fn or a probabilistic one) in '` |
| `E#519829` | `lume: concurrency error [S0001]: cannot capture mutable binding '` |
| `E#526629` | `lume: invalid LUME_GC_HEADROOM (expected a byte count, optionally K/M/G-suffixed)` |
| `E#529459` | `lume: this secret was wiped: there is nothing to reveal` |
| `E#531655` | `lume: real-time error [E0210]: heap allocation forbidden inside '@no_alloc' hard real-time context: ` |
| `E#532475` | `lume: arena error: a number has 1, 2, 4 or 8 bytes` |
| `E#533610` | `lume: invalid memory access` |
| `E#535737` | `lume: region error [O0021]: a borrow of parameter '` |
| `E#541175` | `lume: this number is no character (0 to 1114111, without 55296 to 57343)` |
| `E#543881` | `lume: kernel.buf_at needs an address at a multiple of 8, from 4096 on, and a length that is not below zero` |
| `E#547422` | `lume: temporal verification error [V0005]: temporal law '` |
| `E#547742` | `lume: autodiff error [N0400]: cannot differentiate non-polynomial expression in '` |
| `E#549195` | `lume: invalid LUME_GC_VERIFY (expected on, off, or the bytes of a mark stack, 16 to 4194304)` |
| `E#550519` | `lume: the firmware keeps memory between 0x1000 and 0xA0000, where a Lume kernel goes` |
| `E#552835` | `lume: the firmware did not give its memory map (more than 32 KiB of it, or an error)` |
| `E#554721` | `lume: the file of LUME_CRASH_FILE cannot be written` |
| `E#558554` | `lume: type error: f64 needs an int, an f64, a decimal or a number written as text` |
| `E#562304` | `lume: capability error [E0200]: the program (entry '` |
| `E#565088` | `lume: this machine has no clock that a kernel can read (no timer chip answers, and cpuid does not say the pace of its counter)` |
| `E#566003` | `lume: arena error: this reference is not inside the used part of its arena` |
| `E#569095` | `lume: the firmware loaded this image below 0xA0000, where the kernel goes` |
| `E#569420` | `lume: warning [W0016]: in '` |
| `E#572787` | `lume: tensor shape error [T0300]: argument to '` |
| `E#580056` | `lume: effect error [E0200]: data-parallel 'shard' function '` |
| `E#582538` | `lume: a check failed in code that may not use the heap ('@interrupt', the handlers of a kernel), where the text of its message cannot be made: a number out of the range of its type (u8, i32 ...), or 'str' of a number` |
| `E#583702` | `lume: kernel.ctx_new needs an address that is a multiple of 16, and 8192 bytes or more` |
| `E#589355` | `lume: region error [O0020]: borrowed value '` |
| `E#589595` | `lume: a number needs more than 63 bits in code that may not use the heap ('@interrupt', '@no_alloc', the handlers of a kernel), where it would be a heap cell: keep its numbers in 63 bits (a 64-bit register is read in two halves with mmio_volatile_read32)` |
| `E#592575` | `lume: the stack the firmware gave is below 0xB0000, where the kernel goes` |
| `E#597938` | `lume: a length below zero was given to the module kernel` |
| `E#601736` | `lume: crypto: the state or output must be a byte buffer (buf_new) of the right size` |
| `E#602532` | `lume: incremental error: corrupt cache entry for module ` |
| `E#606241` | `lume: incremental fallback: module ` |
| `E#608752` | `lume: this machine has no memory where the heap of this kernel goes` |
| `E#611679` | `lume: mem.settle and mem.turns need 4 MiB of free memory from 8 MiB on, and this machine has none` |
| `E#616040` | `lume: tensor shape error [T0300]: function '` |
| `E#617864` | `lume: invalid LUME_GC or LUME_GC_STRESS (expected LUME_GC=on\|off, LUME_GC_STRESS=<positive int>)` |
| `E#620160` | `lume: a value of the operating system, or one counted by rc or arc, cannot go to another process` |
| `E#625382` | `lume: this firmware runs with five-level paging, and a Lume kernel starts with four levels` |
| `E#640479` | `lume: the function of a thread or of a processor ended: it must go to another one (kernel.ctx_switch) or stop` |
| `E#645100` | `lume: trait error [T0400]: 'impl ` |
| `E#645461` | `lume: concurrency error [S0001]: unstructured 'spawn' in '` |
| `E#649997` | `lume: effect error [E0200]: data-parallel 'shard' in '` |
| `E#654666` | `lume: packed data is corrupt` |
| `E#654931` | `lume: kernel.heap_at needs memory above 1 MiB, at a multiple of 4096, of 131072 bytes or more` |
| `E#658717` | `lume: incremental fallback: library module ` |
| `E#660241` | `lume: runtime verification failed for unverified value` |
| `E#665184` | `lume: shift count outside 0..63` |
| `E#668523` | `lume: arena error: this reference is dead (its arena was reset or destroyed)` |
| `E#683269` | `lume: a generator that has not ended was kept by a value mem.turns, mem.scope or mem.settle keeps: it holds a piece of the stack, which cannot be moved` |
| `E#686328` | `lume: ownership error [O0004]: temporary resource in '` |
| `E#687879` | `lume: type error [T0604]: operator '` |
| `E#695246` | `lume: constant-time error [C0009]: match scrutinee in ` |
| `E#697311` | `lume: effect error [E0200]: '` |
| `E#700283` | `lume: kernel.heap_at was asked twice: the heap of a kernel is given once` |
| `E#700284` | `lume: type error: secret_seal takes a buffer, a text or a whole number` |
| `E#705879` | `lume: hole error [A0001]: unfilled typed hole '` |
| `E#709289` | `lume: runtime error: crypto_mont_mul: out, a, b and m are buffers of limbs of 8 bytes, out another one with 2 limbs more than m` |
| `E#719112` | `lume: decimal: a scale above 70 cannot be written` |
| `E#723466` | `lume: ownership error [O0002]: cannot move out of borrowed ` |
| `E#725096` | `lume: ownership error [O0030]: public function '` |
| `E#732128` | `lume: type error: arithmetic needs integers` |
| `E#752071` | `lume: codegen error [C0012]: the shift count ` |
| `E#757088` | `lume: concurrency error [E0306]: static deadlock check failed in '` |
| `E#758059` | `lume: f64_int: the value is NaN, infinite or outside the int range` |
| `E#762551` | `lume: the map has no such key` |
| `E#762672` | `lume: a cleanup of the kernel failed` |
| `E#764892` | `lume: internal error: a shard without its function` |
| `E#769662` | `lume: mem.settle or mem.turns was given a value that is not one of the language` |
| `E#773923` | `lume: incremental error: unhashable pattern node (module is not incrementally compilable)` |
| `E#779958` | `lume: the firmware loaded this image above 512 GiB` |
| `E#781665` | `lume: the memory map of the firmware has descriptors shorter than 40 bytes` |
| `E#786631` | `lume: ownership error [O0001]: use of moved value '` |
| `E#795900` | `lume: contract verification error [V0001]: call to '` |
| `E#796051` | `lume: name error [R0202]: call to '` |
| `E#797079` | `lume: a function with @stack_bound was given a number that does not fit 63 bits, or a value that is not a number` |
| `E#797547` | `lume: arena error: the value does not fit in the bytes it is written to` |
| `E#799424` | `lume: concurrency error [S0001]: cannot transfer non-Send value '` |
| `E#815838` | `lume: warning [W0100]: in '` |
| `E#817071` | `lume: ownership error [O0002]: '` |
| `E#822411` | `lume: type error: secret_take takes a buffer (secret_seal copies a text or a number)` |
| `E#834395` | `lume: the heap of the kernel is full: a loop that never ends gives memory back with mem.turns(state, step) or unsafe mem.settle(v)` |
| `E#839263` | `lume: crypto: the block range is outside the data or not a multiple of the block size` |
| `E#842570` | `lume: list index out of bounds` |
| `E#845352` | `lume: compile error [T0401]: a generic function makes copies of itself without end` |
| `E#851400` | `lume: effect error [E0200]: '.await' in synchronous function '` |
| `E#855209` | `lume: no computation is open here that could stop, end or go on` |
| `E#856070` | `lume: ownership error [O0030]: ambient heap allocation '` |
| `E#856976` | `lume: too many nested failure handlers` |
| `E#860882` | `lume: this value has no such field` |
| `E#861427` | `lume: tensor shape error [T0300]: cannot multiply tensor of shape [` |
| `E#864884` | `lume: ownership error [O0001]: use of dropped rc/arc reference` |
| `E#865921` | `lume: constant-time error [C0009]: branch condition in ` |
| `E#876947` | `lume: an error path of a T ! E function` |
| `E#877179` | `lume: effect error [E0200]: 'par for' in '` |
| `E#879378` | `lume: incremental fallback: functions that are values in more than one module (` |
| `E#882658` | `lume: tensor shape error [T0300]: symbolic tensor dimension '` |
| `E#890337` | `lume: region error [O0021]: function '` |
| `E#892209` | `lume: effect error [E0200]: the function given to parameter '` |
| `E#902589` | `lume: codegen error [C0001]: a cleanup without its work` |
| `E#902935` | `lume: a call of std/kernel runs in a kernel only (a program of @target(freestanding)); this program is of a system` |
| `E#905512` | `lume: heap cap exceeded (LUME_HEAP_CAP=` |
| `E#912779` | `lume: these bytes are not a value that another process of this program sent` |
| `E#923417` | `lume: ownership error [O0002]: cannot move '` |
| `E#929835` | `lume: incremental error: stale or mismatched cache entry for module ` |
| `E#930797` | `lume: crypto: a key must have 32 bytes and a ChaCha20 nonce 12` |
| `E#931718` | `lume: type error [T0001]: in a call of '` |
| `E#940338` | `lume: arena error: arena_alloc size must be positive` |
| `E#944217` | `lume: ffi error [I0004]: C FFI boundary supports at most 6 runtime parameters on x86-64` |
| `E#948743` | `lume: effect error [E0200]: the function that '` |
| `E#951001` | `lume: constant-time error [C0009]: variable-latency or short-circuit operator '` |
| `E#953893` | `lume: f64_str: the number of decimals must be 0..17` |
| `E#955723` | `lume: runtime error [E0200]: unhandled effect operation '` |
| `E#959164` | `lume: borrow error [O0010]: cannot borrow immutable binding '` |
| `E#959800` | `lume: type error: this operation needs a string` |
| `E#960572` | `lume: runtime contract violation` |
| `E#963445` | `lume: string index out of bounds` |
| `E#966123` | `lume: record update 'with': the record has no field '` |
| `E#968213` | `lume: no match arm accepts this value` |
| `E#969774` | `lume: type error: this is not a secret (secret_seal makes one)` |
| `E#976343` | `lume: constant-time error [C0009]: '` |
| `E#977336` | `lume: type error: this needs an integer` |
| `E#977443` | `lume: type error: a condition needs a boolean` |
| `E#979409` | `lume: region error [O0021]: public function '` |
| `E#983628` | `lume: incremental error: malformed module fragment (expected ` |
| `E#996247` | `lume: effect error [E0200]: function '` |
| `E#998299` | `lume: arena error: the size of arena_take is negative` |
