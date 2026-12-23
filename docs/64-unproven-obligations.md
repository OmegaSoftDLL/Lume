# 64. The obligations `lume certify` does not prove, one by one

Ledger 517, 518, 536, 547a and 620 to 629. Made on 2026-12-23 on Windows from the tree of 2026.51.28 plus the prover and kernel steps
that this page names (they go in 2026.51.29; the run before is the one of the tools of 2026.51.27). The list is every tracked source under `compiler/stage1`, `examples`, `tests` and
`formal/lean/tests` with a `requires`, an `ensures` or a `law` that `lume certify FILE` answers for: 87 files.

How it was made: `lume certify FILE` for each file with the tools of 2026.51.27 (before) and with the tools of this
change (after); every row of `obligations` whose status is not `proven` was read. The two runs were compared row by row
(file, name, kind, position): no row that was `proven` before is anything else after (0 lost, 183 more proven). 129 rows
are in the run after and not in the run before: 128 are the rows of the two files that had no certificate before
(`levolve.src`, `lneural_cartridge.src`) and one is the `termination` row S10 gave `tri` of `formal/lean/tests/source.src`. One
row of the run before is not in the run after: the `call_requires` of that `tri`, which is proven now, and a proven call
has no row (S14). 55 files were `Lume Verified` before, 70 after.

## Verdicts

- **a**: provable by a sound step the prover or the kernel lacked. The step was added to both
  (`compiler/stage1/lume/06b_phase3.src`, `compiler/stage1/lcert.src`, `compiler/stage1/lcaas.src`), with a test and a
  false neighbour in `compiler/stage1/prover_kernel_ok.src`.
- **b**: provable once the source says what it needs. The source says it now.
- **c**: false. None was found outside the cases of the external certifier, which are false on purpose (**kept**).
- **d**: outside what the prover decides; the fragment is named in the row. The clause is still checked when the
  program runs (`runtime_checked`), and the certificate lists it under `assumed.not_proven`.

| verdict | rows |
|---|---|
| a | 171 |
| b | 13 |
| c | 0 |
| d | 56 |
| kept (false, empty or vacuous on purpose, `formal/lean/tests`) | 25 |
| d, budget rows (`budget_checked`: cycles and stack) | 1431 |

A row of a module is counted in each file whose certificate carries it (the laws of `std/deflate` are in four
bundles). `compiler/stage1/levolve.src` and `compiler/stage1/lneural_cartridge.src` had no certificate before (they
import the amalgamated compiler, which was not there); their rows are those of the run after, so the ten rows of the
compiler's scanners that S10 closed in them (`numendn`, `decimalendn`, `numend`, `decimalend`, `findcloseb`, in each)
are not in the table: they are `proven` in both certificates. The two calls of `decscan` inside itself (S14) are not there
either: proven, they have no row.

## The steps (verdict a)

- **S1** A clause over a sum when each part has a strict bound of its own: the elimination lost a pair whose constants
  pass 64 bits; it is tried again in an order that loses none (`vfm_un3`, `vfm_un_c`).
- **S2** The sign of a product under `/` and `%` (`v * (a - b) / 10000 >= 0`): `vdiv_nonneg`, `vmx_*`; in the kernel
  `lk_nonneg_prod` with `lk_nia_enrich_hyps` and the one-sided `lk_nia_mixed_pair`.
- **S3** A callee whose body is a `let` around an `if`, also as an operand: `vlift_e`, `vlift_hoist`,
  `vprove_body_let_in`.
- **S4** A chain of three calls: the fuel of unfolding is 3 (`vlift_ok`).
- **S5** A law keeps its written parameter types in a program with an `impl` of an operator (`t4_resolve_st`): its
  comparisons were calls of the dispatcher, which no proof reads. This closed about 70 laws of modules in each large
  bundle.
- **S6** Each variable is tried first in a system of 2 to 4 variables with a coefficient that is not 1 or -1
  (`vfm_orders`, `lk_fm_orders`): `i % 2 == 1` and `i >= 4` give `i >= 5`.
- **S7** The test of an `if` in a law gets the facts of a written divisor (`vdl_e`); in the kernel a comparison used as
  a hypothesis gets them (`lk_cmp_dh`).
- **S8** A test the model cannot read (two texts compared) says nothing: both sides are proven without it
  (`vprove_body_cl`, `vprove_goal_cl`, `lk_sp_blind`).
- **S9** The kernel knows what four builtins answer: `buf_len` and `count` from 0 up, `buf_get` 0 to 255,
  `buf_bits_write` the next position or -1 (`lk_bi_fact`, `lk_prove_let_bi`; the term of such a function is
  `(let ?bi.result (call) clause)`, made by `cs_bi_leaf` and made again from the source by `sb_leaf`). A program that
  declares a function with one of the four names is refused ([K0014], `sb_bi_shadow`).

- **S10** (ledger 622) A clause over the result of a recursion over an index. A measure is looked for without a
  `terminates` clause (`n - i`; also one read from a test of the body, `n - (i + m)`: `tot_gcands`, `tm_part_hyps`); the
  function gets a `termination` row (`cs_kt_term`), and with that row proven its contract enters the kernel's table
  (`lk_ct_table_wf`) and is used at the call of itself and at its callers. For that the kernel reads clauses none / one /
  several, names a call only where it always runs (`lk_ind_ucall`), gives one name to one call over two trees
  (`lk_ind_srw`), zips a contract of two parts with its tests (`lk_ind_zip`), reads a `let` over a tree that ends in a
  call (`lk_ind_blet`), a written text as one atom (`lk_text_end`), and a `let` of a text as a name nothing is known of
  (`lk_prove_let_unk`; in the prover `vlet_text`). The function declares its parameter types and `-> int`; a function
  with no measure lends nothing (false neighbours in the tests). A measure over `count(s)` is read since S14.
- **S11** (ledger 623) A name between two written numbers at most 64 apart is tried value by value when nothing else
  closes the clause (`lk_en_sx`: the law `i < 0 or i > 28 or P(i)`, or the bounds among the hypotheses; one name; the
  clause without binders). Each value is a proof of its own by the same engine.
- **S12** (ledger 620) A sum written through the operator of a trait is differentiated under `lume check` as under
  `lume build` (`cs_n4_trop`): `track_l_domains_ok.src` was refused with [N0400] by lcaas, which the kernel reported as
  [K0014].
- **S13** (ledger 517, 629 e) A recursion on a part of a parameter that a pattern bound (the tail of a list, a field of a
  variant of any `enum` of the program) is a proven `termination`. The term is the descent of the sizes,
  `(structural f (measure (size p0) ..) (call (and (sub V Pk)) (size a0) ..) ..)`: with `(sub V P)` read as "V is a proper
  part of P", every call must be a lexicographic descent of the measure. The kernel checks that (`lk_sr_term`) and, with
  the source, makes the calls and the hypotheses again from the patterns (`sb_bind_struct`); a function that does not
  call itself has the term `nonrecursive(f)`, checked against its body. Both rows were `structural_checked` and counted
  with the budgets; they are `proven` and counted with the proofs. A certificate made before is still read
  (`lk_sr_shape`). False neighbours: a call on the parameter itself, a call on a value built from the parts, a `proven`
  row over a bare claim.
- **S14** (ledger 629 d) `count(s)` of a name inside a comparison is a number the prover reads: named by the value the
  name stands for (the handle of the parameter or of the `let` that bound it: a name bound again is another number), the
  same on both sides of a path, zero or more wherever it was evaluated, equal to a `let n = count(s)` (`vcn_key`,
  `vcn_lin`, `vcn_rows`, `vbi_alts`). Before, `i < count(s)` was a call the model did not read: it said nothing and cost
  one of the three rounds of lifting, so a path with three other unread tests before it lost every fact, `i >= 0` with
  them. The law of a call of a function inside itself is asked with the written types of the function and over the names
  its path bound with a `let` (`cs_rec_lt`, `cs_rec_more`). With it a scanner that tests `i >= count(s)` has the measure
  `count(s) - i` (S10) with no length parameter. False neighbours: a call one step back, the count of another text, a
  name bound again, a scanner that calls itself at the same place.
- **S15** (ledger 629 c) A test of several parts that is not read whole is first tried without it (`vsp_both`): when each
  side holds with no fact of the test, the whole holds. Only then is it taken apart, as the kernel does since S10. It
  proves nothing new; `lume prove` of `lk_atom_end` alone went from 13 s to 1 s.

The "what was done" column of a row with verdict a names the step by the form of its term.

## The showcases

| file | before | after |
|---|---|---|
| `examples/apps/verified_accounting/main.src` | 6 of 7, not verified | 7 of 7, verified |
| `examples/apps/brasil_public_id/main.src` | 8 of 9, not verified | 9 of 9, verified |
| `examples/apps/dfe_pix_bacen/main.src` | 7 of 11, not verified | 11 of 11, verified |
| `examples/apps/omniroute_guard/main.src` | 6 of 8, not verified | 8 of 8, verified |
| `examples/apps/sovereign_llm_router/main.src` | 19 of 25, not verified | 25 of 25, verified |
| `examples/apps/agent_desk/main.src` | 158 of 329, not verified | 225 of 329, not verified: 97 budget rows and the 7 rows of `std/deflate` below (d) |
| `examples/topics/06_contracts.src` | 3 of 3, not verified | 3 of 3, verified |
| `compiler/stage1/lume_llm_core.src` | 25 of 31, not verified | 31 of 31, verified |
| `tests/language/model_ok.src` | 9 of 16, not verified | 9 of 16, not verified: 6 budget rows and `held` (d) |
| `tests/prove/builtin_contracts_ok.src` | 4 of 4, not verified | 4 of 4, verified |

The documents say the counts of this table: `lume manual` (EN and PT), `docs/38`, `skills/lume/SKILL.md`. No document
says "N of N" for `agent_desk` or `model_ok`.

