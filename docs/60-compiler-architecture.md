# How the compiler is built, and how to change it

For who opens the repository to change Lume itself. Every file and function named here exists; when one moves, this page moves in the same commit.

## 1. From a source to a program

`lume build app.src -o app` is one driver and four programs. The driver (`compiler/stage1/lume_driver.src`) starts each one, gives it text, keeps its answer.

| Step | Program | Takes | Gives |
|---|---|---|---|
| 1 | `lmod` (`lmod.src`) | the file and every module its `use` lines reach | one text, the *bundle*: names two modules share are told apart (`NAME__module`), private names are renamed, and a map says which line of which file each line came from |
| 2 | `lumec` (`compiler/stage1/lume/*.src`) | the bundle | assembly text for x86-64: the program and the runtime it needs |
| 3 | `lasm` (`lasm.src`) | the assembly | the bytes of an ELF, PE or Mach-O file. There is no linker: `lasm` writes the file itself |
| 4 | the driver | the file | marks it executable, remembers it by the hash of everything that went in |

`lume check` and `lume prove` do not stop at `lumec`: they ask `lcaas` (`lcaas.src`), which holds the same front end as a library, plus the prover, and answers in JSON with
places and proofs. `lume certify` writes a certificate, and `lcert` (`lcert.src`), which imports nothing of the compiler, verifies it alone.

Other targets: `--target wasm32-web-dom` and `wasm32-wasi` go through `lwasm.src`, which translates the assembly text of `lumec`; the rest (`ptx`, `qasm3`, `riscv64` ..) are in `ltarget.src`.

## 2. Inside `lumec`

The files of `compiler/stage1/lume/` are one program cut by number. `scripts/amalgamate.src` joins them, with `runtime_core.lume`, `runtime_lume.lume` and
`name_flow.src`, into `lumec.src`, which is generated: never edit it.

The whole pipeline is two lines of `07_driver.src`:

```
tcheck(ocheck(trf_gate(tpl_gate(tsx_gate(lumec_parse(src))))))          lumec_check
lgen_src(dfe_prog(nf_late(cfold(gerase(lumec_check(src))))), src)      lumec_compile
```

| Pass | File | What it does |
|---|---|---|
| `lumec_parse` | `01_lexer`, `02_parser`, `04_parser_decls` | text to a list of statements. Sugar ends here: `for`, pipes, interpolation and `{r with}` become calls, lets and functions |
| `tsx_gate`, `tpl_gate`, `trf_gate` | `06_typecheck` | operators on values they do not take, `+` that would convert, a record field that does not exist |
| `ocheck` | `06b_phase3` | ownership, borrows, effects, contracts; closures become functions with an environment |
| `tcheck` | `06_typecheck` | declared types against what is known of each value (Hindley-Milner where nothing is declared) |
| `gerase` | `03_comptime` | generic functions lose their type parameters |
| `cfold` | `03_comptime` | `comptime`, `embed`, `quote` and `splice` are evaluated |
| `nf_late` | `name_flow.src` | a name nobody defines, a constructor taken for a variable |
| `dfe_prog` | `07_driver` | functions nothing reaches are left out (`LUME_DCE=on`, which the driver sets) |
| `lgen_src` | `05_codegen` | assembly: a fast body for small integers and a general one for each function that can have both, tight loops in registers, then a peephole pass |
| `lln_apply` | `05_codegen` | the line of each statement for the stack trace (`LUME_LINES=on`, which the driver sets): marks in the text of a function become labels and rows after `__lume_fntab`; the instructions are the same with and without it |

Each pass takes the program and answers the program, or stops with `ctfail`. A pass has no state outside its arguments.

## 3. The runtime

`compiler/stage1/rt/*.src` is Lume, compiled by `lumec --raw`: a subset that works on machine words, with `load64`, `store64`, `sys_call` and `sym_addr`. `gen_runtime.src` compiles it and
writes `runtime_lume.lume`, which is generated too. `runtime_core.lume` holds what has no calling convention of Lume: the entry, the allocator's fast path, the converters of a
value word, the layers that make Windows and macOS answer the Linux system calls.

A value is one 64-bit word. Odd: an integer of 63 bits. Low bits `010`: a text of up to 7 bytes inside the word. Low bits `000`: the address of a cell, whose first word says what it is.
The collector (`rt_gc.src`) marks from the stack and the registers without being told which words are addresses.

A program gets only the groups it uses: `has_crypto`, `has_f64`, `has_dec`, `has_mem` in `05_codegen`.

## 4. A compiler that compiles itself

`bootstrap/lume0/` is a frozen C program, the seed: it only has to understand enough of Lume to compile `lumec.src` once. Then `lumec` compiles itself until two
generations are equal byte for byte (*stage 2 == stage 3*). Three rules follow:

