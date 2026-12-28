# CLAUDE.md — Lume

Read **`AGENTS.md`** first (rules of the repository), then this file (where the current work stands).
Converse with the owner in Portuguese (pt-BR); write code, docs, comments and commits in English.

## Current work: native Windows toolchain

Goal set by the owner: Lume on Windows identical to Linux or better — every function, module and domain, same
outputs, performance never below Linux — and only then start the LumeDesk project (`C:\Users\Ricardo.Bueno\LUMEDESK`).

- Branch: `windows-native-toolchain`, local commits only. **Never push or publish without the owner's explicit
  order.** Commit locally at the end of each closed step.
- This checkout (`L:\lume`, a Dev Drive) is the working copy since 2026-11-13. `C:\Users\Ricardo.Bueno\lume` is the
  older copy (remote `copia-c`); `origin` is GitHub.
- Design, status and the remaining work: `docs/42-windows-native-toolchain.md` (§6 parity table, §6.1 memory,
  §7 design, **§9 the 12 remaining items, smallest first**).
- Step-by-step tracker and the audit reports (Portuguese): `build/windows-native/audit/PLANO_DE_CORRECOES.md`.

## Rules the owner added (also in AGENTS.md)

- Lume generates Lume, 100 % Lume, for everything and every system. Whatever Windows lacks is written in Lume.
- Golden rule (2026-11-16): the runtime itself must be 100 % Lume source too. Today runtime_core.lume holds x86
  assembly text and the Windows layer is win64_layer.s; both are to be migrated to Lume (freestanding subset +
  minimal compiler intrinsics). Never add new runtime code as hand-written asm when it can be Lume.
- Never leave a bug, a correction or an improvement behind before moving to the next step.
- A measured Windows/Linux gap (time or memory) is a defect to fix, not a difference to document.
- "Tested" means the full universe, not a sample: 111 files with `fn test_` (`mem/tests_all.txt`), 205 programs
  (`mem/progs_all.txt`), the memory battery, then the gates and the 114 CLI commands — on both systems, compared.

## State on 2026-12-28, 06:40 (read this first; what is below is older)

- INSTALLED: 2026.52.8 = 8044764f in C:\Lume of this PC (channel `daily`, 0 differ) and on the Dell G3 (Windows and Linux, `self share` run there) and in the two homes
  of this PC. HEAD of L:\lume-k is after the delivery: `formal/` as the auditor left it at 05:22, and,
  LumeForge 30 (a parameter whose type is written gets no mark of `tnu_marks`: `check` says T2001 again, not [T0604]) and LumeSCADA D2 (lmod.src
  `dup_visible`, `dup_seen_at`: [W0003] names only the modules the file of the use sees). They are 2026.52.9.
- THE CODES OF `lume check` DO NOT CHANGE: LumeForge keeps the code and the text of each failure it expects. 1043 (T2001 in check, T0001 in build) is closed
  by `lume explain`, where each names the other; a change of check to T0001 was made and taken back.
- OWNER'S ORDER OF 07:10: NO NEW DELIVERY before the whole open list below is finished; the homes are updated by me after every install
  (`chain528.sh` does it; both homes are at 8044764f).
- IN 52.8, LumeOS 39 whole (ledger 1072): `mem.give_back()`; the bits of where each value begins exist from the outermost `mem.turns` / `mem.within` on
  (`__kg_bon`), so the first `kernel.ctx_new` inside one keeps the loops as they are (`__kg_on3`); `mem.heap_size()` and `heap_used` with threads;
  `crypto_chacha20_xor`, `crypto_poly1305`, `crypto_sha256_blocks` take a byte buffer (`kernel.buf_at`) as data.
- THE FULL HEAP IN `mem.within` WITH THREADS WAS AN OLD DEFECT OF THE COLLECTOR: the end of a pinned value has a bit too (`__kg_bits`), and a word left of a
  value that was given back, pointing right after a pinned one, took that bit for a value of unknown size: all from there to the end of the heap was pinned for
  ever, and a new loop (it begins after all there is, `__kg_last`) found no room. `__kg_nowhere` answers that a word in a free stretch nothing was made in names
  no value. To see the table of the pinned in a kernel, add three ops to `__rt_kloop` for a moment and print `[start end kind]` at each turn: it showed it at once.
- KERNEL TESTS RUN ON THE ACER: `/tmp/e2/k/kq39all.sh` builds the 25 of tests/kernel and sends them, `/tmp/e2/k/kqallrun.sh` (stdin of `wsl -u root -- bash -s`)
  runs them under QEMU with the words of `## run:` and checks `## expects:` / `## refuses:`. A process started with nohup dies with its WSL session there: keep
  the ssh open in a background task. The Lean certifier was built again there from the `formal` of 05:22 (`/root/lume-langs/lean/run/formal`, BUILT).
- OPEN: LumeOS 37, 36, 30, 35 item 3; LumeForge 17, 19 (matcher without backtracking), 22 (one rule for braces), 2; LumeSCADA 51, D1, D3 to D5; LumeClaw
  P2 / P4; the auditor's 7, 2, 4a, 5, 6.

## State on 2026-12-28, 04:00 (older)

- INSTALLED: 2026.52.7 = 3a52ad18 in C:\Lume of this PC (channel `daily`, 0 differ). The Dell G3 has 2026.52.6 = 58d70d2b (Windows and Linux) and gets 52.7 when
  C:\Lume there is let go (`/tmp/e2/g3go527.sh 3a52ad18`); the two homes are at 2026.52.5 until the owner runs the homes command. HEAD of L:\lume-k is after the
  delivery (the self-test of 1077 for Linux, this text).
- C:\Lume IS INSTALLED BY A SWAP now (`mem/update_install_swap.ps1`, called by `/tmp/e2/chain527.sh`): the tree is made in `C:\Lume.incoming`, two renames, the old
  tree is `C:\Lume\previous`. The folder gets exactly the files of the delivery: nine stale files of old deliveries went out, and `lume channel add` refused the
  version until docs/what-may-break.md named their functions. After the swap: `lume self share --prefix C:/Lume` (without the prefix, under Git Bash, it fails).
- IN 52.6 / 52.7 (LumeForge issues closed with the test of the developer run on Windows and Linux: 21, 23 to 28): `why` of a law not decided, `not_checked` of
  certify, [T0604] for a text given to a parameter used in arithmetic, `[check] typed / braces` of lume.toml ([T0617]), [W0021], the policy `"https+public"` of
  std/http, `write:` of std/confine on Windows, `httpd_openapi`, `--json` with one place (LumeSCADA 45-B), the line `calls` of the note of effects is `any` for bytes
  in the code, `int`, `sysenter` (LumeOS 35, part).
- A PRIVATE FILE IN A BOX (LumeForge 29, ledger 1077, 52.7): the Windows layer gives a file of mode 0600 a list with the user alone; a program in an application
  container needs a row of its own, or it cannot open again what it made. `.Lws_pv_ac` (the container of the token) gets a row, and `fs_is_private` takes it.
  scripts/confine_private_selftest.src. An output named `.exe` is a Windows program on every system: a self-test names it by `OS`.
- OPEN, LumeForge: 17 (the two laws of std/deflate), 19 (a matcher without backtracking), 22 (one rule for braces), 2 (inference through several functions), 3 (one
  code for check and build, ledger 1043). LumeOS: 39 (ledger 1072: `mem.give_back`, `crypto_*` over `kernel.buf_at`), 35 (3: calls with a name; the numbers of the
  layers in the note of a program for Linux), 37, 36, 30. LumeSCADA: D2, 51, D1 to D5. LumeClaw: P2, P4.
- HOW IT IS BUILT: on the Mac `/tmp/pp/go526.sh` (the log is the name given); here `/tmp/e2/chain527.sh HASH` (`chain527b.sh` when the delivery has `formal/` as
  the folder of L:\lume has it), `/tmp/e2/g3go527.sh DELIVERY`. A change of the Windows layer makes the Mac build every tool again (14 minutes, not 4).

## State on 2026-12-27, night (older)

- INSTALLED: 2026.52.5 = ea7f1f6c in C:\Lume of this PC; the two homes and the Dell G3 (Windows) are at 2026.52.4 = 6a89dc4c until the owner runs the homes
  command and the G3 lets C:\Lume go (`/tmp/e2/g3go525.sh ea7f1f6c` waits there). After ea7f1f6c, not installed: `LUME_W0006=error`, `app_share` with a path of MSYS.
- IN 52.4 / 52.5 (LumeForge, issues in OmegaSoftDLL/LumeForge): the prover follows a `bool` name (15, 16), `--outside=required` (13), the compiler writes nothing in
  an installation it may not write in (`LUME_CACHE_DIR`, `ld_wk_try`), `lume check` inside std/confine with the plain limits on Linux and Windows (1: std/appshare,
  `lume self share`; an install by a script must run `lume self share --prefix C:/Lume`), std/mcp (18), std/failure (20), `re_check` and `re_*_max` (19), LumeOS 38 / 39.
- A PLAIN FUNCTION OF THE LIBRARY MUST KEEP ITS EFFECTS: every `buf_*` builtin has the effect `alloc`. The first form of the limit of std/regex put a buffer in the
  matcher and a program with `/ {}` over `re_match` was refused ([E0200]); the matcher with a limit is a twin (`rxl_*`). Check with a program that writes `/ {}`.
- "DONE" FOR A REQUEST OF A DEVELOPER means its own test ran on the real installation, on the systems it names (owner, 2026-12-27). Half is said as half.
- OPEN, LumeForge: 17 (the two laws of std/deflate), 19 (a matcher without backtracking), 21 (`why` of `runtime_checked`: the prover must say it, no guess), 22 (one
  rule for braces), `write:` of std/confine on Windows. LumeOS: 37 (ledger 1035 says what `__lume_pack` needs in a kernel), 1032 b, the rest of 1034, 1037 to 1039.
- HOW IT IS BUILT: on the Mac `/tmp/pp/go525.sh` (a copy of go524.sh); here `/tmp/e2/chain549k.sh HASH`, `/tmp/e2/g3go525.sh DELIVERY`. Do not copy C:\Lume (its
  `build` and `versions` are gigabytes; disk C: has about 12 GB free).

## State on 2026-12-27, evening (read this first; what is below is older)

- INSTALLED: 2026.52 = 2187f5d9 in C:\Lume of this PC, in its two homes, and on the Dell G3 (Windows and WSL). The public version is still 1.3.0; the next package is 1.3.1 and needs the
  owner's order. `L:\lume` is at the delivery; the tree of 1.3.0 is the branch `keep-1.3.0-f8b99e48`. Work is done in `L:\lume-k` (branch `cartridge-program`).
- 2026.52.1 IS NEXT (being built): the cut of the library took `pmap_of` / `pset_of` (a program with `pmap{..}` got [R0200] in 2026.52) and `lume genesis` counted 7 of 8 targets.
- THE CUT OF THE LIBRARY (lmod `lp_*`, ledger 982, 1025): a function of the library nothing names is left out of the bundle. A name the compiler writes by itself must be in `lp_forms` or
  `lp_fronts`; `tests/harness/prune_names_ok.src` finds the ones written whole in the compiler, NOT the ones it makes by joining texts (`h.text + "_of"`). The check that finds those is the
  sweep of every source with the cut on against `LUME_PRUNE=off` (`/root/acer52b.sh` on the Acer): run it before an install that touches the cut. A file under the root of Lume is read whole.
- PULL REQUEST 1074 (`lume-2026.52` to `main`, squash, auto-merge on): the CI failed on lasm_gate (`.byte` is taken in code now), `lume genesis` and two lines of the README; fixed in a5d290fc.
- OPEN BY THE OWNER'S ORDER, for the next delivery: 1027 (the state of a cell on more than one machine), 1029 (a plugin that does not start again at each message), 1031 (LumeOS 35: the
  effects of a program inside its ELF, signed), the two laws of std/deflate (756 / 812). Every row of the ledger has an issue in OmegaSoftDLL/Lume (731 closed, 279 open).
- A FOLDER IN USE ON THE G3: the swap waits for no process under C:\Lume; a test program left by a command that ended holds it for ever. Ending them needs the owner's yes.
- HOW IT IS BUILT: on the Mac `/tmp/pp/go52.sh` (n52.fx5.sh, n52.seed3.sh, trees30.sh); here `/tmp/e2/chain549f.sh HASH` (it leaves the changes of `formal/` alone), `/tmp/e2/g3go52.sh DELIVERY`.

## State on 2026-12-26, morning (older)

- PUBLISHED on 2026-12-26 at 23:57: Lume 1.3.0 (tag v1.3.0, commit a274eb91 of main; the same tree as f8b99e48, the delivery). `main` takes squash merges only and the branch of a merged pull request
  is deleted by GitHub, so new work begins on a new branch made from origin/main. No new release without a new order.
- WHAT IS LEFT is the table at the top of docs/47-request-ledger.md ("State after 1.3.0"): 697 done, 257 not whole. The Linux battery runs in the CI (0 failed); no battery has run whole on Windows.
- 2026.51.35 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC have it too (2026-12-27). Back: `lume channel set daily 2026.51.34 --back`. NOT `stable`: the battery of Linux passed on it, the one of Windows was not run.
- IN IT: LumeOS 23 to 29 (memory of a kernel with threads, `lume tv --image`, numbers of messages, std in a kernel), LumeSCADA 47 and after (TLS 1.2 when asked for, exceptions and tail calls of
  WebAssembly), `lume adapt THING` and std/discover, cells (std/cells, docs/67), a buffer where a plain type is written (821), and the three guards of a program: Control Flow Guard (835), ET_DYN for
  aarch64 (836), no segment of macOS to write and run (837).
- A CALL BY ADDRESS ON WINDOWS goes through `.Lws_guard` (win64 layer). A function found with GetProcAddress is told to the system (`.Lws_cfg_grant`), because Windows leaves some of its own out of
  the table. The machine of std/wasmrun has a mark before each step (`rw_stepmark`), and lw_win64 looks for it: one jump for all the steps was 3 times slower.
- WHAT CHANGES THE TEXT `lumec --raw` WRITES needs gen_runtime twice: the first time the old lumec writes runtime_lume.lume.
- THE OWNER ORDERED THE PUBLICATION of 2026.51.35 as the public version 1.3.0: pull request 61 to `main`, CI green, release (ledger 852). Only of this one; the next one needs a new order.
- THE CI IS THE BATTERY OF LINUX NOW: `ci.yml` builds the toolchain once from the seed (job `toolchain`) and the jobs `battery` run the parts of `run.sh` side by side. Do not rename a job
  the protection of `main` asks for.
- THE PACKAGES are made by `release.yml` (a tag `v*`, or by hand with `publish_release=false` for a rehearsal). Linux x86_64, Windows and macOS on Intel carry every native tool; Apple Silicon
  has the tools of x86_64, run through Rosetta 2 (934); Linux aarch64 and riscv64 carry the seed and the cross targets. After a release: the sha256 in `Formula/lume.rb`.
- HOW IT IS BUILT: on the Mac `/tmp/pp/all35.sh`, `trees30.sh` (tools.txt has ldiscover: 65 tools); here `/tmp/e2/chain548.sh HASH`, `/tmp/e2/g3go35.sh DELIVERY`.

## State on 2026-12-25, evening (older)

- 2026.51.34 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC are at 2026.51.33 = 202ffb92 until
  the owner runs `_reinstall_homes2.sh`. Back: `lume channel set daily 2026.51.33 --back`. NOT `stable`: no battery on it, on any system.
- IN IT: LumeSCADA 35 to 46 (ledger 827 to 834, 853 to 875) and LumeOS 1 to 22 (841 to 857, 877 to 882): the kernel language (std/kernel: threads, processors, programs of a user, `@exception`,
  the map of memory, the screen, `buf_*`, `crypto_*`, f64), W^X and addresses that change in ELF and PE, the disc that starts by BIOS and by UEFI, NaN, tuples, constructors by module, `lume explain CODE`.
- THE IMAGE OF A KERNEL IS CUT (compiler/stage1/kprune.src): what the start does not reach goes out. A label found by arithmetic needs a root there (`__krn_exc_*`) and keeps its `.p2align`.
- NOT DONE of LumeOS 14 b (856): `lume tv` does not read a function that calls itself, nor one that reads or writes the memory of a device. 852: a public release needs the owner's order.
- INSTALLED BEFORE THE LONG CHECKS, by the owner's rule: what was run on the last hash is said in the ledger; the sweep, the gate of the real projects and the battery come after.
- HOW IT IS BUILT: on the Mac `/tmp/pp/all34.sh`, `trees30.sh`; here `/tmp/e2/chain547.sh HASH`, `/tmp/e2/g3go34.sh DELIVERY`.
- OPEN: 700 to 707, 721, 731, 741 to 743, 746, 747, 753, 762, 763, 768, 770, 788, 789, 804, 805, 807, 821, 822, 824, 835 to 837, 840, 852, 856, 876, 561, 717, 616 / 617 / 641 / 689 (the Acer, disk full).

## State on 2026-12-25, afternoon (older)

- 2026.51.34 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC follow when the owner runs
  `_reinstall_homes2.sh`. Back: `lume channel set daily 2026.51.33 --back`. NOT `stable`: no battery on it, on any system.
- IN IT: LumeSCADA items 25 B and 35 to 41 (ledger 827 to 834): programs that the system places (Linux x86-64 ET_DYN, Windows with `.reloc`), code that cannot be written, NaN, `t[0]`, `h_on_keys`,
  the line of a statement in a stack trace (838), `os_fork` of Windows (839).
- HOW A PROGRAM STARTS NOW (lasm.src): `el_stub`, 80 bytes after the code of a static program, adds the place to each `.quad name` and makes the constants read-only; a dynamic one has
  R_X86_64_RELATIVE. `--flat` is the old form, only for the comparison with the seed. On Windows the memory comes from 16 to 96 TiB (`.Lws_valloc`), so that the child of a fork finds it free.
- AFTER A CHANGE OF THE WINDOWS LAYER every tool is built again before a test: the driver carries its own copy (an old one failed `lume debug` for an hour).
- ws_call ANSWERS 32 BITS: a handle or an address is asked for with `ws_callq`. A module of a program is above 4 GiB now.
- The layer is edited with `/tmp/e2/w3/lay2.pl dump|put` (runtime_core.lume of L:\lume-k is its source; `win64_layer.s` in L:\lume\build is a copy without comments since this day).
- HOW IT IS BUILT: on the Mac `/tmp/pp/all34.sh` (against ~/lume33ref), `trees30.sh`; here `/tmp/e2/chain547.sh HASH`, `/tmp/e2/g3go34.sh DELIVERY`.
- OPEN: 821 (next), 822, 824, 835 to 837, 840, 700 to 707, 721, 731, 741 to 743, 746, 747, 753, 762, 763, 768, 770, 788, 789, 804, 805, 807, 561, 717 (folders of LumeSCADA and LumeClaw),
  616 / 617 / 641 / 689 (the Acer, disk full).

## State on 2026-12-25, morning (older)

- 2026.51.33 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC are at 2026.51.32 = 9991786f until
  the owner runs `_reinstall_homes2.sh`. Back: `lume channel set daily 2026.51.32 --back`. NOT `stable`: no battery on it, on any system.
- IN IT: [W0013] (806, 814), lmod 817, 818, the compiler needs no stack for a long program (819), many loops over lists (803, 820), the fixtures the battery did not read (822), less memory (823, 825), the warnings of a build on Linux (826).
- THE GATE OF THE REAL PROJECTS stopped it once: 819 made three programs of LumeDesk take 27 to 45 % more memory (823), and 817 made the largest 4 % slower (825). Run `gate` before
  the long checks, and compare with `LUME_GC_HEADROOM=16M`: it shows what is alive, the usual peak moves by 20 % with the moment of a collection. A function between a loop and who
  calls it keeps its argument alive for the whole loop.
- A WRITTEN PLAIN TYPE IS NOT CHECKED: a buffer is taken by `a: int`, and the rule of one owner looks away (821, open, for 2026.51.34; its way is in the ledger). Write bad programs too
  when the rule is made to follow less.
- HOW IT IS BUILT: on the Mac `/tmp/pp/all33.sh`, `trees30.sh`; here `/tmp/e2/chain546.sh HASH`, `/tmp/e2/g3go33.sh DELIVERY` (it gives the old version back when a command begins during the swap).
- OPEN: 700 to 707, 721, 731, 741 to 743, 746, 747, 753, 762, 763, 768, 770, 788, 789, 804, 805, 807, 821, 822 (a check of the list), 824, 561, 717 (folders of LumeSCADA and LumeClaw),
  616 / 617 / 641 / 689 (the Acer, disk full).

## State on 2026-12-25, night (older)

- 2026.51.32 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC follow when the owner
  runs `_reinstall_homes2.sh`. Back: `lume channel set daily 2026.51.31 --back`. NOT `stable`: no battery on it, on any system.
- IN IT: ledger 808 to 813 (the client of std/tls gives the certificate of the server, std/crl, std/ocsp, TLS 1.2 when asked for, `verify-binary --except=`, the dot of a password), 756, 815, 816.
- CHECKED: macOS: fixpoint, 304 ownership fixtures, 62 tools, the tests of `fx5.sh`, the sweep of 1518 files against 31, examples_gate, cli-parity 0, proofs of `prv2.sh`, the 8 programs of
  LumeDesk (with its 5 corrections) checked and built by both (time and memory as in 31). Windows and Linux: the family of TLS and HTTP. The compiler is byte for byte the one of 31.
- THE SWEEP FOUND 815: a parameter that is a function, with no row written, counts as `{io}`, and one deep in std/tlspki changed the effects of every HTTPS request. A row written
  there refused the programs of std/data instead, so the function is gone: `x509_verify_path` answers data. `/tmp/e2/w3/eff.pl DRIVER SRCDIR ROW MODULE..` compares the effects of the public functions of two versions.
- FOR 2026.51.33, in L:\lume-k (on top of 32, not checked whole): [W0013] (806, 814), the marks of lmod (817, 818), 803, 819. It changes the compiler: the seed, the sweep, the fixtures again.
- HOW IT IS BUILT: on the Mac `/tmp/pp/all32.sh` (every check, about 90 min), `trees30.sh`; here `/tmp/e2/chain545.sh HASH`, `/tmp/e2/g3go32.sh DELIVERY`.
- OPEN: 700 to 707, 721, 731, 741 to 743, 746, 747, 753, 762, 763, 768, 770, 788, 789, 803 to 805, 807, 818, 561, 717 (folders of LumeSCADA and LumeClaw), 616 / 617 / 641 / 689 (the Acer, disk full).

## State on 2026-12-24, 21:40 (older)

- INSTALLED: 2026.51.31 = cef993c7 in C:\Lume of this PC (0 differ, channel `daily`) and on the Dell G3 (Windows and WSL, `self verify` passes on both). The two homes of this PC
  are at 2026.51.30 until the owner runs `_reinstall_homes2.sh`: L:\lume stays at cef993c7 until then. Not `stable`: no battery on it, on any system.
- CHECKED BEFORE THE INSTALL (macOS): fixpoint, the seed over lumec.src, 304 fixtures, the sweep of 1484 files, 80 proofs the same, wasm with Node, cli-parity 0, LumeDesk's 8 programs
  checked and built by 30 and 31 (0 refused; the largest 157.7 s against 124.3 s, 1750 MB against 1961 MB). On the packages, Windows and Linux: lumescada31_ok, qr_ok, svc_account_ok,
  math_ok, saml_ok; on Windows also winsys, json_ok, builtins_regress_ok, netctl_ok, evloop_ok. The compiler's own time is 3 to 4 % more on the bundle of the driver (one run of 45 s).
- NOT RUN: the battery; LumeSCADA and LumeClaw (their folders are not known here); a real Windows service (807); a phone reading a QR code (804); SLO with a real provider (805).
- FOR 2026.51.32: 808 `tls_peer`, 809 revocation lists (LumeSCADA item 34), 812 the 10 obligations of std/deflate, 813 the dot of a password field (LumeClaw), then 803, 806, 810.
  811 (a client of TLS 1.2) waits for the owner's decision.
