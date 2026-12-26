# 42 — Native Windows toolchain

Status of each part: **shipped** (runs and is tested in CI), **planned** (not built yet).

## 1. The problem (historical context, pre-v1.2.0)

> **Historical note:** This section documents the pre-`v1.2.0` state that motivated the native Windows
> port. As of `v1.2.0`, Parts 1–5 are shipped: `lumec.exe`, `lasm.exe`, `lmod.exe`, `lume_driver.exe`,
> and the full toolchain run natively on Windows x64, and `lasm` emits ELF64, PE32+, and Mach-O.

Previously, the Windows release archive (`lume-<tag>-windows-x86_64.tar.gz`) shipped only the seed (`lume0.exe`), the
`x86_64-windows-pe` target and two sample executables. It does not ship the native toolchain
(`lume_driver`, `lumec`, `lasm`, `lmod`): those are x86-64 Linux ELF binaries. On Windows the shim
therefore routes every command to `scripts/lume_legacy.sh` and the seed, which:

- rejects Lume-Core `.src` constructs it does not know (`law`, multi-line contracts) in `check` and `test`;
- used to run `lfmt` through the seed interpreter and overwrite the file with its output, even when that
  output had dropped contracts, `law` and `+%` (data loss).

The seed itself is correct: it compiles `lumec.src` on Windows with output byte-identical to Linux. What is
missing is a native toolchain that runs on Windows.

Why the native toolchain is Linux-only: the hosted runtime (`compiler/stage1/runtime_core.lume`) and the
OS builtins emitted by `compiler/stage1/lume/05_codegen.src` are x86-64 code that calls the Linux kernel
directly (about 100 `syscall` sites: `mmap`/`mprotect`/`madvise` for the collector, `read`/`write`/`open`,
`getdents`, clocks, `fork`/`execve`/`pipe`/`wait4` for `os_run*`, `io_uring`, shared memory), and `lasm`
only wrote ELF.

## 2. Plan

| Part | Deliverable | Status |
| --- | --- | --- |
| 1 | Fail closed on seed-only hosts: `lume fmt` refuses `.src` and leaves the file untouched; release gate C on Windows; release notes and README state what each archive contains | **shipped** |
| 2 | `lasm --pe`: Windows x64 PE32+ console executables with a real import table | **shipped** |
| 3 | Win64 hosted runtime: collector on `VirtualAlloc`/`VirtualFree`, files, directories, argv, environment and clocks on `KERNEL32` | **shipped in `v1.2.0`** |
| 4 | Processes: `os_run*` on `CreateProcessW`/`CreatePipe`/`WaitForSingleObject` (timeouts, captured output, exit status); the driver stops depending on `/bin/sh` | **shipped in `v1.2.0`** |
| 5 | `lume_driver`, `lumec`, `lasm`, `lmod` built as `.exe`; the full suite runs on Windows; the Windows archive ships them and its gate runs the same checks as Linux (`check`, `test` with `law`, `prove`, `fmt` preserving the file) | **shipped in `v1.2.0`** |

Part 5 shipped in `v1.2.0` (native PE32+ toolchain built by Lume itself); the Intel macOS self-hosting toolchain is in-tree (§10).

## 3. Part 1 — fail closed (shipped)

- `scripts/lume_legacy.sh` `cmd_fmt`: on a host where the native toolchain cannot run, `.src` files are
  refused with exit 1 and the message `formatting .src needs the native toolchain (x86_64 Linux); this host
  only has the seed — file left unchanged`, in all three modes (in place, `--check`, `--stdout`). `.lume`
  files keep the whitespace formatter.
- Regression test: `tests/harness/claude_audit_gate.src` `cag_check_seed_path` runs the legacy dispatcher
  with `LUME_FORCE_SEED=1` on a `.src` with a contract, a `law` and `+%`, and fails if `fmt` or
  `fmt --check` exits 0 or the file changes. The previous dispatcher exits 0 and rewrites the file to
  `fn wrap_add(a: int, b: int) -> int = requires` / `law`, so the test fails on it.
- `.github/workflows/release.yml` Windows gate C: the installed archive must refuse `fmt` (three modes) and
  `test` on that `.src`, and leave it byte-identical.

## 4. Part 2 — `lasm --pe` (shipped)

`lasm --pe file.s > file.exe` writes the same item stream as the ELF paths as a PE32+ console executable.

Layout:

- Image base `0x400000`, no base relocations (`IMAGE_FILE_RELOCS_STRIPPED | EXECUTABLE_IMAGE |
  LARGE_ADDRESS_AWARE`, no `DYNAMIC_BASE`), so the loader maps the image at its preferred base and every
  absolute address lasm computes (`.quad label`) stays valid.
- Headers in the first 512 bytes: DOS header (`e_lfanew = 64`), `PE\0\0`, COFF header (machine `0x8664`,
  one section), PE32+ optional header (subsystem 3 = console, `NX_COMPAT | TERMINAL_SERVER_AWARE`, stack
  reserve 1 GiB / commit 1 MiB for the recursive compiler front end, import and IAT data directories).
- One section `.lume` at RVA `0x1000`, file offset `0x200`, read/write/execute: code, one 6-byte
  `jmp *IAT(%rip)` thunk per import, rodata (16-aligned), import directory (8-aligned: IDT, ILT, IAT,
  hint/name table, DLL names). `.bss` is the zero-filled tail (`VirtualSize > SizeOfRawData`).
- Entry point `_start`, entered with the Win64 ABI (`rsp = 8 mod 16`, arguments in `rcx`, `rdx`, `r8`,
  `r9`, 32-byte shadow space).

Imports reuse the directives of the dynamic ELF output:

```
    .need "KERNEL32.dll"            # declare a DLL
    .extern ExitProcess             # from the only declared DLL
    .need "ntdll.dll"
    .extern ntdll.dll!RtlComputeCrc32   # explicit DLL, required once two or more DLLs are declared
    ...
    call ExitProcess                # reaches the thunk (ExitProcess@plt works too)
```

Diagnostics (all `[L0001]`, nothing written): a bare `.extern` with several `.need`s, a DLL that is not
`.need`ed, a malformed `DLL!Sym`, an unresolved call target, `.kernel` input, debug directives.

The ELF output is unchanged byte for byte (the PE code is a separate path selected by `--pe`).

Tests:

- `tests/harness/lasm_gate.src` `la_pe` (Linux, `native-assembly` job): assembles two probes, checks the
  PE32+ header bytes, checks the five negative cases, and copies the probes to `build/windows-pe-probes/`.
- `.github/workflows/ci.yml` `windows-pe` job: downloads the probes and runs them on Windows.
  `pe_hello.exe` must print `hello from lasm` and exit 3 (a zeroed `.bss` word + 3); `pe_multi.exe` imports
  from `KERNEL32.dll` and `ntdll.dll`, reads its message through a `.quad` absolute address, and must print
  `123456789ab` and exit 38 (low byte of `RtlComputeCrc32(0, "123456789") = 0xCBF43926`).

Limits of part 2: lasm writes the container; the code that runs inside must already follow the Win64 ABI.
`lumec` output still uses the Linux runtime, so a Lume program does not become a working `.exe` until
part 3.

## 5. What the v1.1.0 qualification package covers on Windows

Sources read in full: `docs/certification/TOR_TOOL_OPERATIONAL_REQUIREMENTS.md`,
`docs/certification/QUALIFICATION_DOSSIER.md`, `docs/certification/RTM_TRACEABILITY_MATRIX.md`,
`docs/RELATORIO_AUDITORIA_E_CERTIFICACAO_CLAUDE_PT_BR.md`, `docs/41-safety-envelope-split-bundle.md`.