1. The compiler is written in what the seed accepts: at most 6 parameters, no `{r with}`, no list literals, no `"""` text, small letters for local names. The gate `tests/harness/seed_safe_gate.src` tells in
   minutes whether the seed can still do it.
2. A new instruction is taught to `lasm` first and used by `lumec` afterwards.
3. A change of the output of `lumec` needs two generations before the bytes stop moving. That is expected; a third that still differs is a defect.

## 5. A change, from the first line to the commit

| You change | Make again | Then run |
|---|---|---|
| a library module (`compiler/stage1/NAME.src`) | nothing | `lume test --own compiler/stage1/NAME.src` |
| a pass of the compiler | `amalgamate`, then `lumec` twice, then `lmod` and the driver | `seed_safe_gate`, the tests of the pass, `scripts/locate_selftest.src` (places of errors) |
| the runtime (`rt/*.src`) | `gen_runtime`, then as above | `tests/harness/runtime_sync_gate.src`, `compiler/stage1/builtins_regress_ok.src` |
| a new builtin | its row in `builtins_table.src`, `builtins_gate.src` with `@mode gen` (it writes the lists of the other files) | `builtins_gate.src`, a call in `builtins_regress_ok.src` |
| the assembler | `lasm` | `tests/harness/lasm_gate.src`: every encoding against GNU `as` |
| the prover | `lcaas`, and `lcert` when the proof terms change | `prover_fuzz_gate.src`, `cert_source_gate.src` |
| anything the user sees | `lmanual.src` in English and Portuguese, then `lume manual --export` | `lume test --own compiler/stage1/lmanual.src` |
| a source, the launcher or a tool that `MANIFEST.sha256` names | `scripts/manifest_refresh.src` after the tools are built (it writes the hash of each named file that is there; `@mode check` only tells) | `tests/harness/audit_2026_12_19_gate.src` `test_audit_doc_c2_manifest_freshness` |

`bootstrap/lume0/tests/run.sh` is the whole battery. It has parts: `run.sh base` is its older sections (the seed, the bootstrap, the gates and programs it names itself), and after them the battery finds its tests by folder: `tests/harness/discover.src` runs every source with a `fn test_`, every `*_selftest.src`, `*_gate.src` and `*_ok.src` of the repository, in the parts `trust`, `memory`, `code`, `library`, then `outside` and `outside-programs` (the certifier in Lean of `formal/`, when `LUME_TEST_LEAN` names it). `run.sh PART` runs one part, `run.sh list` says what would run, `run.sh check` only looks whether a test is left out, `run.sh found` runs what the older sections do not. An `_ok` program without a test function is built and started, and its standard output must be the file `NAME.expected` beside it (`@expected`, `@env` and `@args` in the file of exceptions say otherwise for one program); `@form output` in the request runs only those; a line of the request that is no word of it is refused. A test that passes its time limit is ended with every process it started, and has failed. A file that another test runs (`@ran`) counts only when that test says `  ran PATH` in its output. Nothing is a list of tests: `tests/EXCEPTIONS.txt` is the one file that says what is not run, on which system and why, and what is skipped is told as skipped and counted. A test that nothing runs, or an exception that names no file, fails the battery. The same program runs the same tests on macOS and Windows: `LUME_BATTERY="@root DIR;@part NAME" lume run tests/harness/discover.src`. A version is called stable only after it passed whole on Linux and on Windows ([58](58-channels.md)).

What has to be in the commit: the test that fails without the change, the line of `CHANGELOG.md`, and, when a program that worked could stop, the line of
`docs/what-may-break.md`.

## 6. What catches people

- `fail`, `as` and `try` are not names the seed lets you use, although they are no reserved words of Lume.
- Two functions of the same name in two files of `lume/` are the same function. The amalgamated text has one namespace: look before naming.
- A helper in `rt/*.src` is a symbol of every program. Its name begins with `__rt_`, or it collides with the function of a user.
- Text that grows piece by piece with `+` in a loop is quadratic. Collect a list and join it once; the compiler reads programs of megabytes.
- A check that depends on something outside the function it looks at must be given the whole program: `lume check` looks only at what changed (`cs_dl_*` in `lcaas.src`).
- The fast body and the general body of a function must leave the same stack shape at each label they share.
- Windows and macOS have no system calls of their own in a Lume program. What differs is in `rt_win64_layer` and `rt_darwin_layer`; a library module asks `os_platform()` only
  when the two systems really mean different things.

See also: [memory](38-memory-management.md), [incremental builds](38-incremental-compilation.md), [trust root](43-trust-root-and-reproducibility.md), [Windows](42-windows-native-toolchain.md),
[macOS](44-macos-darwin-and-swift-interop.md), [CONTRIBUTING](../CONTRIBUTING.md).