## Why the certificate itself does not carry the fragment

A row of `obligations` is bound to the source by the kernel (`sb_bind_ob`) and read by the certifier in Lean
(`formal/lean`, which is not changed): its fields stay as they are. The reason of each row not proven is on this page,
and the certificate names the row under `assumed.not_proven`.

Ledger 627: a field for the reason outside the rows (in the entries of `assumed.not_proven`) was looked at and not
added. The reason is a judgement written by hand on this page, not something the kernel derives: a text in the
certificate that the kernel cannot work out again from the source would be the only part of it that
`lume verify-cert --check-source` does not check. The certificate keeps to what is checked.

## Budget rows

A `budget_checked` row is a count of cycles or of stack that the program measures when it runs, against a number
written in the source. It is not a statement about the text of the program: proving it needs a model of the cost of
each instruction of the machine, which neither the prover nor the kernel has. The 1431 budget rows stay as they are; a certificate whose only open rows are budgets is
`Lume Verified` with the count in the badge (`agent_desk`: 97, `model_ok`: 6).

## Files that were not verified with no row left to prove (ledger 620, 621)

- `compiler/stage1/track_l_domains_ok.src`: verified now, 63 proven and 33 budget rows (S12).
- `compiler/stage1/ai_authoring_ok.src`: 3 of 3 proven since S13 (`list_sum`), and not verified: `lume check` refuses the
  file on purpose ([A0003], a value of no proven origin answered by a trusted function; ledger 469), and a program the
  compiler refuses is never verified.
- `examples/06_traits_generics.lume`, `examples/diagnostics/T0607_clause_not_bool.fixed.src`,
  `tests/cli/empty_contract_ok.src`, `tests/kernel/stack_bound.lume`, `tests/runtime/frame_records_ok.src`: 0 rows. A
  certificate with no row is verified now, and its badge says what that means: `Lume Verified ✓ (no row: this program
  has no ensures, law, measure or bound to prove; a requires is checked at run time where the function is called; 0
  obligations; N assumed: see `assumed`)` (`lk_counts_ok`, `lk_badge_empty`; laws
  `lk_no_rows_is_verified_only_with_no_count`, `lk_no_rows_is_never_verified_when_a_check_failed`). A program the
  compiler refuses, or an empty certificate whose head counts a proof, is not verified.

## Every file with a row that was not proven

### `compiler/stage1/ai_authoring_ok.src`

Before: 2/3, not verified. After: 3/3, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `list_sum` | termination | `terminates(list_sum) by strict structural recursion` | a | S13 (ledger 517): a recursion on the tail a pattern bound. The term is the descent of the sizes, `(structural f (measure (size xs)) (call (and (sub t xs)) (size t)))`; the row is `proven`, the kernel checks the term and makes it again from the patterns of the source |

### `compiler/stage1/db.src`

Before: 4/6, verified. After: 4/6, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 2.

No other row.

### `compiler/stage1/deflate.src`