- A NEW INSTALL ON THE G3 may find C:\Lume held for a moment: the swap of names is tried again (`%TEMP%\e2\g3f31.ps1`), nothing is stopped there.

## State on 2026-12-24, 19:00 (older)

- 2026.51.31 is this tree, for C:\Lume of this PC and the Dell G3 (Windows and WSL); DELIVERY.txt of each place names the commit. The two homes of this PC are at 2026.51.30 = 2e4a3b63 until
  the owner runs `_reinstall_homes2.sh`. Back: `lume channel set daily 2026.51.30 --back`. NOT `stable`.
- CHECKED on 2026.51.30: macOS: fixpoint, 292 fixtures, 62 tools, the tests of `fx5.sh`, 80 files of proofs as in 29, the sweep of 1472 files (none that 28 takes is refused), the seed over
  lumec.src, `lume check` of the 8 programs of LumeDesk (with its 5 corrections). Windows, from C:\Lume: httpd_ok, netctl_ok, prover_kernel_ok, process_ok, fn_rows_ok, buf_may_alias_ok,
  gc_proof. NOT on 30: the build gate of LumeDesk, cli-parity, examples_gate, wasm. No battery on any system.
- TRAP: 28 and 29 went out with an old generated `compiler/stage1/lumec.src`, so a program with `use std/lcaas` did not compile. `/tmp/e2/chain544.sh` (it takes the place of chain542)
  makes it again and compares it with the one of the Mac.
- NEW IN 2026.51.31: 754, 766, 777, base64 without a table. Its texts are in CHANGELOG and docs/what-may-break.md.
- THE LEDGER was gone through on this day: each row that said "in the join" or "not joined" names the version it went out in. Two rows had the number 770: the one of `lume mesh` is 778.
- OPEN: 700 to 707, 721, 731, 741 to 743, 746, 747, 753, 756, 762, 763, 768, 770, 788, 789, 561, 717 (folders of LumeSCADA and LumeClaw), 616 / 617 / 641 / 689 (the Acer, disk full).

## State on 2026-12-24, 13:00 (older)

- 2026.51.29 is this tree: the join of every agent's work (all of them ended), delivered to C:\Lume of this PC and to the Dell G3 (Windows and WSL, the package of a user).
  DELIVERY.txt of each place names the commit. The two homes of this PC follow when the owner runs `_reinstall_homes2.sh`. NOT `stable`: no battery on it, on any system.
- CHECKED (macOS, the build machine now): fixpoint, 292 ownership fixtures, 62 tools, about 68 test files, examples_gate, cli-parity 0, cert_source_gate, wasm, the seed over
  lumec.src, the whole sweep of `lume check` compared with 28 (no file 28 takes is refused), `lume prove` of 80 files compared with 28, the 8 programs of LumeDesk (with its 5
  corrections) built by both. NOT RUN: the battery on Linux and Windows, the sources of LumeSCADA and LumeClaw (the owner has not said where they are).
- THE LAST SWEEP FOUND what the tests did not: 765 (a name made twice in a function, [O0013]) and 767 (a proof of 1 s became 100 s; kept proofs hid it). Compare with the
  installed version, with nothing kept, before every install: scripts/regression_gate.src and `/tmp/e2/ac/{swp,cmp,ckc,prv}.sh`.
- OPEN: 766 (a change through a function value under a second name is not refused), 700 to 709 and 741 to 743 (aarch64, morph), 746, 747, 753, 756, 762, 763, 788, 789, 561.
- THE ACER: disk C: 100 % full, its WSL read-only, machine checks under load. The Lean judgement of the installed code stopped at 25 of 354 parts. Its owner must free space.
- HOW A VERSION IS BUILT: on the Mac, ~/lume29 (`git push mac-build-host:lume HEAD:refs/heads/j29`, then `fx5.sh`, `seed3.sh`, `trees.sh` of `/tmp/e2/ac`), then
  `/tmp/e2/chain542.sh HASH` here and `/tmp/e2/g3go29.sh DELIVERY`.

## State on 2026-12-23, 10:30 (read this first; what is below is older)

- THE PC WAS SWITCHED OFF AT 11:00 by the owner. The four agents were told to commit what they had ("wip:" commits in their own worktrees): mo a67f52c2 (L:\lume-mo),
  mc aa8f7833 (L:\lume-mc), mq a88a92f3 (L:\lume-mq), aarch64 a276b231 (L:\lume-me). Take them up again first.
- THE WIP COMMITS (each message holds what was run and what is left; nothing of them is joined): lume-mo a1ea3452 (636 and cli-parity open: 5 mismatches, tv-gate and crypto-gate
  fail in ltv on Windows, the oversize case of lcaas-scale), lume-mc 75d4b6a9 (651, 652, 654), lume-mq 2e5dd63a (542, 563: the assembly of jvm.src differs, not explained;
  conflicts with mp in lcert.src), lume-me 89f6de6f (587: the last la64 was never run; the arena change is in the x86-64 runtime too: no join before the arena
  tests, the seed and the fixpoint pass; its scripts are in L:\lume-me\build\a64-scratch).
- 2026.51.29 IS THE JOIN IN L:\lume-j, HEAD 4dec44b0 (wip): it goes out with everything together, only when all of it is closed. INSTALLED: 2026.51.28.
- NEW RULE OF THE OWNER: no install before the real projects (LumeDesk, LumeSCADA, LumeClaw) build with the new version beside the installed one, and refusals, time
  and peak memory were compared (ledger 717, scripts/regression_gate.src, to be written). A regression like 679 and 715 is inadmissible.
- NEXT, IN ORDER: 715 (false [O0011] of `seq_fold` since 27), 716 (`bo_all` 224 s in one function of the LumeDesk), run 712 / 713, 714 (interpolation in the manual), finish
  677 (httpd2_ok, httpd3_ok, ML-DSA in certificates and jwt, Node), the comparison with the compiler of before, 710 (XML, XML-DSig, SAML), 687, 717, then the list of an install.
- LUMEDESK f525d6a, refused by the rule of 2026.51.26 and right to be (its developer changes them): test_inter_prediction, test_inter_skipped, rb_inter (h264_reader: use
  `fc.fig` everywhere), mfe_encode (the closure given to `wait` holds `e`), vw_compose (`dot` made before another closure writes the same buffer).
- THE SCRIPTS of this work are copied to build/windows-native/mem/v29 (ld, pq, s22, j27); the working copies are in %TEMP%\e2.

## State on 2026-12-23, 01:00

- INSTALLED: 2026.51.28 = 16f5c195 in C:\Lume (51 tools, 0 differ, channel `daily`) and on the Dell G3 (Windows `C:\Lume` and its WSL `/root/.lume`, the package of
  a user, `self verify` passes on both). The two homes of this PC are at 2026.51.27 until the owner runs `_reinstall_homes2.sh`. Not `stable`: no battery on it.
- IN IT: LumeDesk 594 to 596 (`priv fn c`, a false [O0011] on a number, the note of a child a test makes fail), LumeSCADA 597 (`net_wait` after a socket is opened
  again), 606 (`time_unix_ms` and friends), 608 (`-> dyn D ! E`), and the agents s1 (bcrypt, `net_wait(-1)`, `net_close` in Lume, `lume --version`), s2 (std/serial),
  s3 (std/rawnet), s4 (WebSocket in httpd, the listener's backlog, tasks in accept). What each left for hardware is ledger 598 to 604, 609, 611, 612.
- CHECKED BEFORE THE INSTALL: the seed over lumec.src (`build/_seedfull.sh`), `%TEMP%\e2\j27\t28.sh` (15 files), t1.sh (32), og.sh (243 fixtures), the whole sweep (the 15
  known refusals only). A tool the join does not rebuild may be old in L:\lume-j (lprotect was: lumedesk_ok failed 2 of 6 until it was built).
- THE INSTALL: `%TEMP%\e2\chain541.sh` (L:\lume was put back to cc94bd0e first, since lume-j held copies of three of its commits); G3: `uw28.sh`, `ulin28.sh`,
  `g3i28.ps1`, `g3l28.sh` in `%TEMP%\e2` (copy the scripts with scp, run them with `powershell -File` and `wsl .. bash`).
- NOT IN 2026.51.28, for the next version: 557 by agent mb (L:\lume-mb, ledger 613: needs the seed, the sweep, the fixtures) and 518 / 536 / 547a by agent mp
  (L:\lume-mp, sent back to close its open points; its rows will be 620 to 629). claims_gate's 5 lines (610) go with 557.
- RUNNING: the battery of 00fd6c27 on the Acer (428 ok, 0 failed at 00:25) and the Mac round. After them: corrections, the message to agy, `stable`.
- PAUSED AGENTS to take up, at most 4 at a time: mo 550, mg 555 / 556, mc 549, mn `lume test FILE -- args`, me 548; then 542, 563, 587, 588, 589, 607, 614.

## State on 2026-12-22, late night (read this first; what is below is older)

- INSTALLED: 2026.51.27 = 41b4e212 in C:\Lume (0 differ, channel `daily`), on the Dell G3 (Windows `C:\Lume` and its WSL `/root/.lume`, package of a user,
  `self verify` passes on both) and in the two homes of this PC (the owner ran `_reinstall_homes2.sh` at 1b0c95c5 = the same tools + exported references).
  Not `stable`: its battery is running.
- HEAD is after the delivery: 00fd6c27 renames one parameter of the compiler (`loop`, which the seed refuses: the Acer's clone could not build lumec; the
  compiler bytes are the same; ledger 583) and 972c42ad adds ledger 584 to 593. The installs do not have these two source changes: they go with the next delivery.
- BEFORE AN INSTALL the seed check is `build/_seedfull.sh` in WSL (the seed over the whole lumec.src), not only lcli.
- RUNNING: the battery of 00fd6c27 on the Acer (`/root/acer_summary.log`, started 2026-12-22 21:01) and the round on the Mac (`build/macos-native/round27.log`,
  `mac_prog.sh`). After them: corrections, the message to agy with the exact hash, `stable`.
- THE EXTERNAL CERTIFIER, step 6 (LumeData over 45 programs of the battery, Acer): stopped at 8 of 45 to free the machine for the battery; results so far in
  `/root/lume-langs/lean/p8/res.txt`; run the rest after the battery and write each NOT PROVEN in the ledger.
- LUMESCADA (a new project of the owner, Buenoserv) asked for 9 things (ledger 584 to 593; its file is Downloads/04-LUME-GAPS.pt-BR.md). Four agents work in
  L:\lume-s1 (bcrypt, net_wait of -1, the version), s2 (serial port), s3 (raw Ethernet), s4 (WebSocket in httpd, two measures); their brief is
  `%TEMP%\e2\BRIEF3.md`. 587 (aarch64 whole language), 588 (a WebAssembly executor in Lume) and 589 (morph) wait for them.
- THE SEVEN AGENTS PAUSED before the install (518/536/547a, 550, 555/556, 557, 549, `lume test FILE -- args`, 548) and the new ones for 542 and 563 are still to
  take up; this PC is short of memory: few at a time.
- When the owner says "tudo" he means the Lume language.

## State on 2026-12-22, night

- 2026.51.27 IS THE JOIN IN L:\lume-j: every agent's work is in it (ledger 559 to 573 name what each left). It builds whole, twice (the second
  time with its own tools). Not installed until the checks below pass; installed everywhere is still 2026.51.26 = 2d58656a.
- OWNER'S ORDERS OF THIS DAY: an agent commits early and its tests run at the end, together, on the Acer; no agent is started or taken up again
  before 2026.51.27 is installed; what the join shows wrong is corrected by the coordinator itself, in the compiler, never by making a test weaker.
- FOUND BY THE TESTS OF THE JOIN, ALL FIXED IN IT (572, 573): the report of the optimizer stopped `--facts-ask` (`pvf_tell`); a call of a local name
  took the type of the program's function of that name (`tinst_apply_scheme`: any program with a `Drop` and a `fn f` that answers a text was
  refused, in 2026.51.26 too); the region pass of arenas saw no reference since the seal of 448; `spawn f(own h)` and `ch.send(own h)` were refused;
  a record type written in an `own` parameter was followed by nobody.
- ALSO FOUND BY THE WHOLE SWEEP (582): the ownership check looked at each argument of a call twice at every level (`oh_org` after `ochkargs`): a
  file that imports lcaas and std/arena did not end its check. Each argument is looked at once now (`ochkargs_os`, `oh_*_os` in 06b_phase3).
  A value read through a guard is a part of it; with a written plain type it is a copy (`of_ann_plain`).
- CHECKED BEFORE THE INSTALL: the 32 files of `%TEMP%\e2\j27\t1.sh` pass, the 242 ownership fixtures (`j27\og.sh`), the whole `lume check` sweep
  (`%TEMP%\e2\sweep1.sh`: only the 13 of ledger 560, ai_authoring_ok and track_l_domains_ok are refused), the seed (`build/_seed0c.sh` in WSL). The
  install is `%TEMP%\e2\chain540.sh` (it moves the owner's untracked `formal` of L:\lume aside when it is the same bytes, then merges).
- THE EXTERNAL CERTIFIER of 2026-12-22 16:50 is in `formal/` and on the Acer (`/root/lume-langs/lean/run`, results in `p8`); LumeBytes runs on the
  Acer's Windows (`C:\lume-langs\lean`, `lean --tstack=2000000`).
- THE EXTENSION OF A LUME FILE IS `.lme` by the owner's order of 2026-12-22: `.src` and `.lume` both change (ledger 57, section Y.4). Not started.
- THE LUMECLAW DEVELOPER'S LIST of what still hurts is ledger 574 to 581 (576, sqlite parameters bound as text, is priority 0).
- SEVEN AGENTS ARE PAUSED, to take up after the install: 518/536/547a, the audit of the commands (550), 555/556, 557, 549, `lume test FILE -- args`,
  548. A new agent for 542 (class C2) and 563 only after the install too.

## State on 2026-12-22, morning (read this first; what is below is older)

- INSTALLED: still 2026.51.26 = 2d58656a everywhere (C:\Lume, the two homes of this PC, Dell G3 Windows and WSL). 2026.51.27 is NOT installed and NOT in L:\lume: it is the
  join in L:\lume-j (50 commits on eb020de1; HEAD c445603a when this was written). L:\lume gets it by `git merge --ff-only` only when it is installed (parity).
- IN THE JOIN (18 agents of round 2 + corrections): arenas, lock guards and lane places as resources (415 part), arena regions [O0020] (413), the arena seal and the owner rule
  between functions with its run-time look (447 to 449), `secret[T]` (388), precise cells and collections in pieces (387 part, 414, 398), package permissions [E0220] (389),
  facts for release builds (399 part), @stack_bound on AArch64 / RISC-V and frame records (416, 390), no-heap twins and `--target` deciding the form (444, 443), the UEFI image
  (442: written, not yet started by a firmware), HTTP/2 in streams (454), uikit / uidraw (455, 446), `lume package user` (394, 410), `lume verify <folder>` (453, 456), the 9
  failures of the Linux battery of 55c446cb and the 62 of the Mac round (450), the tests lists (451, 452), the manuals EN / PT, CHANGELOG, what-may-break 2026.51.27, the ledger
  up to 529, `formal/` (the certifier in Lean: the ONLY non-Lume piece, only to check; AGENTS.md says it).
- CHECKED ON THE JOIN (Windows, this PC): every tool builds; builtins gate 468; wasm selftest; the seed assembles stage 0 (`%TEMP%\e2\seed0b.sh`); the kernel gates (62 + 9 + 19
  kernels under QEMU). NO battery on any system. The sweep of `lume check` must be run WHOLE after every change of the owner rule (a partial one let 526 through).
- OPEN IN THE JOIN, each with an agent (2026-12-22 08:30): 526 std/uikit refused by a false [O0011] since 688ec622 (blocks the install); the auditor's live bypasses in safe
  code (`%TEMP%\e2\AGY3.md`: M2 crash, M10, M9, M7, M8, M4, M11, M13, M15, M17f: rows 367, 369, 372 to 376, 378, 380, 382 reopened); 482 a contract that can never hold gets
  `Lume Verified`; 508 to 511 the battery finds its tests by folder (owner order: ACER_TESTS_NOT_RUN_2026-12-22.md); 527 to 529 the three LumeClaw reports; 442 the boot under
  OVMF (installed in the WSL of this PC with the owner's yes); the pass of values of one name (386, 412: commit 10272b14 in L:\lume-m2, NOT joined; it ships off by default if
  it cannot be shown right against the collector in pieces, secrets, arenas and addresses taken; its texts are commit 0afd56a3 of L:\lume-doc).
- ORDERS OF THE OWNER, 2026-12-22: correct everything the auditor found; `build/windows-native/audit/CLAUDE_CODE_NEXT_STEPS_2026-12-22.md` and `formal/README.md` in order from
  section 1; check each item in the code before touching it; never write that something is covered without having run it; do not wait for the battery; Lean on a machine of
  the owner needs his yes; agy audits only.
- HOW THE JOIN IS MADE: `%TEMP%\e2\pk1.sh COMMIT..` (cherry-pick, line merge, then word merge; what is left is resolved by hand keeping both sides), `%TEMP%\e2\ag.sh TREE
  [tool..]` (generated files and tools; lmod BEFORE the driver), the reports and the texts of every agent in `%TEMP%\e2\texts2\`. An agent whose commits conflict in many
  places rebases them itself on the join HEAD in its own worktree.
- TO INSTALL 2026.51.27: all of the open list closed and joined, the three checks again (seed, the whole sweep, wasm), a copy of `%TEMP%\e2\chain539.sh` with the new hash and
  version, parity, the user package for the Dell G3 (now `lume package user`), the homes command to the owner, the messages to LumeDesk and LumeClaw with the DELIVERY hash;
  then ONE battery on the Acer and a round on the Mac.
- WORKTREES: L:\lume-m2 .. L:\lume-mn, L:\lume-doc, L:\lume-j: remove when 2026.51.27 is installed and its battery is done.

## State on 2026-12-21, night (read this first; what is below is older)

- INSTALLED: C:\Lume at 2026.51.26 = 2d58656a (51 tools, 0 differ, channel `daily`). The Dell G3 has it as the package of a user: `C:\Lume` and its WSL
  `/root/.lume`, each with `MANIFEST.sha256` (`lume self verify` passes). The two homes of THIS PC are at 2026.51.25 until the owner runs `_reinstall_homes2.sh`.
  HEAD 0816057d = 2d58656a + the exported manuals. Not `stable`: NO battery has run on this version, on any system.
- IN IT: the 8 memory items and M1 to M17 of the audit, the effect `global` and the prover without state (355 to 357), the 38 failures of the battery, constructors
  by module (419), streams and the event loop (421), std/uikit and std/uidraw (420), kernels (438 to 440), the prover by tests (418, 422 part), 424, 437, 441.
- EVERYTHING OPEN IS IN docs/47-request-ledger.md: 442 to 456 are what this work left (never run, not covered, facts of the manual not confirmed: 453), section Y the
  rest. A new finding gets its number there the same day.
- ORDER OF THE OWNER NOW: (1) ONE battery on each system (Acer, Mac) and its corrections; (2) `.src` disappears from Lume (57); (3) only then the phases 2 to 4 of
  the agy (386 to 389, 391, 399, 412 to 417) and 426 to 436. agy only audits an exact hash, it corrects nothing.
- HOW IT WAS JOINED: every agent's commits by cherry-pick in L:\lume-j (generated files made again, never merged by hand), then `%TEMP%\e2\chain539.sh`. BEFORE an
  install: (a) the seed must assemble stage 0 (`%TEMP%\e2\seed0.sh`: an instruction the seed does not know, like `lock`, belongs in a runtime group the seed does not
  get, `rt_lume_lock`); (b) `lume check` over every library module (`%TEMP%\e2\sweep1.sh` with xargs -P 4): it found std/replay, std/embed_c and std/sharedmem broken
  by the join, which no tool imports; (c) `scripts/wasm_selftest.src`.
- A WORD OF THE COMPILER (`__lume_pack`, `__lume_co_*`) is refused to every file ([P0002], `uf_ownw`): a library module that needs one asks the prelude for a function
  (`__lume_p_vpack`, `__lume_p_vunpack`, `__lume_p_cotop` in 04_parser_decls `pre_names`). A value packed as bytes has a head of 16 bytes more since 2026.51.26.
- THE PACKAGE OF A USER (Dell G3): `%TEMP%\e2\userpkg.pl FROM TO EXE` from an installed tree, then MANIFEST.sha256 = VERSION.sha256 over its files; Linux from
  `native_installer --prefix /tmp/..` (`mem/_ulin26.sh`). On the G3: new tree beside, checked, then renamed over the old one; nothing old is kept; D: is never touched.
- WORKTREES TO REMOVE when the battery is done: L:\lume-m2 .. L:\lume-mk, L:\lume-doc, L:\lume-j.

## State on 2026-12-21, morning


- INSTALLED: C:\Lume and the two homes at 2026.51.25 = 36922f4e. Not `stable`: its Linux battery (7480805e) ended with 602 passed, 38 failed (ledger 385).
- EVERYTHING OPEN IS IN docs/47-request-ledger.md, section Y: the memory items 355 to 392, the map of the other open items by subject (Y.3), the plan of the
  `.lume` extension (Y.4). A new finding gets its number there the same day.
- ORDER OF THE OWNER: (1) the memory items of 2026.51.26; (2) joined, built and installed on this PC; (3) only then ONE battery on each system, nothing runs on the
  Acer, the G3 or the Mac before; (4) then `.src` disappears from Lume (57), the stable channel, the speed of the compiler. agy only audits, it corrects nothing.
- HOW THE WORK IS SPLIT: one agent per item, each in its worktree: m2 arenas, m3 shared memory + M13, m4 `with alloc`, m5 one writer of buffers + M7 M8, m6 the collector
  + M17d, m7 keys in stack and registers, m8 `unsafe` + attacks + M2, ma M1 M3 to M6 M12, mb M9 to M11 M17a M17c, mc M14 M15, md global state + prover (355 to 357),
  me the 38 failures, mf M15g M16 M17e (L:\lume-m2 .. L:\lume-mf). Their common rules: %TEMP%\e2\BRIEF.md. Joined in L:\lume-w3 by cherry-pick; the generated files
  (runtime_lume.lume, the builtin lists, lumec.src) are made again after a join, never merged by hand. The texts for the manuals: %TEMP%\e2\texts.
- STILL TO WRITE at the join: manuals EN and PT with the references, docs/what-may-break.md 2026.51.26, CHANGELOG, docs/38, docs/61, `lume fix --unsafe` in the help.

## State on 2026-12-20, night

- INSTALLED: C:\Lume at 2026.51.23 = 2812ded0 (0 differ). 2026.51.24 (lume-w3 HEAD) is being made with `%TEMP%\e2\chain536.sh`. The homes wait for
  the owner's `_reinstall_homes2.sh` after it. Every message to the LumeDesk names the delivery hash and the delivery of each fix (ledger 344).
- IN 2026.51.23: 340 (release/ship with `pub extern "C"`: `lp_exported` in lprotect), 341 (`count` of a written text in a law: `lk_cfold` in lcert,
  `count(p) >= 0`), the start of a Linux / macOS program with exports (2026.51.22 read %fs:0: `lffi_tid_linux` = arch_prctl), `gc_library` only from a
  known stack, 294 (dyn, [T0404]), the agy's three bare-metal risks (mem.settle at 8 to 12 MiB and a shared part copied once; the boot sector makes the
  whole BSS zero; mmio writes refused over the image 0x8000..0x70000: the BSS holds the static arena cap.page() writes; tests/kernel/settle_irq.lume
  in future_selftest, QEMU on the Acer OK).
- IN 2026.51.24: places of [T0608] and of [R0200] in a hole (346), `lume audit unsafe --all` in the command table, `lume fix --words` (345),
  tests/regress/lumedesk_ok.src (343, in tests_all), lmanual tests (347), exported manuals and references.
- CHECKED AND ALREADY CLOSED (agy message 2): f64 sum of query_group, LUME_TELL_BOOLS in a hole, the check of onnx.src, LNG-H5 ([R0209]; mu_mark keeps
  other functions), a closure in a record (call it `(r.f)(x)`); K0006 of @freestanding + embed.src is the refusal of mutual recursion in a kernel.
- OPEN: 342 (the prover and lcert using the range of `x: u8`), the `T ! E` ensures of 291, 338 for a record field, 339 (wasm generators), a slow check of
  std.data + std/llm, 345's warning one version before, 343's battery on the three systems before a version, 324's 41 ELF hashes, old gates (ownership
  P0002 fixture, README claim "20 verified end-to-end applications", tv_rt_gate not built, driver `.cover` left in build/, httpd_ok intermittent,
  grpc_ok EADDRINUSE once on Linux), then the whole battery on the Acer and `stable`.

## State on 2026-12-19, noon (read this first)

- INSTALLED: C:\Lume at the version 2026.51.17 = 21c8f4c2 (50 tools, 0 differ), channel `daily` on it; the Mac has it and its round passed. The two homes have it too (the
  owner ran `_reinstall_homes2.sh`). THE ACER IS BACK since 11:43: the whole battery of 21c8f4c2 runs there (`/root/acer_summary.log`).
- IN 2026.51.16: lasm in blocks (a quarter of the memory, 38), word loops, and `os_kill_tree` ends only a child of this process (179; security: on Windows it reached any process).
- IN 2026.51.17: `os_child_exited` (180; WNOWAIT in the Windows layer's wait4), `os_kill` of a child that ended by itself keeps its status on Windows.
- COMMITTED, NOT INSTALLED (2026.51.18): UDP multicast in netctl (49).
- `_acer_pack.sh` takes the files from the disk: the worktree must have no uncommitted change when the battery is sent.
- The defect of loops that lose an error is in 2026.51 to 2026.51.15 only (9e023d32, fdf267af, 53b1052d and fb8407d4 do not have it). 9e023d32, fdf267af and 53b1052d have the
  older one of self tail calls with more than 6 parameters (149841fb fixed it).
- HOW A VERSION IS MADE NOW: `%TEMP%\e2\chain529.sh` installs first and tests after (the owner's order).

## State on 2026-12-19, morning (read this first; what is below is older)

- FOR 2026.51.16: 87 (AES-NI, PCLMUL, SHA-NI and vectors for the crypto_ and colour builtins: rt_xcrypto.src, rt_xvideo.src, `__rt_xcpu`, `LUME_CPU=plain`; the words `x_*` of --raw in
  05_codegen; `xcrypto_ok.src` compares with a child on the portable path; `mem/_l87.sh` is the Linux round) and cli-parity at 0 again: run `lume cli-parity` before each version, with
  build/bin/native_driver_gate built from tests/cli/driver_gate.src.
- DEFECT FIXED in 2026.51.16: wasm32-web-dom compiled nothing from 2026.51.9 on (rt_fail.src called `frame_ptr`; rt_wasm.src has the forms without a frame). A runtime routine
  added to rt_*.src needs a form in rt_wasm.src when it uses frames, files or vectors: run `scripts/wasm_selftest.src` before each version.
- IN 2026.51.15: `lcert_certify` left LUME_CHECK_LEAN on: in an MCP session lume_check_rot after lume_certify called equal contracts changed.
- IN 2026.51.15: 116, `lume lsp --stdio` (`llsp.src`, `lls_*`; names from the text, errors from a `lume check --diagnostics` beside it, text not saved through LUME_OVERLAY,
  read by `ld_rs`); the client is editors/vscode-lume/extension.js. DEFECT FIXED: joining modules read texts of several lines as code (`multiline.src` `mq_mark` / `mq_unmark` in the
  driver, `lq_*` in lmod, which has no `use`: every reading of lines there goes through `lq_reads` / `lq_map`). `mem/_ls1.sh` compares the bundles of two versions over the repository.
- IN 2026.51.14: 95 (`lume build -g` on the three systems, `pdb.src`), 96 (`lume debug` line by line: marks `#@b`, `#@a` and the table `__lume_dbgpl` from 05_codegen, the stops in
  rt_debug.src `rtd_want` / `rtd_asked`; `lume debug --dap` in ldapdbg.src: `ldp_running` reads the editor while the program runs, only with Content-Length framing;
  `scripts/debug_selftest.src`), 178 (no loss found). Windows layer: `dup2(fd, 0..2)` makes a handle of its own (`.Lws_stddup`). The VS Code window itself was not tried.
