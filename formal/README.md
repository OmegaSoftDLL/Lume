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
| `lean/LumeSource.lean` | Needs no certificate: reads the source, works out what each contract and law says, and proves it: whole numbers, truth values, text, lists, records, enums, `match`, and by induction laws over a type that contains itself. It reports a `requires` that can never hold (`EMPTY`). |
| `lean/LumeAsm.lean` | The machine code: reads the source and the x86-64 code of `lumec`, follows every path, and proves that the answer is the one of the source. |
| `lean/LumeData.lean` | The machine code of text, lists, records, enums, `match`, and of numbers beside them: every path of it gives the value of the source. |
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
    LUME_SRC=tests/source.src LEAN_PATH=. lean LumeSource.lean                   # exit 1: 5 proven, 2 not proven, 1 EMPTY
    LUME_SRC=tests/source_types.src LEAN_PATH=. lean LumeSource.lean             # exit 1: 10 proven, 14 not proven (the `no_`), 4 left out (`next`, the `out_`)

    # 3. a program
    lume certify app.src > app.cert.json;   LUME_CERT=app.cert.json lean LumeCert.lean
    LUME_SRC=app.src LEAN_PATH=. lean LumeSource.lean
    lumec < app.src > app.s;                LUME_SRC=app.src LUME_ASM=app.s lean LumeAsm.lean      # LUME_ONLY=f,g for some functions only

    LUME_SRC=app.src LUME_ASM=app.s LEAN_PATH=. lean LumeData.lean                     # LUME_SECONDS=120 for each function, LUME_SHOW=file tells each as it ends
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
| the machine code of real modules, with `LumeData.lean` | in the works over 12 modules; what is run so far found no mistake of Lume that was confirmed, and long arithmetic is not proven in time |
| contracts from the source, `tests/source.src` | the five true ones proven, the two false ones refused, the empty one reported |
| contracts from the source, `tests/source_types.src`: text, lists, records, enums, induction, products, functions that read state | the 10 true ones proven, the 14 false ones refused, the 3 laws over a function that reads state left out |
| contracts from the source, 12 modules of Lume with what they import (`gc_proof`, `gfx`, `lconcurrency`, `los`, `lsafety_envelope`, `net`, `tensor` and five engines) | **361 contracts and laws proven, none not proven**; the functions of a module that are not read are named: 81, of them 75 in `tensor`, that hold floats, tensors and tuples |
| the proofs | accepted, no `sorry`, only the three axioms of Lean |

Two mistakes of the compiler came out of `LumeRun.lean`; they are in section 1 of the next steps.

## What is not covered yet

The goal is that the certifier from outside covers all that Lume does and certifies. Today it does not cover:

- the tie between the models and the code of the compiler by proof: `LumeRun.lean` ties `LumeLang` to it by test; `LumeCore`, `LumeMem` and `LumeTasks` are tied to nothing;
- machine code: floats, closures, functions with an effect, more than six parameters, long arithmetic (more than 300 paths, or longer than the time given: such a function is left out by name); other targets than x86-64; the bytes the assembler writes;
- the runtime itself: `LumeAsm.lean` and `LumeData.lean` take as given that `addv`, `eqv`, `alloc`, `count`, `slice` and the others do what they are for, how a value lies in memory, and the cache of a field. What they take as given is written at the top of each;
- in the source: floats, tuples, the names of constants (two contracts of `lume_quantum_nexus_engine` are left out for it), a pattern inside a pattern, `for`, parameters with a value of their own, functions as values, and functions that read or write state: a contract over one of these is left out by name;
- what a text operation does (that `slice` or `contains` gives the right text): `LumeSource.lean` uses only that the same call gives the same answer;
- in a contract: a way on which a sum overflows or a division by zero happens stops the program, so nothing is promised of it, and nothing is said of whether it can happen;
- that a function ends: `LumeSource.lean` and `LumeAsm.lean` say nothing of it; the terms `terminates` of a certificate do;
- the code of `lcert`: its rules are proven right, that `lcert.src` follows them is only tested;
- contracts that stay `runtime_checked`, and a cycle budget beyond its comparison;
- in the models: owners inside records and lists, calls that take owners, a borrow that writes, the collector as a program.

What to do about each one: `build/windows-native/audit/CLAUDE_CODE_NEXT_STEPS_2026-12-22.md`, section 3.

Corrected on 2026-12-22, second version of `LumeSource.lean`: the first one could take a function that calls a function with state, itself not read, for a function of its
parameters, and so accept a false law about it. Now such a law is left out (`out_wrap`, `out_loops` in the tests). Use only the version that comes with this page.

This page changes with each step. What is not covered is written here, never implied.
