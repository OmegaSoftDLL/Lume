# 45 — Depth hardening: turning the surface real

Purpose: a single tracked checklist for the gaps between what Lume *claims* and what it *computes/proves today*,
so nothing is lost. Source of truth for the domain classification: `build/windows-native/audit/domains_122_map.md`
(column "Natureza": R = real computation, M = model / toy predicate). The verified core (self-hosting fixpoint,
`prove`/`certify`, runtime-in-Lume, Windows parity 438/0) is strong and is NOT in this list; this document is only the
depth debt around it. Honest framing (owner, 2026-11-27): a model that is labelled a model is fine; a model dressed as
the real thing is the defect to fix.

Status legend: `[ ]` open · `[~]` in progress · `[x]` done. "Real" always means: produces the computation the name
promises, checked against a reference oracle (a published constant, a standard test vector, or a second
implementation), with a `test_` that FAILS if the function is reduced to a stub again.

## P1 — Prune or substantiate the overclaim (cheap, highest credibility gain)

**Status 2026-12-07: the P2 conversion resolved most of P1.1 by substantiation, and obsoleted P1.2.** Every named
offender below now has a real, self-verifiable module behind the claim, so the claim is backed rather than pruned:
"quantum" → `quantum_qec.src` (real stabilizer QEC, domain 8); "1-bit / ternary LLM core" → `llm_router.src`
(17), `liquid_codec.src` (18), `bpe_adamw.src` (88); "self-evolution / superopt" → `pass_evolver.src` (103, verified
equivalence), `superopt.src` (25), `krum_consensus.src` (79, real Byzantine aggregation — NOT autonomous AGI);
"reveng" → `elf_parser.src` (26); "singularity" → `ote_dynamics.src` (4, a 2nd-order dynamical system, not a
cosmological event). The honest accounting of all 49 is in the P2.2/P2.3 sections above.

- [x] **P1.1 (substantiation)** — done for the technical claims: each links to its real module + stub-failing
  `test_`. The CONSCIOUSNESS framing (`phi_integrated_information`, `variational_free_energy`, `epistemic_entropy`,
  `metacognitive_self_model` in `lsentience.src`) was grandiose NAMES on static code counts. **Resolution: make them
  REAL, not relabel them down.** Those names come from actual science — Integrated Information Theory (Φ), the Free
  Energy Principle (Friston), information theory — and the quantities ARE computable for a small discrete system.
  `compiler/stage1/integrated_information.src` now computes them for real, in integers, with self-verifiable oracles
  (validated on the native port, 7/7):
  - **Φ (IIT)** = the minimum-information-partition cut of the cause-effect dependency graph: 0 for a factorizable
    (independent) system, > 0 for an integrated one, monotone non-decreasing as couplings are added (whole beyond
    parts).
  - **Variational free energy** (Laplace / predictive-coding form): minimizing F drives the belief to the
    precision-weighted posterior; the minimizer has the lowest F, a natural-gradient update lands on and fixes at it,
    and higher sensory precision pulls the belief toward the observation.
  - **Epistemic uncertainty**: zero when certain, maximal when uniform, strictly dropping as the belief concentrates.
  - **Metacognition**: calibration error, zero exactly when stated confidence equals actual accuracy.

  This does NOT claim the program is subjectively conscious (no code can, and claiming it would be the very
  dishonesty P1 forbids); it makes the NAMED QUANTITIES compute the real mathematics they refer to, so nothing in the
  engine stays a toy. DONE (2026-12-08, validated 438/0 on the Dell G3): `sentience_awaken` now computes its
  consciousness-named fields from the real integrated-information quantities over the source itself — `phi_integrated_info`
  is IIT Φ (minimum-information-partition cut) of the source's real call-dependency graph (`sn_ii_phi_of`:
  nodes = functions, edges = call references), `variational_free_energy` is the minimized FEP free energy over
  measured contract coverage (`sn_ii_free_energy`), and `epistemic_entropy` is the Gini uncertainty of the
  proof-coverage distribution (`sn_ii_epistemic`) — not count polynomials. The `"autonomous_domains_covered"` value
  is now a MEASURED count (`sentience_domains_covered` counts the 122 domains that resolve to a real name; never
  dropped — it still reads 122/122 because all 122 are real). `sentient_state` stays an honest analysis state.
  Substantiation, not pruning (owner rule: a claim is made true, never removed).
- [~] **P1.2** — OBSOLETE. It asked for a `## MODEL — not the real X` header on every model-only/mixed file; P2
  made all 49 real, so there is no model-only file left to label. The per-domain real module + oracle IS the label.
- [ ] **P1.3** Honesty principle (keep, as a gate when the battery host is available): a doc must not use a strong
  verb ("proven", "verified", "conscious", "sentient", "self-evolving") for something with no backing
  `test_`/`certify`. The rule in one line: **a model labelled as a model is fine; a model dressed as the real thing
  is the defect — and nothing inside Lume may stay a toy.**

## P2 — Model-only → real computation (the core of the debt)

`domains_122_map.md:170` lists **39 model-only** domains (no real computation of what the name promises) and **10
mixed** (toy core). Step one for all 49 is P1.2 (label). Then convert, highest-claim-value first.

### P2.A — The 39 model-only (named, so none is lost)
0 EGM_Elephant_Goldfish · 1 Ring0_CR3_PageTable · 2 Posit_Quire_Interval · **3 Subsea_Catenary_B31G** · 4
Singularity_OTE · 5 IEC62443_Purdue · **6 Omega_Mesh_Raft_DHT** · 9 OpenTPU_Systolic · 10 Pingora_TinyUFO · 12
UFE_7DOF_DLS_SOR · **13 IAPWS_IF97_Carnot_EKF** · 14 Marine_DNV_N001 · 15 Bayesian_SPC_PAVA · 16 NetSentinel_GOOSE ·
17 LLM_Router_Bonsai_MoE · 18 Liquid_Audio_LFM3 · 27 ZeroBreach_Forensics · 32 LumePuter_RV32IM_SwiGLU · 33
DeltaNet_RAM · **34 Bignum_BMAC** · 35 LumePU_VX_NPU · 62 Reversa_SDD_CodeCity · 63 Continuum_ACP_CRDT · 64
LumePuter_Stack_LWeights · 65 Octagon_Prover · 66 Iface_Digest_Cache_v2 · 74 HDC_Chronos_DEQ · 76
Pkg_Assimilator_Purity · 78 FlashAttention3_TensorCore · 79 Hive_Triad_SelfBuild · 86 LumeOS_VFS_Shell · 97
Farkas_Dual · 98 BitShift_Bounds · 99 FFI_Callback_Epoch · 100 SSA_Chaitin_AVX512 · 101 OS_FFI_io_uring_Bridge · 102
Horner_Bernstein · 103 Pass_Self_Evolver · 106 AST_Horner_Quadratic.

