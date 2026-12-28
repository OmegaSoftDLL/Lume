# The protections of an executable

What stops a fault of a program from becoming a way in, on each system, how each is tested, and what is not there. (LumeSCADA process 6, ledger 1014.)

## In every program, on every system

| Protection | What happens | Turned off by | Test |
|---|---|---|---|
| Sum, difference, product that do not fit 64 bits | the program ends: `lume: integer overflow`, with the line | writing `+%`, `-%`, `*%` where the wrap is meant | `protections_ok.src` add, times |
| A place outside a list, a text or a buffer; a part outside a buffer | the program ends with the line | reads and writes at an address, which only `unsafe` has | `protections_ok.src` list, buffer, write, slice |
| Division by zero | the program ends with the line | nothing | `protections_ok.src` divide |
| A recursion with no end | `lume: stack overflow`: a page that may not be touched ends the stack | nothing; its size is `os_stack_limit` | `protections_ok.src` stack |
| Use after the end, two owners, a change under a reader | refused when compiling ([O0001] to [O0020]); the collector owns the rest | `unsafe` | `tests/ownership`, docs/61 |
| A secret that decides a branch or a place | refused when compiling ([C0009]) | nothing | docs/61 |

There is no stack guard word (canary): no generated function keeps an unchecked array in its frame. The slots of `@no_alloc` have a tested index.

## By system

| | Linux x86-64 | Linux aarch64 | Windows x86-64 | macOS x86-64 |
|---|---|---|---|---|
| The system chooses the place of the program | yes (`ET_DYN`) | yes (`ET_DYN`) | yes (`DYNAMIC_BASE`, `HIGH_ENTROPY_VA`, relocations) | the place of the libraries and of the stack; the program is linked as docs/42 says |
| No memory that may be written and run | yes, `PT_GNU_STACK` without run | yes | yes | yes, each segment `r-x` or `rw-` |
| Constants and addresses read-only once it starts | yes | yes | constants | constants |
| A call by address must name a function | no | no | yes (Control Flow Guard, with its table) | no |
| Read in the file by | `lumescada34_ok.src` | `lumescada34_ok.src` | `lumescada34_ok.src` | `lumescada34_ok.src` |
| Seen in a running program by | `protections_ok.src` maps, place | the same under qemu | `lumescada34_ok.src` (0xC0000409) | the bootstrap on a Mac |

Nothing of this table has an option that turns it off in `lume build`. `lasm --flat`, which writes the form of the frozen seed (one segment, a fixed address), exists for
the comparison of the bootstrap with the seed and no command of `lume` uses it.

A program under systemd may have `MemoryDenyWriteExecute=yes`. No module of the library asks the system for memory
it may run: std/wasmrun reads the instructions of a module, it makes no code.

## What is not there

- The shadow stack of the processor (Intel CET, `GCS` of Arm) and `BTI` are not asked for.
- Linux and macOS have no check of a call by address: such a call is written only by the compiler, from a value that holds a function, or by `unsafe`.
- A kernel image (`@freestanding`) has the rights its own code sets up; [K0005] refuses a write over its code that is known when compiling.
- `--protect` hides names and texts. It is no protection of memory.

## How to look at a file

`readelf -lW program` on Linux: no `RWE`. `dumpbin /headers program.exe` on Windows: `Dynamic base`, `High Entropy Virtual Addresses`, `Control Flow Guard`.
`lume test tests/regress/protections_ok.src` and `lume test tests/regress/lumescada34_ok.src` do both without another tool.
