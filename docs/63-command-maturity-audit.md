# 63. Audit of the commands and of the library modules (ledger 550)

Date: 2026-12-23. Tree audited: `40378eb7` (the tools of 2026.51.28 = `16f5c195`, copied from the installed
`C:\Lume\build\bin` into the worktree), then the corrections of this branch on tools rebuilt in the worktree
(`lumec`, `lcaas`, `lcli`, `lmanual`, `ltarget`, `lsafety_envelope`, `lume_driver`, `native_driver_gate`).

System: Windows 11, this PC only. Nothing was run on Linux or on macOS for this audit.

## How each column was decided

- **Label**: `lume --help --json` (132 rows: 15 stable, 62 experimental, 55 research; `ld_mt_of`, lume_driver.src).
- **Promise**: the line of the command in `lume --help --all` (`cli_help`, lcli.src).
- **Run**: the command on a small real input, in a scratch folder with a scratch home. Inputs: `a.src` (a function
  with a contract, two tests, two prints), `b.src` (a list sum and a text, two tests, no contract), and one file per
  command where it needs another form. The exit status is the one the shell saw.
- **Real**: for the research commands, the same command on `a.src` and on `b.src`, the two answers compared field by
  field (name, hash, size, episode number and capsule id left out). "nothing" = no other field differs. Then the
  handler was read; the function and the line are given.
- **Test**: the test, gate or self-test that names the command. "systems: not known" = this audit found no record of
  it having run on the three systems on this tree. The battery of 2026.51.27 on the Acer and the round on the Mac
  were still running when this was written (CLAUDE.md); no result of them is used here.
- **Verdict**: BROKEN (does not do what its line says, on a correct input), MODEL-ONLY (answers the same whatever the
  input, or a text built from a template), PARTIAL (one part real, one part fixed or wrong), NEEDS-OUTSIDE (cannot
  be shown on this PC: it needs a server, a firmware, a browser, an installed tree, or a tool an install does not
  carry), WORKS-NO-TEST (ran right here, no test found that runs it), WORKS (ran right here and a test names it).

## What was NOT run

- `lume bootstrap`, `lume self-prove`, `lume dev selfbuild`, `lume qualify` (whole run), `lume soak`: each is a
  battery or a rebuild of the toolchain; the owner's rule for this PC is no battery.
- 14 of the 16 gate commands: their tools are not in an installed tree (row "gates"). `cli-parity` was built and
  run (section "Ledger 607").
- `lume serve` with a browser, `lume db up|down|status` (PostgreSQL), `lume channel` with versions, `lume self
  status|verify|update` on an installed tree, `lume lsp --stdio` / `lume dap` / `lume mcp` as a live session with a
  client, `docker load` of the image of `lume package docker`, an install of the `.apk`, a boot of the `.iso`.
- `lume test FILE --own` over the 194 stable and experimental modules (counted from the sources; the 10 research
  modules were run).
- Linux and macOS: nothing.

## State after the corrections (ledger 630 to 638; for 2026.51.29)

The tables below this section are the audit as it was made. This section is what the same commands do after the
corrections of this branch. Everything here was run on Windows, this PC, on tools rebuilt in the worktree.
On 2026-12-24 the self-test ran on macOS too, 69 of 69 (ledger 780), and the gate commands from an installation there
(636; tv-gate with every mutant is 788). Linux is left (ledger 639).

| Verdict | at the audit | now | How it is known |
|---|---|---|---|
| BROKEN | 0 (6 corrected) | 0 | `scripts/cmdaudit_selftest.src` |
| MODEL-ONLY | 26 | 0 | one case per command in the self-test, each on two inputs with a value worked out in the script |
| PARTIAL (research, fixed text around a computed field) | 21 | 0 | the same; `synapse` and `neural-kernel` are rows 633 and 634 |
| PARTIAL (`package`) | 1 | 1 | no image was started, loaded or installed here |
| NEEDS-OUTSIDE | 24 | 24 | unchanged: a server, a browser, an installed tree, or a tool an install before 2026.51.29 does not carry (636) |
| WORKS-NO-TEST | 15 | 0 | 14 cases of group f in the self-test (verify-tree and run-verified share one) |

The self-test: `scripts/cmdaudit_selftest.src`, 69 cases, 69 pass on Windows (`CMDAUDIT SELFTEST: OK`) and 69 on macOS.

### The research commands (631, 632)

