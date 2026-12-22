# 62. What is trusted, the known holes, and every false statement the tools accepted

This page says what a result of Lume rests on that nobody proved, where the tools are known to be wrong or blind today, and
each time a tool of Lume said "proven", "verified" or "safe" of something false. A row is here only with a document of the
repository or a run behind it. Where no test guards a correction the row says **no test**.

The list for one program is not here: `lume certify FILE` works it out from the program and puts it in the certificate
(`assumed`, section 2). This page is what holds for every program.

Numbers in parentheses are rows of [the request ledger](47-request-ledger.md).

## 1. What is always trusted

Nothing below is proven. Each line says what stands in its place.

| Piece | What is taken as given | What stands in its place |
|---|---|---|
| The seed | `bootstrap/lume0`, the frozen first compiler that builds the first `lumec` | the compiler built by itself reaches a fixed point, and the seed's output is compared with the native one (`tests/harness/seed_safe_gate.src`, `tests/harness/trust_root_gate.src`) |
| The compiler `lumec` | that the program it writes does what the source says | tests; `lume tv FILE` validates typed integer functions against their x86-64 code, one function at a time, and states its own facts (W1, P1, M1, X10); nothing else is validated. `lume certify` does not run it: its certificate says `"translation":{"validated":"no"}` |
| The bundler `lmod` | that the bundle is the program: a certificate is about the bundle text, and `source_hash` is its hash | tests (`tests/namespaces`) |
| The assembler `lasm` | the bytes of each instruction, and the ELF, PE and Mach-O files | compared with GNU as by `tests/harness/lasm_gate.src`; not proven, and the certifier from outside does not see the bytes |
| The runtime | the routines of `compiler/stage1/rt/*.src` and the builtins | `builtins_regress_ok.src`; `lume tv-rt` validates 18 integer routines symbolically. A certificate names every builtin its proofs reach, with its row of `compiler/stage1/builtins_table.src` |
| The runtime floor | the assembly that is left in `runtime_core.lume`: the start of a program, the fast path of the allocator, the entry of the collector | tests of the collector (`tests/harness/gc_gate.src`, `gc_mutation_gate.src`) |
| The Windows layer and the Darwin layer | `win64_layer.s` and the Darwin layer: system calls of Linux answered by Windows and macOS | the same tests run on the three systems and are compared |
| The kernel `lcert` | that it accepts only true terms | its rules are stated in `formal/lean/LumeRules.lean`; that `compiler/stage1/lcert.src` follows them is only tested: lcert is **tested, not proven** (503) |
| The certifier from outside | Lean 4 and `formal/lean` | it runs by hand, on no machine of the project, and is in no battery (502). What it does not cover is in section 3 |
| Functions of C and other languages | every `extern "c"` function and every call through `std/cabi` and `lchameleon`: what the declaration says of them | nothing: a certificate lists each one a proof reaches |
| `unsafe` | every block and function marked `unsafe` | the reader: `lume audit unsafe` lists them, and a certificate lists each one a proof reaches |
| The system and the processor | the kernel of the system, its loader, the processor and its microcode | nothing |

## 2. What a certificate says of itself (`assumed`)

Since the version after 2026.51.26 the reply of `lume certify` has the object `assumed`, and the badge is never alone: it reads
`Lume Verified ✓ (N assumed: see `assumed`)`. `lume certify --assumed FILE` prints the same list as text.

| Field | What it holds |
|---|---|
| `extern` | each function of C that a function with an obligation reaches: `name`, `at` (file:line), `via` (the function that names it) |
| `foreign` | each `chameleon_` / `cabi_` call reached from outside those modules |
| `unsafe` | each `unsafe` reached: `in` (the function), `at`, `text` |
| `builtins` | each builtin reached: `effect`, `from` (Lume or the floor), `tested`, `asks_unsafe`, `validated` |
| `not_proven` | each obligation that is not `proven` and not a budget: `of` (contract, law, ..), `state`, `says`, and `imported` (`yes` when it belongs to a module the file uses) |
| `budgets` | each cycle budget: it is a comparison of a count made by the tools, not a proof about the machine |
| `translation` | that the program compiled was not compared with the source in this run |
| `trusted` | hashes of the tools that made the certificate (lcaas, lcert, lumec, lmod) and that the kernel is tested, not proven |
| `count` | the number of entries of the first six lists; the same number is `assumed_count` and the N of the badge |