**The package does not cover Windows, and says so.** TOR section 1 states `Host / target: x86-64 Linux (ELF64,
static)` and "every other target is outside this package"; TOR section 3 states the operational environment as
"Linux on x86-64"; the dossier was generated on `Linux 6.18.33.2-microsoft-standard-WSL2 x86_64`. Every PASS in the
package is a Linux x86-64 result. None of it is false; none of it is a Windows result.

Requirement by requirement, what carries over to a native Windows host once parts 3 to 5 ship, and what needs its
own work (checked against the code, not only the documents):

| Requirement / gate | Carries over to Windows? | Why |
| --- | --- | --- |
| HLR-01 front end (LLR-LEX/PAR/TYP), HLR-02 prover and certificates (LLR-CON/PRV/CRT/CAAS/PCH), HLR-03 isolation (LLR-PUR/SEC/FFI) | Yes, same verdicts | Pure Lume computation on the source text; no OS call decides a verdict. Must still be re-run on the Windows binaries. |
| LLR-LTV-01 / LLR-LTV-02 / LLR-SEC-02/03 (`ltv`, `ltv_rt`) | Partly | They validate the x86-64 code and the 18 integer runtime helpers, which are the same instructions on Windows. The Win64 OS layer (part 3) is new trusted code that no validator covers. |
| LLR-ASM-01 (`lasm` vs GNU `as`) | Encodings yes; PE container is new | Instruction encodings are shared. The PE32+ writer (`lasm --pe`) is covered by the `la_pe` checks and the Windows run, not by the GNU `as` differential. |
| LLR-RTE-01 overflow and division by zero | Yes | `__rt_idiv` / `__rt_imod` test the divisor and the `INT64_MIN / -1` case before `idivq`; overflow uses `jo`. No signal is involved. |
| HLR-05 resource exhaustion: stack overflow | Yes (shipped) | Windows handles `EXCEPTION_STACK_OVERFLOW` / `EXCEPTION_ACCESS_VIOLATION` via `__win_veh` -> `__rt_on_segv` (restoring `PAGE_GUARD` on `try`-caught recovery, exiting 12 when uncaught or inside GC). |
| LLR-MEM-01 heap exhaustion | Yes (shipped) | `mmap` failure is a diagnosed stop; the Win64 layer returns `-ENOMEM` when `VirtualAlloc` fails. |
| LLR-CRY-02 OS entropy | Yes (shipped) | Windows reads OS entropy from `BCryptGenRandom` behind the same fd and SP 800-90B health checks. |
| LLR-BOOT-01 (`G-BOOT`, DDC) | To be re-established | stage 2 == stage 3 must be shown for the Windows-built compiler; the DDC of `G-AUDIT` uses `cc`/`clang`. |
| `G-DWARF-CACHE` (LLR-DBG-01) | CodeView/PDB shipped (`pdb.src`) | DWARF v4 is ELF/Mach-O; on Windows, `lume build -g` emits CodeView/PDB (`compiler/stage1/pdb.src`), while full `dwarf_cache_gate` equivalence remains tracked in §9. |
| `G-SOAK` | **No as written** | Fault injection uses `/proc/version`, read-only sysfs, uid 0 and 64 forked instances. Needs Windows equivalents. |
| `G-PFUZZ` | Yes (shipped) | Seeds from `/dev/urandom` go through `BCryptGenRandom`. |
| `G-SMT`, `G-LASM`, `G-MARCH`, `G-ENV` | Linux-hosted tools | `z3` at `/usr/bin/z3`, GNU `as`, `qemu-aarch64` / `qemu-riscv64` / `qemu-system-riscv32`, and voter commands run as `/bin/sh -c 'ulimit -s 8192; exec timeout 15 ...'` (doc 41 section 5). |
| HLR-07 safety envelope (LLR-ENV-01/02/03) | Yes | A split made on Windows has channel A as `channel_a_x86_64.exe` too, and the voter starts it without a shell (2026-12-24: `--split`, `--split-verify`, `--split-run` in `lume cli-parity`). |
| HLR-09 / HLR-10 synergy chain (`G-SYNERGY`, LLR-SYN-01) | Pending Windows qualification | Toolchain Part 5 shipped in `v1.2.0`; running `lume qualify` and the full signed synergy chain natively on Windows remains open (§9 #12). |
| Signing key custody | Host-specific | The key lives at `/root/.lume/keys/qualification_ed25519.seed`. |

Consequence: claiming the qualification evidence "100% for Windows" requires, after parts 3 to 5, running
`lume qualify` on a Windows host with Windows equivalents for the Linux-specific probes above (or listing each one
as excluded, by name, in the TOR), and generating a separate, signed Windows evidence package. Until then the
correct statement is the one the TOR already makes: qualified evidence exists for x86-64 Linux only.

## 6. Parity rule and checklist

Owner's rule (2026-11-12): the Windows package must match the Linux one exactly: no missing function, no missing
process, no different performance. Where Windows has no equivalent, one is built; nothing is moved out of scope.

| Area (Linux implementation) | Windows equivalent | Status |
| --- | --- | --- |
| Hosted runtime syscalls (files, dirs, memory, clocks, exit, argv/envp) | `__win_syscall` on KERNEL32 | shipped in the working tree (part 3) |
| Frozen-arena paging and stack-overflow stop (SIGSEGV + sigaltstack) | vectored exception handler -> `__rt_on_segv` | shipped and verified (§6.1): frozen pages come back on first touch, also under `LUME_ARENA_COLD` + `LUME_GC_STRESS`; stack overflow prints the same message, exit 12 |
| Division faults (SIGFPE backstop) | VEH -> `__rt_on_fpe` | shipped |
| OS entropy (`/dev/urandom`) | `BCryptGenRandom` behind the same fd | shipped |
| Power management | opt out of EcoQoS power throttling at start-up (console processes are otherwise clocked down) | shipped |
| Processes: `os_run*`, `os_spawn_capture`, pipes, `waitpid`, `kill`, timeouts | `CreateProcessW`, `CreatePipe`, `WaitForSingleObject`, `TerminateProcess` | shipped (fork + execve emulated exactly) |
| `os_fork` without `execve` (both processes go on) | a real fork: the same image started, its memory and handles copied, its thread resumed at the fork (§7) | shipped; 20/20 runs of a fork + socket exchange |
| Environment for children (`os_setenv`, `os_unsetenv`, `env NAME=VALUE prog`) | the envp passed to `CreateProcessW` as a UTF-16 block | shipped |
| `io_uring` | the three syscalls answer as Linux (empty queues; no ring-mapping builtin) | done 2026-11-13 (§9 #6) |
| Sockets (`net.src`: TCP, UDP, shutdown) | Winsock (`ws2_32.dll` from System32, loaded on first use), sockets in the fd table | shipped |
| epoll | `epoll_create1` / `epoll_ctl` / `epoll_wait` (pipes by `PeekNamedPipe`, sockets by `WSAPoll`, level-triggered) | done 2026-11-13 (§9 #5) |
| X11 frames (GUI) | Win32 windowing (`compiler/stage1/winsys.src`) | in progress (full `gui.src` parity pending) |
| DWARF v4 (`-g`) | CodeView / PDB (`compiler/stage1/pdb.src`) | shipped in-tree |
| Shared memory (`os_shm_map`) | `CreateFileMapping` / `MapViewOfFileNuma2` pagefile section, shared with real-fork child | done 2026-11-13 (§9 #2) |
| Multi-worker concurrency (`lconcurrency`, concurrency gate) | Lume worker compiled for the host, started with `os_spawn_capture` (no `sh`) | shipped |
| Safety envelope voter (channel commands, channel A) | command lines run without a shell (`hio_cmdline_ict`), channel A built for the host (PE on Windows) | shipped; pipelines in a channel command need an `sh` on the PATH; QEMU channels need QEMU |
| `/bin/mkdir`, `rm`, `cp`, `mv`, `chmod`, `ls`, `pwd`, `printenv`, `test`, `env`, `date`, `uname` started by tools and gates | `compiler/stage1/hostio.src`: the same work in Lume, no process | shipped |
| `lume qualify` on a Windows host, signed Windows evidence | same batteries on Windows | open (§9 #12; toolchain shipped in `v1.2.0`) |
| Mach-O output in `lasm` | `lasm --macho` (static, dyld, dylib, `--macho-obj`, `-g` DWARF) | shipped (§10) |

Measured parity (same machine, Linux under WSL2, 2026-11-12, after the EcoQoS opt-out and the memory work of §6.1).
Times inside the process come from `os_monotonic_ns`; launch times come from the same Lume launcher
(`os_run_capture_timeout`) on both systems:

| Workload | Windows | Linux |
| --- | ---: | ---: |
| `fib(32)` inside the process | 14.6-14.8 ms | 16.8-20.1 ms |
| allocation loop inside the process (`bench_inproc`) | 27.2-27.5 ms | 37.1-37.7 ms |
| collector churn, 2 GiB of short-lived cells under a 64 MiB cap | 190-198 ms | 200-245 ms |
| the same with 400 000 live strings | 52-55 ms | 61-68 ms |
| `lumec` compiling `lumec.src` (`LUME_GC=on`) | 3.36 s | 3.98 s |
| the same with `LUME_GC_STRESS=100000` | 4.39 s | 4.82 s |
| launch + run of hello | 9-12 ms | 9-13 ms |
| launch + run of `atomic_compactor_ok` | 30-49 ms | 42-55 ms |

Output of `lumec.exe` is byte-identical to the Linux `lumec` on every input tried. The first launch of a freshly built,
unsigned `.exe` takes about one second more: Windows Defender inspects it before the process starts (later launches
do not pay it). On a machine where Defender's cloud lookup fails (measured on the development machine, 2026-11-13:
`LastMAPSFailureTime` moving every minute, events 2010 and 1122), every freshly built `.exe` is held 10 s per failed
lookup, at each launch, until one lookup for that exact file succeeds; from then on the same file starts in about
20 ms. It is per file, not per launcher and not per content: the same layer runs in 16-25 ms once cleared. A Dev
Drive does not change it; a folder exclusion or signed executables would. Take timings on files that are already
cleared, or inside the program with `os_monotonic_ns`.

### 6.1 Memory system verification (2026-11-12)

Every program of `tests/memory/` plus `arena_mem.src` and `compiler_perceus_ok.src` was compiled for both systems by
the same `lumec` (`--win64` + `lasm --pe` for Windows), run plain and in 15 environment cases (`LUME_GC_STRESS` 3/5/7,
`LUME_ARENA_COLD=1` alone and with `LUME_GC_STRESS=3`, `LUME_HEAP_CAP` 16m/32m/64m/bogus, `LUME_GC=off|bogus`), and
stdout, stderr and exit status were compared byte by byte (scripts in `build/windows-native/mem/`):

- 62 of 62 runs agree in exit status, stdout and stderr, except one number: the peak RSS that `arena_mem` prints
  (`vmhwm_kb`, 23 424 on Linux and 27 160 on Windows; both pass the 23 000 threshold). Measured cause (2026-11-13):
  - Windows charges every process about 3.1 MiB of resident memory for the system DLLs it maps (shared with all
    processes): a PE that only calls `Sleep` has 3 124 KiB resident, 244 KiB private. An idle Lume program has
    3 260 KiB resident, 300 KiB private: 136 KiB (56 KiB private) above that floor. On Linux the same program has
    52 KiB resident.
  - Growth with data is the same: 24 bytes per cons cell on both (2 496 KiB for 100 000 cells on Windows; Linux
    reports 1 496 KiB there because the kernel updates its RSS counter in batches, and 23 512 KiB for 1 000 000).
  - A defect found and fixed on the way: every Windows process committed 6 164 KiB at start (the 4 MiB argv block
    and 1 MiB of stack committed up front). The argv block is now reserved and committed on first touch (three
    64 KiB parts up front) and the image asks for 64 KiB of stack commit: 1 300 KiB.
- Every `.expected` file of `tests/memory/` matches the Windows output; every check of the memory section of
  `bootstrap/lume0/tests/run.sh` holds (heap cap exit 12 with the cap in the message, invalid environment exit 12,
  live-arena limit, arena budget, no-pin, directory race, stack overflow).
- The compactor (`atomic_compactor_ok`) holds at every level, and its output without the `_bytes` lines is the same
  plain, with `LUME_GC_STRESS=7`, with `LUME_ARENA_COLD=1`, and with both: level 3 freezes arena pages and brings them
  back through the vectored exception handler.
- `lume test` with the native `lume.exe` on `gc_ok.src` (11 tests), `arena_ok.src` (8) and `perceus_ok.src` gives the
  same bytes as on Linux.
- The collector gate (`tests/harness/gc_gate.src`): `lumec.exe` compiling `lumec.src` with `LUME_GC=on` and with
  `LUME_GC_STRESS=100000` writes the same 6 509 683-byte assembly as Linux in both modes
  (SHA-256 `97b4fc9c506d32591ba2f2f997e05f61205bcb806657a0e17ca859c67d67b2c1`).
- Compile-time memory diagnostics (`C0009` secret compression, `V0002` cycle budget) are identical for both targets.
  `freestanding_values_ok` is a `@freestanding` image: it has no hosted form on any system, and `--win64` says so.

Memory semantics of the Win64 layer, each one matching Linux:

- `mmap` with `MAP_NORESERVE` and read/write protection (the collector's mark stack, the compactor's page buffers)
  only reserves; the vectored exception handler commits 64 KiB on first touch, and `read`/`write` commit the part of
  a user buffer inside such a reservation before the kernel sees it (Windows reports `ERROR_NOACCESS` instead of
  faulting there). Without this every collection committed `nchunks * 32 KiB` at once.
- `PROT_READ` and `PROT_READ|PROT_EXEC` become `PAGE_READONLY` and `PAGE_EXECUTE_READ`; nothing is silently writable.
- `madvise(MADV_DONTNEED)` decommits and recommits, so a released chunk reads zero, as on Linux. If the recommit
  fails (commit limit), the process stops with the runtime's out-of-memory message and status 12, not with an access
  violation later.
- Stack: 4 GiB reserve, as the Linux `setrlimit` target. Windows grows the stack one guard page at a time, so
  `lumec --win64` turns every frame allocation of 4 KiB or more into page-by-page steps that touch each page (what
  `__chkstk` does); a 9.6 KiB frame recursing 300 deep gives the same result on both systems.
- The exception handler handles access violations only when they come from this image's code or touch a lazily
  committed reservation; one raised inside a system DLL goes on to that DLL's own handler. An illegal instruction is
  left to the system, so the process ends with `STATUS_ILLEGAL_INSTRUCTION`, which `wait4` reports as signal 4, as
  Linux reports `SIGILL`.
- File descriptors are small integers from a table, as on Linux: 0-2 are the standard handles and a new descriptor
  takes the lowest free number from 3 (`EMFILE` past 4096). Console input in cooked mode loses its `\r`, so a line
  read from a terminal ends in `\n` as on Linux.

A child of `os_fork` is a separate process with its own copy of the heap (§7), so its collector and the parent's
never share memory.

## 7. Parts 3 and 4 as built

`lumec --win64` keeps the Linux program and makes three textual changes (`lw_win64` in `lume/07_driver.src`):
`runtime_hosted_init` becomes `rt_win64_init`, every `syscall` becomes `call __win_syscall`, and the Win64 layer
(`rt_win64_imports` + `rt_win64_layer` in `runtime_core.lume`) is appended; `.Lrt_platform` becomes `"windows"`.
`lasm --pe` writes the result. The Linux runtime and code generator are reused unchanged.

Design decisions:

- **Linux syscall ABI on KERNEL32.** `__win_syscall` takes the Linux number and registers and returns the Linux
  result (`-errno` on error), clobbering only `rax`, `rcx`, `r11`. Implemented: read, write, open, close, lseek,
  mmap (anonymous), mprotect, munmap, madvise, exit, exit_group, flock, fsync, getcwd, chdir, mkdir, rmdir, unlink,
  rename, chmod, getdents64, getpid, uname, clock_gettime (real time, monotonic, process and thread CPU time),
  nanosleep (high-resolution waitable timer), getrusage, getrlimit, pipe, dup2, fork/vfork, execve, wait4, kill,
  socket, connect, accept, bind, listen, setsockopt, sendto, recvfrom, shutdown; rt_sigaction / sigaltstack /
  setrlimit are no-ops because faults arrive through the vectored exception handler. Any other number returns
  `-ENOSYS`.
- **POSIX view of paths.** `fs_current_dir()` and `argv[0]` are `/c/Users/...`; on open, `/x/...` is `X:/...`,
  `/tmp/...` is the Windows temporary directory, `/dev/null` is `NUL`, `/dev/stdin|stdout|stderr` are fds 0-2,
  `/dev/urandom` is `BCryptGenRandom`. Lume code written for Linux runs unchanged, including the repository test
  that requires `fs_current_dir()` to start with `/`.
- **flock is advisory, as on Linux.** Windows byte-range locks are mandatory, so `flock` locks one byte at offset
  2^62 (beyond any real data), not the file's bytes: flock callers still exclude each other, and a reader's
  `LOCK_SH` (every `fs_read_file`) no longer fails another process's writes with `ERROR_LOCK_VIOLATION` (a child
  of `os_spawn_capture` polled by its parent used to lose output). Test: `tests/runtime/spawn_capture_concurrent_ok.src`.
- **One capture file for both streams.** When the `out` and `err` paths of `os_run_capture`, `os_spawn_capture`,
  `os_run_capture_timeout` and `os_run_input_capture*` are the same string, the child's fd 2 is its fd 1 (as
  `> f 2>&1`); two opens had two file offsets and the streams overwrote each other, on Linux too.
- **Processes.** The `os_run*` builtins (fork + open/dup2 + execve) use vfork semantics: the "child" runs inside
  the process until `execve`, then `CreateProcessW` with the redirected handles and the envp, and the parent resumes
  after its `fork` with the real pid; this is exact and costs no copy. `os_fork` (rdi = 'FORK', which Linux ignores)
  is a real fork: the parent starts its own image with `LUME_FORK=1`; the child sets up its exception handler and
  waits in a loop; the parent suspends it, copies every writable region of the image (the runtime's and the layer's
  data), every region the layer mapped (a registry kept by mmap/munmap: the collector heap, arenas, buffers, argv) and
  the used stack, duplicates the file, pipe and socket handles of the fd table, and points the child's thread at
  `.Lws_fork_resume` on a copy of its own system-call frame; the child clears what belongs to the parent alone (its
  children, timer, DLL entry points), restarts Winsock when it holds sockets, puts a guard page under its stack and
  returns 0. The image has a fixed base and the layer maps top-down, so every address is free in the child. A child
  gets the stack limit the program started with, not the 4 GiB the runtime raises for itself. Program lookup tries
  `<path>.exe` first, then `<path>`.
- **Sockets.** Winsock from System32, loaded on first use (no import entry: the image imports only KERNEL32). A
  socket is a descriptor like any other: read, write and close are recv, send and closesocket. `SO_REUSEADDR` is
  Linux's default rebinding rule on Windows and succeeds without a change (Winsock's own `SO_REUSEADDR` would let
  another socket steal the port). Winsock errors become Linux errno values.
- **Faults.** `__win_veh` passes access violations, stack overflows and privileged-instruction faults to
  `__rt_on_segv` with a Linux-shaped siginfo/ucontext (frozen-arena paging resumes; stack overflow prints the same
  message and exits 12), and integer division faults to `__rt_on_fpe`.
- **Power throttling.** Windows 11 clocks down console processes without a visible window (EcoQoS). The start-up
  opts out (`SetProcessInformation(ProcessPowerThrottling)`); without it a compute-bound program ran 3-7 times slower.
- **W^X image.** `.text` read/execute, `.rdata` read only, `.bss` read/write.

New builtins, identical on both systems, so the driver's build path no longer starts `/bin/cp`, `/bin/mv`,
`/bin/rm` or `/bin/chmod`, and on Windows it changes directory with `fs_chdir` instead of `/bin/sh -c 'cd ...'`
(tools and gates do the remaining `/bin/*` work through `hostio.src`; external reference programs such as z3 or QEMU
are looked up on the PATH): `os_platform()` (`"linux"` / `"windows"`), `fs_chdir(path)`,
`fs_copy(src, dst)` (binary-safe, 64 KiB mapped buffer), `fs_rename(src, dst)` (replaces, like POSIX rename),
`fs_make_executable(path)` (mode 0755 on Linux; on Windows the extension decides, so it checks the file exists),
`fs_chmod(path, mode)` (on Windows the owner write bit is the read-only attribute, as the C runtime's `_chmod`),
`fs_rmdir(path)` (an empty directory; `fs_remove` still rejects a directory), `os_getenv(name)`, `os_setenv(name, value)` and `os_unsetenv(name)` (they hold
for every child started afterwards), `os_unix_time()`, `os_uname_field(i)` (`Windows_NT`, the version from the
shared user data page, `x86_64`), `os_spawn_capture(prog, args, out, err)` (start without waiting; `os_waitpid_status`
waits). `lasm` also encodes `call *%reg` and `jmp *%reg` (checked against GNU as in `lasm_gate`, family `indirect`).

Measured differences that remain, and why:

| Item | Linux | Windows | Reason |
| --- | --- | --- | --- |
| `os_last_child_maxrss_kb` of a short child | 0 | peak working set | the WSL2 kernel reports `ru_maxrss=0` for that child (seen with `strace`); Windows reports the real peak |
| `fs_write_sync("/dev/stdout", ...)` with stdout redirected to a file | truncates the file (`O_TRUNC` on the redirect target) | appends to the stream | `/dev/stdout` is fd 1 on Windows |
| `fork` cost | copy-on-write pages | the used memory is copied once | Windows has no copy-on-write fork for a program; `os_run*` (fork + exec) copies nothing |
| a channel command with shell syntax (pipe, redirection) | `/bin/sh` | the `sh` found on the PATH (Git for Windows ships one) | plain command lines run without any shell on both systems |

## 8. Parts 3–5 (original plan)

- **Runtime.** A second OS layer in `runtime_core.lume` for Win64: each Linux `syscall` site gets a
  `KERNEL32` equivalent called through the import thunks, with the Win64 calling convention and shadow
  space at each call. The heap reservation becomes `VirtualAlloc(MEM_RESERVE)` + `MEM_COMMIT` as it grows,
  and chunk release becomes `VirtualFree(MEM_DECOMMIT)`, which keeps the "a free chunk reads as zero"
  invariant. Both assemblers (`lasm` and `lume0 asm`) must accept every instruction (see `AGENTS.md`).
  Two items from section 5 belong here: a vectored exception handler that turns `EXCEPTION_STACK_OVERFLOW` /
  `EXCEPTION_ACCESS_VIOLATION` into the same diagnosed stop as the Linux SIGSEGV handler, and OS entropy from
  `ProcessPrng` / `BCryptGenRandom` behind the existing health checks.
- **Processes.** `os_run`, `os_run_capture`, `os_run_input*`, `os_run_timeout*` on `CreateProcessW` with
  redirected handles and `WaitForSingleObject` timeouts; `os_fork`, `os_pipe_*`, `epoll_*`, `io_uring`,
  and `os_shm_map` are implemented in the Win64 layer (see §6 and §9; `io_uring` returns empty queues as
  there is no ring-mapping builtin).
- **Toolchain build and release.** `lume build --target x86_64-windows-pe` runs through `lumec` + Win64
  runtime + `lasm --pe`; the Windows archive ships the native `.exe` tools (shipped in `v1.2.0`).

## 9. Remaining work to full parity (status 2026-11-13)

Owner's goal: Lume on Windows identical to Linux, every function, module and sovereign domain included. Sources of
this assessment: the audits in `build/windows-native/audit/` (122-domain map, processor and memory audit, the six
reports on the external dossier and catalogue, `PLANO_DE_CORRECOES.md`) and the test runs of §6.

**Identical today (about 80-85 % of the toolchain).** The whole compiler (check, test, prove, fmt, build, run; the
output of `lumec.exe` is byte-identical); the memory system (§6.1); files, directories, processes, a real fork,
environment for children, sockets, clocks; every pure-Lume module, which covers the 63 domains with no host
dependency and the 29 whose only dependency was a fixed host path (now `hostio.src` helpers). On the 25 core test
files (about 900 tests) the only Windows/Linux difference left was the fork + socket TLS loopback test of `net.src`,
which the real fork and Winsock now pass in isolation (20/20); the full re-run is pending.

**Remaining, smallest first:**

| # | Item | Size |
| --- | --- | --- |
| 1 | Stack limit for one child (`soak_battle_gate` uses `ulimit -s`, with item 4); self `kill` with the exact signal: **done 2026-11-13** (`t/selfkill.src`: 15 for a fork child, 9 for an `os_run` child, both systems) | small |
| 2 | Shared memory: `os_shm_map` on a pagefile section, shared with a real-fork child (`MapViewOfFileNuma2`): **done 2026-11-13** (`t/shm.src`) | small |
| 3 | Native installer without POSIX tools (`scripts/install.src` on `hostio`, `.exe` names, `bin/lume.exe`); an installed `lume.exe` resolves `use` from outside the checkout: **done 2026-11-13** | small |
| 4 | Finish the gates that build and run native programs: tv, tv_rt, soak, safety_envelope, crypto, cert_source, synergy, smt_cert, lcaas_scale (`/usr/bin/time`) | medium |
| 5 | epoll: `epoll_create1` / `epoll_ctl` / `epoll_wait` in the layer (pipes by `PeekNamedPipe`, sockets by `WSAPoll`, level-triggered): **done 2026-11-13** (`t/epoll.src`, `t/epoll_sock.src`). Since 2026-12-17 the sockets of the list (up to 4096) wait in one `WSAPoll`, so a server at rest uses no processor; pipes are still looked at every 0.2 ms | medium |
| 6 | io_uring: the three system calls answer as Linux (queues are empty: no builtin maps the rings): **done 2026-11-13** (`t/uring.src`). A ring-mapping builtin would need SQE execution in the layer | medium |
| 7 | C FFI: Win64 ABI stubs, `--link` DLLs (`-lc` = `ucrtbase.dll`), start-up binding with the ld.so message and status 127: **done 2026-11-13** (`t/ffi.src`, `t/ffi_win64_args.src`). Shared library output (`.so` / `.dll` / `.dylib`) is shipped as of `v1.2.0` (`lasm --shared`, `--pe --dll`, `--macho-dylib`) | medium |
| 8 | `scripts/lume_legacy.sh` routes (pkg `~publish` / `~audit`, `.lume` surfaces, the `.wasm` target, `fmt` outside `.src`, `self` with `LUME_HOME`): rewrite in Lume (POSIX sh today) | large |
| 9 | DWARF to CodeView / PDB (`-g`): **shipped in-tree** (`compiler/stage1/pdb.src`, ledger #95); remaining `dwarf_cache_gate` native witness equivalence on Windows stays open | done / follow-up |
| 10 | GUI: `compiler/stage1/winsys.src` ships Win32 windowing; full `gui.src` parity over X11/Win32 remains open | large |
| 11 | `curl`, `git`, `7z` replaced by Lume: `compiler/stage1/tls.src`, `tlsd.src`, `http.src`, and `httpd.src` now implement TLS 1.3 and HTTP/1.1 in Lume; `git ls-files` and `7z` remain open | medium / large |
| 12 | `lume qualify` on a Windows host: the 21 gates, signed evidence, regenerated `MANIFEST.sha256` | medium, after 4 and 10 |

**Note:** Completed items `#1, #2, #3, #5, #6, #7` (and `#9` core PDB writer) are kept above for history; truly open work is `#4`, `#8`, `#10`, `#11`, and `#12`.

**Decisions that are not about Windows:**

- The Stage-0 seed (C), DDC, `make test` / `asan` need a C compiler on every host; Windows has `lume0.exe`. The
  gates that compare against GCC, clang, GNU as, QEMU, z3 or python3 use them as external oracles on purpose; they
  are looked up on the PATH and run when installed.
- The 39 model-only domains (IAPWS-IF97, ASME B31G, Raft, the blockchain engine's "HMAC", and the others listed in
  `build/windows-native/audit/domains_122_map.md`) already behave the same on both systems; making them real
  computations improves Lume itself and is separate from Windows parity.
- The false claims found in the documentation and in the external catalogue (listed in
  `build/windows-native/audit/PLANO_DE_CORRECOES.md` §6) are to be corrected in the texts.

## 10. macOS / Apple Silicon target and Swift interop (roadmap item C)

Owner directive (2026-11-24): extend the parity goal to a macOS target, **Lume must emit Swift-compilable output**,
and once the Mac compiler exists everything must work perfectly (bit-identical to Linux/Windows, performance never
below them). Full design: `docs/44-macos-darwin-and-swift-interop.md`. "Draft on Linux" = writable now without a Mac; "Mac-only" = needs
the Mac to build/validate.

**Mac is LIVE (2026-11-28).** Host: `ssh ricardobueno@100.66.199.59` (Tailscale `macbook-pro-de-ricardo-1`). It is a
genuine **Intel Mac** (Core i7-6820HQ, `x86_64-apple-darwin`, macOS 26.7.3), NOT Apple Silicon — so the target ABI is
**x86-64 System V** (same family as Linux, not AArch64 Apple quirks) and **code signing is not mandatory** (that is
Apple-Silicon-only). Toolchain: Xcode 17 / clang 17 / **Swift 6.2.4** / git. Started: `~/lume` cloned at the current
HEAD, and the **Stage-0 seed builds natively and clean with clang** (`make` in `bootstrap/lume0` → a Mach-O x86_64
`lume0`). Finding: the seed's `asm` emits ELF only, so native macOS executables need the Mach-O path (C1); and
`ltarget.src` already ships an **x86_64-macos-macho** writer in its verified-core universal backend — the foothold to
validate on real hardware and then wire into `lasm --macho`.

**C1 phase 1 done (2026-11-28): first native Mach-O on real Apple hardware.** `lume build --target x86_64-macos-macho`
runs ltarget (through the seed on the Mac) and the image it writes is the executable: a 16432-byte Mach-O 64 with
`LC_MAIN` through dyld, `LC_LOAD_DYLIB libSystem`, the code at file offset 1024 and direct BSD syscalls (`write`
0x2000004, `exit` 0x2000001). On this Intel Mac it runs unsigned and prints `55`, `42` with exit 0; the contract trap
exits 3. Until now the legacy dispatcher threw the Lume image away on Darwin and re-linked its code through `cc`; it now
does that only for the AArch64 image on Apple Silicon (signing, C7). Regression: `bootstrap/lume0/tests/run.sh`, block
"item C1" (Darwin x86_64 only; it fails on the `cc` re-link: size 4272, no `LC_MAIN` at 1024). Also fixed on the way:
`lume test` on macOS failed on its second run (BSD `mktemp` leaves `XXXXXX.src` unexpanded). Open, found here: on
macOS `lume run`/`lume test` of a `.src` go through the Lume-in-seed interpreter (`data_eval.lume`), which answers 0
for a builtin it does not implement (`emit`, `os_getenv`, `mmio_volatile_*`...), so a test file reports nothing and
exits 0. It closes with C1 phase 2 (native Mach-O `lumec`/`lasm`, the real runtime): phase 2 is next.

**C1 phase 2 + C4 v1 done (2026-11-28): the real compiler runs natively on macOS and rebuilds itself.**
`lumec --darwin` keeps the Linux program and its hosted start-up, renames its `_start` to `__darwin_lume_start`, turns
every `syscall` into `call __darwin_syscall` 128 bytes below `%rsp` (past the System V red zone, where the start-up keeps
its `getrlimit` buffer: a plain `call` overwrote it and crashed at 0x3fff000), makes `os_platform()` say `macos` and
appends the Darwin layer `rt_darwin_layer()` (`runtime_core.lume`; working source `build/macos-native/darwin_layer.s`,
like `win64_layer.s`). `lasm --macho` writes a static Mach-O: one 4096-byte header page (`__PAGEZERO` over the low
4 GiB, which XNU requires of a 64-bit image, one RWX `__TEXT` holding the header and the image, `LC_UNIXTHREAD` at
`_start`; no dyld), the code at 0x100001000, rodata and bss as in the static ELF; `.need`/`.extern` are refused until C3.
Layer v1: `_start` maps a 4 GiB main stack (XNU fixes the stack at exec; Linux grows it to the raised soft limit) and
copies argc/argv/envp onto it; `__darwin_syscall` maps the ~40 Linux calls the runtime makes to BSD calls (class
0x2000000) with flags, structs (`stat`, `dirent`, `stack_t`, `sigaction`, `rlimit`) and errno translated, and returns
-ENOSYS for the rest; `__darwin_sigtramp` hands the Linux-shaped siginfo/ucontext to the runtime handler (arena faults,
stack guard) and returns through `sigreturn`. Bootstrap without Linux: the seed compiles `lumec.src` (~40 s), the
Lume tool `compiler/stage1/darwin_seed_bridge.lume` (run by `lume0`) gives that assembly the `--darwin` form plus
`__darwin_fixups` (the 4463 `.quad label` words hold 0x400000 addresses in the seed ELF) and prints the Mach-O header
page placed in front of the seed ELF; `lumec0`/`lasm0` built that way rebuild `lumec`/`lasm` with `--darwin`/`--macho`.
Result on the Intel Mac: the native `lumec` compiles itself in 17 s and the self-build is a byte-identical fixpoint
(assembly and Mach-O); the seed route lands on the same bytes. Linux output is unchanged (63 programs, `lumec`, `lasm`,
`--win64`, compared old vs new compiler). Next: the legacy dispatcher uses this native toolchain on Darwin x86_64
(it still interprets `.src` through `data_eval`, the cause of the 9 macOS-only battery failures), then the layer gaps
(fork/exec/pipes, sockets, `fcntl`, nanosecond clocks).

**Batch 3 (2026-11-28): the native driver on macOS; the seed battery adapted to the Mac.** The `./lume` shim sends
Darwin x86_64 to the native `lume_driver` as on Linux (fresh clone: seed -> `darwin_seed_bridge.lume` -> `lumec`/`lasm`
-> `lmod` -> `lume_driver` -> the core tools, 16.5 min on the i7-6820HQ); the `data_eval` silent-0 path is no longer
used for `.src` on the Mac. On macOS `lumec` writes the `--darwin` form and `lasm` a Mach-O by default (`--linux` /
`--elf` keep the Linux form, for byte comparisons with the seed); `hostio` is the one place that says which flags
the host needs (`hio_cflags`, `hio_aflags`, `hio_linux_form`, `hio_seed_host_asm`). Darwin layer v2: fork (the XNU
child returns rdx = 1), pipe (fds in rax/rdx), kill, setpgid, nanosleep (select), getrusage (`ru_maxrss` bytes ->
KiB), ioctl (TIOCGWINSZ, FIONREAD, FIONBIO), a zero-length mmap is -EINVAL; sockets with the BSD `sockaddr`
(`sa_len` byte, AF_INET6 30), `MSG_*` and `SOL_SOCKET`/IP/TCP/IPv6 option maps (`MSG_NOSIGNAL` -> `SO_NOSIGPIPE`);
epoll on kqueue (EVFILT_READ/WRITE, EV_CLEAR/EV_ONESHOT, packed 12-byte `epoll_event`). The seed battery
(`bootstrap/lume0/tests/run.sh`) runs its native pipeline block on macOS too: `seed_exe` (the seed's ELF on Linux, the
bridge on macOS) and `gnu_exe` (GNU as/ld on Linux); only the checks that execute a seed ELF or GNU as/ld output stay
Linux-only. The raw-ABI, seed-safe and trust-root gates run on macOS (the trust root reproduces the Mach-O `lumec`);
the heap-exhaustion check uses `LUME_HEAP_CAP` there (XNU refuses `RLIMIT_AS`).

Batch 3, clean-clone run on the Mac: the layer gained `poll`, `fcntl` (F_GETFL/F_SETFL flag translation: O_NONBLOCK
0x800 <-> 4, O_APPEND, O_ASYNC; F_DUPFD_CLOEXEC 1030 -> 67) and a pass-through for XNU numbers (>= 0x2000000), so Lume
code reaches macOS-only calls itself; the signal trampoline keeps the ucontext, infostyle and token on its stack (the
Lume fault handler uses r12-r15 freely, as `rt_sigreturn` restores them on Linux: frozen arena pages now come back on
macOS). `use sysinfo` on macOS: `fs_statvfs` through `statfs64` (type `apfs`), `net_interfaces` from the routing
table (`sysctl` NET_RT_IFLIST). `hio_cflags()` is empty on macOS (`lumec` itself writes the --darwin form of a hosted
program and leaves a `.kernel` image plain); the legacy script's `is_native_x86_64` takes Darwin x86_64 to the native
core tools. The QEMU boots are skipped where `qemu-system-x86_64` is missing (the kernel image is still compiled and
assembled).

**C3 (2026-11-28): dyld-loaded Mach-O and Lume dylibs.** dyld 4 (macOS 26) refuses a `__TEXT` that is not exactly
r-x and an executable without libSystem; it accepts an RWX segment of another name and a flat-namespace bind. So a
program with `.need`/`.extern` (an `extern "c"` call, `[ffi] libs`, `--link libX.so`) is written by `lasm --macho`
(and by default on macOS) as: `__TEXT` r-x over the header page only, `__LUME` RWX with the image at the static
address (code at 0x100001000, one `jmp *slot(%rip)` stub per import, the rodata, the GOT, the bss), `__LINKEDIT` with
the bind opcodes (`BIND_SPECIAL_DYLIB_FLAT_LOOKUP`, `_sym`: any loaded library may define it, as with ld.so),
`LC_LOAD_DYLINKER`, `LC_LOAD_DYLIB` for libSystem (what libc/libm/libdl/libpthread/librt name on Linux) and every
other `.need` by its name, and `LC_MAIN` at the layer's `__darwin_dyld_start`, which lays argc/argv/envp out as the
kernel does and enters `_start`. `lasm --shared` on macOS writes an `MH_DYLIB` (`LC_ID_DYLIB @rpath/<soname>`, base 0,
`__TEXT` r-x header page + `__LUME` RWX image, rebase opcodes for every `.quad label`, an export trie of every `.globl`
as `_sym`); a C host links it with `cc` and a Lume program loads it with `.need`. dyld finds a library by
`DYLD_LIBRARY_PATH` (Linux: `LD_LIBRARY_PATH`) or the host's rpath.

**Since 2026.51.35 nothing in a macOS program may be written and run (ledger 837).** The static form has `__TEXT` r-x with the code and the
constants, and `__DATA` rw with the bss; the form for dyld has `__LUME` r-x and `__LUME_DATA` rw, with the slots of the imports; a library the
same. The paragraphs above tell how it was before.

**Control Flow Guard in a Windows program (ledger 835).** `lasm --pe` writes the load configuration and the table of the functions that may be
called by address: the entry, what the program exports, and every place in the code whose address the program takes. A call by address of the
generated code and of the layer goes through `.Lws_guard`, which asks the system (`__guard_dispatch_icall`) where the system has the guard and
jumps where it does not. Some functions of the system (`GetProcAddress`, `SetThreadContext`) are left out by Windows itself, so the layer
tells it with `SetProcessValidCallTargets` that a function found by its name is one the program calls (`.Lws_cfg_grant`).

**C5, objects (2026-11-28): `lasm --macho-obj`.** ld64 makes a segment of another name rw- only, so a relocatable
object keeps two sections of an unnamed segment: __TEXT,__text (the code, a 6-byte `jmp _sym` stub per `.extern`,
the rodata) at 0 and __DATA,__bss (zero-fill) on the next page. The code reaches its rodata and labels
%rip-relatively inside one section; only a %rip operand into the bss (X86_64_RELOC_SIGNED/_1/_2/_4: lasm encodes the
instruction once more with the bss a byte further, and the first byte that changes is the displacement), a `.quad
label` (UNSIGNED against its section) and an import stub (BRANCH to the undefined `_sym`) get relocations. Every
`.globl` and the layer's __darwin_dyld_start are external `_name` symbols. On macOS the legacy dispatcher builds `-o
libNAME.a` with it and `ar`, `-o libNAME.so` with `lasm --shared`, and a program with `--link lib.a` as an object
linked by `cc` (entry `__darwin_dyld_start`): a Lume program calls a C archive, and a C host links a Lume archive.
A library build on macOS also writes `<lib>.modulemap` next to its `.h` (module NAME, header, link NAME), so Swift imports
it: `swiftc -Xcc -fmodule-map-file=libNAME.modulemap -L dir` and `import NAME`. The optional generated `.swift` shim is done (see table row C5).

**C6 (2026-12-07): Lume reaches a Swift-only API through a generated `@_cdecl` shim dylib (docs/44 §3b).** The reverse
of C5: where an Apple API has no C/Objective-C surface (pure SwiftUI), Lume calls it through a tiny Swift shim that
`swiftc -emit-library` compiles into a `.dylib`. The shim's `@_cdecl("name")` entry points are ordinary C symbols, so
the chameleon resolves and calls them exactly like any other C symbol over the C2 float/struct path -- no Swift-mangled
linking, no new runtime code. Validated headless on the Intel Mac (frozen-seed battery, C6 block): a shim over
SwiftUI's `Angle` value type (`Angle(degrees:).radians`), compiled to `liblumeui.dylib`, is called from a `use cocoa`
program via `cocoa_ccall(cocoa_symbol(dylib, "lume_swiftui_deg2rad_milli"), ...)`: 180 deg -> 3142 milliradians
(pi x 1000), 90 deg -> 1571. This closes the §3b path; a full SwiftUI view needs a run loop (AppKit host) and Objective-C blocks (C2b below covers C function-pointer callbacks via ring 1018).

**C2b (2026-12-07): C callbacks into Lume through a ring (sys_call 1018).** A C library that takes a function pointer (qsort, a sort comparator, an AppKit target/action) cannot jump into a Lume closure directly: closures are defunctionalised into per-program `__closure_call_N` dispatchers the asm floor does not know. The Darwin layer instead exposes eight fixed integer-only trampolines `__darwin_cb0..cb7`; each stamps its slot id and enqueues `{slot, a0, a1, a2, a3}` into a 64-entry ring (drop-on-full), so a C caller invoking a trampoline records an event rather than calling back synchronously. `sys_call(1018, 0, _)` resets the ring, `sys_call(1018, 1, slot)` returns a trampoline address to hand to C, and `sys_call(1018, 2, buf)` drains the oldest event into a 40-byte buffer. `cocoa.src` wraps this as `cocoa_cb_reset`, `cocoa_cb_ptr(slot)`, `cocoa_cb_drain(buf)`, `cocoa_cb_event` and `cocoa_cb_count`; Lume reads the events and dispatches to its own closures on the main thread. The ring is pure integer stores, so it needs no `seed_safe()` cut (unlike the 1017 FP dispatch). Validated headless on the Intel Mac (frozen-seed battery, C2 block): qsort over libSystem calls `cocoa_cb_ptr(0)` as its comparator and the drained events reconstruct the comparisons. 430/0/3.

**The chameleon's doors on macOS (2026-12-14).** The branch and the Mac's clone are one tree again (the item C
commits were merged with the Windows / Linux work). `use std/cabi` is the run-time C ABI door on macOS as on Linux:
dlopen / dlsym and the system's libffi (`/usr/lib/libffi.dylib`); a system library is a path dyld's shared cache holds
or a root-owned file, any other file enters under its SHA-256 as a copy in a private folder loaded through `/dev/fd/N` and removed once dyld holds it (the kernel refuses the code signature of a signed library whose file is already unlinked).
The isolated door (languages run as programs, call bridges, sessions) uses the Linux trust rule; the Darwin layer
gained socketpair for the sessions. `use std/cmem` copies through a pipe of the process. A Lume library called back
by C takes its entry lock with `%gs:0` as the owner. On the Intel Mac: cabi 14/0, lchameleon 124/0,
tests/chameleon/langs 159/0, cmem 58/0, cocoa 18/0.

**C2 (2026-11-28): `use cocoa`.** The Darwin layer gained the macOS counterparts of the Windows layer's 1010 / 1011:
`sys_call(1010, lib, sym)` resolves a C symbol with dlopen (RTLD_NOW) + dlsym, whose addresses sit in the layer's
`__darwin_dl_slots` (bound by lasm in every dyld-loaded image; 0 in a static one), and `sys_call(1011, fp, args, n)`
calls fp with n words (x86-64 System V: six in registers, the rest on the stack, al = 0; the call is a push of the
return address and a `ret`, as the seed assembler that builds the layer once has no indirect call; fp 0 answers 0).
`compiler/stage1/cocoa.src` is Lume over them, like `winsys.src`: `cocoa_open`, `cocoa_class`, `cocoa_sel`,
`cocoa_send`/`cocoa_msg` (objc_msgSend with words; an NSRect is its four f64 words on the stack), `cocoa_nsstring`,
`cocoa_str`, `cocoa_appkit` and NSProcessInfo queries. A Cocoa program lists the runtime (`--link objc` or `[ffi] libs =
["objc"]`; the driver maps `objc`, `framework:NAME`, absolute paths and `NAME` -> libNAME.dylib on macOS); elsewhere
every answer is "absent". f64 results (xmm0), the `_stret`/`_fpret` variants and structs land over the full System V call 1017; C callbacks into Lume land over the ring 1018 (C2b above). Left: Objective-C blocks (a block is a struct with an invoke pointer -- a thin wrapper over the same ring).

**C8 (2026-11-29): the full test universe on macOS.** The 271 files with `fn test_` run through the native driver on the
Intel Mac (isolated HOME, each from the repository root, else from its own folder): 3611 tests passed, 0 failed. Two
files give no summary, neither a macOS defect: `tests/registry/pkgver/app/app.src` needs its packages published and
installed first (the battery's package check does that and passes), and `tests/namespaces/namespaces_ok.src` calls its
own `ajuda` unqualified while two imports define it too, which rule #12 (W0003 as an error, required by the battery)
refuses on every platform. The run found and fixed: Mach-O inspection in the reverse-engineering engine, IPv4 / IPv6
interfaces from the routing table (sysctl NET_RT_IFLIST), DYLD_LIBRARY_PATH for `@library` tests, and W0003 firing on
a local binding of the name. The gates found: the monotonic clock of the Darwin layer was the wall clock in microseconds (now
nanoseconds since boot from the commpage time data, as mach_absolute_time; CPU-time clocks from getrusage), and
`lume build --incremental` linked the Linux form (`lumec --link` now writes the Darwin form on macOS). The frozen-seed battery is 425 passed, 0 failed, 3 skipped (the GNU `as` backend and two
QEMU boots; no QEMU on the Mac).

**Debug info on macOS (2026-11-29).** `lume build -g` (`lumec --dwarf`) now gives a Mach-O on macOS too (Windows CodeView/PDB shipped separately in `compiler/stage1/pdb.src`): lasm writes the static image at the same addresses with `__TEXT,__text` described, a
never-mapped `__DWARF` segment holding the DWARF v4 `__debug_abbrev` / `__debug_info` / `__debug_line` of the ELF form,
and an LC_SYMTAB (`_name` per function). No `.dSYM` and no linker: `dwarfdump --verify` is clean, `atos` maps each
function to its `.src` line, and lldb stops at `dw_combine at dw_prog.src:8` with a source-level backtrace.
`dwarf_cache_gate` checks it with `otool -l`, `dwarfdump`, `nm` and `atos` on macOS. Found on the way: the Darwin rename
of the entry label missed it when a `.loc` stood between `.globl _start` and `_start:`, and a module that lmod rejects
made `lume test` leave its bundle, map and request files behind (every platform; now removed on failure).

**Gates on macOS (2026-11-29).** 34 gates built and run as the battery does: 20 pass outright (soak_battle with the
commpage clock, incremental, dwarf_cache, safetensors, gc, ownership, prover_fuzz, trust_root, make, registry, ...),
the capstone gate passes with `@bin`, and lcaas_scale_gate measured no memory because it called GNU `time -f %M`
(the BSD `time` of macOS takes `-l` and reports bytes; fixed). What is left fails the same way on every platform and
is not a macOS item: the translation-validation cluster (ltv / ltv_rt / lstack / tv / tv_rt / smt_cert / crypto_tls /
safety_envelope: Stage 2 audit fixes `PRV-H10`/`PRV-M14` updated `lstack.src`/`ltv.src`/`ltv_rt.src`; full Mac re-run pending), the oversize certificate term (cert_source, lcaas_scale: lcaas now proves the
fixture within the limit), a `V0001` counterexample in realtime_gate, self-prove in claude_audit_gate; and the host
limits lasm_gate (GNU `as`), multi_arch and synergy (qemu-user, readelf). `driver_gate` with every tool built: 22
checks run, the 7 failures are that cluster; its cli_parity section (114 commands, 229 names, 239 options) has 0
mismatches and 2 smoke failures, both ltv. The 116 example programs: 112 exit 0, 2 exit 3 (negative cases), the
ledger server runs until the timeout, and the sidecar host needs its `payment_core` library built first, as on Linux.

| # | Item | Where | Size | Status |
| --- | --- | --- | --- | --- |
| C1 | `lasm --macho`: Mach-O object/executable emission (mirror of `--pe`) | draft on Linux, validate on Mac | large | [x] phase 1 (ltarget writer), phase 2 (`lasm --macho` static executable, native self-hosting fixpoint), and Batch 3 dispatcher wiring done |
| C2 | `cocoa.src`: the Apple surface over `objc_msg`/`objc_get_class`/`sel_register_name` (mirror of `winsys.src`/`ws_call`) | draft on Linux | medium | [~] `use cocoa` over the layer's 1010 / 1011 (dlopen/dlsym slots, SysV generic call): classes, selectors, objc_msgSend with words, NSString, AppKit load; floating point and structs over the layer's full System V call 1017 (f64 in xmm0-7, stack words such as an NSRect, results in rax:rdx / xmm0:xmm1, `objc_msgSend_stret`, `objc_msgSend_fpret` and C long double through an 80-bit <-> f64 conversion in Lume; seed-built intermediates leave 1017 out); C callbacks into Lume over the ring 1018 (qsort validated); left: Objective-C blocks |
| C3 | FFI marshaller for the Apple AArch64 ABI + `objc_msgSend` variants (`_stret`/`_fpret` on x86-64; single entry on arm64) | Mac-only to validate | large | [~] x86-64: dyld-loaded Mach-O (`.need`/`.extern`, flat binds), Lume dylibs (`MH_DYLIB`), Lume <-> C both ways, the `objc_msgSend` `_stret` / `_fpret` variants and f64 / long double / struct marshalling (C2); left: AArch64 |
| C4 | `darwin_layer.s`: the irreducible Darwin ABI floor — Mach-O `_start`, BSD/Mach syscall boundary (class `0x2000000`), dyld symbol resolver (`dlopen`/`dlsym`) | Mac-only | large | [~] v2: `_start` + 4 GiB stack, `__darwin_dyld_start`, ~50 syscalls (poll, fcntl, sockets, kqueue epoll), XNU pass-through, signals; nanosecond monotonic clock from the commpage; io_uring answers -38 as on a Linux kernel that disables it (XNU has none; documented, not faked), and no Lume code calls accept4 |
| C5 | Swift export (3a): emit C-ABI exports + `.h` + `module.modulemap` + optional generated `.swift` shim so `swiftc` compiles against a Lume library | draft on Linux, compile on Mac | large | [x] `lasm --macho-obj`, `.a` both ways; a macOS library build writes `<lib>.h` (every export), `<lib>.modulemap` and the generated `<lib>.swift` shim (`enum Lume`, Int / String) from lcaas; `swiftc` imports and calls it (two battery checks) |
| C6 | Swift import (3b): generated `@_cdecl`/`@objc` shim `.dylib` for Swift-only APIs (SwiftUI) the chameleon calls as C | Mac-only to validate | medium | [~] headless `@_cdecl` shim dylib validated on Intel Mac (180 deg -> 3142 mrad, 90 deg -> 1571 mrad); left: AppKit run loop / blocks |
| C7 | Code signing in `lume build`: ad-hoc `codesign -s -` (required to launch on Apple Silicon); optional `arm64`+`x86_64` universal binary | Mac-only | medium | [~] `lume build` signs ad hoc (`-i lume`, deterministic; `LUME_CODESIGN=0` opts out); lasm ends every Mach-O in a `__LINKEDIT` so codesign accepts it; `codesign --verify` passes on static, `-g` and dyld images; left: the universal binary (needs the AArch64 backend, C3) |
| C8 | Validation: frozen-seed battery 438/0 on macOS, full test universe + programs byte-identical to Linux/Windows, measured perf not below Linux, `swiftc` bridge compiles and matches, `codesign --verify` + clean launch | Mac-only | — | [~] battery 425/0/3 (3 skips: GNU as, QEMU); universe 3611/0; `-g` DWARF Mach-O + dwarf_cache_gate; programs and gates as on Linux, CLI parity 0 mismatches (left: the cross-platform ltv cluster); perf measured (docs/43: no syscall in the hot sections, same checksum; no same-hardware Linux); codesign --verify on built programs |

*(Historical roadmap note: C1–C8 status above reflects the live Intel Mac validation results from 2026-11-28 onward.)* C4/C3 are the same irreducible-ABI category as the Windows
`win64_layer.s` (item 7 of the RUNTIME QUEUE) — intentional asm, not a "migrate to Lume" backlog.