- IN 2026.51.13: 83 whole (HTTP/3 too), 97 (a stack trace has the line of the STATEMENT: `lln_*` in 05_codegen puts marks `#@..` in the text of a function, only with
  `LUME_LINES=on`, which the driver sets, and takes them out again as labels + rows after `__lume_fntab`; the instructions are the same with and without, which is
  how it is checked: `mem/_w3lnv.pl on.s off.s bundle`), a contract that does not hold tells its calls, and Ctrl-C works in a terminal opened by a program that ignores
  it (`pty_usual_signals`, `pty_heed`). A test run in the background of a shell has SIGINT ignored: that is how it was found.
- IN 2026.51.12: 83 without http3 (with it in the version after: `hq_elsewhere`, gen and proof in the identifiers), `httpd` changes its program while it serves (option `next`, `hn_*` in httpd.src: the first process keeps the socket and lends it to
  the next program through LUME_HTTPD_TAKE), `lume run --watch` (`lwr_*` in the driver); `os_kill` is Lume source (rt_fs.src) and reaches any process of the user on Windows.
- AFTER 2026.51.13 (goes in 2026.51.14): 95, `lume build -g` on the three systems (`pdb.src`: the .pdb and .pdata; `ldf_*` in 07_driver; `dw_*` / `mo_dbg` in lasm;
  `scripts/symbols_selftest.src`). `--critical` keeps every function. `tests/harness/synergy_gate.src` needs `build/bin/lsafety_envelope.bundled.src`. Requests 177 (say when the battery passed) and 178 (`check --full` slower?).
- INSTALLED: C:\Lume at the version 2026.51.15 (50 tools, 0 differ), channel `daily` on it. The Mac has the same code. The two homes are at
  fdf267af until the owner runs `_reinstall_homes2.sh`. NO whole battery since 9e023d32; the Acer is offline since 19:07 of 2026-12-18.
- DONE ON 2026-12-19 (docs/47 has each): 119 coverage, 118 `lume fuzz`, 176, 20, 26, 72, 122 (`channel add` refuses a version with something gone), 101 (calls after a
  stack overflow, `LUME_CRASH_FILE`), 40, 41, 67 (`inuse.src`: an installation is not changed under a command that uses it), 63 (`check --undecided`, [W0007]), 45
  (`win_window_live_move`: a real mouse was NOT tried), 120 (docs/60, how the compiler is built).
- In 2026.51.10: 109 (maturity of each module in `manual ai` and `explain`), four
  examples (117, part) and the copy of a scalar field of a resource (`oa_sc_*` in own_flow.src). `tests/docs/claims_gate.src` (55, part): the documents name only what is there.
- In 2026.51.11: 98, `lume run --profile --flame=f.svg --flame-memory=m.svg` (rt_prof.src, flame.src, scripts/flame_selftest.src).
- FIXED: `fs_rename_noreplace` of a directory on a disk of Windows under WSL (EINVAL from renameat2): `lume channel add` failed in a home there.
- HOW A VERSION IS MADE: first `## <version>` in docs/what-may-break.md, then `%TEMP%\e2\chain521.sh` (merge of a fixed hash, Mac beside, `_w82` `_w81` `_w83`, Linux tests `_w521.sh` which stop the install when one
  fails, `update_install.ps1`, `channel add / set daily / check`, `_parity_check.sh`, tests of the installed version). Change the hash and the version in it.
- WAITS FOR THE ACER: the battery, times of the small records, compile cost of the new passes, Kafka of several servers, 157 on Linux and Windows, `stable`.

## State on 2026-12-18, late night

- INSTALLED: C:\Lume at 8c7d8277 (50 tools, 0 differ), version 2026.51.5 made, channel `daily` on it. The two homes are at fdf267af: the owner must run
  `_reinstall_homes2.sh`. NO whole battery since 9e023d32.
- 2026-12-19: acme asks when to renew (RFC 9773; on the Mac acme_ok says nothing, its OpenSSL is too old), docs/59 the catalogue of the chameleon.
  Item 16 done: `grpc_stream_*`, `grpcd`, `httpd_talk` (Windows, Linux, macOS). NEXT: item 119, `lume test --coverage`.
- NEW: large buffers begin at 32 places of a page (`__gc_color`, rt_gc.src; a filter on Windows was 2 to 5 times slower by chance, 1.4 to 7.7 ms,
  now 1.4; `large_place_ok.src`); `net_tcp_abort(fd)`; the network tests take ports the system gives or ports under 32768 and leave none in use.
- FIXED: [C0012] refused a correct program when inlining made a shift count a literal in a branch that never runs (`kafka_ok` did not compile in 2026.51 and
  2026.51.1; `lsh_chk` in 05_codegen looks at the text of the program, `shift_dead_ok.src`). The Mac round at 02a00aa0 has that failure: run kafka_ok there again.
- 157: `scripts/bench_http.src` (LUME_BENCH_GO=/path/go under contract, `none`: only Lume). Mac, quiet: 1.10 / 1.06 / 1.00 times Go 1.27.5, and the 99th percentile is
  longer. CAUSE, measured 2026-12-19: more processes than free processors (the clients take some): with `LUME_BENCH_WORKERS=6` 1.16 / 1.08 / 1.05 times Go,
  p99 2.5 / 3.8 / 4.2 ms against 2.4 / 3.0 / 3.2; with 8 it is 6 to 7. Not the collector, and not how the connections fall (`hd_take` shares them out, which did
  not shorten it). Left: Linux and Windows.
- MAC: the round at 02a00aa0 ended: 458 of 463 files, and the 5 are explained and fixed (two [C0012], two tests, pkgver/app needs its packages). Programs 201 of 205.
  `kill` does not end its scripts (bash waits for its child): `kill -9` on the pids of mac_prog.sh, tall.sh and the test.
- THE ACER IS OFFLINE since 19:07: battery, times of the small records, `t6.sh`, Kafka of several servers, `channel set stable` wait for it.

## State on 2026-12-18, night

- INSTALLED: C:\Lume at 0867e01d (50 tools, 0 differ), with the version 2026.51 in C:\Lume\versions and the channel `daily` on it. The branch, the worktree
  L:\lume-w3 and `wip-tight-loops` are merged. The two homes are at fdf267af: the owner must run `_reinstall_homes2.sh`. NO whole battery since 9e023d32.
- DONE TODAY: 168 part 2 (small records in loops without memory), 170 the mechanism (`lume channel`, docs/58; `stable` needs the reports of a whole battery on
  Linux AND on Windows), 172 (Winsock accept waits for ever when another process took the connection: `net_tcp_accept_now`; it was the intermittent failure
  of httpd_ok on Windows), 173 (`stack_limit`, `os_stack_limit`, httpd option `stack`), 174 (UDP from `::` to IPv4 on macOS).
- TESTED ON THE INSTALLED VERSION, Windows: channel_ok 6, channel_selftest, small_records 12, tight_loops 10, record_chain 6, sysinfo 27, netctl_ok 36, httpd_ok 12,
  builtins_regress 70, 0 failed. The same modules pass on Linux (WSL) and macOS (~/w3m there).
- THE ACER IS OFFLINE since 19:07 of 2026-12-18. When it answers: ONE battery (`mem/_acer_send.sh`), `%TEMP%\e2\b2.sh` (times of the records), t6.sh, the cost of the new
  passes in compile time; then the whole battery on its Windows, for `lume channel set stable 2026.51`.
- MAC: a round of 461 files at 149841fb runs (193 done, only failures explained and fixed: builtins_regress, httpd2_ok, httpd_ok, all of the tests themselves).
- LEFT: 157 (compare with Go), Kafka of several servers, the placement of large buffers on Windows (filter 12.6 ms at some places, 4.6 at others).
- TESTS: one that opens thousands of connections leaves ports in TIME_WAIT on Linux and breaks the tests after it that use fixed ports. A round in the background has
  SIGINT ignored: a test that sends it must look first. `mem/_w3gen.sh TESTS` makes runtime and builtin lists again in a copy and tests.

## State on 2026-12-18, noon

- INSTALLED: C:\Lume at db7f3376 (50 tools, 0 differ): ACME, faster RSA, HTTP/3, `lane`, the `.exe` name on every system. The two homes are at
  fdf267af: the owner must run `_reinstall_homes2.sh`. NO whole battery since 9e023d32.
- IN PROGRESS, request 168 (byte loops at most 2x of C -O2): branch `wip-tight-loops` (197510f6, also the HEAD of L:\lume-w3), NOT merged, NOT
  installed. The tier is 05_codegen `tl_*` (plain numbers in registers, intervals, one bounds test per group; `LUME_TL=off` turns it off), plus `cmovCC`
  in lasm (lasm_gate: 27 families pass). Measured on the Acer, Linux, best of 30: blur 4.7 ms (C 3.7), gain 3.6 (C 1.95), sum 11.5 (C 7.3); without
  the tier 38.5 / 12.5 / 13.1. NOT measured on Windows.
- IN THAT BRANCH, two OLDER defects fixed, both still in the installed version: (1) a self tail call with more than 6 parameters skipped the guard of the
  specialized body (`lcall_tail`, now `ifp_tgt`): a number that does not fit 63 bits (`buf_get_u64le`, `bit_shl`) was then taken by its address, a silent
  wrong answer; (2) `k5_eval_bin` (06b_phase3) stopped the compiler with an integer overflow on large constants.
- HOW IT IS TESTED: random programs, the tier on against off (scripts in `build/windows-native/mem/tl168/`, git-ignored: `w2a.sh X.sh` sends the worktree to
  the Acer and runs X.sh there; `t7.sh` = build lumec, tests/runtime/tight_loops_ok.src on and off, 902 seeds). Run on 197510f6, after every fix: 902 of 902 seeds same
  (5530 tight bodies), tight_loops_ok 10/0 with the tier on and off (the two FAIL lines are of the child processes the tests make fail on purpose).
- NEXT: gates again (`t6.sh`: seed_safe, lasm_gate, the compiler built by itself); Windows measure; small records without allocation (the other
  half of 168); manual, CHANGELOG, ledger; merge; `mem/_w82.sh`, `_w81.sh`, `_w83.sh`, install, parity; homes command to the owner; ONE battery on the Acer.
  Then 170 (stable channel), 157 (compare with Go), Kafka of several servers, httpd_ok intermittent on Windows, the macOS round (no answer).
- OWED: the message to the LumeDesk developer (ACME, RSA, HTTP/3, lane with docs/57, `.exe` from Linux, browser example examples/web/remote.lume, badssl is out
  of service for curl too, his `buf_copy` correction noted, the > 6 parameters defect, plan of 168 and 170).

## State on 2026-12-18, morning

- INSTALLED: C:\Lume at the commit that follows 7697783a; the two homes at fdf267af until the owner runs `_reinstall_homes2.sh` again
  (the tools are the same; only a test of examples/apps/saas and documents differ).
- RUN ON THE ACER (Linux) ON THE TREE OF 0f8d87aa: tls, tlspki_ok, tlscert_ok 16 and httpd2_ok 14 (certificates of clients, with Node and OpenSSL), http_ok,
  grpc_ok, password, pgschema_ok 12, saas_ok 2 against PostgreSQL 18 over TCP, new_selftest 7 of 7 from an installed tree, and the
  clients against their servers: redis 15, nats 16, amqp 15, kafka 18, mysql 19, oidc 3, secrets 3. All passed, 0 failed.
- NOT DONE: the battery (the one of 26acf568 died with a restart of the Acer; the last whole one is 9e023d32, 439 ok), the same clients from Windows
  (`C:\lume-langs\tw.ps1`), the macOS round (the Mac does not answer), HTTP/3, ACME, 157 (compare with Go), a Kafka of several servers,
  the speed of an RSA signature (about 25 ms), `httpd_ok` intermittent on Windows.
- `saas_ok.src` needs a role that may create roles: `root` of the Acer's cluster may not; make a cluster for it (`%TEMP%\e2\r12.sh`).

## State on 2026-12-17, late night

- INSTALLED in C:\Lume: **0f8d87aa** (parity: 551 sources and 50 tools, 0 differ). The two homes wait for the owner's `!` run of
  `_reinstall_homes2.sh`. In it, NOT yet run on a server (the Acer and the Mac were unreachable from ~23:10): mTLS (efbfa445: tlscert_ok,
  httpd2_ok; the EKU check touches every TLS client: run tls, http_ok, grpc_ok, mysql_ok, kafka_ok), `password` (4/0 here), the SaaS
  example `examples/apps/saas` (rules 3/3 proven; saas_ok without a database passes here; with PostgreSQL: `%TEMP%\e2\r9.sh` on the Acer),
  `lume new saas` (checked from C:\Lume: project made, rules 5/0, main checks, saas_ok 2/0 without a server).
- NEXT when the Acer answers: `bash "$TEMP/e2/w2a.sh" "$TEMP/e2/r9.sh"`, fix what it finds, then MySQL / Kafka clients and tw.ps1.

## State on 2026-12-17, night (read this first; what is below is older)

- WHERE: branch `windows-native-toolchain` (local commits, never pushed). INSTALLED in C:\Lume: **16836a97** (parity 0 differ); the two
  homes wait for the owner's `!` run of `_reinstall_homes2.sh`. Commits after it (http form fix, Keycloak / OpenBao / OpenTelemetry tests) are
  not installed. Worktree `L:\lume-w3` (detached HEAD), merged with `git -C L:/lume merge --ff-only <commit>`. Acer battery of 26acf568 started
  19:38 (`/root/acer_summary.log`).
- DONE TODAY: 166 (H.264 builtins), 167 (`lume test --changed` per module, `--slow`), 163 / 164 (`check --full` in up to 3 processes), 165 (TLS
  refusal reasons), 33, 139 part (MySQL client `mysql.src`, 19/0 against MySQL 8.4 on the Acer), AES-GCM / RSA / P-384 in the runtime
  (`rt_aes.src`, `rt_mont.src`: TLS bulk 25x faster), 150 (OIDC against Keycloak 26.8.3; `http` no longer sends a form again after 301 / 302),
  156 (vault against OpenBao 2.7.3, MySQL users from its database engine), 154 done (otelcol-contrib 0.167.0 + Prometheus 3.17.0,
  `scripts/observe_real_selftest.src`).
- NEXT: the client tests from WINDOWS against the real servers: a Windows Lume tree on the Acer at `C:\lume-langs\lume` (tools of C:\Lume +
  worktree sources), nats-server.exe in `C:\lume-langs\natsw`; `/root/srvw.sh` (WSL) starts every server and sleeps, `C:\lume-langs\tw.ps1`
  starts it and runs redis_ok nats_ok amqp_ok kafka_ok mysql_ok oidc_ok secrets_ok http_ok with lume.exe. Run it AFTER the battery. Then:
  macOS round, multi-broker Kafka, 149 (HTTP/3, ACME, RSA server keys, client certificates), 157, 158, 159; httpd_ok intermittent on Windows.
- ACER SERVERS (gone when their WSL session ends: start them inside the same script): MySQL 13306 (`/root/lume-srv/mysql`, TLS with ca.pem),
  Keycloak 18080 (realm lume, client shop / shop-key-1, user ana / "ana pw 1"), OpenBao dev 18200 (root token "root", AppRole shop), otelcol
  14318 + Prometheus 19090 (configs written by the test script), redis 16379, RabbitMQ 5672, Kafka 19092 / 19094.

## State on 2026-12-17, afternoon

- WHERE: the branch `windows-native-toolchain` holds everything (local commits, never pushed). INSTALLED in C:\Lume and in both homes:
  **9e023d32** (parity checked; battery of it on the Acer: 439 ok, 0 failed). The commits after it add library modules only and are NOT
  installed. Work is done in the worktree `L:\lume-w3` (detached HEAD) and merged with `git -C L:/lume merge --ff-only <commit>`.
- READY: HTTPS (TLS 1.3) and HTTP/2 in `httpd` (docs/51; `tlsd`, `tlsrec`, `h2wire`); P-256 in the runtime (`rt_p256.src`: a signature 1.5 ms, it took
  31); UDP from a `::` socket to IPv4 on Windows; jobs, pgshare, pgsql, pgschema, pgtenant against PostgreSQL 18 on Windows; the clients
  `redis`, `nats`, `amqp`, `kafka` on `wire` (docs/56), each against its real server on the Acer's Linux.
- LEFT, IN ORDER (the ledger docs/47 has every item):
  0. LumeDesk, two requests of speed (ledger 166, 167): FIRST `lume test` with a result kept per module and the list of the slowest tests; then the
     loops over bytes of its H.264 decoder (421 ms a picture at 20 Mbit/s, 33 needed).
  1. LumeDesk's answer to 9e023d32 (ledger 163 to 165): `check --full` spends 24.5 s of 36.9 s in "the compiler's own checks", not divided among
     the processes; the kept answer of `--full`; a site that refused TLS with the alert 40. HTTP, UDP worked there.
  2. MySQL client (139) on `wire.src`; mysql-server is installed on the Acer. Then Keycloak (150), Prometheus and the collector (154),
     OpenBao (156): all downloaded in the Acer's `/root/lume-srv`, none tried yet.
  3. The four clients from Windows against the real servers, on macOS, and with a Kafka of several servers.
  4. Build the tools (the manual changed: lmanual, lcli, lume_driver), install C:\Lume, ask the owner for the homes command, battery.
  5. 149: HTTP/3, ACME, RSA keys of a server, certificates of clients. 157 (compare with Go), 158 (`lume new saas`), 159 (the SaaS example).
  6. The Mac has not run anything since 1047f0ac: p256, httpd2_ok, netctl_ok, the new clients and all of the modules of 2026-12-17.
  7. Seen once on Windows and not explained: `httpd_ok` `test_httpd_failures_stay_where_they_are`, a connection still open 3 s after `/die`.
- TEST SERVERS ON THE ACER (Linux, started by hand by the scripts of the session, gone after a restart of that machine): redis-server on 16379, nats-server
  by the test itself (LUME_TEST_NATS_SERVER), RabbitMQ on 5672, Kafka on 19092 (19094 with passwords; folder `/root/lume-srv/kafka/run`). The variables
  of each test are in its first lines. Scratch tree there: `/root/pp`, with tools built from 9e023d32.
- OF THE CLIENTS: `own` is a reserved word; a negative number goes through `wi_w16` / `wi_w32`; parts of a name in two tests of the same second are
  the same topic. State that changes lives in buffers (a message that comes while a call waits for its answer is kept there, 8 MB at most).

## State on 2026-12-15 (newest first)