`lume verify-cert --check-source FILE CERT` works the first six lists out again from the source and refuses a certificate that
hides an entry: [K0018] a function of C or a foreign call, [K0019] an `unsafe`, [K0020] a builtin, [K0021] an obligation not
proven or a budget, [K0022] a wrong count. Without `--check-source` only `not_proven`, `budgets` and the count can be checked, and
the reply says that the rest is the certificate's own word.

Limits of the list, known:

- reaching is by the names in the text of a function. It may list more than runs (a name in a branch never taken), and it
  follows no call the compiler adds by itself (`+` over decimals, `for`, the conversion of a closure);
- the facts of `lume tv` are not brought into a certificate: `certify` does not run it;
- `assumed` is not under `certificate_hash`. A changed list is caught by working it out again from the source, not by the hash;
- the version of Lume is not in a certificate, only the hashes of the tools.

## 3. Known holes, open today

| Ledger | What is wrong or not covered |
|---|---|
| 482 | a contract whose `requires` can never hold is `proven` and gets the badge; `ensures result == result` is proven in silence |
| 367 | `unsafe` was turned off by `let __lume_unsafe = 0` (refused since 2026.51.26); reopened 2026-12-22: a function named `__lume_..` skips the check of `unsafe`, and a program without `unsafe` ended with status 139 |
| 369 | `__lume_arr_new` / `__lume_arr_set` can still be named by a program (reopened 2026-12-22, by reading) |
| 372 | two `mut` parameters given the same cell run (the rule was closed for buffers only) |
| 373 | a buffer used after it was moved, through an alias made by a function that answers its parameter |
| 374 | a borrow of a local leaves its function through a record or a counted reference |
| 375 | a value of a `resource type` is lost without an error (`drop` of a record; a call whose name begins with `__lume_`) |
| 376 | [S0001] does not see `os_fork()`, `ch.send`, a lambda inside `spawn` / `shard` (by reading, not run) |
| 380 | the runtime keeps only the last 64 texts given to C; [R0207] lets `{p: buf_addr(b)}` pass |
| 382 | `cpu_cli`, `cpu_hlt` and `buf_addr` are not marked as asking `unsafe` in the builtins table |
| 503 | `lcert` is tested, not proven |
| 517 | the term `structural_recursion` of a function `f` in a certificate claims that `f` ends and gives nothing to check |
| 518 | 203 terms that `lume certify` itself marks not proven in 78 certificates were not read one by one |
| 519 | the tie between a term and its source is seen only by `lcert --check-source`, inside Lume |
| 520 | no proof ties the models in Lean to the compiler; they are written by hand |
| 521 | contracts that stay `runtime_checked`, and a cycle budget beyond its comparison: a certificate now lists them (`not_proven`, `budgets`) and the badge carries the count; the certifier from outside still does not judge them |
| 516 | the certificates of `lchameleon.src`, `lcrypto_tls.src` and `lsentience.src` were not tried by the certifier from outside |
| 505, 490 | the models do not hold floats, closures, overflow, tasks or the collector; nobody from outside judges the machine code |
| 508 | tests that no battery runs: `bootstrap/lume0/tests/run.sh` names its tests by hand. Of the guarding tests below it names `prover_fuzz_gate` and `cert_source_gate` only |

The rows 367 to 382 are in work for the version after 2026.51.26; [docs/61](61-memory-safety.md) has the rule each one breaks.
What the certifier from outside does not cover is listed whole in `formal/README.md`, "What is not covered yet".

## 4. Every false statement a tool accepted

A row is a case where a tool answered `proven`, `verified`, or accepted as safe a program that is not. "Had it" is a
version known to have the defect (the last one known, where the documents let it be told); "corrected in" is the first version
known to have the correction ("by" a version: that version has it, an earlier one may). Versions before 2026.51 are named by
their release.