Every answer names its input (`"input":{path, bytes, lines, sha256}`). A file that is not there is `lume CMD:
cannot read PATH` and status 3; an answer with `"ok":false` is status 3. A field is computed from the input,
measured on the machine, or a parameter shown as one. What cannot be computed on this machine is `null` and named
in `unavailable` with what it needs; the list is at the end of this section.

- Group A (fa2a38b0): morph-ast, awaken, quantum, bio-dna, cosmic-tmr, hologram, chronos, omega-net, llm-forge.
- Group B1 (a37749f0): recall, laws, memory, consult, hive, saturate-contracts, fuse-mir-neural, triad-orchestrate.
- Group B2 (8a8e4a67): self-build, hot-evolve, evolve-all, replicate, daemon-triad, live-cockpit, ui-layout.
- Groups C1, C2, D (537cf876): bios-core, os-control, multimodal, sensory-cortex, file-indexer, web-research,
  crypto-engine, interface, wireshark, gfx, reverse-engineer, pingora, egm, ncm, opentpu, continuum, quantum-nexus,
  chameleon, unified-field, qwenputer, genesis, synapse.

The commit messages say what each computes. The old fixed engines the commands no longer call are removed.

### 633 and 634

- `lume certify FILE` and `lume synapse FILE` of a program that states nothing: status 0, `"ok":true`, the badge
  says `0 obligations`. A file the compiler refuses fails with the compiler's error. `synapse` also builds the
  file, counts the symbols lprotect names in that build and runs its tests (`organs.build`, `organs.protect`,
  `organs.test`).
- `lume neural-kernel`: the derivative of the first `print NAME(integers)` is computed with `grad` by the oracle;
  the second value the program prints must equal it; a failure is status 3.

### What the tests of 637 found (ledger 635)

Writing a test for each of the 15 commands that "ran right" showed that six of them did not do what their line
says. Each was corrected, not its text:

| Command | What it did | What it does now |
|---|---|---|
| `mir` | printed one fixed line with the length of the source as its constant; four fields were read off words of the source | lowers the program to an SSA form (blocks, values assigned once, `mir.br` / `mir.phi`, `mir.trap`), checks the form, runs it and compares its output with the reference evaluator (`mir_*`, ltarget.src) |
| `heal` | wrote a function with the name `__h`, which the compiler refuses: no healed source was ever proven, and `counterexample_resolved` was always true | writes `healed`; `counterexample_resolved` only when the rewritten source is proven |
| `capsule` | `replay` compared the sealed output with itself and wrote `proof_verified: true`; `open` of a capsule made by `seal -o` answered [C0430] with an empty name; `seal` took any program that ran | `replay` builds and runs the sealed program again, compares the output byte by byte and makes the certificate again; `open` reads the new format; `seal` refuses a program whose certificate does not verify |
| `equiv` | ran the two functions at nine fixed numbers, ignored `requires`, and called the result a proof (`"proof_method":"QF_LIA+BoundedSymbolic"`) | states the law `SPEC(x) == CANDIDATE(x)` under the `requires` of the spec and asks the prover: proven, refuted with the prover's counterexample, or undecided (`"equivalent":null`, status 3). The nine points run as a second route |
| `diff-semver` | counted the `requires` and `ensures` lines of each function | asks the prover whether the old `requires` implies the new one and whether the new `ensures` gives the old one; the counterexample is in `reason` |
| `trace` | described each function from its text; nothing was executed | also builds the program with the call counters of the profiler and runs it: exit status, output, calls of each function, the functions never entered |

`symbolize`, `morph`, `dev`, `registry`, `verify-tree`, `run-verified`, `expand`, `evolve`, `mesh` did what their
line says; each has its case.

### The small ones (638)

(a) a failed command writes its JSON answer once, on the standard output; (b) with no `~/.lume` the vault is
`~/.lume_sovereign_memory/private/lume_memory.jsonl` in a folder made private, and no command falls back to a
shared `/tmp` file; (c) `a_unparsable_output` of `safety-envelope` says what channel A wrote.

### What cannot be computed on this machine, and what each needs (ledger 639)

The command says so at run time (the field is `null` and named in `unavailable`, or the command ends with status
3); nothing is invented.