- JOBS, SCHEDULES, ACTORS, SUPERVISION (request 151, 2026-12-17): `jobs.src` (`jb_*`, on std/pgsql: leases kept by the first process, every
  end fenced by the attempt; an actor's transaction locks its row with `for no key update`, or who sends to it would wait), `cron.src` (`cr_*`),
  `supervise.src` (`su_*`: a pipe tells a child that its supervisor is gone; `httpd_run` looks at it). `jobs_ok.src` 12/0 on PostgreSQL 18 on the
  Acer's Linux, with six protections removed one by one and each caught; NOT run against a server on Windows. `buf_set_u64le` answers
  no number. `lume test`: a process made by a test that comes back or stops on an error ends there (it ran the rest of the suite).
- INSTALLED 2026-12-17: ad09a544 in C:\Lume and in both homes (parity checked). Battery of b8fdad54: 439 ok, 0 failed, every extra rc=0.

- SETTINGS AND SECRETS (request 156, 2026-12-17): `config.src` (`cf_*`: what was asked, found and wrong are lines of a buffer, kinds K F S E, so that
  the readers are plain calls inside a record), `vault.src` (`vu_*`), `kms.src` (`km_*`), `secrets_ok.src`. A source is {name, at, get, keys,
  canon, bad}; `cf_of_json` and `cf_none` make one for another module.
- INSTALLED TREES HAD NO `lwasm` (2026-12-17): `--target wasm32-web-dom` could not work from an install. The build scripts of both trees
  and `_tools_all.sh` name it now. `mem/BUILDING` (a file) makes `_reinstall_homes2.sh` refuse while L:\lume is being rebuilt.

- HTML (request 152, 2026-12-17): the rules are in `web.src` (`wb_aname`, `wb_safe`, `wb_closed`: names, addresses that run a program, the text
  of a script), so a view in the browser has them too; `html.src` (`hm_*`) is what a server needs. `WebRaw` (h_trusted) is for web_html only.
  FIXED ON WINDOWS: `-o site/` named lwasm without `.exe` as the input of the tool (status 127, always); web_selftest gave the browser a
  profile folder written `/l/..`. Both browsers pass natively on Windows now. `--virtual-time-budget` of Chrome hangs on a page with frames.

- LOGIN (request 150, 2026-12-17): `jwt.src` (`jw_*`: the algorithm is the key's, never the token's), `cookie.src` (`ck_*`), `session.src`
  (`se_*`: sealed with a key made for each message from 24 random bytes; a map in memory would not do, the workers are processes),
  `oidc.src` (`od_*`: what the service says is in a shared buffer with a digest; the token address is asked with `ht_go(.., 5)`, which
  follows no redirect: `http_request` would send the body, with the key, to another host). Tests: jwt_ok, oidc_ok (Node).

- WHAT A SERVER TELLS (request 154, 2026-12-17): `observe.src` (`obs_*`, inside `ob_*`): one shared table (buf_shared, atomic_xadd64; 4096
  places of 512 bytes) for the metrics of all the processes, a shared ring of 2048 records for spans and logs; `otlp.src` gives it the
  sender, which under `httpd` is a process of its own (number -1 in `hd_watch`); `redact.src` (`rdc_*`). The httpd option `obs: [..]`;
  a program without it carries neither the table nor the HTTP client. `buf_to_str(b, off, n)`: the third argument is a LENGTH.
  `scripts/observe_selftest.src`. The messages were read strictly with opentelemetry-proto and prometheus_client (Python, scratch folder).

- `lume package docker` AND THE GRACEFUL STOP (request 155, 2026-12-17): `ocimage.src` (`oci_*`) writes an image as OCI layout + docker-save
  in one tar; driver `ldk_*` (lumec `--linux`, lasm `--elf`: on macOS both default to the Mac form). `os_stop_catch` / `os_stop_asked`
  (rt_fs.src, raw handler `__rt_on_stop`); on Windows the layer turns Ctrl-C / Ctrl-Break / close / shutdown into 2 / 15, and
  `wait4(-1)` waits for any child. Tests: `scripts/docker_selftest.src`, `scripts/stop_selftest.src`. No machine has Docker: `docker load`
  itself was never run.
- NO FOLDER OF THE BUILD MACHINE IN A PROGRAM: the stack-trace table held the whole path of every library module (so the same source gave
  other bytes on another machine). `lst_short` (05_codegen): `std/NAME.src`, or the path from the folder of the entry; the debugger
  (LUME_DEBUG) keeps the paths. A Linux program is now the same bytes whether Linux, Windows or macOS compiles it.
- RANDOM BYTES: `lct_os_random` asks getrandom on Linux (no /dev needed, no descriptor), /dev/urandom elsewhere.

- A FRESH CLONE LACKED TOOLS (2026-12-17): the `lume` script builds the tools from a list of its own, and lwasm, lstack, lsmt, ltv_rt, lx509,
  lquery, lneural_cartridge and lproof_cache were not in it: `--target wasm32-web-dom` worked only where somebody had built lwasm by
  hand. A tool the driver calls goes into that list. `mem/_w29.sh` builds a clean copy as a user does and tries it.
- table.src IS COMPILED BY THE SEED TOO (run.sh, D2 and D3: data_asm_cc.lume and the interpreter): no `{r with}`. data_asmgen.lume knows
  `sys_call` and `buf_addr` since 2026-12-17. `mem/_w27.sh` runs D2 / D3, `_w28.sh` the D4 and track-R parts of run.sh, in minutes.
- VALIDATION OF 1047f0ac: Acer 456 ok, 4 failed (D2, D3, D4 from the change to table.src; track-R from the missing lwasm). All four
  fixed afterwards; NOT yet confirmed by a battery.
- WASM AGAINST NATIVE, THE REAL NUMBERS (2026-12-17, Mac, 205 programs, at 1047f0ac): 200 same, 3 refused with [T0902], 2 different and
  both explained (own_ok.src: `lume run` took any @freestanding function for a kernel, fixed; I0004: the limit of 6 C parameters is of
  x86-64 only). The earlier "204 same, 1 different" was WORTHLESS: `lume run FILE --target wasm32-web-dom`, the order the manual
  shows, ignored the option and ran the native program, so native was compared with native. Fixed (`ld_run_after`, devloop_selftest).
- DATABASES (requests 138, 140 to 143): `pgsql`, `pgschema`, `pgtenant`, `persist` (docs/49); `lume db new|up|down|status|check|queries|tenants`.
  Real servers: PostgreSQL 17 on the Mac only (`~/lume-pg/pgt2.sh TEST MODULE`, names without .src; `dbt.sh`). NOT run against a
  server on Linux or Windows. 139 (MySQL, Redis) has no server to test with.
- INTEGRATIONS (request 147): `webhook`, `s3`, `smtp` (docs/50), tested against servers in Node, no real provider. `tls`: ALPN "none".
- HTTP CLIENT, DEFECTS FIXED: a redirect to another scheme, host or port carried Authorization, Cookie and API keys; a body shorter than its
  Content-Length was a success; a broken connection made the reading loop for ever at 100 % CPU.
- MAC ROUNDS: `mac_prog.sh` refuses a second round (`build/macos-native/mac_run.pid`). Check that none runs BEFORE a push + merge there, in
  a separate command.
- VALIDATION OF 1567289e: Acer 438 ok, 1 failed (track-R: first `lume run x.wasm`, fixed in a1ae3a26, then the missing lwasm, above), every extra rc=0; Mac 175 of 176 files,
  0 failed (the last one was cut short). Rounds on 1047f0ac were running when this was written.
- HTTP SERVER (request 148, 2026-12-17): `httpd.src` (`hd_*`; tests httpd_ok.src; docs/51). Forked workers share the listener; the
  first process holds a pipe the workers watch, so they drain when it ends. Two layer rules came out of it, both were wrong on
  Windows and on macOS: an accepted socket never inherits O_NONBLOCK, and EPOLLRDHUP is told only to who asked for it.
- WINDOWS LAYER (2026-12-17): 4096 descriptors (was 1024), epoll of 4096 in one WSAPoll that really waits, getpeername, the
  O_NONBLOCK of a descriptor kept across fork, inheritable handles not duplicated twice. FORK: the child is made inside a
  kill-on-close job until it runs: a parent killed in the middle left it suspended for ever, holding ports and pipes (36 of 40
  tries; netctl_ok `test_a_fork_cut_in_the_middle_leaves_nothing`).
- PTY: macOS had none (the Darwin layer had no setsid, setuid, setgid, setgroups, TIOCSCTTY, TIOCSWINSZ; `pty_slave_mac`). The old note
  that a ConPTY gives the output only to a host without a console was wrong: the child took the standard handles of the host;
  STARTF_USESTDHANDLES with none (`pty_si`) cures it. `pty_spawn_as` without root: no shell, status 126 (it ran the shell as the caller).
- VALIDATION OF 76ae67ba: Acer 439 passed, 0 failed; Mac universe at 1047f0ac clean. Nothing has run on the Acer after it.
- TARGETS (request 160, 2026-12-17): `qasm3` compiles the program (`lqasm.src`, `lq_*`: each integer function is a reversible
  circuit `lume_f`; `lqs_*` simulates it; [T0901] when the recursion depth depends on an input; `LUME_QASM_BITS`).
  `ltgproof.src` (`tp_*` Fourier-Motzkin with a 2^30 range check, `ts_*` for `requires` at the call sites): a target leaves
  a contract check out only with a proof; before, samples were called "proven". Checked with the official openqasm3
  parser and a separate simulator (Mac, `~/lume-langs/qasm`).
- CONFINED BOX ON macOS: a granted folder (or JAVA_HOME) named by a symlink is resolved (`cf_linked`, fcntl F_GETPATH).
  The Mac test home `build/macos-native/home` needs the link `.m2` -> the real one (confined clojure finds its jars there).
- VALIDATION OF d351ce3f: Acer 439 passed, 0 failed, every chameleon extra with exit status 0.
- IN-PROCESS HOSTS (request 10, 2026-12-17): `clr.src` (.NET 8+ through hostfxr; the bridge assembly is PE/CLI bytes made
  in Lume) and `napi.src` (a Node addon written in Lume; loaded with `require`, never process.dlopen with a bare object).
  Tests: clr_ok (LUME_TEST_DOTNET = the root of a user-installed .NET), clr_win_ok, napi_ok (LUME_TEST_NAPI, LUME_TEST_RT_node).
  lasm writes shared libraries WITH imports on ELF and Mach-O (`asmso`, `asmmacho_so`: stubs after the code, GLOB_DAT /
  bind opcodes); PT_GNU_STACK in every dynamic ELF (headers are 288 / 232 bytes now: `cbias` must follow).
- LIBRARY MEMORY (request 15): `__lume_lib_init` leaves `__gc_off` = 2 (not 1: LUME_GC=off) and `gc_library()` turns the
  collector on; the export stub sets `__gc_stack_top` at the outermost call. C interface of a library: lcaas `@mode c-abi`
  (parse only), `scripts/cabi_header_selftest.src`. NEVER commit lmanual.src without building the driver: `{a, b}` in a
  row is an interpolation hole.
- WINDOWS FAULT HANDLER (`__win_veh`): it answers only for faults of its own image (`.Lws_base`). Before, a Lume DLL loaded by
  a Lume program took the program's lazy-memory faults for errors, and a division by zero inside the JVM or .NET ended
  the process. `-o X.dll` works from Linux too. sync_win64_layer moves rt_win64_layer to the end of
  runtime_core.lume: put the two lines back in their place (`%TEMP%\e2\splice.pl`) to keep the diff small.
- VALIDATION OF 1f294c2e (2026-12-16 night): Acer 439 passed, 0 failed, every chameleon extra with exit status 0.
- VALIDATION OF 0e7609ff (2026-12-16 evening): Acer 439 passed, 0 failed, and every chameleon extra clean; Mac 175 files,
  5039 tests, 0 failed. C:\Lume is at it; C:\Lume\previous holds db16c1c2 (runnable; `<prefix>/DELIVERY.txt` names the
  version).
- LEAST PERMISSIONS (request 146, 2026-12-16): `confine.src` (`cf_*`) runs any program in a box the system enforces and
  fails closed; lchameleon has `_confined` forms of run, call and session. Linux: Landlock ABI 3+ and seccomp (setsid /
  setpgid answer 0 and do nothing, so the group kill gets everyone); macOS: `sandbox-exec`, and the sweep finds who is
  still in the box by asking the kernel (`cf_sb_ask`, call 381) for a service name only that profile allows;
  Windows: an AppContainer in a job (`RICARD~1` style names must be made long; PowerShell needs the box as a drive;
  node needs --preserve-symlinks). The caller writes for a LIVE program only through `confine_give`: the box itself
  could hold a planted link. A user-folder runtime on Windows is refused with the icacls command. Windows network refusal
  was measured by hand (no test: a container never reaches loopback).
- PROCESS END (2026-12-16): the runtime and the code generator end with exit_group (231), never exit (60): with the JVM in
  the process `exit` ended only the main thread and the program hung. Test: cabi.src `test_exit_ends_foreign_threads`.
  The Acer battery printed "234 passed" for adapt_ok while it hung 20 minutes under `timeout`: LOOK AT THE EXIT STATUS
  of a test run, not only at the count (the script prints rc and HUNG now).
- CHAMELEON, SWIFT: it HAS run: `chameleon_run("swift", ..)` with Apple Swift 6.2.4 on the Mac (Xcode, /usr/bin/swift): Foundation,
  stdout, stderr and exit status 5 come back; test_every_installed_language_runs covers it there. `matlab` is an alias of
  Octave by the manual. F# and Octave ran on
  the Mac too (`~/lume-langs/dotnet`, `~/lume-langs/octave` from conda: it needs OCTAVE_HOME, else it walks the disk and
  crashes; `env5.sh` sets all). Acer: PostgreSQL 18 (apt, role root, database lumetest, unix socket) and
  `/root/lume-langs/duckdb`; Windows: `C:\lume-langs` (portable PostgreSQL, duckdb.dll, a Lume tree, `run_db.ps1`).
- VERIFY: 21 real modules on the Acer, `--jobs=1`: 408 s -> 141 s; 52 s of what is left is lchameleon.src running the
  installed languages. `certify` asks for the lean check (LUME_CHECK_LEAN in `lcert_certify`): same certificates.
- REQUEST LEDGER: `docs/47-request-ledger.md`, one numbered table of everything asked for (161 items, status per
  item). Update the status in the same commit that closes an item.
- TESTS ONCE PER RUN: ltest used to run every `fn test_` of the whole bundle, so `lume verify` ran a module's tests
  again for each file that imports it. The driver (`lts_*`) names the modules another file of the run covers
  (LUME_TEST_COVERED = a file of normalized paths; `@skip-tests` in the ltest request); library modules are always
  left out; a module covered by nobody keeps its tests. `lume test --own` = the file's own tests only. Keys:
  `lume-verify-v2`, `test-ok-v2`. `scripts/testonce_selftest.src`.
- CHECK PROCESSES: LUME_CHECK_PROCS 1 | 2 | 3 (`ld_check_procs`: by free memory, 360 / 240 MB per process).
- TWO STATES of the check by difference (`state`, `state.1`, `cs_dl_prev`): an edit taken back no longer spoils the
  next one. A body that goes on in the first column belongs to its function (`cs_dl_open_line`); `--timings` says
  "checks everything: <reason>" (`cs_dl_all`).
- TYPE ERRORS WITHOUT ANNOTATIONS (request 85): `tpl_*` in 06_typecheck, [T0604]. Places inside a function:
  `ld_locate_inside`. Coefficients up to 10^15 in lcaas / lcert (request 84).
- TARGETS: `print` of a text is [T0900] where the target prints integers only (`tg_text_ok`, ltarget). SEEN, NOT
  FIXED: the `qasm3` target writes one fixed circuit whatever the program is.
- RESERVED WORDS: the 21 of `kw_reserved` (01_lexer) and no other; every other word of the old list is a legal name.
- CHECK BY DIFFERENCE (request 82 item 1.3, 2026-12-16; it supersedes the "sliced check" notes below): lcaas `cs_dl_*`.
  The driver names a state file (LUME_CHECK_STATE, `ld_check_state`, plain `lume check` only; not --json / --full /
  build / certify) holding the last bundle the compiler PASSED and the proofs. Old and new text are cut at column 0;
  dirty = changed functions + all that reach them by words of their text; a change in any other declaration, or any
  doubt, = full check. Tables are ALWAYS built from the whole program; only the per-function passes take the
  filtered statements (`ochkstmts`, `tchkstmts`, `trf_gate_some`, `cz_prog_some`, `orscheck_some`, `nf_check_some`).
  Closures: `cs_dl_some2` keeps `__lambda_N` of the functions left in; its walk is `cs_kx_kids` (dfe_e does NOT know
  VarIn / OwnE / DeferE: never use it before lowering). ADDING A PER-FUNCTION CHECK to the compiler: if it depends on
  something other than the function and what it reaches, give it the whole program.
  Validate with `mem/_e203.sh REQ FROM TO` (seeded edits, KIND=0..14) against the full check: about 150 edits, 0
  different. Desk-size bundle (5.5 MB, 15134 declarations), lcaas on this PC: 33 s -> 12.5 s cold, 3.9 s after a leaf
  edit at a quiet moment; 4.0 .. 5.8 s over five runs under load (compare binaries alternated, `mem/_e222.sh A B`, never
  across hours). WINDOWS TIMES: Defender holds a NEW .exe 1 .. 13 s per launch, so the first checks after an install
  or a rebuild are slow and the phases do not add up; `lume.exe` and `lume_driver.exe` are the same bytes and differ.
  The driver keeps a tool's hash by path, size and mtime (`ld_tool_sha`): two launches less per command. `sm_ins`
  copies a leaf only for a name it holds; lcaas builds one function table when there is no grad and no hole. The whole command natively, synthetic 250 modules / 34501 declarations: 28-31 s -> about 9-10 s after an edit
  (read 0.4-1 s, lmod 2.1 s, lcaas 5.7-6.1 s), 1 s when nothing changed. THE < 5 s GOAL FOR THE WHOLE COMMAND IS NOT
  MET there: next cuts are lmod (1.4 s alone), the files written between the tools, parsing, the signature tables.
  Quadratics removed (lumec too): nested-if types, `tsx_look`, `tsiglookup` in tcoerce / tcollecti, `ps_fn_lrecs`,
  closure conversion's `nf_arity`; `sm_ins` no longer copies the entry at each level. Proof-cache key v2 (a callee's
  contract is in it) and the folder is named by the tools that wrote it.
  Old (739e64d9) against new (d9885f69) lumec on the Mac: 826 standalone sources x plain / map / debug, 0 different.
  SECOND PROCESS (`cs_fr_*`, `caas_front`): the driver names the request file (LUME_CHECK_REQ); for a lean check over
  400 KB lcaas starts itself as `@front FILE` for the compiler's own checks and takes its verdict at the end; no valid
  answer = the checks run in the one process. Whole command on Windows after an edit, synthetic: 11-13 s -> 8.2 s.
  LMOD (2026-12-16): 1.0 s -> 0.5 s on the synthetic program: the loops over the text test bytes (`idc_any`, ord_at)
  and the shared names are worked out once (`ns_shared`). Old and new agree on the 251 requests the driver sends for
  the repository's sources with `use` (mem/_e234.sh).
  PLACE OF AN ERROR: the per-function passes (`cs_dl_types`, `cs_dl_owns`) leave the function's name in span.file
  (`cs_pl_tag`, a tab in front) and `cs_pl_place` looks for the subject in that function's text only.
- UNIX DOMAIN SOCKETS are in netctl (see below).
- DRIVER TIME PER COMMAND (2026-12-16): `lc_sha256` / `fs_sha256_file` (fs_sha256_file.src) use `crypto_sha256_blocks`
  (the arithmetic one stays as `lc_sha256_ref`, the test compares them at every padding edge; run.sh expects 4
  tests there); `ld_join_nl` joins in pairs, `ld_contains_at` / `ld_line_end` read bytes. `check lcaas.src`:
  "modules read" 6.1 s -> 0.3 s on this PC. Real bundles on the Mac (driver, lcaas, grpc_ok) show a LINEAR check,
  ocheck first (6 s of 17 s for the driver): no other quadratic pass found.
  Mac at 5bb4f748: universe 170 files clean, 4981 tests, 0 failed; `lume check` of the 250-module program 12 s -> 6-7 s
  (driver 0.4 s, lmod 1.1 s, lcaas 4.7 s), peak 0.5 GB. It was 38 s at the start of the night.