| # | Ledger | Found | The false statement | Had it | Corrected in | The test that guards it |
|---|---|---|---|---|---|---|
| 1 | - | by 2026-11-08 | a certificate with no obligation at all was accepted as verified | before 1.1.0 | 1.1.0 | **no test** named by the changelog |
| 2 | - | by 2026-11-17 | the prover took every parameter for an integer: `fn cat(a, b) ensures result == b + a = a + b` was `proven` | 1.1.0 | 1.2.0 | `tests/harness/prover_fuzz.src` (`pf6_fixed_a`, `pf6_fixed_b`), run by `prover_fuzz_gate` |
| 3 | - | by 2026-11-17 | `total fn` over untyped values, and a `total fn` that recurs through its own contract (`requires f(n) > 0`), were said to end | 1.1.0 | 1.2.0 | the same |
| 4 | - | by 2026-11-17 | `simd_add4_i64` / `simd_sub4_i64` were modelled as `4 * (a + b)` with no range, though the lanes wrap; `lcaas` said `proven` where `lumec` kept the check | 1.1.0 | 1.2.0 | the same, and `pf6_fixed_c` |
| 5 | - | by 2026-11-17 | a callee above its caller's callee was invisible to the effects: a function with effects passed under `/ pure` | 1.1.0 | 1.2.0 | the same |
| 6 | - | by 2026-11-17 | `@bound(cycles: N)` did not count a `match` arm or a record field: a function of 300000 steps passed its budget | 1.1.0 | 1.2.0 | the same |
| 7 | - | by 2026-11-17 | one variable of the prover named two different bit operations (`bit_and`, `bit_or`, `bit_xor` of the same operands) | 1.1.0 | 1.2.0 | `pf6_fixed_c`, `pf6_kernel`, `pf6_wide_check`; the mutant `bv_key` of `tests/harness/claude_audit_gate.src` |
| 8 | - | by 2026-11-17 | `ensures` read a `let` of the body that shadowed a parameter: `fn f(x, y) ensures result == x = let x = y in x` was `proven` | 1.1.0 | 1.2.0 | `tests/harness/claude_audit_gate.src` (`cag_check_redteam_r4`); no battery runs it (508) |
| 9 | - | by 2026-11-17 | `requires` was no longer checked at run time once `ensures` was proven | 1.1.0 | 1.2.0 | the same |
| 10 | - | by 2026-11-17 | `bit_shl` was modelled as a multiplication without a range, and `bit_shr` of a negative number as a division | 1.1.0 | 1.2.0 | the same |
| 11 | - | by 2026-11-17 | a parameter could spell the prover's own symbol of a quantifier; a witness of `exists_range` could be captured | 1.1.0 | 1.2.0 | the same |
| 12 | - | by 2026-11-17 | a function of the program named like a builtin (`clone`, `verify`, `dec_add`) was verified as that builtin | 1.1.0 | 1.2.0 | the same |
| 13 | - | by 2026-11-17 | the kernel `lcert` accepted two false proof terms (witness capture, collision of the quantifier symbol) | 1.1.0 | 1.2.0 | the same, and the tests of `compiler/stage1/lcert.src` |
| 14 | 277 | 2026-12-19 | `lcert --check-source` did not check `obligations[].obligation` and `proof_terms[].params`: a forged certificate was bound to a source; a circular fixed point stood for an induction | 2026.51.17 | by 2026.51.23 | `tests/harness/audit_2026_12_19_gate.src` (`test_audit_prv_c1_circularity_and_binding`); no battery runs it (508) |
| 15 | 278 | 2026-12-19 | over f64, `x == x` and an order were proven though NaN breaks them | 2026.51.17 | by 2026.51.23 | the same gate (`test_audit_prv_c2_nan_eq_and_ord`) |
| 16 | 279 | 2026-12-19 | a program with f64 was proven with the integer rules when the kind of a value was decided after the proof; a proof kept in `LUME_PROOF_CACHE` could be given to another program | 2026.51.17 | done 2026-12-20 (the ledger names no version) | the same gate (`test_audit_probe_p8_prv_c3_varin_f64_unsound`, `test_audit_f3_prv_c3_proof_cache_isolation`) |
| 17 | 280 | 2026-12-19 | a parameter with a scalar annotation was marked as uniquely owned. The auditor did not reproduce a wrong program: closed as a defence | 2026.51.17 | done 2026-12-20 (the ledger names no version) | **no test** named by the ledger |
| 18 | 281 | 2026-12-19 | the rules of owners ([O0002]) were not applied inside `requires` / `ensures`: a contract could use a value already given away | 2026.51.17 | done 2026-12-20 (the ledger names no version) | the same gate (`test_audit_probe_p10_prv_c5_contract_own_rejected`) |
| 19 | 282 | 2026-12-19 | an `ensures` that stops the program (`"a" + x` with a number) was taken for true and its check left out | 2026.51.17 | done 2026-12-20 (the ledger names no version) | **no test** named by the ledger |
| 20 | 283 | 2026-12-19 | a law over a parameter that shadows a function was proven with the body of the function: `fn g(x: int) -> int = 1` and `law bogus(g, x: int) = g(x) == 1` answered `proven` | 2026.51.17 | by 2026.51.23 | the same gate (`test_audit_prv_h7_shadowed_callees`) |
| 21 | 284, 285 | 2026-12-19 | a value of a `resource type` could leak or be closed twice through a closure, a field or a partial `own`; a live borrow was not seen through a lambda, `shard` or a handler | 2026.51.17 | by 2026.51.23 | **no test** named by the ledger (the rows 375 and 374 are the same rules, open again) |
| 22 | 287 | 2026-12-19 | a contract with `requires` and no `ensures` was reported `proven` by `lcaas` and `lcert` | 2026.51.17 | by 2026.51.23 | the same gate (`test_audit_prv_h11_requires_only`) |
| 23 | 288 | 2026-12-19 | the count of cycles of `lcert` for `@bound` left out `match`, loops, fields and records that the compiler counts: a budget could be confirmed with a smaller count | 2026.51.17 | by 2026.51.23 | **no test** named by the ledger |
| 24 | 355 | 2026-12-21 | a false law about a function that reads or changes state was proven and certified (`law same(x: int) = next() == next()` while the program prints false); `x - x == 0` over f64 too | 2026.51.25 | 2026.51.26 | `scripts/global_state_selftest.src`; no battery runs it (508) |
| 25 | 482 | 2026-12-22 (known since the round 6 report, item 53) | a contract that is impossible gets the badge: `requires x > 0 requires x < 0 ensures result == 99` is `proven`, "Lume Verified", status 0 | 2026.51.26 and the sources after it | open | **no test** |
| 26 | 366 to 382 | 2026-12-21 | the memory audit: programs without `unsafe` that break memory were accepted. Each case and its state is a row of [docs/61](61-memory-safety.md) and of the ledger; nine are open again (section 3) | 2026.51.25 | part in 2026.51.26 | by row, in docs/61; the reopened ones have **no test** that holds |

