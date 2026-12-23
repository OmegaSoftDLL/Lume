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

## Totals by verdict (132 commands, after the corrections of this branch)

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
| `tv-rt` | experimental | 18 of 18 helpers verified, 745 obligations | tv_rt_gate (not built here) |
| `x509` | experimental | `x509 show` of the repository's signing certificate: version 3, serial, issuer | lx509 tests, smoke when built |
| `entropy` | experimental | 16 bytes, the health checks | smoke when built |
| `cli-parity` | experimental | built and run: section "Ledger 607" | itself |
| `economy` | research | was BROKEN on Windows; now `economy --output econ.json --self-test`: exit 0 in 36 s, 9 attempts, 5 defects observed (the negative fixtures), harness self-test PASS, the report says `Windows` | its own `--self-test`, tests/economic_benchmark; systems: Windows here, Linux and macOS not run (630) |
| `agent` | research | `check`, `symbols`, `eval`, `ast`, `witness`, `grammar`: exit 0; the proof of `sq` is in the answer | llm_gen_eval, cli-parity smoke |
| `intent` | research | `intent build verified_specs.intent`: exit 0, synthesized and proven; a spec that cannot be proven: exit 3, refused | cli-parity smoke (3 forms) |

`qwenputer exec` (the monitor form of a research command) is real: `tri(10)` = 55 in 53 cycles of the RV32IM
interpreter. The status form of the same command is in the MODEL-ONLY table.

## Smaller findings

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

- stable without any test found: `h264`, `jvm`, `utf8` (3 of 26).
- experimental without any test found (17): `cap`, `data`, `date`, `gc_proof`, `h2wire`, `mem`, `persistent`,
  `prob`, `report`, `sync`, `tlsd`, `tlsrec`, `ui`, `uidraw_wcom`, `uidraw_win`, `web`, `wire`. Several are
  exercised through another module's tests (`h2wire`, `tlsd`, `tlsrec` by httpd2_ok; `wire` by the four clients):
  that was read in CLAUDE.md, not run.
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

1. **The 26 MODEL-ONLY commands** (631): one by one, the command runs its engine on the file and a test compares
   two inputs. Start with the seven that already have an engine module.
2. **The gate tools in an install** (636): the 14 tools go into the installed set, or the gate commands say in their
   help line that they run from a source tree. Then each gate once per system.
3. **The 21 PARTIAL research commands** (632): the fixed part of each answer becomes a computation; `synapse`
   (633); the derivative of `neural-kernel` (634).
4. **Tests for the 15 WORKS-NO-TEST** (637): one case each in a self-test that runs on the three systems.
5. **Labels**: a command moves to stable when its test has run on Linux, Windows and macOS. None was moved here.