- INCREMENTAL AT PARITY (Mac, 250 x 80, aeda40a1): plain 56 -> 43 s (lumec 18 s, lasm 23 s), incremental with nothing
  changed 68 -> 42 s (check 1 s cached, lmod 2 s, hash 2.8 s, link 8.8 s, lasm 25 s), cold about 72 s. What went:
  `lst_table` listed every line of the program (now `lst_lpos`, by position: the plain build gains too), the link
  scanned every fragment for runtime groups (now `has_f64` / `has_dec` / `has_crypto` in `@flags`, written at the
  module's compile), `ld_ilink_stream` / `ld_ihash_stream` / `ld_ins_stream` / `ld_unuse` were `piece + rest`. The dead
  line-based fragment parser is removed. WINDOWS DEFECT FIXED: the toolchain key of a fragment was the hash of
  `build/bin/lumec` without `.exe` (no such file: a constant), so a new compiler reused old fragments ("malformed
  module fragment flags" as soon as the format changed). To beat the plain build by much, lasm must stop
  assembling the whole program (object cache per module): NOT done. An incremental executable is 9 % larger (no
  dead-function elimination across modules).
  Mac universe at ac3588db: 170 files clean, 4981 tests, 0 failed.
- CONSTANT DIVISORS (request 80, item 3 of the code-speed list): 05_codegen `ldq_*` (`ldm_core` calls it for a
  literal 3 <= k < 2^31 that is not a power of two): |x| times M = ceil(2^(63+l) / k), high half shifted by l - 1,
  sign put back, remainder = x - q * k. Only `mulq %rcx`, `shrq`, two-operand `imulq`, push / pop: the seed
  assembler knows them (seed check and fixpoint pass; the compiler itself divides by such literals). M is built in
  16-bit pieces (`ldq_div`) and written as a signed number. Measured on this PC: 10 % on a loop of divisions only
  (this CPU divides fast). tests/runtime/divmod_const_ok.src 7/0 on Linux and Windows.
  Mac at 31b5283f: universe 171 files clean (the new test 7/0). The checksum kernel did NOT move there (192 ms, 5.2x
  clang; it was 4.9x): the division was not its cost. What is left in that kernel is the loop itself (values in
  stack slots, the tag checks around `buf_get` and `*`): the register-parameter work.
- THE REAL COST IN THE CHECKSUM KERNEL was `lsmallnum`: `lbin_arith` sent `/` and `%` inline only for a literal up to
  1000000, so `% 1000000007` was `call __rt_mod` in the fast loop. `ldm_lit` takes 2 .. 2^31 - 1. This PC: checksum
  99.5 -> 76.7 ms (3.5x -> 2.6x gcc). READ THE GENERATED CODE of a kernel before guessing (`lumec < f.src`, the
  function between its label and `.Lgen_NAME`): `ladd_imm` / `lsub_imm` still have the 1000000 limit.
- RECORD SPLIT DOWN A CHAIN: `rsr_prog` -> `rsr_iter(prog, cts, 4)`: the pass runs again on its result while it makes
  clones. Before, only the first function that received the literal was split (bk_rows), its clone rebuilt the
  record for the next (bk_row, bk_dot), and those stayed on the general path. This PC after it: fib 4.4x, sieve 2.1x,
  collatz 1.9x, list 0.8x, strings 2.1x, checksum 2.1x, matmul 12.7x gcc (8.4 ms). Fixpoint and seed check pass, every
  tool of both trees rebuilt with it, self-tests and gates pass; tests/runtime/record_chain_ok.src 6/0 with the
  split and with LUME_RSR=off, Linux and Windows.
  Mac at 4ef63da0: universe 172 files clean; against clang -O2 fib 3.1x, sieve 4.6x, list 0.5x, strings 2.5x,
  checksum 3.1x (was 5.2x), matmul 19.5x (15.3 ms; was 26.3x, 20.8 ms).
- MATMUL 19x -> 9x gcc on this PC (5.9 ms): `ifp_buse` knows `buf_get_u64le` (its buffer becomes a guarded B
  parameter) and `ifp_u64(lab, ism, isb)` leaves out the checks the guard made; `ltl_args` / `ltl_pops` skip an
  argument that is the parameter of its own position in a self tail call with more than 6 parameters (no measured
  gain: fewer instructions). What is left in that loop: every value lives in a stack slot and is tagged / untagged
  around each operation (about 40 instructions a turn; gcc vectorizes it). loop_many_params_ok 10/0.
  Mac at ee729bc4: universe 172 files clean; matmul 11.7 ms, 14.9x clang (26.3x at the start of the night).
- SELF TAIL CALL, UP TO 6 PARAMETERS (`ltl_slots` / `lcall_tail6`): when an argument is the parameter of its own
  position, the others are written into their slots and the jump goes to `.Lloop_NAME` (after the parameter store;
  `.Lgloop_NAME` in the general body of a specialized function). RULE FOUND: the specialized body and the general
  one must leave the same stack shape at every twin label, so the choice cannot depend on what only the fast body
  knows; an argument it cannot show small goes through `.Lreload_NAME` (registers loaded back, then the guard).
  loop_many_params_ok 14/0. This PC is too noisy to time it (fib, byte-identical, moved 50 -> 77 ms).
  Mac at 81c9ca2d: universe 172 files clean; sieve 65 ms, 4.1x clang (was 72 ms); fib 82 ms, 2.9x (was 90 ms).
- `lsmallnum` takes a literal up to 2^30 - 1 either way (2n and 2n + 1 fit imm32); `ifp_smbin` uses `ldm_lit` (the
  result of `x % 1000000007` is known small in the fast body). tests/runtime/imm_range_ok.src 5/0, in tests_all.
  Mac at 1ad9fce6: universe 173 files clean; sieve 61.6 ms (3.9x clang), checksum 106.5 ms (2.9x), fib 81 ms (2.8x).
- UNIX DOMAIN SOCKETS (owner request 2026-12-16): netctl.src `net_unix_listen` / `net_unix_connect` /
  `net_unix_connect_timeout` (`nc_un_*`). sockaddr_un in the Linux layout (family 1, path at 2), length path + 3
  (110 on Windows); the Darwin layer converts it as any sockaddr. Windows: the layer`s socket call refuses every
  family but 2 and 10, so `nc_un_wsock` calls ws2_32 `socket(1, 1, 0)` through 1010 / 1011 (after one internet
  socket, which starts Winsock) and wraps the handle with 1012 kind 5: no asm added. netctl_ok 28/0 Linux, Windows.
- BRANCH PADDING, OPT-IN (`LUME_BP=on`): lumec writes the label `.Llume_branch_pad` before `__lume_uf_begin`
  (`lbp_mark`, only with the table on), lasm `bpd_*` turns a jump / call / ret into `IJ(r, b, x)` and pads it off the
  32-byte boundaries (x = 6 for a compare followed by a jcc). Without the label the bytes are unchanged (bootstrap,
  lasm_gate). MEASURED ON THE MAC (i7-6820HQ): one loop alone ran 263 .. 360 ms by a shift of 0 .. 31 bytes, but
  bench_vs showed NO difference with the padding (matmul 11.9 .. 12.5 ms in the four BP x RP settings), and the
  14.8 ms of matmul with LUME_RP=on did NOT repeat: treat single bench runs there as +- 20 %. Size + 4 %.
  Mac at 8daffc8c (padding on by default then): universe 175 files clean. In the driver`s cache tag.
- `lume fix --imports` (request 82 item 4.5): lume_driver `lfx_*` + `ld_fix_entry`, row `fix` of the command table.
  A line is rewritten only when `lfx_islib` (root/compiler/stage1/NAME), not `lfx_found` (the four bases of
  `ld_find_module0`) and NAME is not the stem of any source under the roots (`lg_all`); the file is copied in whole
  pieces around the inserted `std/`. devloop_selftest case 10 (os_run_capture answers the WAIT STATUS on Linux:
  compare with `!= 0`, never `== 1`). docs/LUME_MANUAL_*.md ARE `lume manual [--pt] --export`: regenerate them
  after a change to the command table (the appendix lists every row).
- MATURITY LABELS (request 81 / 82 item 5.1, the commands): lume_driver `ld_mt_of(row)` (lists `ld_mt_stable`,
  `ld_mt_research`; handler `sentience` = research; the rest tested), shown by `ld_tusage`, `ld_tjson_row`,
  `ld_tab_reference`. 124 rows: 15 stable, 54 tested, 55 research. RULE: a command moves to stable only with a
  test that runs on the three systems. NOT labelled yet: the library modules and builtins (`lume manual ref` has a
  status per builtin and module already), the skill file. cli-parity was NOT run with the new `--help` line (Acer).
- LOOP PARAMETERS IN REGISTERS (request 82 item 2.2, first step): 05_codegen `lrp_*`, called by `ifp_fn2`. A text
  pass over the specialized body of a function with a jump back to its start: up to five parameter slots (the most
  loaded) are mirrored in %rbx / %r12 .. %r15; `movq -K(%rbp), %R` becomes a register move, `movq %R, -K(%rbp)` keeps
  the store and adds the move (the slot stays the truth for the general body, cold paths, the collector, the
  trace). Saved after the locals (`subq` of 16 / 32 / 48 more), put back before every `movq %rbp, %rsp` of both
  bodies. It bails out when the body names one of the five registers, touches a parameter slot in another form, or
  the general body jumps to a `Zq` label. `__lume_try_begin` is wrapped (`lrp_try`): the registers go to the try's
  row of `__rt_try_regs` (new bss, 17 rows of 40 bytes) and come back after the call whichever way it returns.
  `LUME_RP=off` (in the driver's cache tag). MEASURED ON THIS PC (noisy): collatz 115 -> 101 ms, checksum 66 -> 59,
  strings 15 -> 13.5 in one pair of runs, nothing in the other: the loads were cheap (store forwarding). What is
  left per turn is `movq %rbx, %rdi / movq %r14, %rsi / cmpq %rsi, %rdi`: operands must come straight from the
  registers (fold in `lrp_rw`, the cold stub of an add reloads %rdi / %rsi) -- NOT done. FIRST RUN AFTER A REBUILD
  on Windows: grpc_ok and winsys failed one test each, then passed 9 times (Defender holds new executables).
- TRACE AT THE TOP LEVEL (LumeDesk: `print pick([1, 2, 3], 7)` printed the message alone): with the table on, the top
  level sits at the end of the user code (`_start` = heap init + `jmp .Lmain_top`; `lst_wrap` / `lst_tail`), each
  statement has a label `.Lmain_p<pfx>_<k>` / `.Lmain_e..` (`lst_mlab`, in `lgen_analysis`) and a row named
  `<top level>`; a print takes the line of the k-th `print` at column 0 when the counts agree (`lst_plines`), inlined
  names come from `rxq_tnotes` (`#_k`, `#n`). rt_trace takes `fp == top` (the top frame IS the stack top). The
  build cache key now holds the hash of the bundle map (same text at another path reused the binary with the old
  file name). `scripts/trace_selftest.src` 8 cases, Linux and Windows. `--incremental`: a module-prefixed local label (`m_p_.Lloop_go`) is no row of the table
  (`lst_dotl`); OPEN there: no lines (the link has no source); the line is the function's, not the failing operation's (the AST has no positions).
- CLOSURE DISPATCHER (LumeDesk: 740 KB of `__closure_call_1/2/3`): 05_codegen `cdt_*`, first thing in
  `lgen_analysis` (after every check and after DFE cut the arms): `let __cid = __cl.__fn_id in let __cenv = __cl.__env
  in` a balanced tree of `<` with up to four `==` at a leaf. `rxq_stmt` no longer inlines into a dispatcher and a
  leaf call is `lsibcall` (`cdt_leafcall`; not under LUME_DEBUG). SEED TRAP: `fail` is a reserved word of the
  Stage-0 checker (as `as` was). 2000 lambdas: 714 KB -> 114 KB, 22.5 s -> 0.11 s. A jump table would be smaller
  still; it needs `.quad label` relocations in PE / Mach-O and the seed assembler: not done.
- "MODULES READ" (LumeDesk: 124 s through WSL, 10 s native) was `ld_find_in_base`: 15 eager `ld_srcpath2` lets (each
  a file probe = an `open`) per base, up to 5 bases per `use`, and `ld_mod_path` ran twice per import. Now
  `ld_fib_go` (lazy), `ld_rc_*` (name + folder -> path, for the run) and `ld_bs_*` (base -> which of the 14 places
  exist); the state rides in `sr = {seen, rc, bs}` through `ld_collect_mem_in`. A name with ".." keeps the plain
  search (`base/src/../x` exists on Windows and not on Linux when `base/src` is missing). The file read itself
  was already one read. Measure with `strace -f -c -e trace=open` (build/tmp_rd2, script mem/_e165.sh).
- `ifp_bset_lit`: buf_set of a literal 0..255 in a specialized body stores the byte without the value checks (sieve
  30 -> 27 ms here). The sieve loop still stores its 4 parameters and loads them back at every turn (a self tail call
  of up to 6 parameters jumps to the label that stores the registers): on the Mac that is most of its 5x.
  Mac at 60d2f18d: universe 172 files clean; sieve 72 ms, 4.7x clang (was 79 ms, 5.0x).
- LASM PROFILED (this PC, a 9.4 MB assembly, `lume run --profile compiler/stage1/lasm.src --strict FILE`; arguments after
  the source go to the program): 1.5 s, 557 MB peak, and the profile is FLAT (the first function, `sy_ins`, is 6 %;
  parse, layout and encode share the rest; GC 10 %). There is no hot spot left to cut: about 6 MB of assembly a second
  is what the design gives. Faster needs the object cache per module (a chunk encoded once into bytes + relocations
  + defined labels, and a link step for ELF / PE / Mach-O): a design of its own, NOT started.
- VALIDATION OF 01f38ea5 (the last code commit of the night): the whole universe on the Mac again, 170 files clean,
  4921 tests, 0 failed (it covers the one-pass macOS form, which every Mac program goes through); the incremental
  gate on Linux and on the Mac; the self-tests on Linux; C:\Lume installed at 1ac4c21d. The Acer never answered: NO
  439 battery on anything after 9dd66fd2.
- SCALE MEASUREMENT ON THE MAC (night into 2026-12-16; `build/macos-native/mac_big.sh M F` writes M modules of F
  functions and builds them plain, incremental cold, incremental warm; `mac_chk.sh` times the check). 250 x 80 =
  20 thousand functions, a 4.1 MB bundle, executable 16.7 MB:
  - plain build 71 s -> 56 s, peak 3.7 GB (lumec 21 s, lasm 31 s). The 11 s were `lw_darwin`: seven `lw_replace`
    passes over the whole assembly; now one pass over the lines (`lw_dl`), byte-identical output on 10 programs.
  - `lume check` 38 s -> 12 s, peak 0.5 GB: lcaas `rf_lookup` / `rf_tget` walked every statement per call site
    (28.5 s -> 0.5 s; `rf_fnmap`, `rf_tab_go` on `sm_*`). THE SAME SHAPE of defect may sit in other lcaas passes
    that the synthetic program does not exercise (no contracts, no laws, no closures): measure on a real bundle.
  - `--incremental`: never ended -> 98 s cold, 68 s warm. What it was: `lil_joinlines_end` (h + rest per line),
    the arithmetic SHA-256 over every fragment (3 times) and over every module's tree, `lpeep` at every link, the
    fragments parsed twice and split into 2 million lines, [C0001] when two modules share constructors (the
    `.lcomm __icm_*` lines rode inside the last table entry). Warm it is hash 3 s + link 16 s + lasm 34 s: IT DOES
    NOT BEAT THE PLAIN BUILD, and cannot while lasm assembles the whole program (an object cache per module in
    lasm is the next step). Left in the link: `lil_fsum` over 81 MB, seven `lil_has` scans per fragment (move them
    to the module's compile, into `@flags`).
- `--incremental` WAS BROKEN (found measuring its memory, night of 2026-12-15): (1) Windows: `lumec --link` never got
  `--win64`, the executable had no layer and died at start (0xC0000045); `lumec --link` takes `--win64` / `--darwin`
  now and the driver passes `ld_cflags_for`. (2) `ld_irw_apply` took lmod's rewritten text, which comes from the
  module FILE and still holds its `use` lines: [P0003]; it goes through `ld_istrip_text` now. (3) lmod `ns_rewrite`
  did not rename private names (`pv_mods`): [L0010]. `tests/cli/incremental_gate.src` is NOT in run.sh; three of
  its expectations were stale (an enum type no longer falls back: the fixture is an `effect` now; R0200 / R0202
  come located, without brackets). It needs `LUME_BIN_DIR=build/bin`.
- LATE EVENING (HEAD 6391be58, C:\Lume installed there): the Mac answered at 22:28 and is at 6391be58 (rebuilt:
  fixpoint, 26 tools). ON THE MAC, run for the first time: sysinfo 25/0 (`fs_mtime_ns`), the watch, selimport,
  devloop, binder, shadow, check_changed, locate and gc_headroom self-tests, the examples gate, loop_many_params 8/0,
  divmod_pow2 5/0, crypto_str / aes / p256, builtins_regress 62/0; bench_vs against clang -O2 (fib 3.3x, sieve 4.4x,
  list 0.7x, strings 2.7x, checksum 4.9x, matmul 25x; clang folds the collatz kernel away). The whole universe
  (`tall.sh`) on the Mac at 6391be58: 170 files, all clean, 4921 tests passed, 0 failed. The dead-function differential ran there too
  (`build/macos-native/mac_dfe.sh`, the 205 programs of progs_all.txt built with LUME_DCE on and off, build
  messages, output and exit status compared): 205 same, 0 different; 18.6 MB of executables with it, 42.0 MB without. The Acer is still
  unreachable. `lume run --profile` already printed GC runs and time; it prints the longest pause now (header word
  104 of `__prof_data`, `lpf_gcwrap`).
- PENDING AT THE END OF 2026-12-15 (HEAD 964e64ff, C:\Lume installed there; the two ~/.lume homes are at 2e6a0f6f and
  wait for the owner's `!` run of mem/_reinstall_homes2.sh): the Acer AND the Mac were unreachable all evening, so
  NO battery has run on anything after 9dd66fd2 (439/0): dead-function elimination, lean check, --watch, the
  power-of-two division. To run when the Acer answers: the battery on HEAD, then `%TEMP%\e2\acer_dfe.sh` (205 programs
  and the test files with LUME_DCE on / off), then `lume run scripts/bench_vs.src` (gcc, rustc, go). On the Mac:
  `fs_mtime_ns` / `--watch` were NOT run (the Darwin layer's stat answers st_mtim at +88 / +96, the call fs_size
  uses; read, not executed).
- THE SLICED CHECK BELOW DOES NOT PAY (worked through before building it, 2026-12-15 night): the slice must hold
  every function a dirty function REACHES, because types are inferred from bodies and the prover unfolds them. An
  edit in application code makes its callers dirty up to the entry function, and the entry function reaches the
  whole program: the slice is the bundle again. It only shrinks for an edit nothing above the test functions calls.
  What gives seconds is the other half: for a function that is neither changed nor dirty, keep its BODY out and
  give the checker what it learned last time (the inferred type scheme, the effect set, the contract, and for the
  prover the unfolded body or a refusal to unfold). That needs (1) lcaas to write these facts per function with the
  hash of the function and of everything it reaches, (2) a body-less declaration the passes accept (today a Sig
  goes with its Fn; there is none), (3) every pass taught what to do at such a declaration: ocheck, tcheck, the
  record-field pass, ownership, effects, name_flow, P35, the prover. It is a compiler project of weeks with a
  soundness argument per pass, not a driver change. Until then the fast paths are the ones delivered: the module
  alone first (`check --watch`), `check --changed`, the lean check, the oracle cache by bundle hash.
- CHECK IN SECONDS, THE FIRST DESIGN (superseded by the note above; the one large item left of requests 78 / 79): the check is linear (about 8 s
  per MB of bundle, no pass above 26 %), so only checking LESS helps. Per-module checking is unsound as the passes
  stand (HM types and the prover's unfolding read the bodies of other modules; `--incremental` builds check the whole
  bundle for that reason, `ld_inc_contract_gate`). Sound plan: keep, per entry, the hash of every top-level function
  of the last bundle that PASSED; changed = functions whose text differs or that name a removed function; dirty =
  changed plus every function that reaches one (word references, strings included: over-approximation); the slice
  = dirty + everything dirty reaches + every declaration that is not a function; functions outside the slice become
  blank lines (line numbers and the bundle map stay). A slice that fails is checked again in full before anything
  is reported; a function defined twice, a change in a non-function declaration, `comptime` / `splice` / `quote` in
  the bundle = full check. Open points: names the compiler calls by itself (decimal_add, seq_*, __lume_*), the
  diagnostics that depend on what is ABSENT (P35 coverage when a test stops calling a function), attribute and
  comment lines that belong to the next function, triple-quoted texts that hold lines starting with `fn`.
- CODE SPEED (request 80), measured with scripts/bench_vs.src on this PC against gcc -O2 (full scale): fib 3.7-5.7x,
  sieve 2.0-2.9x, collatz 4.1x -> 1.9x, list 1.1x, strings 2.7-3.3x, checksum 2.9-3.3x, matmul 20-23x.
  DONE: 05_codegen `ldm_core` / `ldm_pow2`: a literal power-of-two divisor (2^1..2^30) is shifts and a mask (only
  instruction forms the seed assembler already met: movq rax/rcx, sarq / salq $n %rax, andq $imm %rax, addq / subq
  with rcx). DONE AFTER (commit after 3901aaf4): `ifp_ok` takes up to 12 parameters. With more than 6 a self tail call writes
  the SLOTS and jumps past the parameter store, so `ifp_fn2` stores the parameters before the guard and the guard
  reads the slots (`ifp_src`); the first attempt read the registers and crashed crypto tests. `buf_get_u64le` is
  inline (`lbuf_u64`). matmul 15 -> 11 ms only: what is left is (2). WAS: (1) the integer fast path (`ifp_ok`) refuses a function with more than 6 parameters,
  and the record split (`__rsr_NAME`) turns `f(m, pa, pb, left, acc)` with m = {a, b, n} into 7: the whole loop
  then runs on addv / __rt_mul / __rt_cond calls (the matmul 20x); `ifp_elig` also refuses Field, Match and Str.
  (2) parameters live in stack slots (reloaded at every use). (3) a literal divisor that is not a power of two is
  still idivq (C multiplies by a reciprocal): the checksum kernel. The Acer was UNREACHABLE from 20:55 (Tailscale
  502): the battery started there on 383514a6 at 20:14 was not read, the DFE differential and the full-scale
  bench with rustc and go were not run.
- REQUEST 80, FIRST PIECES: text builder in text.src (`str_join`, `strb_new` / `strb_add` / `strb_len` / `strb_text`:
  a {buf, len} that doubles; `sb_*` is taken by lcert.src) and `scripts/bench_vs.src` (seven kernels in Lume, C,
  Rust, Go; the foreign sources are Lume strings GENERATED from files, one string per line, a lone `}` written
  single so W0006 stays quiet; `chameleon_run_flags` in lchameleon.src builds them with -O2 / opt-level=3).
  Small-scale run here (gcc only): results agree; lume/c fib 5.8x, sieve 2.6x, collatz 4.3x, list 0.8x, strings
  2.2x, checksum 2.7x, matmul 21x (buf_get_u64le is not inline). FULL SCALE NOT RUN YET (Acer: gcc rustc go).
  `check --watch` checks a written module alone first (`lw_first`).
- WATCH (request 78): `lume check|test|build|prove|certify|verify FILE --watch` (lume_driver `lw_*`, hooked in
  `ld_entry` before the handler): the command runs as a child, then the driver polls `fs_mtime_ns` (new in
  sysinfo.src: stat st_mtim on Linux / macOS through the Darwin layer, GetFileAttributesExW on Windows) of the
  files of `ld_collect_mem` every 300 ms; the list is made again before every run. `run` is NOT watched (a
  long-running program would need to be stopped). FOUND AND FIXED: 24 driver messages were written by opening
  `/dev/stderr` / `/dev/stdout` with fs_write_sync, which TRUNCATES a redirected file at every message; they go
  through `os_fd_write` / `ld_out` now, and so do the replies of lsafety_envelope, lqualify, lmcdc, lsmt, lstack,
  ltv, ltv_rt, lx509, lregistry and the quantum engine (commit after 5583b1a1); process_probe keeps its own. `scripts/watch_selftest.src` (5 cases, Linux and Windows).
- LEAN CHECK (request 78/79, check speed): `lume check` (no --json, no --full) asks lcaas `@mode check-lean`: the
  real compiler stops before code generation (`cs_front_steps` = the passes of lumec_expand + nf_late + lkonly_chk;
  K0007 was raised only inside lgen_analysis), no AST text, expansion, assembly or evaluation in the reply. Cache
  kind `oracle-lean-v1`. MEASURED: tls.src 9.6 s -> 6.7 s only. `--timings` now shows the phases of lcaas and of
  the compiler under it (`cs_tm`; the driver forwards the timing lines of a tool`s captured stderr, `ld_tm_fwd`),
  `LUME_TIMINGS=deep` takes ocheck apart. FINDING: the check is roughly LINEAR, about 8 s per MB of bundle, half of
  it in `ocheck` (ochkstmts 0.9 s of 3.4 s, lowering 0.3, tcheck runs TWICE when the program has a lambda). No
  quadratic left to cut: seconds on a 5.5 MB bundle needs the per-module analysis cache (interface hash), not done.
  lumec cannot call os_monotonic_ns (the seed-safe gate: it pulls the port I/O group).
- DEAD-FUNCTION ELIMINATION (request 79, smaller executable): 07_driver.src `dfe_*`, between `nf_late` and `lgen_src`
  in `lumec_compile`, only when LUME_DCE=on (the driver sets it around the lumec call in `ld_compile_assembly0`;
  `LUME_DCE=off` in the user's environment keeps every function; cache tag `_dfe1`). Roots: Print / ExprS, every Fn
  with an OSig whose freef > 0 or fromp != "", every `__` function that is not `__lambda_` / `__fnval_` /
  `__closure_call_`. References: Var, Call, a Str of 96 characters or less, a Rec with `__fn_id` (the closure where
  it is created). Dispatchers are not walked and their arms are cut to the live closures (`dfe_disp_arms`). A Sig
  goes with its Fn (lstmt_sig takes the NEXT Fn by position). `lumec` alone (run.sh, bootstrap, `--module`,
  `--raw`) is unchanged. lfmt 4.74 MB -> 478 KB. The tools of both trees are built with it.
- SELECTIVE IMPORT (request 78): `use m (a, b)` / `use m as x (a, b)` in lmod (`sel_line`, `extractsel`, the record field
  `sel`, `sel_vis` in `ns_to` and `dup_visible`, `sel_check` = [R0208] for an unlisted name written unqualified or a
  listed name the module does not define). The driver already cut the module word at `(` (`ld_delim`). The holes of
  a text ARE looked at since 2026-12-16 (`sel_sw`, and `dup_use_str` for W0003; 11 cases in the self-test). `scripts/selimport_selftest.src` (8 cases, Linux and Windows),
  examples/diagnostics/R0208_unlisted_import, examples_gate 72 diagnostics. Bundles of 30 sources unchanged.
- BUNDLING SPEED + W0003 PLACES (night; the dev measured 125 s of "modules joined" in `lume check` of LumeDesk):
  - lmod: `pv_go` / `pv_str` / `pv_id` copy a line in whole pieces (`st.k` = start of the piece not yet copied) and
    look names up by first character (`pv_bk`); `ns_lines` reads a line once against the set of shared names,
    aliases and segments (`ns_pre`, off when a name is not one plain word); `cx.um` = the module's plain imports,
    listed once. Synthetic 250 modules / 14 MB: lmod 9.3 s -> 4.2 s (private names 10.7 -> 0.9 s); bundles
    byte-identical on 31 sources. The dev's 125 s was NOT reproduced here (2-10 s on three synthetic shapes): the
    per-step and per-module lines of `--timings` (`lm_ph`, `lm_tm`, LUME_TIMINGS) are what will show it on his tree.
  - `[W0003]` lists `defined at <module>.src:<line>` for each owner and `used at ... (sees a and b)`.
  - Battery on 05e926ee (Acer): 437/2, both expectations: F4 (`f4_core.src` now holds the interpolated text, fmt
    keeps a text as written) and M1 (28 of 28 proven and kernel_verified true since request 75's kernel pass).
  - TRAP: an outer `timeout N lume_driver build` kills the driver and leaves lumec running: use
    `--build-timeout-ms`. Heavy measurements belong on the Acer.
- LUMEDESK REQUESTS 77-79 (evening; owner: no battery wait, regenerate, commit, install):
  - Driver: `ld_use_fix` (R0200 fix-it from the real library, also the JSON `fixit` / `fix`; name_flow's `net_`
    prefix guess removed), `ld_brace_warn` ([W0006], hooked BEFORE the build cache and in check; files under
    compiler/stage1 and stdlib are not scanned), `lume exports` / `explain` / `manual ai` (`ld_ex_*`, `ld_xp_*`,
    `ld_ai_*`; a library module = a .src of compiler/stage1 with no top-level `print`, not *_ok / *_gate),
    `lume test --changed` (`lt_*`, cache kind `testok`), `--timings` (`ld_tm*`; the flag is dropped by
    `ld_args_from` / `ld_args_raw`).
  - lfmt: `lf_strinterp` keeps the raw text. Sweep of 796 repository sources: 0 not idempotent, 58 refused (NOT
    looked at yet). 06_typecheck: `trf_scalar` (T2101 on a literal / operator result), `tchkfield_of` (T0001 names
    the callee). lcaas: `rf_scalar`, int accepted where bool is declared (`cs_chk_ret3`). `lume` script: refuses
    the Stage-0 fallback on MINGW / MSYS / CYGWIN.
  - `scripts/devloop_selftest.src` (8 cases). NOT reproduced: request 77 (undefined function accepted by build)
    and request 60 (fmt needing 2-3 passes): the developer's minimal repro is needed.
  - `lume build --report` (`ld_rp_*`, commit after bdeb35c5): the driver appends a mark and two addresses to the
    assembly, finds the mark in the built file and reads `__lume_fntab`; no cache when it is on. FIRST FINDING:
    lfmt carries all of lumec.src (2.37 MB of 2.5 MB of functions): there is NO dead-function elimination; that is
    the cut for LumeDesk's 21 MB. `--timings` does not print the lmod phase of a build yet.
  - OPEN from 78 / 79: selective import `use m (a, b)`, `--watch` / server mode, per-module incremental check and
    build, `lume build --report` (size per module), dead code / test functions in the binary (not measured),
    lumec / lasm memory. A lex error inside a module IS located (measured); the one seen without a place was the
    driver building itself (lmanual.src), not reproduced in a small case. `check` printed JSON escapes raw and cut a
    message at its first quote (`ld_jsv_text`, commit after 05e926ee).
- EASY ITEMS OF THE 61-ITEM LIST (owner: "resolva os mais faceis"; the Acer was offline, so NO 438 battery yet):
  - 17, capitalized binders: `fn f(Total)`, `fn(Acc, v) => ..`, `let Sum = ..`, `let (Left, r) = ..` compiled and
    stopped at run time ("no match arm"). Now [P0002] where written (01_lexer `cap_check`, in `checknames`,
    `parselet`, `parsevar`; `let Cons(h, t) = xs` stays). `Cons(H, t) => H` silently took the next arm: new [R0206]
    (name_flow `nf_capuse`: the arm body walks with the mark `#H` in scope; only when one is met the program is
    walked again to see whether anything outside builds the name; a declared variant is never suspect).
  - 19, clash with a runtime routine: measured 925 of 1350 global runtime labels accepted as a user function name
    (rt_*, rta_*, rtc_*, ep_*, es, buf_get, _start ...). Which collide depends on the runtime groups the program
    links, so the driver turns lasm's [L0010] on a name the bundle defines into a located [R0201]
    (`ld_link_clash`). `lume check` does not link, so it still says nothing for these.
  - 24, column after a qualified call: the bundle drops the alias; `ld_true_col` finds the word again in the line of
    the file (same occurrence from the left, also under the name before `__module`). Used by the three places that
    print file:line:col (`ld_site_text`, `ld_locate_lcaas`, `ld_locate_lex`).
  - 27, logical shift right: new module `bits.src` (`use std/bits`): `bits_shr_u`, `bits_rotl` / `bits_rotr`,
    `bits_shr_u32`, `bits_rotl32` / `bits_rotr32`. A library on the bit_ builtins, not a new builtin.
  - 22 / 23 (commit 4eefca6c): no `buf_addr(<call>)` left inline in pty / tun / netctl / keychain / process / cocoa;
    lmod's priv rename stops at `#`. 25: `lume run --profile` already prints per-function self ms / calls / allocs.
  - Tests: `scripts/binder_selftest.src` (9 cases through `lume build`; LUME_BIN names the driver), bits.src 6/0,
    examples_gate with R0206. Old compiler (the home's) against the new one on 810 standalone sources: 808 identical,
    the 2 others are the R0206 example and nat_mutual.lume (already failing, new message); the parser alone over
    the 320 sources with `use`: no capitalized binder anywhere in the repository.
  - 36, GC limit by the environment: `LUME_GC_HEADROOM=<bytes>[K|M|G]` (rt_fail.src `__rt_env_cap` reads it into
    `__gc_step`; rt_gc.src `__gc_sweep` never sets the next limit further than that past the live bytes). The first
    limit (8 MiB) is now stored by `__rt_env_cap` too, not by the asm of `__gc_init` (one asm line removed). The
    floor was already 8 MiB, under the 15 MB target. Measured: peak 8.7 MB -> 392 KB with 64K (1500 collections
    instead of 14, 68 -> 147 ms). `scripts/gc_headroom_selftest.src` (an output named `.exe` is a WINDOWS program
    on every system: the self-test names it by system; os_run_capture answers the wait status on Linux).
  - ltv_rt FIXED (it failed closed on every program since 313f5754, 2026-11-21, when the integer helpers became
    Lume: `lume tv`, `tv-rt`, `mcdc --exec`, `safety-envelope` with ltv, `tv-rt-gate`; none of them is in run.sh).
    The symbolic model now follows calls and tail jumps between runtime routines, %rbp frames, case splits on a
    word known modulo 2^64, the sign-xor and divide-back overflow tests, the `__rt_die3` trap stubs. Nothing
    relaxed: 18 of 18 helpers verified (was 3), named arithmetic facts W1 / P1 / M1 and CPU fact X10 in the report.
    tv_rt_gate at stride 1: 3524 mutants, 2026 behaviour-changing, all rejected, 0 unsound acceptances; 33 wrong
    variants rejected. `__rt_idiv` / `__rt_imod` are DEAD asm in runtime_core (nothing calls them since rt_divi):
    still verified, out of `rg_reached()`; removing them is a runtime cut to do with rebuild_core.py.
    ltv executes `.p2align K` as the NOP padding it is. cli-parity 8 -> 1.
  - ltv and the small-call inliner (commit after e0238e58): `lume tv` rejected every function calling a small
    function (`AST (+ (f_k7) x) vs x86-64 (+ 7 x)`), so `smt-cert-gate` failed. ltv now retries a rejected
    function with callees UNFOLDED on both sides (the callee's own source body: `tv_den_user`, `tv_call_user2`,
    `tv_uf_*`; the inliner's table is only a hint; a callee the code still calls must itself validate). Report
    fields `callees_unfolded`, `callees_unfolded_at_calls`; certificates hold the unfolded terms. ltv 92/0,
    smt-cert-gate ok, cli-parity 0 MISMATCHES (was 38 two days of work ago). The gate needs
    `build/bin/lsmt.bundled.src` and `smt_cert_gate.bundled.src`, which only `lume build` leaves (not _tb.sh).
  - FOUND, NOT FIXED: `lume tv-gate` fails at once (ltv has no model for codegen's inline `x / k`, `x % k` with a
    literal k: `sarq, cqto, idivq`, "instruction outside the validated set: cqto"), so ltv's own mutation gate has
    not run on the unfolding; `lume mcdc --exec` on a program whose inlined callee calls ctfail ("the interpreter
    predicts a contract trap, the real binary exits 3 and prints low"). Neither is in run.sh or cli-parity.
  - `lume safety-envelope --split-run` answered the usage text for a complete command line: `ld_args_from` drops
    the build option `--manifest <m>`, which is an option of the vote too (`ld_args_raw`).
  - 28, forced exits: the stack trace names inlined functions, `at middle (f.src:2) [inlined here: inner]`
    (05_codegen `rxq_in` answers the names it inlined in `nl`; `rxq_notes` only under LUME_SRC_MAP; the table has a
    second string after each name; rt_trace `rtt_entry`). run.sh has the case: THE BATTERY IS NOW 439.
  - `fs_path_exists` answered 0 for a path that exists and cannot be opened; `fs_mkdir_private` could not take
    such a directory back (rt_fs.src `__rt_fs_kind`: the layer's 1006 on Windows, stat on Linux). Consequence
    found and fixed: chameleon's PATH search met `WindowsApps\python3.exe` (an app execution alias: exists, cannot
    be read) before the real Python; `cham_which_in` wants a readable file on Windows. Any other code that read
    "exists" as "can be opened" has the same exposure. `C:/pagefile.sys` (sharing violation) still answers 0.
  - 12, `lume adapt <ecosystem>` / `lume chameleon`: no invented `bound_symbol` (the text's or ""), `bound_from`,
    `ecosystems_verified` counted from the checks, each flag is its check, `toolchain` found on this machine.
  - 16, gRPC compressed messages: `grpc_call_gzip` / `grpc_call_many_gzip` send every request message in gzip
    (`grpc-encoding: gzip`); every call sends `grpc-accept-encoding: identity,gzip,deflate` and opens compressed
    answers (`grpc_split_enc`, deflate.src `gunzip_max` / `zlib_decompress_max`, 64 MiB per message =
    `grpc_max_message()`). A message that does not open (no encoding named, an unknown one, broken bytes, past the
    limit) is status 13 of that call and the connection goes on. grpc_ok.src against Node (gzip, deflate, mixed,
    the four refusals, an 80 MiB bomb). grpcb.in has no gzip installed (answers status 12): the public test
    accepts that.
  - 43, `pty_spawn_as` on Windows started the shell as the CALLING user (SYSTEM in a service) when asked for
    another one. It refuses now (`ok` 0, no process; `pty_run_as` opens no pty), as `pty_spawn_as_session` /
    `pty_run_as_session` do on Linux (that one leaked an open pty). 42 (`fs_is_private` on a SYSTEM +
    Administrators file) was already fixed in the layer (`.Lws_fip_wk`): measured 1 on a `fs_write_service` file
    and directory, 0 on a plain file; winsys.src has the test now.
  - 28 (one of its five): `lume check --changed [<file|dir>...] [--json]` checks every source whose BUNDLE is not
    the one that last passed (driver `lg_*`, one child `lume check FILE --if-changed` per source; the oracle cache
    of `ld_check` already keyed a passing check by the bundle hash). An edit in a module rechecks the files that
    use it and nothing else; a failing file is never remembered; names starting with a dot, build, lume_modules
    and node_modules are not entered. `scripts/check_changed_selftest.src` (6 cases, Linux and Windows).
  - 18, a function named like a builtin (`fn read`, `fn flush`, `fn count`): done in lmod, not in the compiler. A
    name of the builtins table with a runtime label is a shared name with one owner (`ns_groups`), always written
    `name__module` (`ns_target`, the entry too); a module that is not the owner gets it only through a DIRECT `use`
    (`ns_to`), every other module keeps the builtin. `lm_builtin` (lmod.src) and `ld_builtin` (lume_driver.src: a
    file without `use` goes to lmod only when it defines such a function) are WRITTEN BY THE BUILTINS GATE
    (`@mode gen`, tests/harness/builtins_sync.src which = lm / ld; the check mode reports a hand edit). lmod now
    rewrites the words inside the holes of a string (`ns_str`, the compiler's own hole rule copied from 02_parser
    isvalidhole): shared names in `"{f(x)}"` were left alone before. `lumec` alone still answers [R0201] for
    `fn count` (run.sh and the ownership gate rely on it). The R0201 example and the driver_gate case now use
    `__rt_count`. `scripts/shadow_selftest.src` (6 cases, builds and runs).
  - 22, the diagnostic: `buf_addr(f(...))` where `f` makes the buffer is [R0207] (name_flow `nf_bufarg` leaves the
    fact `bufq`; `nf_buffin` looks at the callee only then: buf_new / buf_from_str / buf_slice, or a function whose
    result is a buffer it made, through let / if / match and eight calls deep; a function answering a buffer it
    was given is accepted). Three tests wrote it and were rewritten (builtins_regress_ok, tests/runtime/
    builtin_edges_ok and enotdir_ok). binder_selftest has the case (10 cases now).

## State on 2026-12-14 (newest first)

- LUMEDESK REQUEST 76 (night; a physical FIDO2 key of the client used on the remote machine). Three pieces, no asm, no
  foreign library:
  - `lasm --pe`: an EXECUTABLE that has `.globl` symbols besides `_start` gets an export directory (`asmpe2`,
    `hasx`), so a program finds its own `pub extern "c" fn` with GetProcAddress(GetModuleHandleW(0), name): COM
    methods and other system callbacks are Lume code. A program without exports is byte-identical (old vs new).
  - `webauthn_plugin.src` (`use std/webauthn_plugin`): the Windows 11 plugin passkey authenticator. COM local
    server of `IPluginAuthenticator` in Lume (STA, the methods are exported Lume functions), each request relayed
    over a named pipe to the agent (`webauthn_plugin_serve` / `_next` / `_reply`), registration calls
    (`_register`, `_state`, `_remove`, `_op_public_key`, `_add_credential`), `webauthn_plugin_manifest(m)` (the
    package's AppxManifest.xml: COM server class + an execution alias, the way a program gets the identity that
    registering needs; Windows parsed the generated file on this PC and stopped only at the developer licence,
    0x80073CFF). `scripts/webauthn_plugin_selftest.src` is the end-to-end run for a real machine (build it, then
    `install <folder>` / `agent N` / `uninstall`): it packages itself, registers, and prints every request
    Windows sends, decoded as CBOR. It needs Developer Mode and a console session: NOT run past the licence check. Windows 72/0: the three-process test (plugin, a COM client in another process, the
    agent) carries make / get / cancel through real COM marshalling. Linux 72/0 (the Windows calls refuse).
  - `ctap.src` (`use std/ctap`): CTAP2 over USB HID for the client side (the plugin request carries the client data
    HASH, which the system dialog API does not accept): CTAPHID framing, a CBOR codec, PIN protocol one (ECDH P-256
    on the pk_* / pj_* field code of lcrypto_tls, AES-256-CBC with the inverse cipher written here), Linux hidraw
    and Windows hid.dll / setupapi. 34/0 on both; vectors: RFC 8949 A, FIPS 197 C.3, SP 800-38A F.2.5.
    A name starting with `ct_` makes its parameters secrets (C0009): the helpers are `fk_*`.
  - REAL REGISTRATION DONE ON THIS PC (21:20; the owner allowed Developer Mode, turned on through an elevated
    `reg add ... AppModelUnlock AllowDevelopmentWithoutDevLicense`): `wps.exe install` registered the package and
    `WebAuthNPluginAddAuthenticator` answered hr 0, state `disabled` until the user turns it on in Settings. The
    operation key Windows returns is its ECC public blob `ECS3` = ECDSA P-384 (104 bytes):
    `webauthn_plugin_verify(key, request, signature)` checks it through bcrypt.dll (raw r|s or DER, SHA-256 of the
    request; tested with keys Windows itself generates). So the Dell's 0x80090029 was the RDP session or build
    26300, not the manifest. STILL OPEN: a real request (the user must enable the authenticator and pick it in a
    dialog): the request offsets, the hash the signature covers, the CTAP command byte.
  - MEASURED, NOT SOLVED: `WebAuthNPluginAddAuthenticator` answers 0x80073D54 without package identity (this PC)
    and 0x80090029 NTE_NOT_SUPPORTED with identity on the Dell G3 (build 26300, an RDP session, loose registration
    in Developer Mode). Which of the three is the cause is unknown: it needs a packaged run in a CONSOLE session on
    24H2 / 25H2. NOT run: any physical key (no machine has one): `ctap_open` / `ctap_pin_token` / `ctap_request`
    against hardware, the struct offsets of the plugin request against a real Windows call, the operation
    signature check, whether the request bytes carry the CTAP command byte (`ctap_request` takes both).
  - Acer battery on 73f73d64: 436/2. The two were expectations, not defects: request 75's kernel pass now PROVES
    hbind, parsetypedecimal2, nia_cauchy_schwarz and arr_row_diff (certificates `checked:true`); run.sh updated.
    The Acer's language part: lchameleon 130/0 (go rustc javac node python there), langs_ok 166/0, adapt, lbind,
    lmorph, morph (fpc and hbmk2 outputs equal), cpython_ok 25/0, sqlite_ok 22/0, tls 181/0.

- macOS JOINED THE BRANCH (morning; the Mac answered at 04:31 after a night offline). The whole macOS target (item C:
  lumec --darwin, lasm --macho, the Darwin layer, the native driver, `use cocoa`, Swift shims, DWARF) lived in 12
  commits on the Mac's own clone, never pushed, based on 2026-12-07: merged here (e3698d19; 7 conflicts: lasm
  arguments, lume_driver, runtime_core, sysinfo, the manuals). The Mac's clone was fast-forwarded to the merge
  (`git push mac-build-host:lume HEAD:refs/heads/from-pc`, then `git merge --ff-only from-pc` there) and
  its native toolchain rebuilt (`build/macos-native/rebuild_mac.sh [quick]` ON THE MAC: fixpoint, 26 tools, ~8 min;
  `t1.sh` / `t2.sh <test files>` run tests with an isolated HOME). Keep the Mac awake: `caffeinate -ims -t 28800 &`.
  - CHAMELEON ON macOS, all run on the Mac: `use std/cabi` is the C ABI door there too (cabi 14/0). A system library
    is one dyld's shared cache holds (`_dyld_shared_cache_contains_path`, the files are not on disk) or a root-owned
    file; `libc.so.6` / `libm.so.6` open libSystem; the pinned copy is a file in a private 0700 folder (removed once loaded) opened through
    `/dev/fd/N` (no memfd there; measured: dyld loads it); libffi is `/usr/lib/libffi.dylib` (`## @link libffi.so.8`
    maps to it). The isolated door trusts a root-owned runtime in root-owned folders as on Linux, sessions work
    (the Darwin layer gained socketpair, call 53), `/usr/bin/java` without a JDK is "not installed"
    (`/usr/libexec/java_home`). `cmem` reads and writes through a pipe of the process (the kernel's checked copy:
    EFAULT instead of a crash). Callbacks: the entry-lock owner is `%gs:0` there (07_driver `lw_darwin_tls`).
    Mac results: lchameleon 124/0, tests/chameleon/langs 159/0 (C calls Lume back, doubles, four threads), cmem
    58/0, cocoa 18/0. 10 isolated languages are installed on that Mac.
  - The Darwin layer's working file is `build/macos-native/darwin_layer.s` (git-ignored, on the Mac AND here);
    `build/macos-native/sync_darwin_layer.src <root>` regenerates `rt_darwin_layer()` (round trip checked: identical).
    The seed assembler builds the layer too: no xmm / x87 outside the block the seed bridge cuts.
  - GO SESSION, JULIA BRIDGE + SESSION, DUCKDB (owner allowed Go 1.27.5, Julia 1.10.10 and libduckdb 2.0.1 in
    `~/lume-langs/` ON THE MAC, a user folder: not root-owned, so they run under contract). Tests name them with
    `LUME_TEST_RT_go=~/lume-langs/go/bin/go LUME_TEST_RT_julia=~/lume-langs/julia/bin/julia
    LUME_TEST_DUCKDB_LIB=~/lume-langs/duckdb/libduckdb.dylib` (lchameleon `cham_t_have` / `cham_t_pin`). Mac:
    lchameleon 128/0, duckdb_ok 17/0, cabi 14/0. `chameleon_session_open_go(names)` compiles the named functions
    into one program (Go has no lookup by name); Julia has no JSON library, its bridge reads and writes it.
    macOS door fix: the kernel refuses the code signature of a signed library whose file is ALREADY UNLINKED
    ("code signature invalid", libduckdb): the pinned copy now lives in a private folder until dyld has loaded it.
    NOT run: the Go session on Windows and Linux (no Go there; the Acer has it), DuckDB on Linux / Windows.
    postgres.src stays uncommitted (no server anywhere).
  - POSTGRESQL, BUN, DART, RACKET (afternoon; owner allowed them in `~/lume-langs/` ON THE MAC): PostgreSQL 17.6
    (EDB binaries zip in `~/lume-langs/pg`, data in `pgdata`, a private server on a unix socket only:
    `~/lume-langs/pg5.sh` starts it, socket folder `~/lume-langs/pgsock`, port 54329, user lume, trust).
    `postgres.src` / `postgres_ok.src` are now verified and committed: Mac 23/0 with
    `LUME_TEST_POSTGRES="host=<pgsock> port=54329 dbname=postgres user=lume"`,
    `LUME_TEST_POSTGRES_LIB=<pg>/pgsql/lib/libpq.5.dylib`, `LUME_TEST_POSTGRES_DEPS=$(bash ~/lume-langs/deps5.sh)`.
    libpq needs its neighbours (`@loader_path/../lib/libssl.3.dylib` ...), which a single pinned copy cannot find:
    new `cabi_open_pinned_set(pins)` (`cabi_pin(path, sha)`; dependencies first, the library last). Linux loads
    them one by one (ld.so matches the loaded SONAMEs; test: copies of libssl + libcrypto, no file named libcrypto
    mapped), macOS puts every hashed copy in one private folder `<d>/lib/` (dyld does NOT reuse a pre-loaded
    pinned copy: measured). bun 1.4.5, dart 3.14.3, racket 8.15 run through the pinned door
    (`LUME_TEST_RT_bun=~/lume-langs/bun/bun-darwin-x64/bun`, `..._dart=~/lume-langs/dart/dart-sdk/bin/dart`,
    `..._racket=~/lume-langs/racket/racket/bin/racket`; new test
    `test_every_language_named_by_the_environment_runs`). Windows has the set too:
    `chameleon_c_open_pinned_set(pins)` with `chameleon_pin` (the loader answers imports with the pinned modules
    already loaded; test on this PC with another program's libssl-3-x64 + libcrypto-3-x64: alone refused, the set
    loads), and both doors carry `open_pinned_set`. NOT run: PostgreSQL on Linux / Windows (no libpq / server
    there), fsharp octave matlab swift.
  - KOTLIN, SCALA, GROOVY, CLOJURE (evening; owner allowed a JDK and the four in `~/lume-langs/` ON THE MAC): Temurin
    21 (`jdk/jdk-21.0.13.1+2/Contents/Home`), kotlinc 2.5.0, scala 3.10.1, groovy 6.0.1, clojure tools 1.12.8
    (installed by hand into `clojure/inst`; its first run fetches the Clojure jars into ~/.m2). `~/lume-langs/env5.sh`
    exports every LUME_TEST_* name plus JAVA_HOME / PATH; with it lchameleon is 130/0 on the Mac (the four run
    through the pinned door). A JDK in a user folder is refused by `chameleon_call` (not root-owned) and enters by
    `chameleon_call_pinned`: test_isolated_java_when_installed now takes whichever the machine has. The whole
    universe on the Mac at 02c6f191: 167 files clean.
- LUMEDESK REQUEST 75 (check never ends on large modules; certify fails a file for an imported module's law):
  - `lume check src/app/client_app.src` was stuck in ONE law (`sha3_out_bounded`): the size estimate of a
    certificate term (`cs_cw_e`) counted a `match` as written, but the cleaner reduces a match whose scrutinee is a
    constructor and inlines the calls of the arm (a fold over a literal table unrolls). `cs_cw_arms` now charges
    every arm both ways. Measured: never ended (30 min) -> lcaas ends; `check` 143 s on the scratch copy (90 s of
    it the driver's bundling on /mnt/c). 10 of 110 repository sources with contracts used to pass 240 s in certify.
  - A contract or law the prover leaves open goes to the kernel (`lk_prove_term` on the certificate term) before it
    is reported `runtime_checked` (`cs_kp_all`): the kernel already proved a `let` whose value is an `if` and the
    range of `bit_and(x, mask)` over a non-linear x; lcaas gave up first. Old vs new lcaas, `certify` on 110
    sources: 0 obligations lost, 24 files gained proofs, 5 more are kernel_verified.
  - `lume verify`: a file whose unproven obligations all belong to imported modules passes certify and the line
    says `[not proven in imported modules: ...]` (`lv_cert_imported`); a FAIL line leads with the file's own
    obligation. `lume certify` of one file is unchanged (the certificate covers the bundle).
  - lcaas ends with its parent on Linux (PR_SET_PDEATHSIG): a killed driver left lcaas running for hours.
  - Tests: compiler/stage1/prover_kernel_ok.src. WSL here has no pgrep / pkill: use ps + awk.
  - THE WHOLE TEST UNIVERSE RAN ON THE MAC (the 165 files of mem/tests_all.txt, `build/macos-native/tall.sh`, results
    in `build/macos-native/ta_m/`): 163 clean at first, now all. What it found: `use sysinfo` had no macOS side for
    `mem_info`, `uptime_secs`, `cpu_times`, `process_names` and the `index` of `net_interfaces` (now sysctl, and for
    the CPU counters a Mach message: the layer's new call 1019 = mach_msg2, because XNU kills a process that uses the
    old mach_msg trap; Mach trap numbers from 0x1000000 pass through the layer unchanged); getpgid (Linux 121) was
    not mapped, so `os_kill_tree` never killed the group. lasm has no `pushq $imm`: push a zeroed register.
  - `thismodule.name` (lmod `ns_self_als`): a module that defines a name one of its imports defines too could not
    follow W0003's own fix-it for its own function (it became a method call, R0202). Only for shared names, never
    when the module binds a local of the module's name. tests/namespaces/namespaces_ok.src was failing on every
    system since the W0003-is-an-error change (it is not in the 438 battery). Old vs new lmod: 19 programs, same
    binaries.
  - Found on the way, every system: `lume run` / `lume test` left LUME_SRC_MAP in the program's environment (a
    program that calls lumec got the stack-trace table: trust_root_gate / runtime_sync_gate failed when RUN and passed
    when built); the `embed("` path rewrite copied the source one character at a time (the driver's own build: 45 s
    of driver CPU on the Mac, now none).
- LARGE PROGRAMS BUILD (LumeDesk request 74: `lume build` of LumeDesk 0.4.1 — 252 modules, a 5.5 MB bundle, 18.9
  thousand functions — never finished and died with "heap cap exceeded" at 8, 12 and 18 GB). Measured on this PC with
  the developer's exact command: **98-103 s, exit 0** (lmod ~25 s, lumec 44 s / 2.9 GB peak, lasm 18 s / 4.1 GB peak);
  with the developer's real mistake left in, 29 s and `src/app/node_app.src:552:30: ... [T2101]`. What was wrong:
  - a true type error (T2101) was hidden: the driver located compile errors by running lcaas over the whole bundle
    (minutes, gigabytes). It now finds the line in the bundle text and maps it through the bundle map.
  - lmod's `splitlines_dc` dropped a blank line when its halving cut fell right after one (every later line number of
    the module was one too small). `splitlines_left` in lmod.src and ltest.src; test in lmod.src.
  - the compiler was quadratic in the number of functions: assoc lists walked at every call (HM environment,
    `tilookup`, `trf_lookup`/`trf_tget`, `vfnlookup`, `nf_arity`, `tsiglookup`, `kreach`, `rxq_find`, `rsr_tfind`). New
    persistent string map `sm_*` in 06_typecheck.src (a binary trie over an arithmetic hash: no bit operations, the
    seed compiles it). `if ... else if` chains are generated by collecting the pieces and joining once (`lif_go`).
  - the stack-trace table (`__lume_fntab`, only with LUME_SRC_MAP, which the driver always sets) grew one text row by
    row and searched the declarations linearly: 4 of the 5 minutes, and the memory that passed every cap. `lst_index`
    / `lst_pick` + one join; the debugger table (`ldbg_rows`) the same way.
  - lasm's symbol table was 256 buckets of lists (a million labels: 4000 comparisons per reference, every pair of a
    bucket compared for duplicates): 9+ minutes for the 93 MB assembly. Now a trie (`sy_*`), 22 s; the PE image is
    written section by section instead of as one list of every byte; the parsed lines die before the back end runs.
  - the collector grows a large heap in smaller steps: next collection at 3x the live bytes under 512 MiB, from there
    live + 768 MiB + live/2 (rt_gc.src `__gc_sweep`).
  - the driver names the tool that reached LUME_HEAP_CAP and its peak memory (`ld_cap_note`).
  Validation: old vs new compiler on 802 standalone sources, three modes (plain, LUME_SRC_MAP, LUME_DEBUG): same
  assembly, messages and exit status; the LumeDesk assembly with the table is byte-identical old vs new (96,056,755
  bytes); old vs new lasm identical on 7 programs (ELF, PE, DLL) and on the LumeDesk .exe; seed_safe_gate, the frozen
  seed compiles lumec.src and its output equals the native one (also with the table); bootstrap fixpoint; all tools of
  both trees rebuilt; C:\Lume installed (48 tools). `scripts/locate_selftest.src` (LUME_BIN names the driver on
  Windows). NOT done: the 438 battery (Acer offline all night), the two ~/.lume homes (owner's `!` run).
- TRAPS paid for tonight: (1) profile the compiler WITH `LUME_SRC_MAP` set, as the driver runs it: all my first
  profiles missed the table generator. (2) An OOM kill inside WSL poisons the VM's `init.scope` cgroup: every session
  then dies 90 s after the distro starts (`Wsl/Service/E_UNEXPECTED`); only `wsl --shutdown` clears it. Every heavy WSL
  run gets `LUME_HEAP_CAP`, a finite `ulimit -s` and `systemd-run --scope -p MemoryMax=...` (mem/_guard.sh,
  _diffc.sh). (3) A `|` inside an argument of `wsl -- grep ...` from Git Bash is a pipe on the other side: script file.
- CALLBACKS, second half of the night (commits a5819173, a3d79e38, cc2cac5a; C:\Lume installed, 48 tools):
  - `pub extern "c" fn` takes `f64` (C double) and `f32` (C float) parameters and results, mixed with integers
    (05_codegen `lffi_export_stub_fp`; the Win64 wrapper reorders by position from the `.Lfpsig_NAME__sig_<i|d..>`
    label the generator writes before the stub: 07_driver `lw_fpsig` / `lw_wargs`).
  - C may call a Lume library from any thread: every exported function takes a re-entrant lock (`lffi_x_enter` /
    `lffi_x_leave`, owner = %fs:0 / TEB). Four C threads at once crashed before. On Windows the waiter calls `Sleep`
    directly (`lw_xwait`): the Win64 layer is NOT re-entrant between threads (three of four threads hung in
    `__win_syscall` nanosleep while the lock holder was inside the layer).
  - lasm: `movq %fs:N / %gs:N, %r64`, `cvtss2sd`, `cvtsd2ss`; lasm_gate has 26 families (its stale `nop` negative
    case made the gate fail since the alignment work: fixed).
  - `LUME_HEAP_CAP=6GB` is accepted (rt_fail.src `rtm_end`); cpython.src / cabi.src tests bind buffers before the
    argument list. The other `buf_addr(<call>)` sites are direct `sys_call` arguments (nothing allocates in between).
  - Tests: tests/chameleon/langs Linux 159/0, Windows 146/0 (twice); lchameleon 124/0 both; cabi 14/0; differential
    old vs new compiler 799 same / 3 different (the 3 sources with exports); seed gate, seed check, fixpoint.
  - A Lume LIBRARY never collects (runtime_core "library" note: the host may hold its pointers): 2000 callbacks that
    each build a 1000-element list keep 50 MB. Documented in the manual; a collection at the outermost exit would free
    what the host still points at, so it needs an explicit design (pins), not a switch.
  - BLOCKED, nothing to run them on: the Acer (offline since 12-13); no machine has go (but the Acer), julia,
    PostgreSQL or libduckdb. So still open: the 438 battery, Go session, Julia bridge, PostgreSQL / DuckDB
    verification, the never-run languages. (The macOS door: done, see above.)
- Chameleon on Windows (commit 98a59231): `bash.exe` in System32 / WindowsApps is the launcher of the Linux subsystem;
  it now gets the script as `/mnt/<drive>/...` (`cham_script_arg`). From PowerShell `test_every_installed_language_runs`
  failed for bash; lchameleon.src is 124/0 on Windows and Linux.
- Still open from this work: lasm still peaks at 4.1 GB on that assembly (the parsed items); `vfnlookup` list callers
  in veval (the prover); the check/verify side (lcaas) was not measured on the large bundle; lmod's priv rename also
  rewrites words inside `#` comments; the column of an error in a qualified call is the bundle's column.

## State on 2026-12-13 (newest first)

- gRPC CLIENT IN LUME (new module `grpc.src`, `use std/grpc`; no asm, no foreign library): HTTP/2 client (RFC 9113:
  HPACK with the Huffman code generated from RFC 7541's table, CONTINUATION, flow control both ways, one request at a
  time per connection), gRPC framing (`grpc_open`, `grpc_call`, `grpc_call_many`, `grpc_close`: unary, client streaming,
  server streaming) and the Protocol Buffers wire format (`pb_*`). `tls.src` gained ALPN (`tls_open_alpn`,
  `tls_upgrade_alpn`; the handshake fails unless the server names the protocol) and `tlspki.src` certificates issued to
  an ADDRESS (iPAddress names, field `ips`; a host written as an address is never matched against a dNSName and gets no
  SNI). Tests `grpc_ok.src`: RFC 7541 Appendix C, the protobuf specification's bytes, Node's `http2` server (h2c and
  TLS, 1.5 MiB each way, 20000-byte metadata) and, with LUME_TEST_NET=1, www.google.com (HTTP/2) and grpcb.in (a real
  gRPC service). Linux and Windows: 194/0. The test root/key inside grpc_ok.src are throwaway (nothing trusts them).
  NOT there: bidirectional streaming (interleaved send/receive), a gRPC server.

## State on 2026-12-12 (newest first)

- CHAMELEON DELIVERY (owner /goal: everything real, nothing simulated; commits 658b0f1a .. dc9f1e62, C:\Lume installed
  at dc9f1e62; the two ~/.lume homes wait for the owner's `!` run of mem/_reinstall_homes2.sh):
  - C ABI door (cabi.src on Linux, chameleon_door() on Windows): variadic calls (`.` in the signature), structs by
    value (`{..}`), callbacks into Lume (a Lume library with `pub extern "c" fn`, built by chameleon_build("lume")),
    new module cmem.src (memory at an address). Pinned (SHA-256) or system-vouched libraries only.
  - Isolated door: 50 language names in chameleon_run; call bridges (chameleon_call) for python node javascript
    typescript dotnet java perl ruby php lua r go wasm; sessions (one runtime kept alive) for the same minus go.
    `lume chameleon` reports the machine's real doors under `doors` (chameleon_doors_json).
  - wasm: a module's exports and WASI programs (`_start`) through Node; a `lume build --target wasm32-wasi` program
    runs through the door (in the tests as 238 literal bytes).
  - dbf.src: a new memo file is written `.dbt` / `.fpt` in lower case (Harbour on Linux opens only that name).
  - The Acer has every compiler (cobc fpc gfortran gnat gobjc hbmk2 zig nim ldc2 deno ruby php lua tcl gawk guile sbcl
    ocaml R erlang elixir ghc go rustc javac node): `test_every_installed_language_runs` is the real proof there.
    Battery script: mem/acer_battery_bg.sh (`make test < /dev/null`: a qemu test reading the tty stopped the run).
  - WRITTEN, NOT VERIFIED, NOT COMMITTED: compiler/stage1/postgres.src (libpq) and duckdb.src (libduckdb C API) with
    postgres_ok.src / duckdb_ok.src. They compile and their refusal tests pass; no server or library was available
    (installing PostgreSQL / downloading libduckdb on the Acer was not permitted in that session). Run with
    LUME_TEST_POSTGRES=<conninfo> and LUME_TEST_DUCKDB_LIB=<libduckdb.so> before committing and documenting them.
  - Still open: C ABI door on macOS (needs the Mach-O backend, item C), a julia call bridge (no julia on any
    machine), a session for go. (Done since: gRPC client 12-13; callbacks with doubles and from any thread 12-14.)
    Never run on any machine: julia bun swift kotlin scala groovy dart fsharp racket clojure octave matlab.
- LumeDesk requests 66-70 (all pure Lume over `ws_call` / COM vtables, no new asm, no runtime change):
  - 66 `win_window_list()` / `win_window_rect(hwnd)` (winsys.src): GetTopWindow/GetWindow walk (no callback), DWM
    extended frame bounds, cloaked windows count as not visible. Checked live (290 windows, own window found).
  - 67 new module `audio.src` (`use std/audio`): WASAPI shared mode with AUTOCONVERTPCM, 16-bit interleaved PCM;
    `audio_capture_open("loopback"|"mic", rate, ch)`, `audio_capture_read` (non-blocking, a carry area in the handle
    buffer), `audio_capture_read_wait`, `audio_play_open/write/queued/close`, `audio_set_mute` / `audio_get_mute`.
    Checked live: a tone played by Lume is heard back by the loopback stream (LUME_TEST_AUDIO=1), 6 channels, mic, mute
    flip. Loopback delivers nothing while nothing plays and is independent of the device mute. Linux: absent.
  - 68 `xinput_get_state(i)` / `xinput_set_vibration` (winsys.src). No controller on this PC: only the "not
    connected" path ran. A VIRTUAL controller needs a third-party bus driver (ViGEmBus) = a chameleon exception the
    OWNER must approve; not done.
  - 69 `win_overlay_open/draw/draw_premultiplied/move/close` (winsys.src): WS_EX_LAYERED|TRANSPARENT|TOPMOST|NOACTIVATE
    + UpdateLayeredWindow; straight alpha is premultiplied in Lume (a transparent pixel costs one read). Checked live:
    opaque and half-alpha pixels read back from the screen, WindowFromPoint is not the overlay, focus kept.
  - 70 `win_hello_status/available/verify` (winsys.src; WinRT UserConsentVerifier via RoGetActivationFactory, the
    interop interface and IAsyncInfo polling) and new module `webauthn.src` (`use std/webauthn`): client over
    webauthn.dll (`webauthn_make_credential`, `webauthn_get_assertion`) + the relying-party side in Lume on any system
    (`webauthn_verify_registration`, `webauthn_verify_assertion`, ES256 through lcs_p256_verify), tested with an
    authenticator simulated in Lume. NOT tested with a real prompt: this PC has no Hello device (status "no_device")
    and no security key; the struct offsets of WEBAUTHN_CREDENTIAL_ATTESTATION / WEBAUTHN_ASSERTION are from the SDK
    header, unconfirmed by a real result.
  - Still open from the hazard sweep: ~19 sites with `buf_addr(<call>(...))` inline (pty.src 7, winsys.src 6, ...).
- LumeDesk requests 64 and 65 (both pure Lume, no runtime change):
  - 64: `tun_nrpt_add_named(rule, suffix, servers)` / `tun_nrpt_del_named(rule)` / `tun_nrpt_get_named(rule)` in
    `tun.src`: one registry key `Lume-<rule>` per rule (rule = 1-64 letters, digits, `-`, `_`), servers separated by
    commas, spaces or semicolons and stored with `;`. `tun_nrpt_add` / `tun_nrpt_del` are the rule "MagicDNS"; deleting
    a rule that does not exist answers "". The live HKLM round trip (test_nrpt_two_rules_live) runs only with
    LUME_TEST_NRPT=1 in an elevated session: NOT run here (this session is not elevated).
  - 65: `inflate_buf_max` / `zlib_decompress_max` / `gunzip_max` / `gunzip_str_max` in `deflate.src`: the decoder stops
    with err "output larger than the limit" and its output buffer never passes max_out + 259 bytes. The limit rides in
    the literal/length table record (`ib_lim`) and is read only when the buffer has to grow, so the symbol loop is
    unchanged (4 MiB: 196 ms before, 190 ms after). `http.src` caps a gzip body at 512 MiB and `lpkgreg.src` a package
    at 256 MiB.
- Installer (commits ab4b0fb1, 85777f9f): a tool in use is renamed aside (`<name>.old-<pid>`), every install path fails
  closed, native_installer and amalgamate are in the installed set. `mem/update_install.ps1` checks every .exe by hash.
- Installs must equal the repository (owner: "não podemos ter diferenças"): `mem/_parity_check.sh` (read-only) compares
  the sources and tools of C:\Lume and the two WSL homes by content; `mem/_clean_homes.sh` removes leftovers and
  reinstalls (the owner runs the home scripts with `!`). 2026-12-11: 449 sources 0 differ, tools 46/46 and 45/45.

## State on 2026-12-11 (newest first)

- LumeDesk urgent winsys report (4 items), all in `winsys.src` (pure Lume over `ws_call`, no new asm):
  - Black window: every `win_window_draw` keeps the frame in a memory DC owned by the window (props LumeBackDC/Bmp/W/H)
    and registers it with the 1017 window procedure (new sub-op 4 in `win64_layer.s`), which stretches it over the
    client area on WM_ERASEBKGND; the class brush is dropped at the first frame. Measured old vs new: after an
    invalidation and after a resize the old window is 0,0,0, the new one keeps the frame (also in the new area).
  - Icon: `win_window_open` puts the exe's `--icon` in hIcon/hIconSm and sends WM_SETICON.
  - `clipboard_get_files()` / `clipboard_set_files(paths)` (CF_HDROP + Preferred DropEffect = copy), checked both ways
    against .NET with an accented path.
  - Wintun stall (LumeDesk): `buf_addr(<unnamed temporary>)` passed to `ws_callq` is collectable while ws_callq
    allocates (measured: 7 of 300000 GetProcAddress lookups answered 0; let-bound: 0 of 2000000). chameleon_c_sym binds
    the name; tun resolves the five packet functions once at open (`t.fns`); `tun_set_mtu` works on Windows
    (MIB_IPINTERFACE_ROW, NlMtu at 152). RULE: never write `buf_addr(f(...))` inline in a ws_call argument list.
    Not tested on a real adapter (no wintun.dll on this PC). Clipboard functions retry OpenClipboard for 0.5 s.
  - Stale Windows package: `build/windows-native/lumec|lasm` (the cross compilers of the Windows tree) were frozen at
    2026-12-09; `build_inst_win64.sh` now refreshes them from `build/bin`. Rebuild the WHOLE Windows tree after a gate.

## State on 2026-12-10 (newest first)

- LumeDesk scale report (226 files / 60k lines, 15.5 GB PC). Shipped two fixes (commits da7d2ec3 + 1c0aafbe, 438/0,
  C:\Lume installed, WSL homes pending the owner's `!` run of mem/_reinstall_homes2.sh):
  - `priv fn quote` gave P0002 alone but passed silently in the bundle — lmod renamed `priv fn <reserved>` and hid the
    error; `pv_name`/`pv_reserved` now keep reserved names out of the rename set so the bundle rejects them at the
    source file:line.
  - `verify` certify FAIL cut off the failing obligation (lv_tail fell back to the JSON end) — new `lv_cert_bad`
    (lume_driver.src) leads the FAIL line with the first non-proven obligation's name/status/term/counterexample.
- DIAGNOSIS — the memory/speed wall is SCALE, not a GC bug: `verify`/`check` re-bundle + re-analyze ALL imports per
  file; dozens of files importing session/mesh/QUIC repeat the work (~7 min/file, >20 GB; client_app blew a 4 GB cap
  and FAILED = LIVE memory, not garbage; even lcaas's own full build times out >30 min on the same O(n²)). A GC tweak
  does nothing. INTERIM delivered: `lume build --incremental` (per-module .frag + interface-sig cache v2, validated:
  correct binaries, reuses frags, lower peak) + `LUME_HEAP_CAP=4G` to `6G`. REAL FIX (next, big, focused): a per-module
  check/verify analysis cache by SHA-256, reused across files AND across check/test/prove/certify. See
  [[open-language-fixes]] #15.
- STILL OPEN from the same report: #4 col-0 line silently accepted (parser layout) — needs the dev's EXACT minimal
  repro (my reduction behaves differently; the fix is a regression-prone column-sensitive parser change — do not do it
  blind). UDP ::ffff Windows parity (win64_layer .Lws_sendto retry — intricate asm, dev has the ::ffff workaround).
  See [[open-language-fixes]] #14.

## State on 2026-12-09 (newest first)

- PROOF-CARRYING BINARIES (owner priority 0, "verify before execute") — slice 1 SHIPPED (driver-only; reuses the
  lcert `@check-source` kernel). `lume build --cert <src> [-o <bin>]` writes a self-contained `<bin>.lcert` (format
  `lume-pcb-v1`: binary sha256 + the certificate + the embedded bundled source, sentinel-delimited `@@LUME-PCB-CERT@@`
  / `@@LUME-PCB-SRC@@`). `lume verify-binary [--rebuild] <bin>` confirms the cert is bound to the binary's exact bytes
  AND the independent kernel re-binds every obligation to the embedded source. New fns in `lume_driver.src`
  (ld_emit_pcb / ld_verify_binary / ld_pcb_* / ld_strip_flag), command-table rows + build `--cert` flag, help in
  lcli.src + lmanual.src, design `docs/46-proof-carrying-binaries.md`, 100%-Lume self-test `scripts/pcb_selftest.src`
  (3/3: verifies; tamper fails; no-cert refused). "verified" = cert↔binary bytes + kernel re-derives source; and
  `lume verify-binary --rebuild` now recompiles the embedded source to the EXACT shipped bytes
  (`source_binary_match:true`) — the cert embeds the bundle source-map (`@@LUME-PCB-MAP@@`) which the rebuild restores
  via `LUME_SRC_MAP`, so the binary provably implements the proven source (caveat: same toolchain version). Installed
  on all targets (/root/.lume, C:\Users\Ricardo.Bueno\.lume, C:\Lume, win64 trees). See
  [[killer-feature-proof-carrying-binaries]].
- GENERAL-ADT STRUCTURAL INDUCTION (docs/45 P1, #1 prover depth) — prove AND independent certify now discharge `law`s
  by induction over ANY user `enum` (not just the built-in list). `lcaas.src`: the real parser already keeps variant
  field types as `ptys`; cs_townerize propagates them; cs_vind_adt builds one case per constructor with an IH per
  recursive field, emits `(induction-adt <case>...)`. `lcert.src`: sb_read now captures `type X = enum ...`; lk_prove_sx
  accepts `induction-adt`; sb_ind_adt re-derives it independently from the source enum decls → forgeries/false laws
  rejected (lcert self-test test_lcert_adt_false_law_rejected). Validated: Tree/Expr proven+certified ok:true, false
  laws runtime_checked+rejected, list induction intact, 32/0 lcert self-tests. Full 438 battery running as the gate;
  then commit (`lcaas.src`+`lcert.src`) + install. TRAP: lcaas `use lcert`s the kernel, so REBUILD lcaas after any
  lcert change or `certify` runs a stale embedded kernel. See [[general-adt-induction]].

## State on 2026-11-24 (newest first)

- Depth-hardening checklist written: `docs/45-depth-hardening.md` — the debt between what Lume claims and what it
  computes/proves today (the verified core is NOT in it). P1 prune/substantiate the overclaim (sovereign sentience,
  quantum, 1-bit LLM, self-evolution); P2 the 39 model-only + 10 mixed domains (named by audit index) → real
  computation vs a reference oracle; P3 perf debt (#24 bn_modexp 60x, hot builtins 1.5x, GC 64MiB floor, SIMD); P4
  macOS/Swift (= §10). Source: `build/windows-native/audit/domains_122_map.md:170`.
- macOS target (roadmap item C) is being UNBLOCKED: the owner is bringing a Mac onto Tailscale as the macOS
  build/validate host (the way `notacer` is the Acer host). Design plan written: `docs/44-macos-darwin-and-swift-
  interop.md`. Owner directive: **Lume must emit Swift-compilable output**, and once the Mac compiler exists
  everything must work perfectly (parity rule extended to the Mac target). The chameleon reaches Apple via the C ABI +
  Objective-C runtime (`objc_msgSend`), NOT Swift directly; Swift-only APIs go through a generated `@_cdecl`/`@objc`
  shim; `darwin_layer.s` is the irreducible Darwin ABI floor (same category as `win64_layer.s`). Needs `lasm --macho`
  + ad-hoc `codesign`. Awaiting the Mac's Tailscale hostname/ssh user to start.
- Branch `windows-native-toolchain` == `origin/main` == **9c583fa7** (pushed to both; push is automatic). The current
  package is installed on all four targets: Linux `/root/.lume`, `C:\Users\Ricardo.Bueno\.lume`, the Windows tool
  trees and `C:\Lume`. The frozen-seed battery is 438/0.
- LumeDesk developer features shipped (each 438/0, installed, pushed): #22 resolver (ambiguous `M.name(x)` is an
  error, not a silent method call), #13 (P35 fires only on the user package's public fns), #2 `os_fd_write(fd, s)`,
  #3 winsys clipboard/focus/drag-drop (via `ws_call`, no new asm), #5 `buf_get_u64le`/`buf_set_u64le`, #17
  (`lume verify` lists FAIL files first), #12 (an unqualified use of a name defined in two visible modules is now a
  compile error, keeping the `[W0003]` code). Still pending, none blocked: #16 udp multicast/broadcast and #4 sysinfo
  (small/medium), then the Win64-layer ones (#1 `fs_size`/`fs_is_dir`, #14, #15), and the big #24 `bn_modexp`
  (buffer-backed bignum rewrite). #23 needs the dev's exact repro.
- Windows<->Linux parity: DONE — 438 tests identical on both systems; measured performance Windows >= Linux
  (X25519 593 vs 733 us, buf 8 vs 10 ns, 1080p BGRA->I420 8.2 vs 9.3 ms, identical checksum). Report:
  `docs/43-performance-parity.md`.
- Runtime in Lume: the computational runtime is 100 % Lume; `runtime_core.lume` is ~203 lines. What remains is the
  intentional ABI floor (the `__gc_collect` thunk + `__gc_sweep_chunk`, `_start`, BSS decls) plus item 7, the Windows
  ABI layer `win64_layer.s` — a Lume rewrite of either is circular, not a backlog (see RUNTIME QUEUE item 7).
- `lmod` is a SEPARATE tool (`build/bin/lmod`), invoked by `lume_driver` at module resolution; a change to `lmod.src`
  needs `build/bin/lmod` rebuilt or the local smoke uses stale behaviour. `dev_rebuild_validate.sh` now rebuilds it.

## State on 2026-11-18 (newest first)

- RULE (owner, inviolable): the repository is 100 % Lume. 192 non-Lume helper files under build/windows-native
  (Perl, shell, PowerShell, Python) had been force-added and showed GitHub's language bar as "Perl 99%"; removed in
  cf37ed6 (kept on disk). Never `git add -f` under build/; check `git diff --cached --name-only` before each commit.
- CI repair round (main was a0c16d7, 7 of 17 jobs red): seed `.byte 0` -> `.asciz ""` (os_getenv of an unset
  variable), runtime split rt_lume_core / rt_lume_os (kernels get no fs code; rt_int moved to rt_text), the three
  gates get LUME_BIN_DIR=build/bin, runtime-refusal tests through `dyn(x: any)`, `any` accepted both ways
  (06_typecheck tcompat), lasm --shared section headers, hostio `env -C` and PATH lookup of bare names, fs_copy keeps
  the source mode, lcaas without `{r with}` (the Stage-0 checker on macOS has none), driver never fails silently.
- Performance for LumeDesk (repro38 follow-up): GC keeps freed chunks mapped and zeroed up to the collection limit
  (alloc 20 -> 8 ns, sys time 0.16 -> 0.02 s); field reads through an inline per-field cache (__ic_NAME, slow path
  __rt_recget_ic in rt_text.src). The 64 MiB minimum collection limit is still above the agent's 15 MB target.
  Next: SIMD (lasm packed encodings + --raw vector intrinsics), unboxed loops, --raw leaf mode with cold calls (2b).

- v1.2.0 published (release, main = branch 75e880f). The tag's workflows failed before publishing (assets intact):
  the seed could not parse a parameter named `as` (renamed in 05_codegen / lcrypto_tls; fresh-clone seed bootstrap
  verified in WSL) and release.yml checked "lume 1.1.0" (now the tag's version). Not pushed yet.
- LumeDesk repro37 (stages 9-10): winsys gained displays (Per-Monitor-V2), DXGI Desktop Duplication in Lume over COM
  vtables + GDI fallback, cursor shape, SendInput, key state, SendSAS, a viewer window without callbacks, and the
  WH_KEYBOARD_LL hook (the only asm: layer pseudo call 1016, a 64-event ring). 32 tests, Linux and Windows.
- LumeDesk repro38 (loop speed): buf_get/buf_set inline fast path and literal div/mod in 05_codegen (5x); colour
  conversion builtins buf_bgra_to_i420 / buf_i420_to_bgra in rt/rt_video.src (~10-15 ms per 1080p frame). NEXT for
  the 16 ms budget: SIMD (lasm packed-integer encodings + --raw vector intrinsics) and type-directed unboxed loops.
  Register locals for ordinary code were tried and reverted: see memory runtime-asm-clobbers-callee-saved.
- lume run / lume test scratch binaries are `.exe` on Windows (D3D kills extensionless images at exit).

## Runtime in Lume: state on 2026-11-16

- Lume sources of the runtime: `compiler/stage1/rt/*.src`, compiled by `lumec --raw` (freestanding words; intrinsics
  load8/32/64, store8/32/64, bit_*, sys_call, sym_addr("label"); any number of parameters/arguments (the 7th on go on
  the stack, never in leaf mode); operands are computed left to right as in ordinary Lume (since 2026-11-21); functions
  may span lines (`lume fmt` lays them out one `let` per line); gen_runtime refuses a name the runtime does not define). `gen_runtime.src` writes
  `runtime_lume.lume`: `rt_lume()` (rt_text, rt_fs: in every program) and `rt_lume_crypto()` (rt_x25519, rt_ed25519:
  only when a program names a crypto_ builtin, through rt_crypto/has_crypto).
- Migrated so far (asm removed from runtime_core): strlen, streq, __rt_nofield_text and 28 fs_*/os_*/io_* builtins;
  batch 5 (fs_*_private, os_keychain_*) is written in rt_fs.src, not yet cut from runtime_core. Left: about 385
  global labels (74 public builtins). Hot ones (buf_*, ord_at, slice, count, chr, addv...) wait for two --raw
  improvements: save only the registers a function uses, and inline mkint / __rt_uint.
- Cutting asm: NEVER by hand or by "next label" regexes (that once crossed fn boundaries and dropped three fn
  headers). Run `python build/windows-native/mem/rebuild_core.py build/windows-native/mem/rc_head.lume
  compiler/stage1/runtime_core.lume`: it rebuilds from the commit's file and cuts, inside each fn line, every routine
  rt/*.src defines (refresh rc_head.lume from `git show HEAD:...` after each commit).
- A routine whose Lume needs a primitive the installed lumec lacks: two bootstraps (strip it from rt/*.src, rebuild_core,
  gen_runtime, bootstrap; restore, rebuild_core, gen_runtime, bootstrap). A new builtin: add its row to
  compiler/stage1/builtins_table.src, run tests/harness/builtins_gate.src with `@mode gen` (rewrites the name_flow,
  06b_phase3 and lcaas lists), define, document and call it in builtins_regress_ok; rebuild lcaas and lcert too.
- RUNTIME QUEUE, executed in this order without skipping (owner: "nada fica pra depois"; tick each when committed):
  1. [x] rt_io.src (read, readall) cut from runtime_core (commit fc5b13d; Linux battery clean).
  2. [x] (fc5b13d + next commit) first five values in rbx/r12-r15; immediates/registers as direct operands; if on
     a comparison jumps straight to else; bit ops with immediates (ord_at draft 163 -> 108 instructions). Was:
     --raw register allocation: keep lets/params in registers (callee-saved r12-r15/rbx saved once), not
     rbp slots, so hot builtins are not slower than the asm (measure X25519 and a buf_set loop before/after).
  2b.[x] (2026-11-20: up to 3 calls in a leaf, tail calls as jumps, cold `__rt_*` branches laid out last, code
     aligned to 32 bytes) leaf mode done (no frame, params in their registers; X25519 800 -> 550 us). Left in 2b: a call on a
     cold path (mkint's boxed case, __rt_not_str) must not disqualify a leaf: spill around it. Was: --raw leaf routines: a function whose common path makes no call keeps its parameters in the incoming
     registers (rdi, rsi, rdx, r8, r9; the 4th moves off rcx) and needs no frame; calls only on cold paths
     (__rt_not_str, mkint's boxed case) spill around themselves. Target: ord_at/buf_get within 1.5x of the asm.
  3. [~] (done 2026-11-20: buf_*, ord, ord_at, at, chr, count, slice, slicen, toint, str, strni, utf8_chr, wch,
     wint, print_int, emit, flush, __rt_write_fd1; left: printval/showval and the rest of the list) hot builtins
     to Lume after (2) and (2b): buf_new/len/get/set/copy/slice/from_str/to_str, ord, ord_at, chr, count,
     at, slice, slicen, str, strni, toint, utf8_chr, emit/flush/wch/wstr/wint/print_int, printval/showval.
  4. [ ] --raw stack intrinsics (read/set %rsp/%rbp, jump) -> ctfail, __lume_try_begin/end/msg, __rt_die*.
  5. [x] --raw f64 intrinsics (fp_* on bits, x87_* on 16-byte slots) -> every f64_* builtin is def lume in
     rt/rt_f64.src (rt_lume_f64, has_f64). Done (was already done when this line said [ ]).
  5b.[x] (2026-11-21) arenas and heap counters: rt/rt_arena.src + rt/rt_mem.src (group rt_lume_mem, has_mem);
     the fault handler calls __rt_az_in(entry, az, page) in the argument registers.
  6. [~] the GC collector (__gc_*) is in rt/rt_gc.src (commit 1c767cc5); crypto_sha256_blocks/chacha20_xor/poly1305
     in rt/rt_crypto_blocks.src (commit 57e5cc64). LEFT: the value-model builtins (addv, cmpv*, eqv*, mkint/mkstr/
     mklist/mkarray, lidx/lset/recget) and the span-locked allocator fast path (__lume_alloc_a/__gc_pop/__gc_refill,
     ltv_rt-locked -- intentional asm), plus the 14-line __gc_collect ABI thunk + __gc_sweep_chunk (intentional asm:
     spills callee-saved roots + captures live %rsp, which a Lume fn cannot do for itself).
  7. [=] Windows layer win64_layer.s (6131 lines). INSPECTED 2026-11-23: this is the Windows ABI FLOOR, not deferred
     Lume logic -- __win_syscall (~1800, emulates the Linux syscalls sys_call maps to), __win_ffi_resolve (~3600, DLL
     resolution + Win64 calling-convention marshalling = the 1010/1011 generic call), __win_start (_start), __win_veh
     (exception handler), + data. Irreducible like the Linux _start / GC thunk / syscall boundary (writing it in Lume
     is circular). The Lume-expressible Windows surface is already Lume (winsys.src, net.src, ... over ws_call). Not a
     migration backlog; the Windows anchor. Leave as asm.
  STATE 2026-11-23: runtime_core.lume is 203 lines total; the computational runtime is Lume. What remains is
  intentional ABI-boundary asm (allocator, GC thunk) and item 7 (the Windows ABI layer).
  After each item: both batteries compared, commit, install /root/.lume, update C:\Lume.
- New crypto (lcrypto_tls): AES-128/256 + GCM, ECDSA P-256 (verify/sign RFC 6979), X25519 and Ed25519 point math in
  Lume runtime routines; tests crypto_{aes,p256,x25519,ed25519}_ok.src. Module fixes: lmod segment aliases, driver keeps
  the written name when a module gets a canonical name (tests/namespaces/same_seg_ok.src, rel/a/rel_ok.src).

## How to build and test

Everything lives in `build/windows-native/` (git-ignored; the sources there were added with `git add -f`).

- **NEVER run the battery on this PC** (owner, repeated 2026-11-22, 2026-11-28, 2026-12-12): the LumeDesk developer works
  here. The 438 battery runs on the Acer (`ssh notacer`, `/root/acer_battery_to.sh`; see the memory notes
  use-acer-not-this-pc and acer-build-helper). Commit and install what is ready without waiting for it; if the Acer is
  offline, say so and leave the battery pending. The script below is for the Acer, or for its build steps only.
- **One entry point for a validated change:** `wsl ... bash build/windows-native/mem/dev_rebuild_validate.sh`
  regenerates the runtime, bootstraps to the fixpoint, rebuilds lcaas/lcert/lume_driver, and runs the frozen-seed
  battery in an isolated clone; it prints `ok=438 fail=0` when the change is validated. Use it instead of
  re-assembling the steps.
- Layer source: `win64_layer.s`. `sync_win64_layer.src` turns it into `rt_win64_imports` / `rt_win64_layer` inside
  `compiler/stage1/runtime_core.lume`. Edit the `.s` (by hand or with a small perl script), never the generated text.
- `rebuild_all.sh` (run inside WSL): rebuilds `lumec` / `lasm`, the Windows test programs (`t/*.src` -> `t/*.exe`)
  and both tool trees: `inst/bin` (Windows `.exe`) and `instl/bin` (Linux). Then run `link_trees_linux.sh` and create
  the Windows junctions (`inst\compiler\stage1`, `inst\stdlib`) so `use` finds the modules, as an install does.
- Linux side: `mem/full_linux.sh` (tests + programs), `mem/mem_all_linux.sh` (memory battery).
- Windows side (PowerShell): `mem/run_windows.ps1` (memory battery), `mem/tests_windows.ps1 -List tests_all.txt -Out ta_w`,
  `mem/progs_windows.ps1`, `mem/osrun_windows.ps1`. Compare the result directories byte by byte.
- Never run the Linux and the Windows test runs at the same time on this checkout: tests use fixed-name probe files.

## Traps already paid for

- Call WSL from Git Bash as `MSYS_NO_PATHCONV=1 wsl -d Ubuntu -u root -- bash /mnt/l/lume/...script.sh`; an inline
  command with `$` is mangled. In WSL the drive needs `montar-l` (or `mount -t drvfs L: /mnt/l -o metadata`).
- After a reboot the Dev Drive is mounted by the scheduled task "Lume - montar Dev Drive"
  (`C:\DevDrive\montar_lume.ps1`); by hand: `Mount-DiskImage C:\DevDrive\lume.vhdx`.
- Text with backslashes: write it with a perl script and `chr(92)`, or with the editor tool; shell heredocs and perl
  `\h`, `\b` have corrupted sources here.
- `while read` loops that start a program reading stdin need `< /dev/null`.
- PowerShell variables are case-insensitive (`$P` and `$p` are one variable); `"$p.s"` is a property access.
- Defender on this machine holds every newly built `.exe` about 10 s per launch until its cloud lookup for that file
  succeeds (per file). It is not a Lume defect, exclusions cannot be set locally, and the Dev Drive does not change it.
  Do not rebuild probe executables needlessly, and take timings on cleared files or with `os_monotonic_ns`.
- `lume` on this machine from PowerShell is the released toolchain inside WSL, not the port; the port is
  `build\windows-native\inst\bin\lume.exe`.

## Progress 2026-11-13 late night (newest first)

- '+' never converts (T0604) in all code (tpl_* pass in 06_typecheck + runtime refusal in addv); closure dispatcher
  __closure_call_N gets no fixed type (seq_loop with str acc + any annotation); seq_loop_inv + lcaas loop proofs.
- lcert: range facts (bit_and with a constant mask, ct_eq), non-linear antecedents dropped, byte masks as low(a, m)
  variables: lcrypto_tls certifies 48/48. ltv_rt executes the f64/decimal hooks (.Lrt_anyf/.Lrt_anyd ...) it meets.
- codegen: bit_and/or/xor/shl/shr inline fast path for two small ints (3.5x); lcrypto_tls gained the string API
  lcs_* (SHA-256 12 MB/s, AEAD 13 MB/s, memory of the output only); crypto_str_ok.src.
- Memory is short on this machine: run builds and batteries in foreground batches (tb_*.lst, wb_*.lst, test parts),
  never one long background job while idle (the session reaper kills it).

## Progress 2026-11-13 night (newest first)

- LumeDesk developer's list, all on Linux (commit 39a9cbb + the f64 commit): seq.src (repetition without recursion),
  module namespaces (`use X as Y`, `X.NAME`, a name in two modules kept apart as NAME__module, ambiguity is an error
  with file:line:col), error locations everywhere (spans skip comments/strings now), fmt nested match, effect docs.
- f64: lasm encodes scalar SSE2 and x87 (lasm_gate family "float", 23 families byte-identical to GNU as); kind-17
  cells in runtime_core (rt_f64), hooks in addv/__rt_sub/__rt_mul/__rt_div/cmpv/eqv/str/showval. A program gets
  rt_f64 only when it calls an f64 builtin (has_f64), else rt_f64_stub: the seed `lume0 asm` (frozen C) assembles the
  stage-0 lcli and knows no xmm/x87. data_asmgen.lume (the seed's code generator) uses the stubs too.
- Decimals: print/str write 1.5, 0.10 (rt_dec, always, seed-safe); a decimal through a parameter/list/record goes to
  the sugar's __lume_dyn_* (decimal_add and friends) when the program has them (has_dec), else rt_dec_dyn_stub.
  `__lume_` names are runtime-reserved: compiler helpers must be listed in name_flow nf_comp_helper.
- Next: Linux battery (th_l_0x, ph_l_0x), then the Windows tree with all of it, Windows batteries, compare,
  update C:\Lume, commit; tell the owner the message for the LumeDesk developer.

## Progress 2026-11-13 evening (newest first)

- Both trees rebuilt complete after the low-memory stop (mem/inst_part.sh, batches; drop the WSL page cache between
  batches when memory is short: `echo 3 > /proc/sys/vm/drop_caches`). Run long batteries in the 6 parts
  (tests_part_0x, progs_part_0x) so each fits a 10-minute foreground call, then merge into ta_* / pr_*.
- Tests, full universe, new trees: Windows = Linux test by test (1773 passed, 15 failed on both; the 15 are the four
  precondition files, which pass 3/7/13/13 on both with precond_*.{sh,ps1}; sidecar 127 on both). Linux programs
  re-run (pr_l): 87 exit 0, 117 exit 3, 1 timeout (ledger_server). Windows programs re-run in progress (pr_w_0x).
- `lume run` on an @freestanding kernel: same message and exit 3 on both (commit 350b68c).
- The owner uses the native Windows toolchain installed in C:\Lume (native installer). After every tested step
  rebuilt into inst/bin run `mem/update_install.ps1` and tell him. Never touch C:\Users\Ricardo.Bueno\LUMEDESK. Owner
  authorization (2026-11-18): after a tested step, install with native_installer into /root/.lume (the LumeDesk
  developer's WSL toolchain) and C:\Users\Ricardo.Bueno\.lume; never write there by other means (tests run in a
  sandboxed home). The user PATH still resolves `lume` to the WSL release: change it only on his order.
- Told the owner: macOS targets are only the verified-core subset (write/exit syscalls); a LumeDesk for macOS needs a
  Darwin runtime layer like the Win64 one. He has not decided yet whether to add it to §9.
- Next: compare pr_w with pr_l, then the 30 gates (mem/gates_*.{sh,ps1}; six still call /bin/sh), then the 114 CLI
  commands, then §9 items 10 (Win32 GUI) and 11 (TLS over sockets) - the two the LumeDesk needs most.

## Progress 2026-11-13 afternoon (newest first; details in the commit messages and doc 42 §9)

- Done and committed: §9 items 2 (os_shm_map), 3 (native installer), 5 (epoll), 6 (io_uring), 7 (C FFI, Win64 ABI,
  --link, ld.so-style binding), self-kill of item 1; test runs isolated from the real home (HOME / USERPROFILE /
  LUME_WIN_HOME / LUME_SYSTEM_VAULT sandbox in every runner) after a test overwrote ~/.lume sanctuary files (restored
  from gen_4081); tests/registry/gate.src expectation fixed; precond runners (precond_*.{sh,ps1}).
- Coverage with the 11:31 trees: 111 test files identical on both systems (sidecar now 127 on both with the new
  driver); 205 programs identical except the two @freestanding kernels.
- Not committed yet: lume_driver.src `ld_is_freestanding` (lume run refuses a bare-metal kernel with a message on
  both systems) - needs the rebuild, then both batteries again.
- The rebuild of 12:13 was stopped by low memory: build/windows-native/lumec and lasm are new, inst/bin is a MIX of
  new and old tools, instl/bin is from 11:31. Run mem/rebuild_isolated.sh to completion before any battery.
- Next: rebuild, Linux then Windows batteries (tests, precond, programs), then gates (mem/gates_*.{sh,ps1};
  six gates still call /bin/sh), then the 114 CLI commands.

## State when this file was written (2026-11-13 ~10:00)

Done and tested on both systems: `lumec --win64`, `lasm --pe`, the Win64 layer (fd table, lazy memory, VEH, real
fork, Winsock, envp for children, uname, clocks), the new builtins, `hostio.src`, the 13 defects of the audits, the
memory battery (62/62 identical), a 24-file test sample and `net.src`.

Open in the current step, in order:

1. Full coverage. Linux is done on this checkout (`mem/ta_l`, `mem/pr_l`, 2026-11-13 ~10:20): 1769 passed, 16
   failed, 6 files not zero — `fs_path_exists_ok` and `fs_read_byte_ok` (paths relative to `bootstrap/lume0/tests`:
   run them from there, as `run.sh` does), `os_run_ok` and `process_ok` (need the probes built first; `os_run_ok` is
   13/13 on Linux with them), `examples/interop/sidecar/host.lume` (needs the example's C library built), and
   `tests/registry/gate.src` (`test_replace_once_does_not_duplicate_text` fails with the released toolchain too: an
   old defect, to fix). Programs: 88 exit 0, 114 exit 3 (mostly negative cases), 2 exit 127 and 1 timeout to look at.
   Next: the same on Windows (`tests_windows.ps1 -List tests_all.txt -Out ta_w`, `progs_windows.ps1`), compare with
   the Linux directories file by file, fix every difference, then set up the preconditions and run those files too.
2. `os_run_ok` on Windows: 11/13; the two failures give a probe 1 s and Defender holds it longer — reconfirm.
3. `lasm_gate` with the new `indirect` family (`call *%reg`, `jmp *%reg`), and the self-`kill` signal test.
4. Gates (~35) and the 114 CLI commands on Windows.
5. Then §9 of doc 42. For LumeDesk the items that matter most are epoll, real TLS over sockets and the Win32 GUI.
