# The certifier from outside Lume

Lume is 100 % Lume: Lume generates Lume, for everything and for every system. The compiler, the runtime, the library, the prover and its kernel (`lcert`) are Lume.

The certifier from outside is the only piece of this project that is not Lume, and it only tests. It is not Lume on purpose: a judge that is made with the thing it judges
could repeat its mistakes. No build, installation or program needs it, and nothing of it goes into what Lume generates.

## The two certifiers

| Certifier | Written in | Role | State |
| --- | --- | --- | --- |
| `lcert` | Lume | Lume's own kernel: checks every proof again | in use |
| Lean 4 | outside | the judge from outside | works by hand with Lean 4.14.0; not in the CI yet |

## What is in here

| File | What it does |
| --- | --- |
| `lume_core.lume` | The core of the language, stated in Lume: 8 laws, checked by `lume certify formal/lume_core.lume`. |
| `lean/LumeCert.lean` | Reads the certificate of a program and has Lean prove every term of it from nothing, with no piece of Lume running. |
| `lean/LumeRules.lean` | The rules `lcert` uses are right: induction, termination, transition systems, arithmetic, reading and writing a store. |
| `lean/LumeCore.lean` | Numbers, texts, booleans, `let`, `if`, move, verify and effects: five theorems. |
| `lean/LumeLang.lean` | Functions that call themselves, records, enums, `match`, lists and contracts: types are sound, a program has one answer, a proven program never breaks an `ensures`, and the checks may go. |
| `lean/LumeMem.lean` | Memory without a collector: owners, moves, borrows and arenas. No use after free, no double free, nothing left behind. |
| `lean/tests/` | The tests of `LumeCert.lean`: what it has to confirm, what it has to refuse, and an empty contract it has to report. |

## How to run

    lume certify app.lume > app.cert.json
    LUME_CERT=app.cert.json lean formal/lean/LumeCert.lean

Exit 0: Lean confirmed every term. Exit 1: some term was not confirmed (`NOT CONFIRMED`), Lume itself does not say it is proven (`NOT CLAIMED`), or it belongs to a contract whose `requires`
can never hold (`EMPTY`). A term that is not read is never a pass.

## What was run, 2026-12-22, Lean 4.14.0

| Input | Result |
| --- | --- |
| the certificates of 78 programs of the repository, made by the version installed | 3321 of the 3322 terms that Lume says are proven were confirmed |
| the one left | `list_sum` of `ai_authoring_ok.src`: `structural_recursion(list_sum)` is a claim with nothing in it to check |
| 203 more terms in the same certificates | Lume itself marks them not proven; they are not counted |
| `tests/accept.json`, 35 of them from the tests of `lcert` | 42 of 42 confirmed |
| `tests/refuse.json`, false or malformed | 0 of 15 confirmed |
| `tests/empty.json`, `x > 0` and `x < 0` | reported EMPTY |
| `LumeCore.lean`, `LumeRules.lean`, `LumeLang.lean`, `LumeMem.lean` | accepted, no `sorry`, only the three axioms of Lean |

## What is not covered yet

The goal is that the certifier from outside covers all that Lume does and certifies. Today it does not cover:

- the certificates of `lchameleon.src`, `lcrypto_tls.src` and `lsentience.src`, that are over 200 kB and were not tried;
- the tie between a term and its source: only `lcert --check-source` checks it, inside Lume;
- the tie between the models and the compiler: `LumeCore`, `LumeLang` and `LumeMem` are written by hand, and no proof says that `lumec` follows them;
- the code of `lcert`: its rules are proven right, that `lcert.src` follows them is only tested;
- contracts that stay `runtime_checked`, and a cycle budget beyond its comparison;
- in the models: text beyond `LumeCore`, floats, closures, overflow, calls that take owners, owners inside records and lists, a borrow that writes, tasks, the collector as a program;
- the machine code that is generated.

What to do about each one: `build/windows-native/audit/CLAUDE_CODE_NEXT_STEPS_2026-12-22.md`, section 3.

This page changes with each step. What is not covered is written here, never implied.