### 4.1 Other answers that were false

These are not verdicts of a proof; a tool or a document said something that was not so.

| # | Ledger | Found | What was false | Had it | Corrected in | The test that guards it |
|---|---|---|---|---|---|---|
| 27 | 160 | 2026-12-17 | a target left a contract check out and called it "proven" when only samples supported it; the `qasm3` target wrote one fixed circuit whatever the program was | before 2026.51 | by 2026.51 (`ltgproof.src`, `lqasm.src`) | **no test** in `ltgproof.src` itself; the tests of `lqasm.src` simulate the circuits |
| 28 | - | 2026-12-17 | "204 programs the same on WebAssembly and native": `lume run FILE --target wasm32-web-dom` ignored the option, so native was compared with native | before 2026.51 | by 2026.51 | `scripts/devloop_selftest.src` |
| 29 | - | 2026-12-18 | a function that ends by calling itself with more than 6 parameters took a number that does not fit 63 bits for an address: a wrong answer without an error | the trees before 2026.51 | 2026.51 (149841fb) | `tests/runtime/loop_many_params_ok.src` |
| 30 | - | by 2026-12-19 | a loop that keeps numbers in registers lost an error (a read outside a buffer, an overflow) when the value was used on one path only | 2026.51 to 2026.51.15 | 2026.51.16 | `tests/runtime/tight_loops_ok.src` |
| 31 | - | 2026-12-22 | the first `formal/lean/LumeSource.lean` could take a function that calls a function with state for a function of its parameters, and accept a false law about it | the first version of 2026-12-22 | the second version of 2026-12-22 | `formal/lean/tests/source_types.src` (`out_wrap`, `out_loops`); it runs by hand (502) |

## 5. How this page is kept

A false statement found gets its row here the day it gets its number in the ledger, with the version that had it. The row gets its
"corrected in" and its test when the correction is in a version; a row with **no test** is a debt, not a closed case.
