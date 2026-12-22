# The certifier from outside Lume

Lume is 100 % Lume: Lume generates Lume, for everything and for every system. The compiler, the runtime, the library, the prover and its kernel (`lcert`) are Lume.

The certifier from outside is the only piece of this project that is not Lume, and it only tests. It is not Lume on purpose: a judge that is made with the thing it judges
could repeat its mistakes. No build, installation or program needs it, and nothing of it goes into what Lume generates.

## The two certifiers

| Certifier | Written in | Role | State |
| --- | --- | --- | --- |
| `lcert` | Lume | Lume's own kernel: checks every proof again | in use |
| Lean 4 | outside | the judge from outside | works by hand with Lean 4.14.0; it goes in the battery of the Acer |

## What is in here

| File | What it does |
| --- | --- |
| `lume_core.lume` | The core of the language, stated in Lume: 8 laws, checked by `lume certify formal/lume_core.lume`. |
| `lean/LumeCert.lean` | Reads the certificate of a program and has Lean prove every term of it from nothing, with no piece of Lume running. |
| `lean/LumeSource.lean` | Needs no certificate: reads the source, works out what each contract and law says, and proves it: whole numbers, truth values, text, lists, records, enums, `match`, and by induction laws over a type that contains itself. It shows which functions that call themselves end. It reports a `requires` that can never hold (`EMPTY`). |
| `lean/LumeAsm.lean` | The machine code: reads the source and the x86-64 code of `lumec`, follows every path, and proves that the answer is the one of the source. |
| `lean/LumeData.lean` | The machine code of text, lists, records, enums, `match`, numbers with a point, loops, more than six parameters, and functions that change the world outside (files, processes, cells): every path gives the value of the source, and leaves the world as the source does, effect by effect. |
| `lean/LumeRuntime.lean` | The arithmetic of the runtime, from its own code: `addv`, `__rt_sub`, `__rt_mul`, `__rt_div`, `__rt_mod`, `cmpv`, `eqv`, `mkint`, `rt_int`, `__rt_un2`, for every two whole numbers, small or in a box; and that they stop only where the result does not fit or the divisor is 0. |
| `lean/LumeBytes.lean` | The assembler: takes the bytes of a program for Windows apart again and lays them beside the text of the machine code: every instruction, every address, every byte of data, every function of the system. |
| `lean/LumeRules.lean` | The rules `lcert` uses are right: induction, termination, transition systems, arithmetic, reading and writing a store. |
| `lean/LumeCore.lean` | Numbers, texts, booleans, `let`, `if`, move, verify and effects: five theorems. |
| `lean/LumeLang.lean` | The language: functions that call themselves, functions as values, records, enums, `match`, lists, text, floats, numbers of 64 bits that trap, contracts, effects. Types are sound, a program has one answer, a proven program never breaks an `ensures`, the checks may go, and a part with no effect does not depend on the world outside. |
| `lean/LumeRun.lean` | Makes programs at random and runs them in the model of `LumeLang.lean`; `lume run` has to print the same. |
| `lean/LumeMem.lean` | Memory without a collector: owners, moves, borrows and arenas. No use after free, no double free, nothing left behind. |
| `lean/LumeTasks.lean` | Tasks that own what they touch: no race, the same answer in every order of the steps, and a place changes hands only by a message. |
| `lean/tests/` | What each judge has to accept and what it has to refuse. |

## How to run

