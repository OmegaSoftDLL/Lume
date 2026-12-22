# 63 — Command maturity audit (ledger 550)

STATE: UNFINISHED. Paused by the coordinator on 2026-12-22 (the PC was loaded). 21 of 132 commands have a row.
Next command to audit: `opentpu` (the 30 other research commands were run on both inputs, their outputs are in the
scratch folder and are not read yet), then the 62 experimental commands, then the 9 other stable ones, then the modules.

- Date: 2026-12-22. Hash audited: c00387e4 (the join, L:/lume-j). Tools: L:/lume-j/build/bin/lume.exe, Windows, read only.
- The list: `lume --help --json` gives 132 rows: 15 stable, 62 experimental, 55 research (`ld_mt_of`,
  compiler/stage1/lume_driver.src:4245; table `ld_cmd_table_text`, :4064).
- Inputs: two programs of 13 and 11 lines (A: a contract `sq`, two tests, two prints; B: a list sum and a text, two tests).
- How "real" was decided for a research command: it ran on A and on B; the two outputs were compared field by field;
  the handler was read in compiler/stage1/lsentience.src. A field that changes only with the file name, its SHA-256,
  its size or the episode counter is not a computation about the program.
- Home, USERPROFILE, LUME_WIN_HOME and LUME_SYSTEM_VAULT were a scratch folder.

## Not run
- 14 commands whose tool is not built in the join (build/bin has no cert_source_gate, concurrency_gate,
  crypto_tls_gate, dwarf_cache_gate, lcaas_scale_gate, multi_arch_gate, native_driver_gate, prover_fuzz_gate,
  realtime_gate, safetensors_gate, soak_battle_gate, synergy_gate, tv_gate, tv_rt_gate): their refusal path is still to run.
- Linux and macOS: nothing. No test was run by this audit yet; column (c) is still to fill.

## Findings that are not one command
1. Every research command of `lsentience.src` writes the "memory" file. When `~/.lume` does not exist the active vault
   is `/tmp/lume_memory.jsonl` (`mem_vault_active`, lsentience.src:297), a file every user and every test of the
   machine shares. The first runs of this audit read 25561 episodes from it and added to it. `memory_episodes_learned`
   in the output is the length of that file, not something the command learned.
2. The texts of these commands state facts the code does not measure: "3 Triad computers ... online"
   (`"triad_peers_online":3` is a literal, `sentience_daemon_triad_json`, lsentience.src:455), "self_healing_active":true
   (literal, `sentience_laws_json`, :346), "TLS 1.3 keepalive pool and zero-downtime hot upgrade" in the voice of
   `pingora` (:549) whatever the input.
3. `lume certify` of a program with no contract answers `"ok":false,"badge":"unverified"`, exit 3, and prints the JSON
   twice. `lume prove` prints its JSON twice when the program does not parse.

## Rows so far (verdicts of the research rows are from the A/B comparison and one reading of the handler)

| Command | Label | Ran (exit) | What changed between input A and B | Verdict |
|---|---|---|---|---|
| qwenputer | research | 0 / 0 | nothing: 2749 bytes, identical (the argument is taken as a command name, `sentience_lumeputer_lumepu_json`, :605) | MODEL-ONLY for the form without `exec`; `exec` not run yet |
| self-build | research | 0 / 0 | nothing: 3921 bytes, identical (:478) | MODEL-ONLY |
| laws | research | 0 / 0 | only the episode counter (:346) | MODEL-ONLY: a fixed text |
| unified-field | research | 0 / 0 | episode counter and capsule id (:572) | MODEL-ONLY for a source argument |
| replicate | research | 0 / 0 | capsule id, episode counter, bytes of the memory file (:440). Nothing is sent to another machine | MODEL-ONLY |
| hot-evolve | research | 0 / 0 | capsule id, episode counter (:457). The text says "proved 100% of the QF_LIA invariants ... on the 3 PCs" | MODEL-ONLY |
| daemon-triad | research | 0 / 0 | comparison not read yet; `triad_peers_online` is the literal 3 (:455), no network call | MODEL-ONLY |
| ui-layout | research | 0 / 0 | the title (the file name); the window styles are constants | MODEL-ONLY |
| reverse-engineer | research | 0 / 0 | file name; "unpacked 0 internal binaries"; on a source file nothing is reversed (:499) | PARTIAL: a binary input is not tried yet |
| pingora | research | 0 / 0 | file name, size, SHA-256, episode counter (:549). It serves no connection | MODEL-ONLY: runs a fixed scenario |
| egm | research | 0 / 0 | file name, size, SHA-256 (:552) | MODEL-ONLY (provisional: the report files it writes are not read yet) |
| ncm | research | 0 / 0 | file name, size, SHA-256 (:555) | MODEL-ONLY (provisional) |
| live-cockpit | research | 0 / 0 | `visual_deq_z_star` 823 / 800, episode counter (:459) | PARTIAL: one number depends on the text; the rest is fixed |
| consult | research | 0 / 0 | `phi_integrated_information`, `epistemic_entropy_before` (6 / 0), capsule id (:361) | PARTIAL: two measures of the source; the answer text is fixed |
| bios-core | research | 0 / 0 | comparison not read yet (:448) | not decided |
| check | stable | 0 / 0 | "OK" for both; a wrong program gave P0002 with file:line:col, exit 1 | WORKS (tests: still to list) |
| run | stable | 0 / 0 | 36, 0 / 18, hello world: correct | WORKS (tests: still to list) |
| test | stable | 0 / 0 | 2 passed, 0 failed on each | WORKS (tests: still to list) |
| prove | stable | 0 / 0 | A: `sq` contract proven; B: no proofs | WORKS (tests: still to list) |
| certify | stable | 0 / 3 | A: 1 of 1, kernel_verified true; B (no contract): ok false, exit 3 | PARTIAL: see finding 3 |
| fmt | stable | 0 / 0 | no output; whether the file changed is not looked at yet | not decided |