| Command | Field or case | Needs |
|---|---|---|
| `laws` | `constitution[0]`, `[1]`, `[2]`, `[5]`, `[7]` | five of the eight laws of the core speak of other processes and machines; this process can measure three |
| `hive` | `active_peer_count` | another machine that runs the hive protocol |
| `triad-orchestrate` | `nodes_reached` | the three machines of the triad |
| `replicate` | `triad_nodes_synchronized` | the same |
| `daemon-triad` | peers | the addresses in LUME_TRIAD_PEERS; with none, no peer is tried |
| `live-cockpit` | `screen_vision_loop`, `ears` | a screen capture and a microphone |
| `ui-layout` | `win32_nc_hittest_rax_preserved` | a window on a Windows desktop session |
| `os-control` | `lan_topology`; `loadavg`, `proc_net_dev` on Windows | a network scan; the /proc files of Linux |
| `multimodal` | the picture or the recording | an input that is a picture or a WAV file |
| `sensory-cortex` | `devices`, `voiceprint` | a capture device; a recorded voice |
| `file-indexer` | the recall | a folder of three entries or more |
| `bios-core` | the firmware vendor | DMI tables this process may read |
| `web-research` | a URL | curl and a connection; a saved document works without them |
| `reverse-engineer` | `semantic_equivalence`, `wcet_budget` | the source of the target; a timing model of its processor |
| `quantum-nexus` | state vectors | circuits of more than two wires are rewritten, not simulated |
| `qwenputer` | `toolchain_gates`, `stories260k_in_weights` | the gate tools (636); the weights file |
| `neural-kernel` | `simulators_agree_with_derivative` | a program that prints the derivative as its second value |
| `capsule replay` | a program that imports modules outside the library | the capsule holds one source |
| modules `cap`, `mem` | their tests (tests/kernel/*.lume) | QEMU (the kernel gates) |

## Totals by verdict at the audit (132 commands, after its first corrections, before ledger 631 to 638)

| Verdict | stable | experimental | research | total |
|---|---|---|---|---|
| BROKEN | 0 | 0 | 0 | 0 |
| MODEL-ONLY | 0 | 0 | 26 | 26 |
| PARTIAL | 0 | 1 | 21 | 22 |
| NEEDS-OUTSIDE | 0 | 22 | 2 | 24 |
| WORKS-NO-TEST | 0 | 12 | 3 | 15 |
| WORKS | 15 | 27 | 3 | 45 |

Found BROKEN and corrected in this branch:
`patch-fn` (took the name of the patch file as the text of the function), `safety-envelope` on Windows (never found
`ltv.exe`, so every vote tripped), `repl FILE` (answered the usage text), `economy` on Windows (answered the usage text for `--output F --self-test`, then started the `lume` shell
script and built Linux programs it could not run), `neural-kernel` (invented a gradient of 7 and a forward
value of 44 when the program printed one line), the place of [R0201] in `lume build` and `fn es` refused when its
runtime group is not linked (ledger 614). `scripts/cmdaudit_selftest.src` (8 cases, 8 pass on Windows) holds the
cases of patch-fn, repl, neural-kernel, genesis and safety-envelope; `scripts/binder_selftest.src` those of 614.

## Table, worst first

### BROKEN

None left after the corrections of this branch.

### MODEL-ONLY (research; the answer does not depend on the input)

25 are arms of `ld_sentience_cmd` (lume_driver.src:3892) that print what a function of
`compiler/stage1/lsentience.src` builds. Each ran twice, exit 0 both times. No test checks the answer of any of
them.

| Command | Handler (lsentience.src line) | What differs between `a.src` and `b.src` |
|---|---|---|
| `bios-core` | `sentience_bios_core_json`:448 | nothing |
| `chronos` | `chronos_timetravel_json`:233 | nothing |
| `crypto-engine` | `sentience_crypto_blockchain_json`:536 | nothing |
| `daemon-triad` | `sentience_daemon_triad_json`:455 | nothing (`"triad_peers_online":3` is written in the source) |
| `fuse-mir-neural` | `sentience_fuse_mir_neural_json`:379 | nothing |
| `gfx` | `sentience_gfx_ied_scada_hmi_json`:546 | nothing |
| `hive` | `hive_collective_sync_json`:369 | nothing |
| `hologram` | `hdc_hologram_json`:229 | nothing |
| `hot-evolve` | `sentience_hot_evolve_json`:457 | nothing |
| `interface` | `sentience_interface_json`:538 | nothing |
| `laws` | `sentience_laws_json`:346 | nothing (a fixed list of eight laws) |
| `memory` | `sentience_memory_json`:348 | nothing but the episode count of the vault file |
| `omega-net` | `omega_neural_net_json`:262 | nothing |
| `pingora` | `sentience_pingora_proxy_json`:549 | nothing |
| `quantum-nexus` | `sentience_quantum_nexus_json`:564 | nothing |
| `quantum` | `quantum_synthesize_json`:144 | nothing |
| `qwenputer` (status form) | `sentience_lumeputer_lumepu_json`:605 | nothing |
| `replicate` | `sentience_replicate_json`:440 | nothing |
| `self-build` | `sentience_self_build_json`:478 | nothing |
| `sensory-cortex` | `sentience_sensory_cortex_json`:524 | nothing |
| `triad-orchestrate` | `sentience_triad_orchestrate_json`:383 | nothing |
| `ui-layout` | `sentience_ui_layout_json`:461 | the title only |
| `unified-field` | `sentience_cyber_physical_ufe_ote_json`:572 | nothing |
| `web-research` | `sentience_web_research_json`:435 | nothing; it does open a TLS connection to one fixed address of Wikipedia (2599 bytes read) whatever is asked |
| `wireshark` | `sentience_wireshark_scada_json`:543 | nothing |
| `genesis` | `genesis_synthesize_json` (lgenesis.src:37) | the application name and the domain are pasted into one template and `"targets_ready":8` is written in the source: nothing is built. Corrected here: `proof_status`, `obligations` and `obligations_proven` are what the oracle answers for the generated source (3 of 3) |

Missing for stable, all 26: a computation that reads the input, and a test that fails when the answer stops
depending on it (ledger 631). Modules with real engines exist for seven of them (`lume_pingora_proxy_engine`,
`lume_quantum_nexus_engine` and the others of the research table below); the command prints a fixed summary
instead of running the engine on the file.

### PARTIAL

| Command | Label | Run and what is real | What is not | Test | Missing for stable |
|---|---|---|---|---|---|
| `awaken` | research | exit 0; contract count, entropy and free energy follow the file (`sentience_awaken_json`:127) | the rest of the answer is fixed | none | 632 |
| `bio-dna` | research | exit 0; the strand and the nucleotide count follow the file (`dna_synthesize_json`:177) | fixed text around | none | 632 |
| `consult` | research | exit 0; one field (`epistemic_entropy_before`) follows the file (:361) | all else fixed | none | 632 |
| `continuum` | research | exit 0; score, byte counts, citation share follow the file (:561) | fixed text around | none | 632 |
| `cosmic-tmr` | research | exit 0; `nominal_value` follows the file (:187) | fixed text around | none | 632 |
| `egm` | research | exit 0; anchors, scores, contracts follow the file (:552) | fixed text around | none | 632 |
| `evolve-all` | research | exit 0; the entropy field only (:386) | all else fixed | none | 632 |
| `file-indexer` | research | exit 0; the vector and the byte count follow the file (:531) | fixed text around | none | 632 |
| `live-cockpit` | research | exit 0; one field (`visual_deq_z_star`) (:459) | all else fixed | none | 632 |
| `llm-forge` | research | exit 0; vocabulary and token count follow the file (:287) | the "trained" figures are fixed | none | 632 |
| `morph-ast` | research | exit 0; `morphed_source` is made from the file (:121) | fixed text around | none | 632 |
| `multimodal` | research | exit 0; `frame_bytes` and one number (:413) | all else fixed | none | 632 |
| `ncm` | research | exit 0; the encoded signal, scales, residuals follow the file (:555) | fixed text around | none | 632 |
| `opentpu` | research | exit 0; energies and digests follow the file (:558) | fixed text around | none | 632 |
| `os-control` | research | exit 0; the memory of the process is read (:428) | nothing of the system is controlled | none | 632 |
| `recall` | research | exit 0; `inspected_contracts` follows the file (:340) | all else fixed | none | 632 |
| `reverse-engineer` | research | exit 0; sizes, opcode counts, blocks, complexity follow the file (:499) | fixed text around | none | 632 |
| `saturate-contracts` | research | exit 0; contracts counted and written follow the file (:375) | fixed text around | none | 632 |
| `chameleon` | research | exit 0; the adapter text follows the argument (:567) | fixed text around | claude_audit_gate names it | 632 |
| `synapse` | research | `a.src` exit 0; `b.src` (no contract) exit 3 with the certify answer `"badge":"unverified"` (:338) | a file with nothing to prove is an error of the command | none | 633 |
| `neural-kernel` | research | exit 0; the program is compiled for PTX, SPIR-V, Verilog, VHDL and run on three simulators, which agree (`neural_kernel_synthesize`, ltarget.src:1318) | "differentiable": the gradient is the second value the program itself prints. Corrected here: no invented 7 / 44; `null` and `values_printed` | `test_t12_neural_kernel_differentiable_silicon` (ltarget.src), gate smoke | 634: the derivative made by the tool |
| `package` | experimental | `iso` exit 0 (4 s), `docker` exit 0, `apk` exit 0 (7 s): files written; the iso answer reads the boot record back from the image | no image was started, loaded or installed here; `"anti_reverse_engineering":true` is a text | docker_selftest, uefi_image_selftest, userpkg_selftest, gate smoke; systems: not known | a start under a firmware, `docker load`, a device (ledger 442, 155) |

### NEEDS-OUTSIDE

| Command | Label | Run here | Needs | Test |
|---|---|---|---|---|
| gates: `tv-gate`, `soak`, `prover-fuzz`, `realtime-gate`, `concurrency-gate`, `crypto-gate`, `multi-arch-gate`, `safetensors-gate`, `dwarf-cache-gate`, `cert-source-gate`, `tv-rt-gate`, `lcaas-scale-gate`, `synergy-gate` (13) | experimental | each: exit 3, "the native tool '..._gate' is not built" | the installed tree does not carry the gate tools (51 tools; these 13 and `native_driver_gate` are not among them): ledger 636 | each gate is its own test; systems: not known |
| `smt-cert-gate` | experimental | exit 3: "no build/bin/lsmt.bundled.src" | a file only `lume build` of lsmt leaves; not in an install (636) | itself |
| `qualify` | experimental | `--verify`: exit 3, no evidence file. The whole run was not started | a whole qualification run (a battery) | none found |
| `bootstrap` | experimental | usage only | a rebuild of the toolchain | the battery (`run.sh`) |
| `serve` | experimental | exit 3 on a missing file (the message is right) | a browser | web_selftest, devloop_selftest; systems: not known |
| `db` | experimental | `db new first --dir migs`: exit 0, the file is written. Without DATABASE_URL: exit 3, the message says so | PostgreSQL | pgschema_ok (Acer, Mac: CLAUDE.md 2026-12-18) |
| `channel` | experimental | exit 0, "no versions"; `check daily`: exit 1, no such channel | a tree with versions | channel_ok, channel_selftest (three systems at 2026.51: CLAUDE.md) |
| `lsp` | experimental | `lsp --json a.src`: exit 0, the description of the server | an editor or a client on stdio | lsp_selftest; systems: not known |
| `dap` | experimental | `dap --json a.src`: exit 0, the description | a client | debug_selftest covers `debug --dap`; systems: not known |
| `mcp` | experimental | `mcp --json a.src`: exit 0, the list of tools | a client | driver_gate (`dg_run_input`); systems: not known |
| `self` | research | `self`, `self verify`: exit 3, "manifest verification failed" (the worktree is not an installed tree: right) | an installed tree | userpkg_selftest; `self verify` passes on C:\Lume and the Dell G3 (CLAUDE.md) |
| `self-prove` | research | usage only | a proof battery | none found |

### WORKS-NO-TEST

| Command | Label | Run | Note |
|---|---|---|---|
| `mir` | experimental | exit 0, a JSON of the lowered form | not compared on a second input |
| `symbolize` | experimental | `build --lsym`, then `symbolize a.lsym sq` and `F1`: exit 0, both name `sq` | |
| `trace` | experimental | exit 0; the result `36\n0` and the flow of `sq` are those of the file | |
| `diff-semver` | experimental | `a.src` against `a2.src` (which has no `test_sq`): exit 0, `MAJOR_BREAKING`, "removed function 'test_sq'", counts 4 and 3: right | a pair that only adds a function was not tried |
| `equiv` | experimental | `sq` against itself: exit 0, `equivalent: true` | a pair that is NOT equivalent was not tried |
| `morph` | experimental | `x.py` -> `x_morph.src`, 2 functions: exit 0 | the output was not compiled |
| `capsule` | experimental | `seal`, `verify`, `replay`: exit 0, the same cid; `open` of the new format: [C0430] | gate smoke runs `capsule seal` only |
| `dev` | experimental | `dev sync-check DIR`: exit 1 and the list of files that differ (the folder given was empty) | `selfbuild` not run |
| `registry` | experimental | `registry` (discover): exit 0, no components; `publish` asks for an adapter and tests | tests/registry/gate.src exists; not run here |
| `verify-tree` | experimental | exit 0, 1 verified | |
| `run-verified` | experimental | exit 0: verifies `ac.exe`, then runs it (36, 0) | |
| `expand` | experimental | exit 0, the program after expansion | |
| `heal` | research | exit 0 on a file already proven (`already_proven: true`) | a file that needs healing was not tried |
| `evolve` | research | `evolve`, `status`, `goals`, `budgets`: exit 0, the proposals of `evolve/proposals` | gate smoke runs `evolve verify` |
| `mesh` | research | `mesh --json canonical_a.mesh`: exit 0, a negotiated session | fixtures in tests/conformance/stage1/semantic_mesh; no runner found |

### WORKS

Stable (15): every one ran with exit 0 on a correct input and with a located error on a wrong one.

| Command | Run | Test |
|---|---|---|
| `--version` | `lume 1.2.0 (edition 2026)` | cli-parity probes |
| `--help` | short help and `--help --all` (37596 bytes) | cli-parity (help text against the table) |
| `manual` | a chapter, and `manual ai` (443 lines) | lmanual tests, cli-parity smoke (10 forms) |
| `build` | `a.exe` in 4 s; `--cert`, `--lsym`, `--check-passes` | the battery, cli-parity smoke (8 forms), pass_check_gate |
| `run` | prints 36 and 0 | the battery, driver_gate (`dg_run_cli`) |
| `test` | 2 passed, 0 failed (14 s the first time) | testonce_selftest, the battery |
| `check` | OK; a parse error is `bad.src:1:9: P0002`, exit 1 | cli-parity (diagnostic fixtures), check_changed_selftest |
| `fmt` | `--check` exit 0, `--stdout` prints the file | cli-parity smoke |
| `prove` | `sq`: proven | cli-parity smoke (4 forms), prover tests |
| `certify` | `a.src`: ok, kernel_verified, 1 of 1. `b.src` (no contract): `"badge":"unverified"`, exit 3 | lcert tests, cli-parity smoke |
| `verify` | 1 file passed | testonce_selftest |
| `verify-binary` | `ac.exe`: verified; `--rebuild`: verified | pcb_selftest |
| `cert-attach` | exit 0, writes `ac.exe.lcert` | pcb_selftest |
| `exports` | the two functions of `b.src` | devloop_selftest |
| `explain` | `buf_new` (builtin), `text` (module) | devloop_selftest |

On which systems these tests ran on THIS tree: not known. The last whole battery with a recorded result is of
`76ae67ba` / `0e7609ff` (Linux 439 passed, 0 failed; Mac universe clean), 2026-12-16 and 17.

Experimental (27) and research (3):

| Command | Label | Run | Test |
|---|---|---|---|
| `describe` | experimental | exit 0, JSON | cli-parity smoke |
| `targets` | experimental | exit 0, the list with the form of each | cli-parity smoke |
| `audit` | experimental | "no unsafe code in a.src" | cli-parity recognition; ledger 346 |
| `fix` | experimental | `--imports`, `--unsafe --check`: 0 to rewrite (right for the file) | devloop_selftest case 10 |
| `new` | experimental | `new saas d1`: the project is written | new_selftest (7 of 7 on the Acer, 2026-12-18) |
| `debug` | experimental | `break sq`, `run`, `bt`, `locals`, `continue`: stops at `a.src:2` with `x = 6` | debug_selftest |
| `fuzz` | experimental | finds the planted defect (`"BUG"`) in 2 runs, keeps the input, exit 1 | ledger 118 tests |
| `compile` | experimental | 48318 lines of assembly; `--json --run`: ran, `stdout` 36 and 0 | cli-parity smoke |
| `doc` | experimental | Markdown, `--json`, `--html` | cli-parity smoke |
| `query` | experimental | `defs`, `callers`, `outline`: the right lines | lquery tests |
| `verify-cert` | experimental | certificate of `a.src`: ok, hash verified; `--check-source` too | cli-parity smoke |
| `proof-cache` | experimental | `store` 4, then `check`: 4 hits | lproof_cache tests |
| `pkg` | experimental | `init`, `check`, `lock`, `verify`, `tree`, `keygen`: exit 0 | depperm_selftest, pkgver tests |
| `adapt` | experimental | C header with `int64_t`: adapter written; with `int`: refused with [I0003] and the reason; Python: 2 functions | cli-parity smoke (4), adapt_ok |
| `repl` | experimental | `--json a.src`: 36; `repl FILE` was BROKEN (usage text), corrected here | cli-parity smoke, cmdaudit_selftest (2 cases) |
| `patch-fn` | experimental | was BROKEN (the name of the patch file was taken as the text); now `patch-fn a.src sq patch.src`: exit 0, `status: applied`, 1 proof | cmdaudit_selftest (2 cases) |
| `pack` | experimental | `pack` then `unpack`: the same bytes | cli-parity smoke |
| `tv` | experimental | exit 0, the theorem and the functions validated | ltv tests, smoke when built |
| `mcdc` | experimental | exit 0, decisions and conditions of the file | smoke when built |
| `bundle` | experimental | writes the bundled source | safety_envelope_gate, smt_cert_gate |
| `safety-envelope` | experimental | was BROKEN on Windows (ltv never found: `cert_ltv_missing`); now `VerifiedActuatorCommit`, 55 on both channels, 53 cycles | cmdaudit_selftest, safety_envelope_gate (not run here) |
| `stack` | experimental | the bound of `tri` in bytes | stack_bound_gate, trace_selftest |
| `smt-check` | experimental | 2 certificates, 2 unsat, 0 forged | smoke when built |
| `tv-rt` | experimental | 23 of 23 helpers verified (the sums of code without the heap and the comparison of `>` since 2026.51.35) | tv_rt_gate (not built here) |
| `x509` | experimental | `x509 show` of the repository's signing certificate: version 3, serial, issuer | lx509 tests, smoke when built |
| `entropy` | experimental | 16 bytes, the health checks | smoke when built |
| `cli-parity` | experimental | built and run: section "Ledger 607" | itself |
| `economy` | research | was BROKEN on Windows; now `economy --output econ.json --self-test`: exit 0 in 36 s, 9 attempts, 5 defects observed (the negative fixtures), harness self-test PASS, the report says `Windows` | its own `--self-test`, tests/economic_benchmark; systems: Windows here, Linux and macOS not run (630) |
| `agent` | research | `check`, `symbols`, `eval`, `ast`, `witness`, `grammar`: exit 0; the proof of `sq` is in the answer | llm_gen_eval, cli-parity smoke |
| `intent` | research | `intent build verified_specs.intent`: exit 0, synthesized and proven; a spec that cannot be proven: exit 3, refused | cli-parity smoke (3 forms) |

`qwenputer exec` (the monitor form of a research command) is real: `tri(10)` = 55 in 53 cycles of the RV32IM
interpreter. The status form of the same command is in the MODEL-ONLY table.

## Smaller findings

All three are corrected (ledger 638; section "State after the corrections").

- A failure with `--json` writes the same JSON to the standard output and to the standard error (`ld_json_fail`,
  lume_driver.src:543): a person at a terminal sees it twice (`check --json`, `certify`, `adapt`, `patch-fn`).
  Ledger 638.
- With no `~/.lume` folder the research commands write their episodes to the shared `/tmp/lume_memory.jsonl`
  (`mem_vault_active`, lsentience.src:297): two users of one machine share it. Ledger 638.
- `safety-envelope` on a kernel file that has a `print` of its own answers `a_unparsable_output` with an empty
  detail; after one trip every later call answers `latched` until `--reset`. Both are as designed; the first
  message could say why.

## Ledger 607 (cli-parity) and 614 (binder self-test)

- 614: 12 of 12 cases pass (11 before, one added). `ld_about` (lume_driver.src) knows the words of [R0201], so
  `lume build` gives `rt_clash.src:2:4`. `nf_labs` (name_flow.src) asks, for a name that is a label of the crypto
  or of the f64 group, whether the program gets that group, with the rules of the code generator: `fn es` builds
  alone, and is [R0201] at its place when the program calls `crypto_x25519` or is built for the debugger.
- 607: `lume cli-parity` on Windows: 68 mismatches before, `TOTAL MISMATCHES: 0, cli_parity_gate passed` now. The
  gate provokes 40 diagnostic codes on real inputs (26 before).

## Library modules (`lume manual ai`: 204 modules)

Labels: 26 stable, 168 experimental, 10 research. Counted from the sources (`fn test_` in the module and in
`<module>_ok.src`), not run:

The first count looked only for `fn test_` in the module and in `<module>_ok.src` and named 20 modules without a
test. Read again (ledger 637), 17 of them have tests in a file of another name, and the three others have a test
file now:

| Module | Label | Where its tests are |
|---|---|---|
| `h264` | stable | builtins_regress_ok.src, h264_*_ok.src |
| `jvm` | stable | jvm_win_ok.src |
| `utf8` | stable | csv_utf8_ok.src |
| `data` | experimental | tests/language/data_index_ok, data_query_ok, report_form_ok |
| `date` | experimental | dates_ok.src |
| `persistent` | experimental | rules_persistent_ok.src |
| `prob` | experimental | prob_ok.src |
| `report`, `ui` | experimental | report_form_ok |
| `sync` | experimental | sharedmem_ok.src, sharing_ok.src |
| `tlsd` | experimental | httpd2_ok.src, tlscert_ok.src, http_stream_ok.src |
| `uidraw_wcom`, `uidraw_win` | experimental | uidraw_ok.src, uikit_win_ok.src |
| `web` | experimental | the tests of html.src, tests/web/*.lume |
| `cap`, `mem` | experimental | tests/kernel/*.lume under QEMU (the kernel gates) |
| `gc_proof` | experimental | run.sh: `lume certify compiler/stage1/gc_proof.src`, gc_mutation_gate |
| `mesh` | experimental | tests/conformance/stage1/semantic_mesh/gate.src (run.sh); `lume mesh` in cmdaudit_selftest |
| `wire` | experimental | NEW `wire_ok.src`: 221 passed, 0 failed, 24 skipped with its imports (Windows) |
| `tlsrec` | experimental | NEW `tlsrec_ok.src`: 11 passed (Windows) |
| `tls12` | experimental | NEW `tls12_ok.src`: 6 passed (Windows), against Node |
| `crl` | experimental | NEW `crl_ok.src`: 15 passed (Windows) |
| `ocsp` | experimental | NEW `ocsp_ok.src`: 11 passed (Windows), against Node |
| `h2wire` | experimental | NEW `h2wire_ok.src`: 39 passed with its imports (Windows) |

The files of the first 17 rows were found by reading; only the three new files were run for this audit.

- research (10), each with tests:

| Module | Lines | Tests | Claim (first line of the module) |
|---|---|---|---|
| `ai_runtime` | 166 | 6 | Stage 4 Track N3 |
| `capsule` | 67 | 3 (capsule_ok) | capability-sealed data capsules |
| `lconcurrency` | 352 | 4 | linear concurrency, SPSC ring, dispatcher |
| `lume_continuum_nexus_engine` | 437 | 5 | Continuum Nexus engine |
| `lume_egm_engine` | 352 | 4 | Elephant-Goldfish model engine |
| `lume_ncm_engine` | 272 | 6 | Next-Concept modeling engine |
| `lume_opentpu_engine` | 427 | 4 | systolic accelerator and ISA engine |
| `lume_pingora_proxy_engine` | 387 | 5 | edge proxy, cache, Ketama balancer |
| `lume_quantum_nexus_engine` | 909 | 7 | quantum nexus engine |
| `lume_reversa_engine` | 1521 | 4 | spec-driven reverse engineering |

`lume test FILE --own` on Windows, each of the ten: all pass, 0 failed (48 tests; `capsule` through capsule_ok.src).

## Proposed order of correction

Items 1, 3 and 4 are done on Windows (section "State after the corrections"); 2 is ledger 636, approved by the owner and in 2026.51.29;
5 waits for the three systems (ledger 639).

1. **The 26 MODEL-ONLY commands** (631): one by one, the command runs its engine on the file and a test compares
   two inputs. Start with the seven that already have an engine module.
2. **The gate tools in an install** (636): the 14 tools go into the installed set, or the gate commands say in their
   help line that they run from a source tree. Then each gate once per system.
3. **The 21 PARTIAL research commands** (632): the fixed part of each answer becomes a computation; `synapse`
   (633); the derivative of `neural-kernel` (634).
4. **Tests for the 15 WORKS-NO-TEST** (637): one case each in a self-test that runs on the three systems.
5. **Labels**: a command moves to stable when its test has run on Linux, Windows and macOS. None was moved here.