One line for each step, in `formal/lean`, with Lean 4.14.0. Nothing is downloaded and no library is needed.

    # 1. the proofs: exit 0, and no `sorry` in what is printed
    lean LumeRules.lean;  lean LumeCore.lean;  lean LumeLang.lean;  lean LumeMem.lean;  lean LumeTasks.lean

    # 2. the tests of the judges
    LUME_CERT=tests/accept.json lean LumeCert.lean      # exit 0, 42 of 42
    LUME_CERT=tests/refuse.json lean LumeCert.lean      # exit 1, 0 of 15 confirmed
    LUME_CERT=tests/empty.json  lean LumeCert.lean      # exit 1, EMPTY
    LUME_SRC=tests/machine.src LUME_ASM=tests/machine.s     lean LumeAsm.lean    # exit 0, 7 proven, 1 left out: about 4 minutes
    LUME_SRC=tests/machine.src LUME_ASM=tests/machine_bad.s lean LumeAsm.lean    # exit 1, 6 not proven
    lean -o LumeCert.olean LumeCert.lean;  lean -o LumeAsm.olean LumeAsm.lean;  lean -o LumeLang.olean LumeLang.lean
    lean -o LumeSource.olean LumeSource.lean                                     # with LEAN_PATH=.
    LUME_SRC=tests/data.src LUME_ASM=tests/data.s     LEAN_PATH=. lean LumeData.lean   # exit 0: 24 proven
    LUME_SRC=tests/data.src LUME_ASM=tests/data_bad.s LEAN_PATH=. lean LumeData.lean   # exit 1: 14 proven, 10 not proven
    LUME_SRC=tests/state.src LUME_ASM=tests/state.s     LEAN_PATH=. lean LumeData.lean # exit 0: 19 proven
    LUME_SRC=tests/state.src LUME_ASM=tests/state_bad.s LEAN_PATH=. lean LumeData.lean # exit 1: 10 proven, 7 not proven, 2 left out
    LUME_SRC=tests/ends.src LEAN_PATH=. lean LumeSource.lean                     # exit 0: the 6 `yes_` end, the 5 `no_` are not shown to
    LUME_SRC=tests/source.src LEAN_PATH=. lean LumeSource.lean                   # exit 1: 5 proven, 2 not proven, 1 EMPTY
    LUME_SRC=tests/source_types.src LEAN_PATH=. lean LumeSource.lean             # exit 1: 10 proven, 14 not proven (the `no_`), 4 left out (`next`, the `out_`)

    # 3. a program
    lume certify app.src > app.cert.json;   LUME_CERT=app.cert.json lean LumeCert.lean
    LUME_SRC=app.src LEAN_PATH=. lean LumeSource.lean
    lumec < app.src > app.s;                LUME_SRC=app.src LUME_ASM=app.s lean LumeAsm.lean      # LUME_ONLY=f,g for some functions only

    LUME_SRC=app.src LUME_ASM=app.s LEAN_PATH=. lean LumeData.lean                     # LUME_SECONDS=120 for each function, LUME_SHOW=file tells each as it ends
    LUME_ASM=app.s LEAN_PATH=. lean LumeRuntime.lean                                   # exit 0: 10 pieces proven, about 12 minutes
    LUME_ASM=app.exe.s LUME_EXE=app.exe lean LumeBytes.lean                            # Windows: `lume build app.src -o app.exe` leaves app.exe.s
    # if Lean stops with "deep recursion": `ulimit -s 1000000`, and `lean --tstack=500000`

    # 4. the model against Lume
    LUME_RUN_SEED=1 LUME_RUN_COUNT=300 LUME_RUN_OUT=run1 LEAN_PATH=. lean LumeRun.lean
    lume run run1.src > run1.got;  cmp run1.got run1.expected;   each run1.trap*.src stops with a status other than 0

The `.olean` files are made, not kept: they do not go in the repository. A program of several modules is given to `lumec` and to `LumeAsm.lean` as one text, the `.bundled.src` that `lume build` leaves beside its output.

`NOT CONFIRMED`, `NOT PROVEN`, `NOT CLAIMED` (Lume itself does not say it is proven) and `EMPTY` end with status 1. What is `left out` is named, and is never a pass.

## What was run, 2026-12-22, Lean 4.14.0, against 2026.51.26