### P2.B — The 10 mixed (toy core, real shell)
7 DeFi_AMM_UTXO_Merkle · 8 Quantum_SurfaceCode · 11 NCM_RVQ_Sudoku · 20 Chameleon_Polyglot · 25 WCET_Superopt_EGraph ·
26 Binary_RevEng_ELF_PE · 73 DNA_ECC_Cosmic_TMR · 75 Sensory_RIFF_Indexer_Genesis · 88 LLM_Core_AdamW_BPE · 96
Trap_Ecall_Mret.

### P2 work items
- [x] **P2.1 Triage** all 49 — done by the conversion: all of them went to (a), convert to real now; the list below is the record.
- [x] **P2.2 Convert the claim-bearing few first**, against a reference oracle:
  - [x] 13 **IAPWS_IF97** — DONE: the properties of water and steam in all five regions of the standard, in
    `compiler/stage1/iapws_if97.src`: the basic equations of regions 1, 2, 3 and 5, the saturation line both ways (region 4), the
    boundary of regions 2 and 3, and `if97_props(t_k, p_mpa)`, which finds the region. The coefficients were read on 2026-12-24 from
    the release itself (R7-97(2012), iapws.org; the draft of region 2 made before had an error of transcription and was not
    shipped). Oracle: every value the release prints for the verification of these equations (tables 5, 15, 33, 35, 36, 42 and the
    point of the B23 equation) to a part in a million; and the regions meet at their borders inside the differences the
    release allows. 24 tests, run on Windows and macOS. Not there: the supplementary equation of the metastable vapour, T(p,h) and
    T(p,s).
  - [x] 102 **Horner_Bernstein** + 106 **AST_Horner_Quadratic** — DONE: real polynomial evaluation in
    `compiler/stage1/horner_bernstein.src`. Both shared one model (`lsentience.src` lp_horner_quad = x*x+2x+1+c0, a
    single hardcoded quadratic). The real module evaluates an ARBITRARY polynomial by Horner's method, by synthetic
    division (remainder theorem), and in the Bernstein basis (de Casteljau). Three self-verifiable internal oracles,
    no constant table: Horner == naive term sum; synthetic-division remainder == p(r) and (x-r)q(x)+rem reconstructs
    p; de Casteljau == explicit Bernstein sum (exact, kept integer by scaling by q^d). `test_` fails on a stub.
    Validated on the native Windows port (7/7).
  - [x] 100 **SSA_Chaitin** — DONE: real Chaitin-style graph-colouring register allocation in
    `compiler/stage1/ssa_chaitin.src`. The model (`lsentience.src` lp_ssa_spill_cost) was only a spill-cost formula,
    never a graph. The real module runs simplify (remove a node of degree < k, else spill-pick) then select (assign
    the lowest colour free of coloured neighbours, spilling when k is too small). Self-verifiable oracle: the
    colouring is PROPER (no interference edge shares a colour) within k colours; a k-colourable graph needs no spill,
    an under-resourced one spills but stays proper. `test_` fails on a stub. Validated on the native Windows port (5/5).
  - [x] 98 **BitShift_Bounds** — DONE: real exact-bound + monotonicity prover for bit shifts in
    `compiler/stage1/bitshift_bounds.src`. The model (`lchameleon.src` prover_bitshift_shl_exact_bound) only handled
    shift 0..3 via a hardcoded ladder. The real module proves, for an arbitrary shift and interval, that
    { x<<s : x in [lo,hi] } has exact bounds [lo<<s, hi<<s] and is monotonic, using the real bit_shl/bit_shr
    builtins. Self-verifiable oracle: brute force over the whole interval confirms containment, monotonicity, and
    that the builtins equal x*2^s / floor(x/2^s) exactly. `test_` fails on a stub. Validated on the native port (6/6).
  - [x] 9 **OpenTPU_Systolic** — DONE: real systolic matrix-multiply unit in `compiler/stage1/opentpu_mxu.src`.
    The model (`lume_opentpu_engine.src` otpu_exec_mm_systolic_4x4) computed a bogus "energy" scalar with w0+1/w0+2
    offsets, never a matrix product. The real module computes C = A·B with a weight-stationary dataflow plus the
    column replay tiling the engine only counted. Self-verifiable oracle: an independent naive triple-loop matmul;
    systolic == naive on square and non-square products, each replay tile matches the full product, replay passes =
    ceil(N/mcols). `test_` fails on a stub. Validated on the native Windows port (5/5).
  - [x] 99 **FFI_Callback_Epoch** — DONE: real arena epoch guard in `compiler/stage1/ffi_epoch_guard.src`. The model
    (`lsentience.src` lp_ffi_epoch_ok) only compared two epoch numbers. The real module is the generation-counter
    mechanism: per-slot gen + live flag, allocation stamps {slot, gen}, free bumps gen and clears live, a handle is
    valid only if live AND generation-matching — catching use-after-free and ABA — with fuzzy repair that re-syncs a
    stale handle to a live slot. Self-verifiable oracle: the safety properties themselves (freed handle invalid,
    reused slot differs by one generation, live handle survives an unrelated free, repair restores validity only when
    live). `test_` fails on a stub. Validated on the native Windows port (5/5).
  - [x] 15 **Bayesian_SPC_PAVA** — DONE: real pool-adjacent-violators isotonic regression in
    `compiler/stage1/pava_isotonic.src`. The model (`lchameleon.src` analytics_pava_monotonic_pair_hi) did one pair
    step only. The real module runs full PAVA over a sequence with a stack of {sum, count} blocks and a cascading
    merge. Self-verifiable oracle (exact integer): the fitted block means are non-decreasing (cross-multiplied, no
    division) and the fit preserves the total sum and count; a 3-deep pool ([5,1,1]) exercises the cascade. `test_`
    fails on a stub. Validated on the native Windows port (6/6).
  - [x] 3 **Subsea_Catenary_B31G** — DONE: real ASME B31G remaining-strength + catenary tension in
    `compiler/stage1/b31g_catenary.src`. The model (gfx.src) was a toy predicate. The real module computes the B31G
    RSF in integer fixed-point — the short-defect parabolic form (1−⅔d/t)/(1−(⅔d/t)/M) with the Folias factor
    M=sqrt(1+0.8A²), A²=0.893²L²/(Dt), via an integer sqrt — plus the steel-catenary-riser top tension
    T=sqrt(H²+V²). Oracle is structural (no memorized worked-example table — the post-IAPWS-Region-2 discipline): a
    zero-depth defect leaves full strength (1.000); RSF is monotonically decreasing in both depth and length; RSF
    stays in (0,1.000]; the safe/unsafe decision flips at the required factor; the catenary tension is exact on a
    300/400/500 triple and never below the horizontal. `test_` fails on a stub. Validated on the native Windows port
    (6/6).
  - [x] 6 **Omega_Mesh_Raft** — DONE: real Raft leader election + log replication in
    `compiler/stage1/raft_core.src`. The model (net.src mesh_raft_quorum_ok + mesh_raft_backtrack_index) was two
    isolated predicates. The real module runs the core state machine: election with one vote per term (disjoint
    votes), AppendEntries with nextIndex backtracking until a divergent follower is made consistent, Log Matching,
    and commit advancement to the highest majority-replicated index. Self-verifiable oracle: Raft's own safety
    invariants (one leader per term / split vote elects none; follower driven to equal the leader; Log Matching holds
    and its violation is detected; commit index is the majority one). `test_` fails on a stub. Validated on the
    native Windows port (8/8).
  - [x] 34 **Bignum_BMAC** — DONE: real arbitrary-precision decimal bignum multiply-accumulate in
    `compiler/stage1/bignum_bmac.src`. The model (`lchameleon.src` lumeputer_bmac_digit_file_step) was a single-digit
    MAC step. The real module is schoolbook add/multiply on little-endian base-10 digit lists plus acc + a·b.
    Self-verifiable oracle: small products decode to native int, and products exceeding 2^63 (where int cannot be the
    oracle) satisfy a·b == b·a and (a+b)·c == a·c + b·c under the bignum ops, with (10^64)^2 == the 129-digit 10^128.
    `test_` fails on a stub. Validated on the native Windows port (6/6). (Distinct from P3.1 #24 bn_modexp perf, which
    still needs the battery host.)
  - [x] 97 **Farkas_Dual** — DONE: real Farkas infeasibility certificates in `compiler/stage1/farkas_dual.src`. The
    model (`lsentience.src` lp_farkas_unsat_ok) was a predicate over an already-aggregated coeff diff + dual rhs;
    the real module COMPUTES the certificate y (y>=0, y^T A = 0, y^T b < 0) for an infeasible linear system by
    Fourier-Motzkin elimination with nonneg-multiplier tracking, and VERIFIES it independently of how it was found
    (duality is its own oracle — no constant table). `test_` fails on a stub. Validated on the native Windows port
    (5/5). This is the self-verifiable-oracle pattern chosen after IAPWS Region 2 blocked on untrusted coefficients.
  - [x] 65 **Octagon_Prover** — DONE: real difference-bound (octagon-style) abstract domain in
    `compiler/stage1/octagon_prover.src`. The model (`lsentience.src` lp_octagon_upper = c_xy + c_yz) was a single
    two-hop sum; the real module runs the actual operation — Floyd-Warshall shortest-path closure of a DBM and
    emptiness by a negative-weight cycle. Oracle is self-verifiable (no constant table): closure PRESERVES the
    solution set, checked point-by-point over an integer box against the original constraint list, plus idempotence
    and a real implied-bound tightening. `test_` fails on a stub. Validated on the native Windows port (5/5).
  - [x] 10 **Pingora_TinyUFO (Ketama)** — DONE: real Ketama consistent-hash ring in
    `compiler/stage1/ketama_ring.src`. The model (`lume_pingora_proxy_engine.src` ketama_select_upstream /
    ketama_best_two_lp) was a toy: one virtual point per upstream, a linear scan of the two nearest ring distances,
    then P2C by load — no ring of virtual nodes, no sorted ring-walk, no consistent-hashing guarantee. The real
    module places every node at many virtual points spread around a 2^31-1 ring and owns each key by the first point
    at or after its hash (wrapping to the smallest). Self-verifiable oracle: MINIMAL DISRUPTION — removing a node
    moves only that node's keys (every other key keeps its owner), adding a node steals only the new node's keys —
    plus coverage (every node owns a key) and determinism (a rebuilt ring gives identical owners); the two-nearest
    stub cannot express any of these. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 2 **Posit_Quire_Interval** — DONE: real posit quire + real interval arithmetic in
    `compiler/stage1/posit_quire_interval.src`. The model (`lchameleon.src` fp_quire_exact_dot_accum,
    fp_interval_add_lo/hi) was two one-liners: a single add, and a single interval add with a symmetric ulp widen —
    no dot product, no multiply, no enclosure. The real module computes a whole dot product in a wide exact quire
    (no rounding) and does interval add/sub/mul (mul over the four corners). Self-verifiable oracle: on a
    cancellation vector the quire recovers the exact answer against an independent exact dot while a rounding
    accumulator loses it (the quire's whole purpose); and the intervals are SOUND (every integer point of the box
    maps inside the result, by enumeration) and TIGHT (mul endpoints equal the exact grid min/max — a loose
    [-BIG,BIG] stub would fail). `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 78 **FlashAttention3** — DONE: real online (streaming) softmax in `compiler/stage1/flash_attention.src`. The
    model (`lchameleon.src` fp_flash_attention_o1_sram_tiles) only computed ceil(seq_len/tile) — a tile count, never
    an attention output. The real module runs FlashAttention's block-by-block online softmax: a running max `m`, a
    running denominator `l` and weighted-value accumulator `acc`, rescaling the earlier partial result (the max
    subtraction, done as an exact bit shift) when a new block raises the max. Softmax weights are 2^score so the whole
    thing is integer-exact, no floating point. Self-verifiable oracle: FlashAttention's correctness claim — the
    streaming result is identical to a single naive pass for ANY block partition (one block, 2+3, all singletons),
    checked by cross-multiplication, plus block-size invariance and the real output value floor(243/31)=7. `test_`
    fails on a stub. Validated on the native Windows port (6/6).
  - [x] 63 **Continuum_ACP_CRDT** — DONE: real LWW-Element-Set CRDT in `compiler/stage1/crdt_lww_set.src`. The model
    (`lume_continuum_nexus_engine.src` crdt_lww_merge_ts / crdt_lww_merge_val) merged a single (timestamp, value)
    register and proved commutativity/idempotence for that one register — no set, no add/remove clocks, no replicas,
    no convergence. The real module is the actual set: a canonical state of {id, add_ts, rem_ts} per element, add/
    remove raise the respective clock, merge is the element-wise max, and an element is alive iff add_ts > rem_ts.
    Self-verifiable oracle: the CRDT guarantees on canonical states (structural ==) — merge commutative, associative,
    idempotent; STRONG CONVERGENCE (the same op multiset in three different orders reaches the byte-identical state);
    partition healing; and the alive/dead verdicts match LWW semantics. `test_` fails on a stub. Validated on the
    native Windows port (6/6).
  - [x] 74 **HDC_Chronos** — DONE: real hyperdimensional associative memory in
    `compiler/stage1/hdc_assoc_memory.src`. The model (`lsentience.src` hdc_* + hdc_hologram_json) had bind/bundle/
    match primitives but no key->value store, no cleanup codebook, no verified algebra — just one hardcoded recall
    demo comparing a similarity % to >= 70. The real module: avalanche-hashed bit hypervectors, XOR binding, majority
    bundling, cyclic-shift permutation, Hamming cleanup, and a 3-pair record bundling key⊗value bindings. Self-
    verifiable oracle: binding is its own inverse bit-for-bit; a bundle is nearer to each constituent than to an
    unrelated vector; associative recall returns each stored value's exact codebook index by key (and survives 20
    flipped bits); permutation is an invertible cycle (rotate^dim == id) and a single rotate is not the identity.
    `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 32 **LumePuter_RV32IM** — DONE: real RV32IM integer core in `compiler/stage1/rv32im_core.src`. The model
    (`lchameleon.src` lumeputer_rv32im_pc_step) only computed a program counter (rom_base + (anchor+commits)*4 or a
    jump) — it never decoded or executed an instruction. The real module is a 32-register file (x0 hard-wired to 0),
    a PC, and a fetch-decode-execute loop over RV32I + M instructions (ADD/SUB/MUL/DIV/REM/AND/OR/XOR/SLL/SRL/SLT/
    ADDI/LI, branches BEQ/BNE/BLT/BGE, J), so it runs real programs. Self-verifiable oracle: a GCD program (Euclid
    with REM and a back-branch loop) equals gcd_ref, a sum-to-n loop equals n(n+1)/2, MUL/DIV/REM match native
    arithmetic, x0 stays 0 when written, DIV-by-zero returns −1 (RISC-V mandate), and the PC halts 4-byte aligned.
    `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 33 **DeltaNet_RAM** — DONE: real DeltaNet delta-rule associative memory in
    `compiler/stage1/deltanet_ram.src`. The model (`lchameleon.src` lumeputer_deltanet_ram_step_exact) was a single
    scalar cell (one-hot gated overwrite) — no matrix memory, no delta rule, no vector keys/values. The real module
    is a state matrix S with read(k)=S·k and the delta-rule write S' = S + (v − S·k)kᵀ/(k·k), kept integer-exact by
    using orthogonal Hadamard ±1 keys (norm²=d) and storing T=d·S. Self-verifiable oracle: read-after-write returns
    the stored value; orthogonal keys don't interfere; an unwritten key reads zero; and re-writing an existing key
    corrects the memory to the new value (the actual delta) while every other key stays intact. `test_` fails on a
    stub. Validated on the native Windows port (6/6).
  - [x] 86 **LumeOS_VFS_Shell** — DONE: real VFS path resolver/canonicalizer in
    `compiler/stage1/vfs_path_resolve.src`. The model (`los.src` vfs_find_dentry / vfs_fstype_for_path) matched paths
    by exact string equality — no resolution of ".", "..", repeated/trailing slashes, or relative-against-base joins,
    which is a dentry resolver's whole job. The real module splits on "/", folds components through a stack ("."
    dropped, ".." pops but never past root, names pushed), renders a canonical absolute path, and resolves relative
    vs absolute paths against a base. Self-verifiable oracle: idempotence canon(canon(p))==canon(p); well-formed
    output (absolute, no "//", "/./", "/../" by search); ".." inverse; root clamp (".." can't escape "/"); and resolve
    semantics (absolute overrides, relative joins, "." is a no-op). `test_` fails on a stub. Validated on the native
    Windows port (6/6).
  - [x] 101 **OS_FFI_io_uring_Bridge** — DONE: real io_uring SQ/CQ ring buffers in
    `compiler/stage1/io_uring_ring.src`. The model (`lchameleon.src` io_uring_zero_copy_ring_submit) was a single
    backpressure predicate, (tail−head)+batch ≤ entries — it never stored or retrieved a ring entry. The real module
    is a fixed-capacity ring with free-running head/tail counters and modular slot wraparound, a submission queue the
    app fills, a kernel step that drains the SQ and pushes a completion per request into the completion queue, and
    the app draining the CQ. Self-verifiable oracle: FIFO end-to-end (completions in submission order, each carrying
    its request); real transform completion; backpressure (push to a full ring rejected, entries intact — the
    model's predicate, now over data); wraparound integrity over 20 push/pop on 4 slots; occupancy in [0,cap] draining
    to empty. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 66 **Iface_Digest_Cache_v2** — DONE: real incremental interface digest cache in
    `compiler/stage1/iface_digest_cache.src`. The model (`lchameleon.src` incremental_module_iface_digest) computed
    the digest as a weighted sum of four counts — unsound as a cache key, since two different interfaces with equal
    counts collide and a downstream module would be wrongly reused after a breaking change. The real module hashes the
    actual interface content (each public entry's name, arity, effect mask, in order) with a rolling polynomial hash,
    plus a cache that reuses iff the upstream digest is unchanged. Self-verifiable oracle: determinism; sensitivity
    (added fn / changed arity / changed effect / rename all change the digest); the decisive collision-resistance
    shown side by side (the count-sum model collides two equal-count interfaces, the real digest distinguishes them);
    and cache correctness (unchanged → reuse, any change → recompile). `test_` fails on a stub. Validated on the
    native Windows port (6/6).
  - [x] 64 **LumePuter_Stack_LWeights** — DONE: real stack-machine compiler + VM in `compiler/stage1/stack_vm.src`.
    The model (`lchameleon.src` lumeputer_stack_push_frame_sp / pop_frame_sp + lumeputer_compile_src_bundle_lweights)
    was stack-pointer arithmetic (sp −/+ frame*4) and a "compile" that returned a constant 11..16 — it never compiled
    or executed anything. The real module compiles an expression AST (an `enum Expr` of Num/Bin) to RPN stack
    bytecode (PUSH/ADD/SUB/MUL + DUP/SWAP/DROP) and executes it on an operand stack. Self-verifiable oracle: running
    the compiled bytecode equals a direct recursive eval over several expressions; stack discipline (a well-formed
    expression leaves exactly one value); DUP/SWAP semantics; and the frame push/pop identity. `test_` fails on a
    stub. Validated on the native Windows port (6/6).
  - [x] 5 **IEC62443_Purdue** — DONE: real Purdue zone/conduit reachability guard in
    `compiler/stage1/purdue_conduit.src`. The model (`net.src` iec62443_purdue_conduit_ok) handled a single special
    case (level 40 ↔ ≤20 requires a DMZ) — a two-level predicate, not a zone/conduit policy. The real module makes
    Purdue zones graph nodes, conduits the only traversable edges, and permits a flow iff a conduit path exists
    (reachability). The DMZ (L3.5) is the sole conduit between OT (L0..L3) and IT (L4..L5). Self-verifiable oracle:
    OT internal connectivity; IT reaches OT only through the DMZ (removing the DMZ node makes enterprise reach no OT
    zone — a mandatory cut vertex, the actual 62443 requirement); reachability symmetric and transitive; a direct
    enterprise→operations jump denied. `test_` fails on a stub. Validated on the native Windows port (7/7).
  - [x] 16 **NetSentinel_GOOSE** — DONE: real IEC 61850 GOOSE stNum/sqNum state machine in
    `compiler/stage1/goose_stnum.src`. The model (`net.src` netsentinel_fw_policy_audit_ok / broadcast_storm_code) was
    firewall and broadcast-storm predicates — nothing about GOOSE. The real module is the publisher/subscriber
    protocol: a data-change EVENT bumps stNum and resets sqNum to 0, a RETRANSMIT keeps stNum and bumps sqNum, and a
    subscriber accepts a frame only if strictly newer in (stNum,sqNum) lexicographic order. Self-verifiable oracle: a
    normal trace is accepted in strictly increasing order; EVENT increases stNum and zeroes sqNum, RETRANSMIT keeps
    stNum and increments sqNum; replays, duplicates and out-of-order sqNum are rejected; and a frame past its TTL is
    flagged stale. `test_` fails on a stub. Validated on the native Windows port (7/7).
  - [x] 27 **ZeroBreach_Forensics** — DONE: real forensic IOC scanner + STIX verifier in
    `compiler/stage1/ioc_scanner.src`. The model (examples/apps/zero_breach_forensics/main.src) took IOC counts as
    scalar inputs plus a verdict predicate and a validity-window check — it never scanned anything. The real module
    searches a set of IOC patterns against a forensic corpus (counting every occurrence and its position), matches
    STIX indicators only in-window and not withdrawn, and derives the verdict from the real scan. Self-verifiable
    oracle: a compromised corpus yields exactly the planted distinct hits and a compromised verdict; clean and
    near-miss (truncated) corpora yield zero (no false positives); repeated occurrences counted exactly; first
    position correct; STIX active only in-window/present/not-withdrawn; evidence weight monotone. `test_` fails on a
    stub. Validated on the native Windows port (7/7).
  - [x] 76 **Pkg_Assimilator_Purity** — DONE: real package purity/assimilation gate in
    `compiler/stage1/pkg_purity_gate.src`. The model (`lchameleon.src` pkg_assimilate_purity_gate_ok) took the four
    verdicts (hidden_io, unbounded_ptr, proven, signed) as pre-computed scalar flags and AND-ed them — it scanned no
    package. The real module takes a package manifest (functions with the effect they perform vs declare, and
    pointer-op/bound status), COMPUTES the verdicts from that content, and checks a rolling content signature.
    Self-verifiable oracle: a clean/honest/signed package is admitted; hidden io (performs io, doesn't declare it) is
    detected and rejected; an unbounded pointer op is rejected; a tampered package (payload under a clean manifest's
    signature) fails the digest (supply-chain backdoor); an honestly-declared io fn is not flagged; repairing the
    impurity flips the verdict to admit. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 103 **Pass_Self_Evolver** — DONE: real verified optimization pass in `compiler/stage1/pass_evolver.src`. The
    model (`lchameleon.src` compiler_pass_evolve_verified_promote) took the equivalence verdict and the before/after
    costs as pre-computed scalar inputs and AND-ed them — it ran no pass and proved nothing. The real module applies a
    genuine pass (constant folding + algebraic identities x+0=x, x*1=x, x*0=0, x−0=x) to an expression IR, COMPUTES
    equivalence by evaluating the original and rewritten IR under sample environments, and promotes only when
    equivalent and not larger. Self-verifiable oracle: meaning preserved over several environments; a pure-constant
    expression folds to one literal; identities collapse; node count never grows; the pass promotes exactly when
    equivalent-and-not-larger. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 1 **Ring0_CR3_PageTable** — DONE: real x86-64 4-level page-table walk in
    `compiler/stage1/page_table_walk.src`. The model (`lsentience.src` ring0_cr3_pml4_index / ring0_align_page_4k)
    only extracted one index slice of a virtual address and did a 4K align — no walk, no translation. The real module
    splits a VA into PML4/PDPT/PD/PT indices + offset and walks from CR3 through all four levels following present
    entries to the physical frame (frame*4096 + offset), faulting on any non-present entry. Self-verifiable oracle:
    the slices recompose the VA; a mapped VA translates to its frame+offset; two VAs sharing a path but differing in
    the PT index map to independent frames; same-page addresses differ only by offset; and an unmapped VA or a
    non-present entry at ANY level faults (−1). `test_` fails on a stub. Validated on the native Windows port (7/7).
  - [x] 18 **Liquid_Audio_LFM3** — DONE: real audio codec (DPCM + ADPCM) in `compiler/stage1/liquid_codec.src`.
    media.src already had real PCM16/WAV, but the "LiquidCodec" name promised an actual codec (compression) that was
    absent. The real module adds lossless DPCM (delta coding, exact round-trip, shrinks the value range) and a
    quantized ADPCM that predicts each sample from the RECONSTRUCTED previous value so the decoder stays in lock-step
    and the error cannot drift. Self-verifiable oracle: DPCM decode(encode(s))==s exactly; delta coding shrinks the
    range; ADPCM error is bounded by the step at every sample and does NOT drift — contrasted against a naive
    predict-from-original codec whose error grows past the bound on the same input; silence round-trips. `test_` fails
    on a stub. Validated on the native Windows port (6/6).
  - [x] 17 **LLM_Router_Bonsai_MoE** — DONE: real quota-aware multi-provider router + top-2 MoE gating in
    `compiler/stage1/llm_router.src`. The model (`lume_llm_core.src` llm_select_tier) was a 3-way tier predicate —
    no multi-provider cost/quota selection, no MoE top-k routing, no failover. The real module picks the cheapest
    provider that is healthy AND has quota (skipping unhealthy or exhausted ones), deducts the served tokens, and a
    MoE gate routes each token to its top-2 scoring experts. Self-verifiable oracle: the minimum-cost feasible
    provider is chosen (an unhealthy cheaper one and a quota-short one are skipped); an over-quota request fails
    (−1); quota decreases exactly by the served amount; the MoE gate selects exactly the two highest-scoring experts
    (each selected score ≥ every non-selected one). `test_` fails on a stub. Validated on the native Windows port
    (7/7).
  - [x] 35 **LumePU_VX_NPU** — DONE: real VX NPU vector/matrix engine in `compiler/stage1/npu_vx.src`. The model
    (`lchameleon.src` lumepu_vdot_int8_int4_mac, lumepu_vx_vmat_row_mac_exact) was a 2-tap MAC and a scalar scale of
    an already-computed dot — it never reduced a vector or multiplied a matrix. The real module does VDOT over
    arbitrary-length vectors, a VMAT matrix-vector product (each row dotted then scaled by a per-row quantization
    factor via a rounding right-shift), and INT8 quantize/dequantize. Self-verifiable oracle: VDOT equals the
    explicit term sum and generalizes the 2-tap model on length-2; each VMAT row equals its row·x scaled; the
    rounding shift returns nearest(v/2^shift) (round-up/down/half locked); INT8 quantize→dequantize stays within half
    a scale; clamp into [−127,127]. `test_` fails on a stub. Validated on the native Windows port (7/7).
  - [x] 0 **EGM_Elephant_Goldfish** — DONE: real two-tier memory in `compiler/stage1/egm_memory.src`. The model
    (`lume_egm_engine.src` egm_context_isolation_guard / egm_comprehension_paraphrase_score) was review-methodology
    predicates — nothing about the memory the name describes. The real module is the metaphor made real: a GOLDFISH
    short-term store that is capacity-bounded and evicts its least-recently-used entry, and an ELEPHANT long-term
    store that never forgets; an entry accessed enough times is promoted to long-term. Self-verifiable oracle: the
    short-term store never exceeds capacity; the least-recently-used entry is evicted (a recently-accessed one
    survives in its place); a promoted entry is recalled forever even after flooding; a non-promoted evicted entry is
    genuinely forgotten. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 79 **Hive_Triad_SelfBuild** — DONE: real Krum Byzantine-resilient aggregation in
    `compiler/stage1/krum_consensus.src`. The model (`lsentience.src` hive_krum_consensus) took three honest
    gradients and one Byzantine, averaged the three and hand-flagged the outlier — a 4-input toy. The real module is
    the Krum rule from Byzantine-resilient federated learning: over N gradient vectors with up to f adversarial,
    each vector's score is the sum of squared distances to its N−f−2 nearest neighbours, and Krum selects the
    smallest score. Self-verifiable oracle: a far Byzantine outlier is never selected and carries the largest score;
    the selected index is honest; the choice is robust when the outlier moves farther; and where a naive mean is
    poisoned (coord ~208) the Krum pick stays in the honest cluster (≤11). `test_` fails on a stub. Validated on the
    native Windows port (6/6).
  - [x] 62 **Reversa_SDD_CodeCity** — DONE: real call-graph reverse-engineering analysis in
    `compiler/stage1/reversa_callgraph.src`. The model (`lume_reversa_engine.src` reversa_dead_code_count = total −
    reachable, reversa_excess_coupling) took the reachable count and fan-out as scalar inputs and just subtracted —
    it analysed no graph. The real module takes a directed call graph and entry roots and COMPUTES the reachable set
    by transitive closure, the dead-code set, and each function's fan-out (distinct callees). Self-verifiable oracle:
    dead code is computed (not supplied); a function reachable only through a dead one is dead; making a root call a
    dead function revives it and its whole subtree (reachability monotonicity); fan-out equals the distinct callee
    count and de-duplicates repeated edges. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 4 **Singularity_OTE** — DONE: real 2nd-order dynamical transition engine in
    `compiler/stage1/ote_dynamics.src`. The model (`lchameleon.src` ote_* — omega/Nyquist/damping-regime predicates)
    was isolated thresholds that never simulated a system. The real module integrates a damped 2nd-order step
    response (mass-spring-damper to a setpoint, x''=(S−x)/16−c·x') in integer fixed-point and reads overshoot,
    settling and stability off the trajectory. Self-verifiable oracle: a lightly-damped system overshoots strongly,
    a heavily-damped one barely (overshoot ordered by damping); both settle near the setpoint; the oscillation is
    stable (amplitude decays — a later peak strictly below the first — and never diverges); the overshoot classifier
    agrees. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 12 **UFE_7DOF_DLS_SOR** — DONE: real Damped-Least-Squares + SOR iterative solver in
    `compiler/stage1/dls_sor.src`. The model (gfx.src) was a toy predicate; the named core is the DLS step a 7-DOF IK
    controller takes — solving (JJᵀ+λI)y=e — driven by Successive Over-Relaxation. The real module runs SOR
    (over-relaxed Gauss-Seidel) on a linear system in integer fixed-point. Self-verifiable oracle: SOR drives the
    residual to ~0, converging to the known exact solution of an SPD system; over-relaxation (ω=1.2) converges too;
    and the DLS point — a singular inconsistent system with λ=0 stays stuck at a high residual (never converges),
    while damping (λ>0) regularizes it so SOR converges to a small residual with a bounded solution. `test_` fails on
    a stub. Validated on the native Windows port (6/6).
  - [x] 14 **Marine_DNV_N001** — DONE: real DNV-N-001 marine heavy-lift feasibility in
    `compiler/stage1/marine_lift.src`. The model (gfx.src marine_heavy_lift_feasible_ok) took the hook load, DAF and
    SWL as scalar inputs and compared them. The real module COMPUTES the lift: static weight from mass (W=m·g), the
    dynamic hook load by applying the DNV DAF ladder, the SWL utilisation, and feasibility including the CoG
    envelope. Self-verifiable oracle: the DAF stays in [1.100,1.300] and is monotonically non-increasing with mass;
    the dynamic hook load always exceeds the static weight and grows with mass; a light lift within SWL is feasible
    while a heavy one overloads the crane and is rejected (a computed max liftable mass, not supplied); and a CoG
    shift inside the envelope passes while the same lift outside is rejected. `test_` fails on a stub. Validated on
    the native Windows port (6/6).

  **P2.2 COMPLETE: all 39 model-only domains converted to real computation (0–4, 5, 6, 9, 10, 12, 13, 14, 15, 16, 17,
  18, 27, 32, 33, 34, 35, 62, 63, 64, 65, 66, 74, 76, 78, 79, 86, 97, 98, 99, 100, 101, 102, 103, 106). Every one has
  a standalone `compiler/stage1/*.src` module with a self-verifiable oracle (no memorized constant tables) and a
  `test_` that fails on a stub, all validated on the native Windows port. The one partial, IAPWS regions 2 to 5, was finished on
  2026-12-24 (13 above). All the modules this page names were run again that day on macOS: 0 failed (ledger 522).**
- [x] **P2.3 Convert the 10 mixed** cores to the real algorithm, same oracle test.
  - [x] 7 **DeFi_AMM_UTXO_Merkle** — DONE: real Merkle inclusion proofs in `compiler/stage1/merkle_proof.src`. The
    AMM constant-product swap was already real, but the integer Merkle was a toy (merkle_leaf_tag = 257v+17,
    merkle_node_combine linear — invertible, not collision-resistant, and no inclusion proof). The real module uses
    an avalanche-mixed hash, builds a binary Merkle tree over N leaves, produces an authentication path for any leaf,
    and verifies by folding the path back to the root. Self-verifiable oracle: a valid proof verifies; a wrong leaf
    or a tampered sibling fails; changing or swapping any leaf changes the root; and the AMM constant-product
    invariant (k non-decreasing under a fee swap, reserves move correctly) holds. `test_` fails on a stub. Validated
    on the native Windows port (6/6).
  - [x] 73 **DNA_ECC_Cosmic_TMR** — DONE: real single-error-correcting code (Hamming 7,4) + TMR in
    `compiler/stage1/dna_ecc_tmr.src`. The DNA quaternary round-trip was already real, but the "ECC" was absent —
    the only redundancy was a 3-way majority that works only for exactly-equal lanes; no code that repairs a
    corrupted symbol. The real module encodes 4 data bits into a 7-bit Hamming codeword, and the syndrome names the
    exact flipped bit to correct. Self-verifiable oracle (exhaustive): a clean codeword has syndrome 0 and decodes to
    the original; flipping ANY of the 7 bits is corrected (syndrome = position, data recovered) for every position
    and for multiple words; a double-bit error is honestly NOT corrected (the Hamming limit); and the TMR voter
    recovers the nominal under any single faulty lane. `test_` fails on a stub. Validated on the native Windows port
    (5/5).
  - [x] 11 **NCM_RVQ_Sudoku** — DONE: real 4x4 Shidoku backtracking solver in `compiler/stage1/sudoku_solver.src`.
    The RVQ residual math was real, but the Sudoku was a toy: it filled the 4th cell as 10−c1−c2−c3 and checked
    validity only by sum==10 (necessary but not sufficient — [1,1,4,4] sums to 10 yet is invalid), with no search.
    The real module backtracks over empty cells, placing a value only when absent from its row, column and 2x2 box,
    with validity by DISTINCTNESS (each unit a permutation of {1,2,3,4}). Self-verifiable oracle: the solved board is
    valid by distinctness; it respects the givens; an over-constrained puzzle returns no solution; the distinctness
    check rejects the sum-10 non-solution the old test accepted; and corrupting one cell breaks validity. `test_`
    fails on a stub. Validated on the native Windows port (5/5).
  - [x] 96 **Trap_Ecall_Mret** — DONE: real RISC-V machine-mode trap/CSR state machine in
    `compiler/stage1/riscv_trap.src`. The RV32IM interpreter was real, but trap handling was two scalar functions
    (mepc=pc+4, mret=mepc) — no CSR file, mcause, privilege or mstatus. The real module models the CSR state {pc,
    priv, mepc, mcause, mtvec, mie, mpie, mpp} with ecall/exception entry and MRET return per the privileged spec.
    Self-verifiable oracle: ecall saves mepc and the right mcause (8 from U, 11 from M), disables interrupts, stashes
    old MIE/privilege into MPIE/MPP and vectors to mtvec; a handler that advances mepc and MRETs resumes at PC+4 with
    privilege and interrupts restored; illegal-instruction/load-fault set mcause 2/5; and a nested trap works only
    because the handler saves/restores mepc. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 88 **LLM_Core_AdamW_BPE** — DONE: real BPE tokenizer + AdamW convergence in `compiler/stage1/bpe_adamw.src`.
    The AdamW loop was a real regression, but the BPE was fabricated (invented vocab/token counts, no merges, no
    encode, no decode). The real module trains merges by repeatedly merging the most frequent adjacent pair, encodes,
    and decodes tokens back to the original bytes; AdamW runs on a convex objective. Self-verifiable oracle: BPE is
    lossless (decode(encode)==original); it compresses a repetitive input; the first merge is the genuinely most
    frequent pair; and AdamW drives the loss far below the initial toward zero and converges to the target (for more
    than one target). `test_` fails on a stub. Validated on the native Windows port (5/5).
  - [x] 26 **Binary_RevEng_ELF_PE** — DONE: real ELF/PE header parser in `compiler/stage1/elf_parser.src`. The
    reversa parser read bytes from a host FILE (not validatable offline) and the SSA/decompile claim was unbacked.
    The real module decodes little-endian 16/32-bit fields from an in-memory byte buffer, detects the format from its
    magic, parses the ELF64 and PE (MZ + e_lfanew) headers, and can build a header blob from fields and parse it
    back. Self-verifiable oracle: little-endian decode is correct (read(write(v))==v, low byte first); an ELF header
    built from fields parses back to exactly those fields; a PE header reached via e_lfanew recovers machine/entry;
    the magic classifier distinguishes ELF/PE/WASM/unknown; a buffer with no magic is unknown. `test_` fails on a
    stub. Validated on the native Windows port (6/6).
  - [x] 8 **Quantum_SurfaceCode** — DONE: real stabilizer QEC (distance-d repetition / bit-flip code, the surface
    code's core) in `compiler/stage1/quantum_qec.src`. The model was formulas ((d−1)/2 capacity, even-overlap
    commutation) with no decoder. The real module encodes a logical bit into d physical bits, measures the
    adjacent-pair Z stabilizers (syndrome), and decodes by majority. Self-verifiable oracle (exhaustive): a clean
    codeword has an all-zero syndrome; every single-qubit flip (each position, each logical value) is corrected;
    distinct flips give distinct syndromes (localization); a distance-5 code corrects any 2 errors while 3 errors are
    honestly uncorrectable; and the correctable count equals (d−1)/2. `test_` fails on a stub. Validated on the
    native Windows port (6/6).
  - [x] 25 **WCET_Superopt_EGraph** — DONE: real WCET superoptimizer with verified equivalence in
    `compiler/stage1/superopt.src`. The "e-graph" pass was raw text replacement on source (no IR, no equivalence
    check, would corrupt string literals). The real module superoptimizes an expression IR over one variable:
    strength-reduction rewrites (x*1→x, x+0→x, x+x→x<<1, x*2^k→x<<k) with a WCET cycle cost model (multiply dearer
    than add/shift). Self-verifiable oracle: every rewrite PRESERVES VALUE over a set of inputs (the check the text
    pass never did) and never increases cost; x*8→x<<3 strictly cheaper; identities fold; a compound expression
    optimizes to x<<2 equivalent and cheaper; a non-power-of-two multiply is left intact (no unsound rewrite).
    `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 75 **Sensory_RIFF_Indexer** — DONE: real RIFF/WAVE container chunk indexer in
    `compiler/stage1/riff_indexer.src`. The RIFF "indexer" never parsed a container. The real module checks the RIFF
    magic and WAVE form over a byte buffer, walks the chunk list (FourCC id, little-endian u32 size, data, odd-size
    pad byte), builds an index of {id, offset, size}, and can build a RIFF blob so the parse round-trips.
    Self-verifiable oracle: a RIFF built from chunks parses back to exactly those chunks (ids/offsets/sizes); lookup
    by FourCC returns the right chunk and reports an absent one missing; an odd-sized chunk is word-aligned so the
    whole buffer is consumed (count exact); the declared RIFF size equals buffer length − 8; a non-RIFF buffer is
    rejected. `test_` fails on a stub. Validated on the native Windows port (6/6).
  - [x] 20 **Chameleon_Polyglot** — DONE: real C signature parser + SysV ABI classifier in
    `compiler/stage1/polyglot_sig.src`. The chameleon already generates adapter text, but the polyglot FFI core was
    predicates over supplied flags. The real work an adapter needs is parsing a foreign signature: the module parses
    "ret name(params)" into {ret, name, arity} and classifies each argument's SysV placement (first six integer args
    in registers, rest on the stack). Self-verifiable oracle: a plain function, a pointer-returning one and a
    no-argument "(void)" recover exact name/arity; the extracted name occurs in the source; the SysV classifier puts
    args 0–5 in registers and the 7th on the stack (a 7-arg function has exactly one stacked arg); a malformed
    signature is rejected. `test_` fails on a stub. Validated on the native Windows port (6/6).

  **P2.3 COMPLETE: all 10 mixed-core domains converted to real computation (7, 8, 11, 20, 25, 26, 73, 75, 88, 96).
  Each toy core is now a standalone `compiler/stage1/*.src` module with a self-verifiable oracle and a `test_` that
  fails on a stub, validated on the native Windows port. Together with P2.2 (39/39), ALL 49 model-only + mixed
  sovereign domains now compute what their name claims.**
- [~] **P2.4** (each conversion has its tests; the column of the audit map, a file outside the repository, was not changed) Each conversion lands with a `test_` that fails on a stub, and (where applicable) a `certify`
  obligation, and flips the domain's Natureza M→R in the audit map.

## P3 — Performance debt (measured gaps, not cosmetic)

- [x] **P3.1** (ledger 33, done 2026-12-17: `crypto_mont_mul` in the runtime, constant time; on the Acer an RSA-2048 signature is checked in under 10 ms, it took 160) **#24 `bn_modexp` 60× slow** (`compiler/stage1/bignum.src`): rewrite buffer-backed bignums (32/64-bit
  limbs) + Montgomery + sliding window. *Done:* < 10 ms on the dev's target; TLS/SRP/crypto tests still pass. (Big,
  delicate — validate with the crypto/TLS suite.) Related to domain 34/94.
- [ ] **P3.2** **Hot builtins within 1.5× of asm** — close the ones still over (printval/showval and the rest of
  RUNTIME QUEUE item 3). *Done:* measured X25519 and a `buf_set` loop within target before/after.
- [x] **P3.3** (ledger 36: the first limit is 8 MiB, and `LUME_GC_HEADROOM` sets how far past the live bytes the next goes: a peak of 8.7 MB went to 392 KB with 64K, `scripts/gc_headroom_selftest.src`) **GC minimum collection limit 64 MiB > the agent's 15 MB target** — lower the floor without
  regressing alloc (8 ns today). *Done:* the LumeDesk loop's peak RSS ≤ 15 MB.
- [ ] **P3.4** **SIMD + unboxed loops** (lasm packed-integer encodings + `--raw` vector intrinsics; type-directed
  loops) to close the 16 ms/1080p-frame budget. *Done:* `buf_bgra_to_i420` within the frame budget with SIMD.

## P4 — macOS / Swift (promise until it runs)

Tracked in full as `docs/42` §10 (C1–C8) and `docs/44`. *Done:* 438/0 on macOS, byte-identical universe, `swiftc`
bridge compiles, perf not below Linux. Blocked on the Mac being on Tailscale.

## Recommended order

P1 (prune — days, recovers credibility immediately) → P2.1 + P1.2 (label the 49 — immediate honesty) → P3.1 (#24,
the perf gap the dev cites most) → P2.2/P2.3 and the rest of P3 → P4 when the Mac is up. Heavy bootstraps go to the
Acer (don't compete with the dev's CPU).

## Nothing-lost master index

4 workstreams · P1 (3 items) · P2 (49 domains named above + 4 sub-work-items) · P3 (4 items) · P4 (8 sub-items in
§10). Every model-only (39) and mixed (10) domain is named here by audit index so none is dropped.