Before: 12/22, not verified. After: 15/22, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `inflate_buf_max` | contract | ` => (or (== (field result ok) 0) (<= (field result n) max_out))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `inflate_gives_the_bytes_of_the_stream` | law | `(== (df_same (inflate_buf (field z b) (field z off) (field z n)) (rfd_inflate (field z b) (field z off) (field z n))) 1)` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `deflate_stands_for_its_input` | law | `(or (or (< level 0) (> level 9)) (== (df_round (field z b) (field z off) (field z n) (deflate_level (field z b) (field z off) (field z n) level)) 1))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `lbase_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lbase i) (rfd_lbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lext i) (rfd_lext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dbase_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dbase i) (rfd_dbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dext_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dext i) (rfd_dext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `clorder_in_range` | law | `(or (or (< i 0) (> i 18)) (and (>= (df_clorder i) 0) (<= (df_clorder i) 18)))` | a | order of elimination and the facts of a written divisor in the test of an `if` (S6, S7): proven |
| `lbase_in_range` | law | `(or (or (< i 0) (> i 28)) (and (>= (df_lbase i) 3) (<= (df_lbase i) 258)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `dbase_in_range` | law | `(or (or (< i 0) (> i 29)) (and (>= (df_dbase i) 1) (<= (df_dbase i) 24577)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |

### `compiler/stage1/gfx.src`

Before: 41/77, verified. After: 41/77, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 36.

No other row.

### `compiler/stage1/lchameleon.src`

Before: 161/258, verified. After: 161/258, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 97.

No other row.

### `compiler/stage1/lconcurrency.src`

Before: 23/37, verified. After: 23/37, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 14.

No other row.

### `compiler/stage1/levolve.src`

Before: , not verified. After: 57/63, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 1.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `decscan` | contract | `(>= i 0) (>= scale 0) (>= digits 0) (>= past 0) => (>= (field result scale) scale)` | d | the result is a record made at the end of a recursion (`result.scale >= scale`): S10 uses the contract of a function that answers an integer; the body is also over the size the kernel reads in one term |
| `parsevariantend` | contract | `(>= ar 0) => (== (isnil (field result items)) 0)` | d | `isnil(result.items) == 0`: a field of a record that holds a list, made by `parsevariantcons` from a parser result; no integer in the clause |
| `tifn3` | contract | `(== (len env) (len ps)) => (== (len (field result iptypes)) (len ps))` | d | `len(result.iptypes) == len(ps)` through `tiptypes(env, subst)`, a recursion over a list: needs the length law of `tiptypes` used inside an `ensures`; the term is also over the size the kernel reads |
| `henv0` | contract | `(>= i 0) => (== (len result) (len ps))` | d | `len(result) == len(ps)` by recursion over the list `ps` in a `match`: induction over a list is done for a `law`, not for the `ensures` of a function |
| `hbind` | contract | `(>= n 0) => (== (isnil result) 0)` | d | `isnil(result) == 0` over a list the body builds with `Cons`: the clause is about a list, not an integer; the prover and the kernel read constructors only in the induction of a law |

### `compiler/stage1/lneural_cartridge.src`

Before: , not verified. After: 59/65, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 1.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `decscan` | contract | `(>= i 0) (>= scale 0) (>= digits 0) (>= past 0) => (>= (field result scale) scale)` | d | the result is a record made at the end of a recursion (`result.scale >= scale`): S10 uses the contract of a function that answers an integer; the body is also over the size the kernel reads in one term |
| `parsevariantend` | contract | `(>= ar 0) => (== (isnil (field result items)) 0)` | d | `isnil(result.items) == 0`: a field of a record that holds a list, made by `parsevariantcons` from a parser result; no integer in the clause |
| `tifn3` | contract | `(== (len env) (len ps)) => (== (len (field result iptypes)) (len ps))` | d | `len(result.iptypes) == len(ps)` through `tiptypes(env, subst)`, a recursion over a list: needs the length law of `tiptypes` used inside an `ensures`; the term is also over the size the kernel reads |
| `henv0` | contract | `(>= i 0) => (== (len result) (len ps))` | d | `len(result) == len(ps)` by recursion over the list `ps` in a `match`: induction over a list is done for a `law`, not for the `ensures` of a function |
| `hbind` | contract | `(>= n 0) => (== (isnil result) 0)` | d | `isnil(result) == 0` over a list the body builds with `Cons`: the clause is about a list, not an integer; the prover and the kernel read constructors only in the induction of a law |

### `compiler/stage1/lsafety_envelope.src`

Before: 2/3, verified. After: 2/3, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 1.

No other row.

### `compiler/stage1/lsentience.src`

Before: 432/704, not verified. After: 432/704, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 269.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `q_pipe_add_gates` | contract | `(>= delta 0) => (and (== (field result logical_qubits) (field frame logical_qubits)) (== (field result active_gates) (+ (field frame active_gates) delta)))` | d | a record changed through a pipeline of functions held in fields: the prover follows no function value |
| `q_pipe_boost_fidelity` | contract | ` => (and (== (field result logical_qubits) (field frame logical_qubits)) (== (field result fidelity_permille) 999))` | d | a record changed through a pipeline of functions held in fields: the prover follows no function value |
| `q_ergonomics_10_10_pipeline` | contract | `(and (and (and (>= q 1) (<= q 256)) (>= g0 0)) (<= g0 1000000000000)) => (== result (+ (+ (+ q 999) g0) 12))` | d | a record changed through a pipeline of functions held in fields: the prover follows no function value |

### `compiler/stage1/lstd.src`

Before: 70/117, verified. After: 70/117, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 47.

No other row.

### `compiler/stage1/lume_continuum_nexus_engine.src`

Before: 170/295, verified. After: 170/295, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 125.

No other row.

### `compiler/stage1/lume_egm_engine.src`

Before: 73/129, verified. After: 73/129, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 56.

No other row.

### `compiler/stage1/lume_llm_core.src`

Before: 25/31, not verified. After: 31/31, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `llm_binary_1bit_mac` | contract | `(and (and (>= x (- 0 127)) (<= x 127)) (or (== bit_sign 1) (== bit_sign (- 0 1)))) => (and (>= result (- acc 127)) (<= result (+ acc 127)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_ternary_158bit_mac` | contract | `(and (and (and (>= x (- 0 127)) (<= x 127)) (>= trit (- 0 1))) (<= trit 1)) => (and (>= result (- acc 127)) (<= result (+ acc 127)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_ternary_dot3_relu` | contract | `(and (and (and (and (and (and (and (and (and (and (and (>= x0 (- 0 127)) (<= x0 127)) (>= x1 (- 0 127))) (<= x1 127)) (>= x2 (- 0 127))) (<= x2 127)) (>= w0 ...` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `llm_lfm3_liquid_step` | contract | `(and (and (and (>= h_prev 0) (>= u_in 0)) (>= decay_permille 0)) (<= decay_permille 1000)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `llm_dspark_accepted_step` | contract | `(and (and (>= draft_k 1) (>= matched_k 0)) (<= matched_k draft_k)) => (and (>= result 1) (<= result (+ draft_k 1)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_cegis_repair_price_cents` | contract | `(and (and (>= llm_price_cents 0) (> html_anchor_cents 0)) (>= max_delta_cents 0)) => (and (>= result (- html_anchor_cents max_delta_cents)) (<= result (+ htm...` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |

### `compiler/stage1/lume_ncm_engine.src`

Before: 102/177, verified. After: 102/177, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 75.

No other row.

### `compiler/stage1/lume_opentpu_engine.src`

Before: 140/244, verified. After: 140/244, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 104.

No other row.

### `compiler/stage1/lume_pingora_proxy_engine.src`

Before: 68/107, verified. After: 68/107, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 39.

No other row.

### `compiler/stage1/lume_quantum_nexus_engine.src`

Before: 55/99, verified. After: 55/99, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 44.

No other row.

### `compiler/stage1/lume_reversa_engine.src`

Before: 52/94, verified. After: 52/94, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 42.

No other row.

### `compiler/stage1/net.src`

Before: 43/68, verified. After: 43/68, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 25.

No other row.

### `compiler/stage1/tensor.src`

Before: 9/15, verified. After: 9/15, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 6.

No other row.

### `compiler/stage1/track_l_domains_ok.src`

Before: 48/96, not verified. After: 63/96, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 33.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `net_vlan_lower_bound_sound` | law | `(if (and (>= (__tr_cmp vid 1) 0) (<= (__tr_cmp vid 4094) 0)) (== (net_vlan_id_valid vid) 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `net_mpls_ttl_decreases` | law | `(if (>= (__tr_cmp ttl 1) 0) (== (net_mpls_ttl_step ttl) (__tr_sub ttl 1)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `net_ansi50_sound` | law | `(if (and (> (__tr_cmp pickup 0) 0) (>= (__tr_cmp i_amp pickup) 0)) (== (net_ansi50_trip_decision i_amp pickup) 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `net_ansi27_undervoltage_sound` | law | `(if (and (< (__tr_cmp uv ov) 0) (< (__tr_cmp v uv) 0)) (== (net_ansi27_59_code v uv ov) 27) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `net_ansi59_overvoltage_sound` | law | `(if (and (< (__tr_cmp uv ov) 0) (> (__tr_cmp v ov) 0)) (== (net_ansi27_59_code v uv ov) 59) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `net_ansi81_nominal_no_trip` | law | `(if (and (and (< (__tr_cmp u o) 0) (>= (__tr_cmp f u) 0)) (<= (__tr_cmp f o) 0)) (== (net_ansi81_trip_decision f u o) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `conduit_infinite_session_rejected_law` | law | `(if (or (<= (__tr_cmp timeout_min 0) 0) (> (__tr_cmp timeout_min 15) 0)) (== (conduit_admin_timeout_ok timeout_min) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `conduit_ha_order_mismatch_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp cnt 0) 0) (>= (__tr_cmp hello_ms 1) 0)) (>= (__tr_cmp hold_ms 1) 0)) (or (< (__tr_cmp seq_a seq_b) 0) (> (__tr_cmp seq_a seq...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `conduit_severity_monotonic_law` | law | `(if (and (and (and (and (and (>= (__tr_cmp base_rank 0) 0) (<= (__tr_cmp base_rank 4) 0)) (>= (__tr_cmp exp_b 0) 0)) (<= (__tr_cmp exp_b 1) 0)) (>= (__tr_cmp...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ot_goose_replay_reset_detected_law` | law | `(if (and (>= (__tr_cmp st 0) 0) (>= (__tr_cmp sq_prev 1) 0)) (== (ot_goose_state_transition_code st st sq_prev 0 4) 2) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mesh_nat_token_preservation_law` | law | `(if (and (and (and (>= (__tr_cmp ip_tokens 0) 0) (>= (__tr_cmp node_tokens 0) 0)) (>= (__tr_cmp cost 1) 0)) (< (__tr_cmp node_tokens cost) 0)) (== (mesh_atom...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mesh_dht_hierarchy_law` | law | `(if (and (and (and (>= (__tr_cmp hub_rtt 0) 0) (<= (__tr_cmp hub_rtt 999999) 0)) (>= (__tr_cmp agent_rtt 0) 0)) (<= (__tr_cmp agent_rtt 999999) 0)) (and (< (...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mesh_raft_quorum_intersection_law` | law | `(if (and (and (and (and (>= (__tr_cmp n 1) 0) (>= (__tr_cmp votes_a 0) 0)) (>= (__tr_cmp votes_b 0) 0)) (> (__tr_cmp (__tr_rmul votes_a 2) n) 0)) (> (__tr_cm...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ui_modal_always_above_parent_law` | law | `(if (>= (__tr_cmp parent_z 0) 0) (> (ui_modal_z_index parent_z 1) parent_z) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `db_wal_ops_strictly_increasing_law` | law | `(if (and (>= (__tr_cmp ops 0) 0) (>= (__tr_cmp d 1) 0)) (> (db_wal_ops_monotonic ops d) ops) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |

### `compiler/stage1/vec.src`

Before: 5/9, verified. After: 5/9, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 4.

No other row.

### `compiler/stage1/win64_gui_and_interp_regression_ok.src`

Before: 4/10, not verified. After: 5/10, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 5.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `ui_split_horizontal` | contract | `(and (and (and (and (>= total_w 200) (>= left_pct 10)) (<= left_pct 90)) (>= gap 0)) (<= gap 32)) => (and (>= result 0) (<= result total_w))` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |

### `examples/04_errors_optionals.lume`

Before: 0/1, not verified. After: 0/1, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `divide` | contract | `(>= a 0) => (if (__lume_bad result) true (let result (__lume_val result) (<= (* result b) a)))` | d | `ensures result * b == a or ..` after `a / b` with `b` a parameter: a quotient by a parameter times that parameter. The prover and the kernel know the facts of a quotient by a written number only (`vlin_div_hyps`, `lk_collect_div_hyps`). The `T ! E` result is not the reason: a clause over a `T ! E` result with `a / 2` is proven (test `test_a_clause_over_a_result_that_may_be_an_error`) |

### `examples/06_traits_generics.lume`

Before: 0/0, not verified. After: 0/0, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `examples/07_contracts_defer.lume`

Before: 0/2, not verified. After: 0/2, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `Account` | invariant | `(>= balance 0)` | d | an `invariant` of a record type (`balance >= 0`): it is checked where a value is made and after each `mut` function; a proof needs every function that changes the record to keep it, which is the row of `withdraw` (fields of a record, above) |
| `withdraw` | contract | `(> amount 0) => (let _old_acct acct (let _mr_ result (let acct (field _mr_ _1) (let result (field _mr_ _0) (if (__lume_bad result) true (let result (__lume_v...` | d | a clause over the fields of a `mut` record with `old()` (`acct.balance == old(acct.balance) - amount`, a `decimal(12,2)`). The kernel proves the term once the fields are integers, but the row carries no type of a field (`lk_term_ints` cannot say `acct.balance` is an integer; adding the types changes the row the certifier in Lean reads), and the kernel`s reader of the source has no records ([K0014] under `--check-source`) |

### `examples/apps/agent_desk/main.src`

Before: 158/329, not verified. After: 225/329, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 97.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `inflate_buf_max` | contract | ` => (or (== (field result ok) 0) (<= (__tr_cmp (field result n) max_out) 0))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `inflate_gives_the_bytes_of_the_stream` | law | `(== (df_same (inflate_buf (field z b) (field z off) (field z n)) (rfd_inflate (field z b) (field z off) (field z n))) 1)` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `deflate_stands_for_its_input` | law | `(or (or (< (__tr_cmp level 0) 0) (> (__tr_cmp level 9) 0)) (== (df_round (field z b) (field z off) (field z n) (deflate_level (field z b) (field z off) (fiel...` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `lbase_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (== (df_lbase i) (rfd_lbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (== (df_lext i) (rfd_lext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dbase_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (== (df_dbase i) (rfd_dbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dext_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (== (df_dext i) (rfd_dext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_in_range` | law | `(and (>= (__tr_cmp (df_lext i) 0) 0) (<= (__tr_cmp (df_lext i) 5) 0))` | b | the table functions `df_lext`, `df_dext` got their written types (`i: int -> int`): proven |
| `dext_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (and (>= (__tr_cmp (df_dext i) 0) 0) (<= (__tr_cmp (df_dext i) 13) 0)))` | b | the table functions `df_lext`, `df_dext` got their written types (`i: int -> int`): proven |
| `clorder_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 18) 0)) (and (>= (__tr_cmp (df_clorder i) 0) 0) (<= (__tr_cmp (df_clorder i) 18) 0)))` | a | order of elimination and the facts of a written divisor in the test of an `if` (S6, S7): proven |
| `lbase_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (and (>= (__tr_cmp (df_lbase i) 3) 0) (<= (__tr_cmp (df_lbase i) 258) 0)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `dbase_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (and (>= (__tr_cmp (df_dbase i) 1) 0) (<= (__tr_cmp (df_dbase i) 24577) 0)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `length_index_in_range` | law | `(or (or (or (< (__tr_cmp r 0) 0) (< (__tr_cmp (% r 512) 257) 0)) (> (__tr_cmp (% r 512) 285) 0)) (and (>= (__tr_cmp (__tr_sub (% r 512) 257) 0) 0) (<= (__tr_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `peek_in_range` | law | `(or (or (or (< (__tr_cmp p 0) 0) (< (__tr_cmp n 0) 0)) (> (__tr_cmp p (__tr_add (__tr_mul n 8) 48)) 0)) (and (>= (__tr_cmp (__tr_div p 8) 0) 0) (< (__tr_cmp ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `stored_read_in_range` | law | `(or (> (__tr_cmp (__tr_mul (__tr_add (__tr_add i 4) len) 8) (__tr_mul n 8)) 0) (<= (__tr_cmp (__tr_add (__tr_add i 4) len) n) 0))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `match_write_in_range` | law | `(or (or (> (__tr_cmp (__tr_add cnt 258) room) 0) (> (__tr_cmp len 258) 0)) (<= (__tr_cmp (__tr_add cnt len) room) 0))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `room_never_passes_the_limit` | law | `(<= (__tr_cmp (if (> (__tr_cmp (__tr_mul (__tr_add have need) 2) (__tr_add cap 259)) 0) (__tr_add cap 259) (__tr_mul (__tr_add have need) 2)) (__tr_add cap 2...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `word_bytes_in_range` | law | `(or (or (< (__tr_cmp v 0) 0) (> (__tr_cmp v 65535) 0)) (and (and (and (>= (__tr_cmp (% v 256) 0) 0) (<= (__tr_cmp (% v 256) 255) 0)) (>= (__tr_cmp (__tr_div ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_sha256_pad_fills_block` | law | `(if (and (>= (__tr_cmp left 0) 0) (<= (__tr_cmp left 55) 0)) (== (__tr_add (__tr_add (__tr_add left 1) (- 55 left)) 8) 64) (if (and (>= (__tr_cmp left 56) 0)...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_sha512_pad_fills_block` | law | `(if (and (>= (__tr_cmp left 0) 0) (<= (__tr_cmp left 111) 0)) (== (__tr_add (__tr_add (__tr_add left 1) (- 111 left)) 16) 128) (if (and (>= (__tr_cmp left 11...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_be16_roundtrip` | law | `(if (and (>= (__tr_cmp n 0) 0) (<= (__tr_cmp n 65535) 0)) (== (__tr_add (__tr_mul (__tr_div n 256) 256) (% n 256)) n) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_be16_hi_is_a_byte` | law | `(if (and (>= (__tr_cmp n 0) 0) (<= (__tr_cmp n 65535) 0)) (and (>= (__tr_cmp (__tr_div n 256) 0) 0) (<= (__tr_cmp (__tr_div n 256) 255) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_rotation_complement` | law | `(if (and (>= (__tr_cmp n 1) 0) (<= (__tr_cmp n 31) 0)) (and (>= (__tr_cmp (- 32 n) 1) 0) (<= (__tr_cmp (- 32 n) 31) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_tls13_record_overhead` | law | `(if (and (>= (__tr_cmp data_len 0) 0) (<= (__tr_cmp data_len 16384) 0)) (== (__tr_sub (__tr_add (+ 5 (__tr_add data_len 1)) 16) data_len) 22) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_ent_rct_cutoff_covers_alpha` | law | `(if (== c 6) (and (>= (__tr_cmp (* 8 (__tr_sub c 1)) 40) 0) (< (__tr_cmp (* 8 (__tr_sub c 2)) 40) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_c_align_nonneg_law` | law | `(if (and (>= (__tr_cmp raw_size 0) 0) (>= (__tr_cmp pad 0) 0)) (>= (__tr_cmp (__tr_add raw_size pad) raw_size) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_rust_borrow_exclusivity_law` | law | `(if (and (== mut_borrows 1) (== imm_borrows 0)) (== (__tr_add mut_borrows imm_borrows) 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_python_refcount_conservation_law` | law | `(if (and (>= (__tr_cmp rc_init 1) 0) (>= (__tr_cmp inc_ops 0) 0)) (== (__tr_sub (__tr_add rc_init inc_ops) inc_ops) rc_init) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_wasm_linear_memory_page_law` | law | `(if (and (and (>= (__tr_cmp pages 1) 0) (>= (__tr_cmp offset 0) 0)) (< (__tr_cmp offset (__tr_mul pages 65536)) 0)) (>= (__tr_cmp offset 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_omega_counterphase_law` | law | `(if (and (and (>= (__tr_cmp tm_ms 4) 0) (>= (__tr_cmp tau_ms 0) 0)) (> (__tr_cmp (__tr_mul tau_ms 4) tm_ms) 0)) (== (ote_omega_boundary_crossed tau_ms tm_ms)...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_nyquist_aliasing_law` | law | `(if (and (and (>= (__tr_cmp tm_ms 1) 0) (>= (__tr_cmp ts_ms 1) 0)) (< (__tr_cmp tm_ms (* 2 ts_ms)) 0)) (== (ote_nyquist_status_code tm_ms ts_ms) 2) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_power_triangle_conservation_law` | law | `(if (and (>= (__tr_cmp s_app 1) 0) (<= (__tr_cmp s_app 1000000) 0)) (and (== (ote_power_factor_milli s_app s_app) 1000) (== (ote_reactive_waste_ratio_milli 0...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_cascade_resonance_law` | law | `(if (and (and (>= (__tr_cmp tm_in 1) 0) (>= (__tr_cmp tm_out 1) 0)) (< (__tr_cmp tm_out (* 3 tm_in)) 0)) (== (ote_cascade_bandwidth_decoupled_ok tm_in tm_out...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `spc_cusum_nonnegative_law` | law | `(if (>= (__tr_cmp c_prev 0) 0) (>= (spc_cusum_upper_step_milli c_prev x k_ref) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ops_cpm_critical_path_zero_float_law` | law | `(if (and (>= (__tr_cmp es 0) 0) (>= (__tr_cmp dur 0) 0)) (== (ops_cpm_total_float_hours es dur (__tr_add es dur)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `analytics_k_anonymity_privacy_law` | law | `(if (and (and (>= (__tr_cmp contributors 0) 0) (>= (__tr_cmp k_min 5) 0)) (< (__tr_cmp contributors k_min) 0)) (== (analytics_k_anonymity_release_ok contribu...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `fp_quire_associativity_law` | law | `(== (fp_quire_exact_dot_accum (fp_quire_exact_dot_accum q0 p1) p2) (fp_quire_exact_dot_accum q0 (__tr_add p1 p2)))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `fp_interval_soundness_enclosure_law` | law | `(if (>= (__tr_cmp eps 0) 0) (and (<= (fp_interval_add_lo x y eps) (__tr_add x y)) (>= (fp_interval_add_hi x y eps) (__tr_add x y))) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `pkg_mvcc_uncommitted_invisible_law` | law | `(if (and (>= (__tr_cmp snap_ts 1) 0) (> (__tr_cmp future_commit snap_ts) 0)) (== (pkg_omni_stdlib_mvcc_visibility_ok snap_ts future_commit 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_swiglu_relu_zero_gate_law` | law | `(if (and (and (>= (__tr_cmp a_val 0) 0) (<= (__tr_cmp b_gate 0) 0)) (>= (__tr_cmp k_gain 18) 0)) (== (lumeputer_swiglu_exact_relu_unit a_val b_gate k_gain) 0...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_norm_absorption_immunity_law` | law | `(if (and (and (>= (__tr_cmp residual_abs 0) 0) (>= (__tr_cmp ballast_b 1) 0)) (> (__tr_cmp (__tr_mul residual_abs 4) ballast_b) 0)) (== (lumeputer_ballast_rm...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_rv32im_pc_4byte_aligned_law` | law | `(if (and (and (and (>= (__tr_cmp rom_base 262144) 0) (>= (__tr_cmp anchor_word 0) 0)) (>= (__tr_cmp commits_n 0) 0)) (<= (__tr_cmp commits_n 63) 0)) (>= (lum...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumepu_vx_vmat_zero_bf16_drift_law` | law | `(if (and (and (>= (__tr_cmp acc_vm 0) 0) (>= (__tr_cmp dot64_sum 0) 0)) (>= (__tr_cmp row_scale_sr 1) 0)) (>= (lumepu_vx_vmat_row_mac_exact acc_vm dot64_sum ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_stack_frame_push_pop_identity_law` | law | `(if (and (and (and (>= (__tr_cmp sp_bytes 1024) 0) (<= (__tr_cmp sp_bytes 32512) 0)) (>= (__tr_cmp frame_words 1) 0)) (<= (__tr_cmp frame_words 64) 0)) (== (...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_octagon_transitivity_soundness_law` | law | `(if (and (<= (__tr_cmp (__tr_sub x y) c_xy) 0) (<= (__tr_cmp (__tr_sub y z) c_yz) 0)) (<= (__tr_cmp (__tr_sub x z) (__tr_add c_xy c_yz)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_loop_ranking_strict_decrease_law` | law | `(if (and (and (and (>= (__tr_cmp cur_measure 1) 0) (<= (__tr_cmp cur_measure 1000000000) 0)) (>= (__tr_cmp step_dec 1) 0)) (<= (__tr_cmp step_dec cur_measure...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `incremental_iface_mismatch_forces_recompile_law` | law | `(if (and (and (>= (__tr_cmp old_iface_digest 0) 0) (>= (__tr_cmp new_iface_digest 0) 0)) (!= old_iface_digest new_iface_digest)) (== (incremental_can_reuse_d...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_ecall_mret_roundtrip_law` | law | `(if (and (>= (__tr_cmp pc_bytes 262144) 0) (<= (__tr_cmp pc_bytes 524280) 0)) (== (lumeputer_mret_restore_pc (lumeputer_ecall_save_mepc pc_bytes)) (__tr_add ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_inweights_lcert_soundness_law` | law | `(if (and (< (__tr_cmp obligation_slack 0) 0) (>= (__tr_cmp obligation_slack (- 0 1000000)) 0)) (== (lumeputer_inweights_lcert_check obligation_slack 1) 0) (=...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_farkas_contradiction_soundness_law` | law | `(if (and (and (<= (__tr_cmp (__tr_sub x b1) 0) 0) (<= (__tr_cmp (__tr_sub (- 0 x) b2) 0) 0)) (< (__tr_cmp (__tr_add b1 b2) 0) 0)) (== 0 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_bitshift_shl_monotonic_law` | law | `(if (and (>= (__tr_cmp val 1) 0) (<= (__tr_cmp val 100000000) 0)) (> (prover_bitshift_shl_exact_bound val 2) (prover_bitshift_shl_exact_bound val 1)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ffi_callback_stale_epoch_rejected_law` | law | `(if (and (and (and (and (>= (__tr_cmp arena_epoch 1) 0) (>= (__tr_cmp cb_epoch 1) 0)) (>= (__tr_cmp slice_len 0) 0)) (>= (__tr_cmp slice_cap 1) 0)) (< (__tr_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ssa_zero_spill_when_k_colorable_law` | law | `(if (and (and (and (and (>= (__tr_cmp live_vars 0) 0) (<= (__tr_cmp live_vars 4096) 0)) (>= (__tr_cmp phys_regs 4) 0)) (<= (__tr_cmp phys_regs 32) 0)) (<= (_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ssa_inline_nonnegative_gain_law` | law | `(if (and (and (and (>= (__tr_cmp call_overhead_cycles 4) 0) (>= (__tr_cmp callee_ir_nodes 1) 0)) (>= (__tr_cmp max_inline_budget 8) 0)) (<= (__tr_cmp callee_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ffi_auto_abi_size_mismatch_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp c_struct_bytes 1) 0) (>= (__tr_cmp lume_rec_bytes 1) 0)) (>= (__tr_cmp abi_align 1) 0)) (< (__tr_cmp c_struct_bytes lume_rec...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `io_uring_backpressure_no_overflow_law` | law | `(if (and (and (and (and (and (and (>= (__tr_cmp sq_head 0) 0) (>= (__tr_cmp sq_tail sq_head) 0)) (>= (__tr_cmp ring_entries 64) 0)) (>= (__tr_cmp batch_pkts ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `compiler_pass_wcet_regression_rejected_law` | law | `(if (and (>= (__tr_cmp wcet_cycles_before 1) 0) (> (__tr_cmp wcet_cycles_after wcet_cycles_before) 0)) (== (compiler_pass_evolve_verified_promote 1 wcet_cycl...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `vex_simd_hardware_add4_linearity_law` | law | `(if (and (and (and (>= (__tr_cmp a 0) 0) (<= (__tr_cmp a 100000000) 0)) (>= (__tr_cmp b 0) 0)) (<= (__tr_cmp b 100000000) 0)) (== (vex_simd_hardware_add4_sum...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `io_uring_kernel_sqe_cqe_conservation_law` | law | `(if (and (and (>= (__tr_cmp ring_entries 8) 0) (>= (__tr_cmp sq_pending 0) 0)) (<= (__tr_cmp sq_pending ring_entries) 0)) (== (io_uring_kernel_syscall_sqe_ba...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ast_native_quadratic_square_completion_law` | law | `(if (and (>= (__tr_cmp x (- 0 1000000)) 0) (<= (__tr_cmp x 1000000) 0)) (and (and (>= (__tr_cmp (__tr_add (__tr_add (__tr_mul x x) (* 2 x)) 1) 0) 0) (>= (__t...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `c_header_unterminated_ifdef_rejected_law` | law | `(if (and (>= (__tr_cmp ifdef_depth 1) 0) (>= (__tr_cmp valid_protos 1) 0)) (== (c_header_preprocessor_macro_strip_ok ifdef_depth valid_protos 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lasm_differential_Mismatch_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp b 0) 0) (<= (__tr_cmp b 254) 0)) (>= (__tr_cmp n 1) 0)) (<= (__tr_cmp n 15) 0)) (== (lasm_vs_gnu_as_differential_byte_eq b (...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mutation_surviving_mutant_rejected_law` | law | `(if (>= (__tr_cmp total 2) 0) (== (mutation_testing_kill_ratio_verified total (__tr_sub total 1)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ddc_bootstrap_divergence_rejected_law` | law | `(if (and (>= (__tr_cmp h 0) 0) (>= (__tr_cmp d 1) 0)) (== (ddc_diverse_double_compilation_bit_identical h h d) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ltv_unbalanced_frame_rejected_law` | law | `(if (and (and (and (and (and (>= (__tr_cmp t 0) 0) (<= (__tr_cmp t 1) 0)) (>= (__tr_cmp v 0) 0)) (<= (__tr_cmp v 1) 0)) (>= (__tr_cmp e 0) 0)) (<= (__tr_cmp ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mcdc_one_sided_condition_rejected_law` | law | `(if (>= (__tr_cmp t 0) 0) (== (mcdc_condition_independence_shown t 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lockstep_any_divergence_trips_law` | law | `(if (!= d 0) (== (lockstep_2oo2_vote_commit 1 1 1 v (__tr_add v d)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `do330_uncovered_mcdc_blocks_qualification_law` | law | `(if (and (and (and (>= (__tr_cmp r 0) 0) (<= (__tr_cmp r 1) 0)) (>= (__tr_cmp u 1) 0)) (>= (__tr_cmp t 0) 0)) (== (do330_rtm_mcdc_qualification_ok r u t) 0) ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_2oo2d_divergence_veto_law` | law | `(if (!= diff 0) (== (lumeputer_2oo2d_lockstep_voter_commit 1 1 1 w (__tr_add w diff)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `no_alloc_heap_escape_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp h 1) 0) (>= (__tr_cmp sb 0) 0)) (>= (__tr_cmp ms 64) 0)) (>= (__tr_cmp cy 1) 0)) (== (no_alloc_zero_heap_wcet_ok h sb ms cy ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `multiarch_fixed_width_misaligned_rejected_law` | law | `(if (and (>= (__tr_cmp rem 1) 0) (<= (__tr_cmp rem 3) 0)) (== (multiarch_isa_word_encoding_ok 2 4 rem) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `linear_channel_lock_cycle_rejected_law` | law | `(if (>= (__tr_cmp rank 0) 0) (== (linear_channel_zero_race_dag_ok 1 0 rank rank) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `constant_time_tag_forgery_or_leak_rejected_law` | law | `(if (and (and (>= (__tr_cmp diff 1) 0) (>= (__tr_cmp br 0) 0)) (>= (__tr_cmp mem 0) 0)) (== (constant_time_aead_tag_verify_ok diff br mem) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `safetensors_lumeputer_output_drift_rejected_law` | law | `(if (!= drift 0) (== (safetensors_lumeputer_weight_equiv_ok 1 1 out_v (__tr_add out_v drift)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |

### `examples/apps/brasil_public_id/main.src`

Before: 8/9, not verified. After: 9/9, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `qsa_remaining_equity` | contract | `(and (and (and (> capital_social_cents 0) (>= allocated_partner_cents 0)) (> new_partner_cents 0)) (<= (+ allocated_partner_cents new_partner_cents) capital_...` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |

### `examples/apps/dfe_pix_bacen/main.src`

Before: 7/11, not verified. After: 11/11, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `dfe_difal_total` | contract | `(and (and (>= v_bc_uf_dest 0) (>= aliq_interna_bp aliq_inter_bp)) (>= aliq_inter_bp 0)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `dfe_fcp_total` | contract | `(and (>= v_bc_uf_dest 0) (>= aliq_fcp_bp 0)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `dfe_difal_with_fcp_total` | contract | `(and (and (and (and (>= bc_cents 0) (>= aliq_inter_bps 0)) (>= aliq_intra_bps aliq_inter_bps)) (>= fcp_bps 0)) (<= fcp_bps 400)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `pix_devolucao_saldo_restante` | contract | `(and (and (and (>= valor_liquidado 0) (>= ja_devolvido 0)) (<= ja_devolvido valor_liquidado)) (>= nova_devolucao 0)) => (and (>= result 0) (== (+ (+ result j...` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |

### `examples/apps/omniroute_guard/main.src`

Before: 6/8, not verified. After: 8/8, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `omniroute_remaining_budget` | contract | `(and (and (and (> budget_cap_micros 0) (>= spent_micros 0)) (> req_cost_micros 0)) (<= (+ spent_micros req_cost_micros) budget_cap_micros)) => (and (>= resul...` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `omniroute_retry_delay_ms` | contract | `(and (and (and (>= base_delay_ms 100) (>= attempt 1)) (<= attempt max_attempts)) (<= max_attempts 5)) => (and (>= result 300) (<= result (+ base_delay_ms 100...` | b | `requires base_delay_ms <= 3600000` added: proven |

### `examples/apps/sovereign_llm_router/main.src`

Before: 19/25, not verified. After: 25/25, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `llm_binary_1bit_mac` | contract | `(and (and (>= x (- 0 127)) (<= x 127)) (or (== bit_sign 1) (== bit_sign (- 0 1)))) => (and (>= result (- acc 127)) (<= result (+ acc 127)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_ternary_158bit_mac` | contract | `(and (and (and (>= x (- 0 127)) (<= x 127)) (>= trit (- 0 1))) (<= trit 1)) => (and (>= result (- acc 127)) (<= result (+ acc 127)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_ternary_dot3_relu` | contract | `(and (and (and (and (and (and (and (and (and (and (and (>= x0 (- 0 127)) (<= x0 127)) (>= x1 (- 0 127))) (<= x1 127)) (>= x2 (- 0 127))) (<= x2 127)) (>= w0 ...` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `llm_lfm3_liquid_step` | contract | `(and (and (and (>= h_prev 0) (>= u_in 0)) (>= decay_permille 0)) (<= decay_permille 1000)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |
| `llm_dspark_accepted_step` | contract | `(and (and (>= draft_k 1) (>= matched_k 0)) (<= matched_k draft_k)) => (and (>= result 1) (<= result (+ draft_k 1)))` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |
| `llm_cegis_repair_price_cents` | contract | `(and (and (>= llm_price_cents 0) (> html_anchor_cents 0)) (>= max_delta_cents 0)) => (and (>= result (- html_anchor_cents max_delta_cents)) (<= result (+ htm...` | b | the source states the bound the sum needs (`LLM_ACC_MAX`, `LLM_DRAFT_MAX`, `LLM_PRICE_MAX_CENTS` in `requires` and in the law): proven |

### `examples/apps/supply_chain_demo/ledger_guard.src`

Before: 4/6, verified. After: 4/6, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 2.

No other row.

### `examples/apps/verified_accounting/main.src`

Before: 6/7, not verified. After: 7/7, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `compute_tax_retention_cents` | contract | `(and (and (>= gross_cents 0) (>= aliq_bps 0)) (<= aliq_bps 10000)) => (>= result 0)` | a | callee with a `let` around an `if`, three calls deep, or a sum with two strict bounds (S1, S3, S4): proven |

### `examples/diagnostics/T0607_clause_not_bool.fixed.src`

Before: 0/0, not verified. After: 0/0, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `examples/diagnostics/V0022_model_not_total.fixed.src`

Before: 0/1, not verified. After: 0/1, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `step` | contract | `(>= (field s left) 2) => (== (if (<= (field result left) 0) 0 (/ (+ (field result left) 1) 2)) (- (if (<= (field s left) 0) 0 (/ (+ (field s left) 1) 2)) 1))` | d | division of a field of the result record inside a model function (`/ 2` of `result.left`): the model of a record field under a quotient is not linear here |

### `examples/future/13_llm_agent.lume`

Before: 158/329, not verified. After: 225/329, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 97.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `inflate_buf_max` | contract | ` => (or (== (field result ok) 0) (<= (__tr_cmp (field result n) max_out) 0))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `inflate_gives_the_bytes_of_the_stream` | law | `(== (df_same (inflate_buf (field z b) (field z off) (field z n)) (rfd_inflate (field z b) (field z off) (field z n))) 1)` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `deflate_stands_for_its_input` | law | `(or (or (< (__tr_cmp level 0) 0) (> (__tr_cmp level 9) 0)) (== (df_round (field z b) (field z off) (field z n) (deflate_level (field z b) (field z off) (fiel...` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `lbase_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (== (df_lbase i) (rfd_lbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (== (df_lext i) (rfd_lext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dbase_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (== (df_dbase i) (rfd_dbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dext_is_the_table` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (== (df_dext i) (rfd_dext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_in_range` | law | `(and (>= (__tr_cmp (df_lext i) 0) 0) (<= (__tr_cmp (df_lext i) 5) 0))` | b | the table functions `df_lext`, `df_dext` got their written types (`i: int -> int`): proven |
| `dext_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (and (>= (__tr_cmp (df_dext i) 0) 0) (<= (__tr_cmp (df_dext i) 13) 0)))` | b | the table functions `df_lext`, `df_dext` got their written types (`i: int -> int`): proven |
| `clorder_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 18) 0)) (and (>= (__tr_cmp (df_clorder i) 0) 0) (<= (__tr_cmp (df_clorder i) 18) 0)))` | a | order of elimination and the facts of a written divisor in the test of an `if` (S6, S7): proven |
| `lbase_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 28) 0)) (and (>= (__tr_cmp (df_lbase i) 3) 0) (<= (__tr_cmp (df_lbase i) 258) 0)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `dbase_in_range` | law | `(or (or (< (__tr_cmp i 0) 0) (> (__tr_cmp i 29) 0)) (and (>= (__tr_cmp (df_dbase i) 1) 0) (<= (__tr_cmp (df_dbase i) 24577) 0)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `length_index_in_range` | law | `(or (or (or (< (__tr_cmp r 0) 0) (< (__tr_cmp (% r 512) 257) 0)) (> (__tr_cmp (% r 512) 285) 0)) (and (>= (__tr_cmp (__tr_sub (% r 512) 257) 0) 0) (<= (__tr_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `peek_in_range` | law | `(or (or (or (< (__tr_cmp p 0) 0) (< (__tr_cmp n 0) 0)) (> (__tr_cmp p (__tr_add (__tr_mul n 8) 48)) 0)) (and (>= (__tr_cmp (__tr_div p 8) 0) 0) (< (__tr_cmp ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `stored_read_in_range` | law | `(or (> (__tr_cmp (__tr_mul (__tr_add (__tr_add i 4) len) 8) (__tr_mul n 8)) 0) (<= (__tr_cmp (__tr_add (__tr_add i 4) len) n) 0))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `match_write_in_range` | law | `(or (or (> (__tr_cmp (__tr_add cnt 258) room) 0) (> (__tr_cmp len 258) 0)) (<= (__tr_cmp (__tr_add cnt len) room) 0))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `room_never_passes_the_limit` | law | `(<= (__tr_cmp (if (> (__tr_cmp (__tr_mul (__tr_add have need) 2) (__tr_add cap 259)) 0) (__tr_add cap 259) (__tr_mul (__tr_add have need) 2)) (__tr_add cap 2...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `word_bytes_in_range` | law | `(or (or (< (__tr_cmp v 0) 0) (> (__tr_cmp v 65535) 0)) (and (and (and (>= (__tr_cmp (% v 256) 0) 0) (<= (__tr_cmp (% v 256) 255) 0)) (>= (__tr_cmp (__tr_div ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_sha256_pad_fills_block` | law | `(if (and (>= (__tr_cmp left 0) 0) (<= (__tr_cmp left 55) 0)) (== (__tr_add (__tr_add (__tr_add left 1) (- 55 left)) 8) 64) (if (and (>= (__tr_cmp left 56) 0)...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_sha512_pad_fills_block` | law | `(if (and (>= (__tr_cmp left 0) 0) (<= (__tr_cmp left 111) 0)) (== (__tr_add (__tr_add (__tr_add left 1) (- 111 left)) 16) 128) (if (and (>= (__tr_cmp left 11...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_be16_roundtrip` | law | `(if (and (>= (__tr_cmp n 0) 0) (<= (__tr_cmp n 65535) 0)) (== (__tr_add (__tr_mul (__tr_div n 256) 256) (% n 256)) n) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_be16_hi_is_a_byte` | law | `(if (and (>= (__tr_cmp n 0) 0) (<= (__tr_cmp n 65535) 0)) (and (>= (__tr_cmp (__tr_div n 256) 0) 0) (<= (__tr_cmp (__tr_div n 256) 255) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_rotation_complement` | law | `(if (and (>= (__tr_cmp n 1) 0) (<= (__tr_cmp n 31) 0)) (and (>= (__tr_cmp (- 32 n) 1) 0) (<= (__tr_cmp (- 32 n) 31) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_tls13_record_overhead` | law | `(if (and (>= (__tr_cmp data_len 0) 0) (<= (__tr_cmp data_len 16384) 0)) (== (__tr_sub (__tr_add (+ 5 (__tr_add data_len 1)) 16) data_len) 22) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lct_ent_rct_cutoff_covers_alpha` | law | `(if (== c 6) (and (>= (__tr_cmp (* 8 (__tr_sub c 1)) 40) 0) (< (__tr_cmp (* 8 (__tr_sub c 2)) 40) 0)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_c_align_nonneg_law` | law | `(if (and (>= (__tr_cmp raw_size 0) 0) (>= (__tr_cmp pad 0) 0)) (>= (__tr_cmp (__tr_add raw_size pad) raw_size) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_rust_borrow_exclusivity_law` | law | `(if (and (== mut_borrows 1) (== imm_borrows 0)) (== (__tr_add mut_borrows imm_borrows) 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_python_refcount_conservation_law` | law | `(if (and (>= (__tr_cmp rc_init 1) 0) (>= (__tr_cmp inc_ops 0) 0)) (== (__tr_sub (__tr_add rc_init inc_ops) inc_ops) rc_init) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `cham_wasm_linear_memory_page_law` | law | `(if (and (and (>= (__tr_cmp pages 1) 0) (>= (__tr_cmp offset 0) 0)) (< (__tr_cmp offset (__tr_mul pages 65536)) 0)) (>= (__tr_cmp offset 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_omega_counterphase_law` | law | `(if (and (and (>= (__tr_cmp tm_ms 4) 0) (>= (__tr_cmp tau_ms 0) 0)) (> (__tr_cmp (__tr_mul tau_ms 4) tm_ms) 0)) (== (ote_omega_boundary_crossed tau_ms tm_ms)...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_nyquist_aliasing_law` | law | `(if (and (and (>= (__tr_cmp tm_ms 1) 0) (>= (__tr_cmp ts_ms 1) 0)) (< (__tr_cmp tm_ms (* 2 ts_ms)) 0)) (== (ote_nyquist_status_code tm_ms ts_ms) 2) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_power_triangle_conservation_law` | law | `(if (and (>= (__tr_cmp s_app 1) 0) (<= (__tr_cmp s_app 1000000) 0)) (and (== (ote_power_factor_milli s_app s_app) 1000) (== (ote_reactive_waste_ratio_milli 0...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ote_cascade_resonance_law` | law | `(if (and (and (>= (__tr_cmp tm_in 1) 0) (>= (__tr_cmp tm_out 1) 0)) (< (__tr_cmp tm_out (* 3 tm_in)) 0)) (== (ote_cascade_bandwidth_decoupled_ok tm_in tm_out...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `spc_cusum_nonnegative_law` | law | `(if (>= (__tr_cmp c_prev 0) 0) (>= (spc_cusum_upper_step_milli c_prev x k_ref) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ops_cpm_critical_path_zero_float_law` | law | `(if (and (>= (__tr_cmp es 0) 0) (>= (__tr_cmp dur 0) 0)) (== (ops_cpm_total_float_hours es dur (__tr_add es dur)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `analytics_k_anonymity_privacy_law` | law | `(if (and (and (>= (__tr_cmp contributors 0) 0) (>= (__tr_cmp k_min 5) 0)) (< (__tr_cmp contributors k_min) 0)) (== (analytics_k_anonymity_release_ok contribu...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `fp_quire_associativity_law` | law | `(== (fp_quire_exact_dot_accum (fp_quire_exact_dot_accum q0 p1) p2) (fp_quire_exact_dot_accum q0 (__tr_add p1 p2)))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `fp_interval_soundness_enclosure_law` | law | `(if (>= (__tr_cmp eps 0) 0) (and (<= (fp_interval_add_lo x y eps) (__tr_add x y)) (>= (fp_interval_add_hi x y eps) (__tr_add x y))) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `pkg_mvcc_uncommitted_invisible_law` | law | `(if (and (>= (__tr_cmp snap_ts 1) 0) (> (__tr_cmp future_commit snap_ts) 0)) (== (pkg_omni_stdlib_mvcc_visibility_ok snap_ts future_commit 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_swiglu_relu_zero_gate_law` | law | `(if (and (and (>= (__tr_cmp a_val 0) 0) (<= (__tr_cmp b_gate 0) 0)) (>= (__tr_cmp k_gain 18) 0)) (== (lumeputer_swiglu_exact_relu_unit a_val b_gate k_gain) 0...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_norm_absorption_immunity_law` | law | `(if (and (and (>= (__tr_cmp residual_abs 0) 0) (>= (__tr_cmp ballast_b 1) 0)) (> (__tr_cmp (__tr_mul residual_abs 4) ballast_b) 0)) (== (lumeputer_ballast_rm...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_rv32im_pc_4byte_aligned_law` | law | `(if (and (and (and (>= (__tr_cmp rom_base 262144) 0) (>= (__tr_cmp anchor_word 0) 0)) (>= (__tr_cmp commits_n 0) 0)) (<= (__tr_cmp commits_n 63) 0)) (>= (lum...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumepu_vx_vmat_zero_bf16_drift_law` | law | `(if (and (and (>= (__tr_cmp acc_vm 0) 0) (>= (__tr_cmp dot64_sum 0) 0)) (>= (__tr_cmp row_scale_sr 1) 0)) (>= (lumepu_vx_vmat_row_mac_exact acc_vm dot64_sum ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_stack_frame_push_pop_identity_law` | law | `(if (and (and (and (>= (__tr_cmp sp_bytes 1024) 0) (<= (__tr_cmp sp_bytes 32512) 0)) (>= (__tr_cmp frame_words 1) 0)) (<= (__tr_cmp frame_words 64) 0)) (== (...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_octagon_transitivity_soundness_law` | law | `(if (and (<= (__tr_cmp (__tr_sub x y) c_xy) 0) (<= (__tr_cmp (__tr_sub y z) c_yz) 0)) (<= (__tr_cmp (__tr_sub x z) (__tr_add c_xy c_yz)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_loop_ranking_strict_decrease_law` | law | `(if (and (and (and (>= (__tr_cmp cur_measure 1) 0) (<= (__tr_cmp cur_measure 1000000000) 0)) (>= (__tr_cmp step_dec 1) 0)) (<= (__tr_cmp step_dec cur_measure...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `incremental_iface_mismatch_forces_recompile_law` | law | `(if (and (and (>= (__tr_cmp old_iface_digest 0) 0) (>= (__tr_cmp new_iface_digest 0) 0)) (!= old_iface_digest new_iface_digest)) (== (incremental_can_reuse_d...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_ecall_mret_roundtrip_law` | law | `(if (and (>= (__tr_cmp pc_bytes 262144) 0) (<= (__tr_cmp pc_bytes 524280) 0)) (== (lumeputer_mret_restore_pc (lumeputer_ecall_save_mepc pc_bytes)) (__tr_add ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_inweights_lcert_soundness_law` | law | `(if (and (< (__tr_cmp obligation_slack 0) 0) (>= (__tr_cmp obligation_slack (- 0 1000000)) 0)) (== (lumeputer_inweights_lcert_check obligation_slack 1) 0) (=...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_farkas_contradiction_soundness_law` | law | `(if (and (and (<= (__tr_cmp (__tr_sub x b1) 0) 0) (<= (__tr_cmp (__tr_sub (- 0 x) b2) 0) 0)) (< (__tr_cmp (__tr_add b1 b2) 0) 0)) (== 0 1) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `prover_bitshift_shl_monotonic_law` | law | `(if (and (>= (__tr_cmp val 1) 0) (<= (__tr_cmp val 100000000) 0)) (> (prover_bitshift_shl_exact_bound val 2) (prover_bitshift_shl_exact_bound val 1)) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ffi_callback_stale_epoch_rejected_law` | law | `(if (and (and (and (and (>= (__tr_cmp arena_epoch 1) 0) (>= (__tr_cmp cb_epoch 1) 0)) (>= (__tr_cmp slice_len 0) 0)) (>= (__tr_cmp slice_cap 1) 0)) (< (__tr_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ssa_zero_spill_when_k_colorable_law` | law | `(if (and (and (and (and (>= (__tr_cmp live_vars 0) 0) (<= (__tr_cmp live_vars 4096) 0)) (>= (__tr_cmp phys_regs 4) 0)) (<= (__tr_cmp phys_regs 32) 0)) (<= (_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ssa_inline_nonnegative_gain_law` | law | `(if (and (and (and (>= (__tr_cmp call_overhead_cycles 4) 0) (>= (__tr_cmp callee_ir_nodes 1) 0)) (>= (__tr_cmp max_inline_budget 8) 0)) (<= (__tr_cmp callee_...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ffi_auto_abi_size_mismatch_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp c_struct_bytes 1) 0) (>= (__tr_cmp lume_rec_bytes 1) 0)) (>= (__tr_cmp abi_align 1) 0)) (< (__tr_cmp c_struct_bytes lume_rec...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `io_uring_backpressure_no_overflow_law` | law | `(if (and (and (and (and (and (and (>= (__tr_cmp sq_head 0) 0) (>= (__tr_cmp sq_tail sq_head) 0)) (>= (__tr_cmp ring_entries 64) 0)) (>= (__tr_cmp batch_pkts ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `compiler_pass_wcet_regression_rejected_law` | law | `(if (and (>= (__tr_cmp wcet_cycles_before 1) 0) (> (__tr_cmp wcet_cycles_after wcet_cycles_before) 0)) (== (compiler_pass_evolve_verified_promote 1 wcet_cycl...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `vex_simd_hardware_add4_linearity_law` | law | `(if (and (and (and (>= (__tr_cmp a 0) 0) (<= (__tr_cmp a 100000000) 0)) (>= (__tr_cmp b 0) 0)) (<= (__tr_cmp b 100000000) 0)) (== (vex_simd_hardware_add4_sum...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `io_uring_kernel_sqe_cqe_conservation_law` | law | `(if (and (and (>= (__tr_cmp ring_entries 8) 0) (>= (__tr_cmp sq_pending 0) 0)) (<= (__tr_cmp sq_pending ring_entries) 0)) (== (io_uring_kernel_syscall_sqe_ba...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ast_native_quadratic_square_completion_law` | law | `(if (and (>= (__tr_cmp x (- 0 1000000)) 0) (<= (__tr_cmp x 1000000) 0)) (and (and (>= (__tr_cmp (__tr_add (__tr_add (__tr_mul x x) (* 2 x)) 1) 0) 0) (>= (__t...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `c_header_unterminated_ifdef_rejected_law` | law | `(if (and (>= (__tr_cmp ifdef_depth 1) 0) (>= (__tr_cmp valid_protos 1) 0)) (== (c_header_preprocessor_macro_strip_ok ifdef_depth valid_protos 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lasm_differential_Mismatch_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp b 0) 0) (<= (__tr_cmp b 254) 0)) (>= (__tr_cmp n 1) 0)) (<= (__tr_cmp n 15) 0)) (== (lasm_vs_gnu_as_differential_byte_eq b (...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mutation_surviving_mutant_rejected_law` | law | `(if (>= (__tr_cmp total 2) 0) (== (mutation_testing_kill_ratio_verified total (__tr_sub total 1)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ddc_bootstrap_divergence_rejected_law` | law | `(if (and (>= (__tr_cmp h 0) 0) (>= (__tr_cmp d 1) 0)) (== (ddc_diverse_double_compilation_bit_identical h h d) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `ltv_unbalanced_frame_rejected_law` | law | `(if (and (and (and (and (and (>= (__tr_cmp t 0) 0) (<= (__tr_cmp t 1) 0)) (>= (__tr_cmp v 0) 0)) (<= (__tr_cmp v 1) 0)) (>= (__tr_cmp e 0) 0)) (<= (__tr_cmp ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `mcdc_one_sided_condition_rejected_law` | law | `(if (>= (__tr_cmp t 0) 0) (== (mcdc_condition_independence_shown t 0) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lockstep_any_divergence_trips_law` | law | `(if (!= d 0) (== (lockstep_2oo2_vote_commit 1 1 1 v (__tr_add v d)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `do330_uncovered_mcdc_blocks_qualification_law` | law | `(if (and (and (and (>= (__tr_cmp r 0) 0) (<= (__tr_cmp r 1) 0)) (>= (__tr_cmp u 1) 0)) (>= (__tr_cmp t 0) 0)) (== (do330_rtm_mcdc_qualification_ok r u t) 0) ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `lumeputer_2oo2d_divergence_veto_law` | law | `(if (!= diff 0) (== (lumeputer_2oo2d_lockstep_voter_commit 1 1 1 w (__tr_add w diff)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `no_alloc_heap_escape_rejected_law` | law | `(if (and (and (and (>= (__tr_cmp h 1) 0) (>= (__tr_cmp sb 0) 0)) (>= (__tr_cmp ms 64) 0)) (>= (__tr_cmp cy 1) 0)) (== (no_alloc_zero_heap_wcet_ok h sb ms cy ...` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `multiarch_fixed_width_misaligned_rejected_law` | law | `(if (and (>= (__tr_cmp rem 1) 0) (<= (__tr_cmp rem 3) 0)) (== (multiarch_isa_word_encoding_ok 2 4 rem) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `linear_channel_lock_cycle_rejected_law` | law | `(if (>= (__tr_cmp rank 0) 0) (== (linear_channel_zero_race_dag_ok 1 0 rank rank) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `constant_time_tag_forgery_or_leak_rejected_law` | law | `(if (and (and (>= (__tr_cmp diff 1) 0) (>= (__tr_cmp br 0) 0)) (>= (__tr_cmp mem 0) 0)) (== (constant_time_aead_tag_verify_ok diff br mem) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |
| `safetensors_lumeputer_output_drift_rejected_law` | law | `(if (!= drift 0) (== (safetensors_lumeputer_weight_equiv_ok 1 1 out_v (__tr_add out_v drift)) 0) (== 1 1))` | a | law keeps its written parameter types beside an operator `impl` (S5): proven |

### `examples/idiomatic/https_server.src`

Before: 223/330, not verified. After: 226/330, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 97.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `inflate_buf_max` | contract | ` => (or (== (field result ok) 0) (<= (field result n) max_out))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `inflate_gives_the_bytes_of_the_stream` | law | `(== (df_same (inflate_buf (field z b) (field z off) (field z n)) (rfd_inflate (field z b) (field z off) (field z n))) 1)` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `deflate_stands_for_its_input` | law | `(or (or (< level 0) (> level 9)) (== (df_round (field z b) (field z off) (field z n) (deflate_level (field z b) (field z off) (field z n) level)) 1))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `lbase_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lbase i) (rfd_lbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lext i) (rfd_lext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dbase_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dbase i) (rfd_dbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dext_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dext i) (rfd_dext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `clorder_in_range` | law | `(or (or (< i 0) (> i 18)) (and (>= (df_clorder i) 0) (<= (df_clorder i) 18)))` | a | order of elimination and the facts of a written divisor in the test of an `if` (S6, S7): proven |
| `lbase_in_range` | law | `(or (or (< i 0) (> i 28)) (and (>= (df_lbase i) 3) (<= (df_lbase i) 258)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `dbase_in_range` | law | `(or (or (< i 0) (> i 29)) (and (>= (df_dbase i) 1) (<= (df_dbase i) 24577)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |

### `examples/interop/sidecar/payment_core.src`

Before: 3/5, verified. After: 3/5, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 2.

No other row.

### `examples/safety_envelope/critical_kernels.src`

Before: 5/10, verified. After: 5/10, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 5.

No other row.

### `examples/synergy/critical_pipeline.src`

Before: 3/5, verified. After: 3/5, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 2.

No other row.

### `examples/topics/06_contracts.src`

Before: 3/3, not verified. After: 3/3, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `formal/lean/tests/source.src`

Before: 4/9, not verified. After: 6/9, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `wrongmax` | contract | ` => (and (>= result a) (>= result b))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `imp` | contract | `(> x 0) (< x 0) => (== result 99)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `tri` | contract | `(>= n 0) => (>= result n)` | a | S10: the recursion `n + tri(n - 1)` has the measure `n`, its `termination` row is proven and the contract is used at the call of itself: proven (the certifier in Lean proved this row already) |
| `tri` | call_requires | `(if (and (!= n 0) (>= n 0)) (>= (- n 1) 0) (== 1 1))` | a | S14 (ledger 629 d): the law of a call of a function inside itself is asked with the written types of the function (`n: int`), so `n != 0` and `n >= 0` give `n >= 1`: the call is proven, and a proven call has no row |
| `bad_law` | law | `(== (clamp x 0 10) x)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |

### `formal/lean/tests/source_types.src`

Before: 5/27, not verified. After: 5/27, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `yes_len` | contract | ` => (>= result 0)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `yes_len2` | contract | ` => (== result (count l))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_len3` | contract | ` => (== result (count l))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_deposit` | law | `(== (field (deposit a v) cents) (field a cents))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_id` | law | `(if (== (field a cents) (field b cents)) (== (field a id) (field b id)) true)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_area` | law | `(> (area s) 0)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `yes_text` | law | `(== s s)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_text` | law | `(== (+ s t) (+ t s))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_text2` | law | `(== s "a")` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `yes_text3` | law | `(if (== s "a") (!= s "b") true)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_list` | law | `(> (count l) 0)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `yes_cons` | law | `(== (count (Cons h t)) (+ (count t) 1))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_total` | law | `(>= (total l) 0)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `out_state` | law | `(== (next) (next))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `out_wrap` | law | `(== (wrap x) (wrap x))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `out_loops` | law | `(== (loops n) (loops n))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_match` | law | `(match s)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_untyped` | law | `(== a b)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_size` | law | `(<= (size t) (deep t))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_leaf` | law | `(>= (size t) 1)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_grow` | law | `(if (== (size t) 0) (== (deep t) 1) true)` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |
| `no_product` | contract | `(and (and (>= a 0) (>= b a)) (>= s 10)) => (>= result (* b 11))` | kept | a case of the external certifier that is false, empty or vacuous on purpose (`formal/` is not changed) |

### `tests/cli/empty_contract_ok.src`

Before: 0/0, not verified. After: 0/0, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `tests/kernel/stack_bound.lume`

Before: 0/0, not verified. After: 0/0, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `tests/language/llm_ok.src`

Before: 222/329, not verified. After: 225/329, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 97.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `inflate_buf_max` | contract | ` => (or (== (field result ok) 0) (<= (field result n) max_out))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `inflate_gives_the_bytes_of_the_stream` | law | `(== (df_same (inflate_buf (field z b) (field z off) (field z n)) (rfd_inflate (field z b) (field z off) (field z n))) 1)` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `deflate_stands_for_its_input` | law | `(or (or (< level 0) (> level 9)) (== (df_round (field z b) (field z off) (field z n) (deflate_level (field z b) (field z off) (field z n) level)) 1))` | d | a loop over the bytes of a buffer (inflate / deflate round trip): no induction over a buffer in the prover |
| `lbase_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lbase i) (rfd_lbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `lext_is_the_table` | law | `(or (or (< i 0) (> i 28)) (== (df_lext i) (rfd_lext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dbase_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dbase i) (rfd_dbase i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `dext_is_the_table` | law | `(or (or (< i 0) (> i 29)) (== (df_dext i) (rfd_dext i)))` | d | the law compares the function with an entry of a written list (`df_nth(df_lbase_list(), i)`). Its term carries `(match (_tylist_ ..))` without the index: the kernel reads no `match` over a list, so S11 has no term to try value by value. A term with the index would be a new operator in the rows, which the certifier in Lean reads (`formal/lean` is not changed). Checked by the tests of `deflate.src` at each entry |
| `clorder_in_range` | law | `(or (or (< i 0) (> i 18)) (and (>= (df_clorder i) 0) (<= (df_clorder i) 18)))` | a | order of elimination and the facts of a written divisor in the test of an `if` (S6, S7): proven |
| `lbase_in_range` | law | `(or (or (< i 0) (> i 28)) (and (>= (df_lbase i) 3) (<= (df_lbase i) 258)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |
| `dbase_in_range` | law | `(or (or (< i 0) (> i 29)) (and (>= (df_dbase i) 1) (<= (df_dbase i) 24577)))` | a | S11: the name is between two written numbers, each value is tried (`bit_shl(a, k)` with k from the argument): proven |

### `tests/language/model_ok.src`

Before: 9/16, not verified. After: 9/16, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 6.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `held` | contract | `(let _gl x (let _gr (record) (if (tensor_is _gl) (> (tensor_order _gl _gr) 0) (if (tensor_is _gr) (> (tensor_order _gl _gr) 0) (> _gl _gr))))) => (let _gl re...` | d | a comparison of values of no written type (`tensor_order` of untyped operands) |

### `tests/language/type_model_ok.src`

Before: 5/9, not verified. After: 7/9, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `tick_left` | contract | `(and (>= (+ (field (field p left) ticks) (field (field p right) ticks)) 0) (<= (+ (field (field p left) ticks) (field (field p right) ticks)) 1000000)) => (=...` | d | sum over fields of a record inside a record (`p.left.ticks`): two levels of fields are not followed |
| `bag_add_grows` | law | `(== (let __gm_b (bag_add b v) (bag_len (field __gm_b items))) (+ (bag_len (field b items)) 1))` | d | the length of a list held in a record after a call (`bag_len(b.items)`): induction over a list inside a record |
| `bag_size` | termination | `terminates(bag_size): not recursive` | a | S13 (ledger 517): a function that does not call itself. The row is `proven` with the term `nonrecursive(f)`, which the kernel checks against the source (no call of its own name in the body) |
| `bag_len` | termination | `terminates(bag_len) by strict structural recursion` | a | S13 (ledger 517): a recursion on the tail a pattern bound. The term is the descent of the sizes, `(structural f (measure (size xs)) (call (and (sub t xs)) (size t)))`; the row is `proven`, the kernel checks the term and makes it again from the patterns of the source |

### `tests/prove/builtin_contracts_ok.src`

Before: 4/4, not verified. After: 4/4, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `tests/runtime/frame_records_ok.src`

Before: 0/0, not verified. After: 0/0, verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

### `tests/runtime/io_contract_ok.src`

Before: 2/3, not verified. After: 2/3, not verified. Budget rows (`budget_checked`, a count of cycles or of stack, measured and not proven: class d, the bound is a fact of the machine): 0.

| name | kind | term | verdict | what was done |
|---|---|---|---|---|
| `add_line` | contract | `[input/output; not followed]  => (or (!= result 1) (== (count (fs_read_file path)) (+ (count (old (fs_read_file path))) (count line))))` | d | input / output: the clause reads a file before and after (`fs_read_file`); the prover follows no effect |