| Input | Result |
| --- | --- |
| the certificates of 81 programs of the repository | 4326 of the 4327 terms that Lume says are proven were confirmed |
| the one left | `list_sum` of `ai_authoring_ok.src`: `structural_recursion(list_sum)` is a claim with nothing in it to check |
| 208 more terms in the same certificates | Lume itself marks them not proven; they are not counted |
| 2825 programs at random, in the model and in Lume | the same answer in all; 45 of 45 that trap in the model stop in Lume |
| the machine code of 8 functions | 7 proven, 1 left out; the same with a mistake put in six of them: the six refused |
| the machine code of real modules, with `LumeAsm.lean` | tried on two of them; it reads few functions of each (14 of 99 in `los.src`), and their proofs were not run to the end |
| the machine code of 24 functions of the collector's model and of `lconcurrency` (`tests/data.src`), with lists, records, enums, text and divisions | **24 proven on every path**; with a mistake put in ten of them: the ten refused |
| the machine code of 19 more functions (`tests/state.src`): loops that the compiler writes twice, divisions as products, processes that are begun, eight parameters | **19 proven on every path**; with a mistake put in nine of them: seven not proven, two left out, none passes |
| the arithmetic of the runtime | **10 of 10 pieces proven**, 323 paths |
| `lcert.exe` beside its text | **129972 instructions and 7240 lines of data the same**, 44993 addresses go to their labels, 1563 places in memory do not overlap; four programs with one byte changed: the four refused |
| functions that call themselves, in 8 of the 12 modules | 71 shown to end, 9 not shown |
| the machine code of real modules, with `LumeData.lean` | not run to the end. The last long run, of 125 functions of `gc_proof`, `gfx`, `lconcurrency` and others with the version of that hour: 113 proven, 12 not (nearly all too slow). No mistake of Lume was confirmed among them |
| contracts from the source, `tests/source.src` | the five true ones proven, the two false ones refused, the empty one reported |
| contracts from the source, `tests/source_types.src`: text, lists, records, enums, induction, products, functions that read state | the 10 true ones proven, the 14 false ones refused, the 3 laws over a function that reads state left out |
| contracts from the source, 12 modules of Lume with what they import (`gc_proof`, `gfx`, `lconcurrency`, `los`, `lsafety_envelope`, `net`, `tensor` and five engines) | **361 contracts and laws proven, none not proven** (at 12:40; `LumeSource.lean` reads more since then, and these modules were not run again); the functions of a module that are not read are named: 81, of them 75 in `tensor`, that hold floats, tensors and tuples |
| the proofs | accepted, no `sorry`, only the three axioms of Lean |

Two mistakes of the compiler came out of `LumeRun.lean`; they are in section 1 of the next steps.

## What is not covered yet

The goal is that the certifier from outside covers all that Lume does and certifies. Today it does not cover:

- the tie between the models and the code of the compiler by proof: `LumeRun.lean` ties `LumeLang` to it by test; `LumeCore`, `LumeMem` and `LumeTasks` are tied to nothing;
- machine code: closures, `list[i]`, methods, a second version of a function that writes over its argument (`__rsr_..`), and functions with more than 512 ways or 300 paths, or longer than the time given: such a function is left out by name; other targets than x86-64; the bytes of programs that are not for Windows;
- numbers with a point: what `f64` makes of two numbers is a name for the prover: it proves that the program asks the runtime for the same thing in the same order, not that the answer is the one of IEEE 754;
- a function with no types written, given numbers with a point: for `-`, `*`, `/`, `%` and `<` of two values of no known type the theorem is about whole numbers;
- the runtime beyond whole numbers: texts, `slice`, `alloc`, the collector. `LumeData.lean` takes as given that they do what they are for, how a value lies in memory, and the cache of a field. What is taken as given is written at the top of each file;
- in the source: tuples, functions as values, `list[i]`, methods, `for`, a pattern inside a pattern, the names of constants (two contracts of `lume_quantum_nexus_engine` are left out for it), a text with a value in it. A law over a function that reads or changes the world outside is proven only when it holds whatever that function gives;
- what a text operation does (that `slice` or `contains` gives the right text): `LumeSource.lean` uses only that the same call gives the same answer;
- in a contract: a way on which a sum overflows or a division by zero happens stops the program, so nothing is promised of it, and nothing is said of whether it can happen;
- that a function ends, where no parameter is taken apart and no simple number gets smaller, and for functions that call each other in a circle;
- the code of `lcert`: its rules are proven right, that `lcert.src` follows them is only tested;
- contracts that stay `runtime_checked`, and a cycle budget beyond its comparison;
- in the models: owners inside records and lists, calls that take owners, a borrow that writes, the collector as a program.

What to do about each one: `build/windows-native/audit/CLAUDE_CODE_NEXT_STEPS_2026-12-22.md`, section 3.

Corrected on 2026-12-22, second version of `LumeSource.lean`: the first one could take a function that calls a function with state, itself not read, for a function of its
parameters, and so accept a false law about it. Now such a law is left out (`out_wrap`, `out_loops` in the tests). Use only the version that comes with this page.

This page changes with each step. What is not covered is written here, never implied.
