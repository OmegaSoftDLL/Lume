# Compatibility and support of the 1.x line

What a project written in Lume may count on while the version begins with 1. (LumeSCADA D4 and process 8, ledger 1021 and 1016.)

## What stays

1. A program that `lume check` takes and that runs without `unsafe` on a public version 1.x compiles, and gives the same answers, on every later 1.x. The exceptions are the
   ones of the next section, and each is written in [what-may-break.md](what-may-break.md) before the version goes out.
2. The names, the order of the parameters and the meaning of every builtin and of every library function marked *stable* in `lume manual ref` stay. `lume channel add` compares
   the library with the version before and refuses the version when one is gone and the text does not name it.
3. The code of a message (`[T0616]`) keeps its meaning. Its words, and the place it names, may get better.
4. The options and the exit status of the commands marked *stable*, and the names of the fields of `--json`, stay. New fields may come.
5. *Tested* means that it runs in our tests on the systems it names, and may still change, with a line in what-may-break. *Research* promises nothing.

## What may change

- A fault that let a wrong program through. The compiler then refuses what it took in silence: the text says which programs, with an example and the change to make. This is the
  only change that may refuse a program of yours, and it names a program that would have stopped, or answered wrong, when it ran.
- A security fault, at once ([security-notices.md](security-notices.md)).
- The numbers of the version note, the assembly, the size and the speed of a program.

A program we break by mistake is a regression: it is corrected before anything else, and the program is kept in `tests/regress`.

## How a project protects itself

- `.lume-version` in the folder of the project names the version that builds it; the next delivery changes nothing there until the file does ([58-channels.md](58-channels.md)).
- `lume channel set daily OLD --back` returns to the version of before.
- `lume channel breaks NEW` tells what may break before a move.
- `scripts/regression_gate.src` builds the programs of a project with two versions side by side and compares refusals, time and memory.

## How long a version is corrected

| Version | Corrections of faults | Corrections of security |
|---|---|---|
| The newest public 1.x | yes | yes |
| The one before it | no: the correction is in the newest | yes, for 90 days after the newest went out |
| Older ones | no | no: move to the newest, which section 1 makes possible |

A daily delivery (`2026.52`) is corrected by the next one. The deliveries of before stay installed beside it.

## Who can keep it

How the compiler is made is in [60-compiler-architecture.md](60-compiler-architecture.md), how it is built from the seed in [43-trust-root-and-reproducibility.md](43-trust-root-and-reproducibility.md), what was
asked and what was answered in [47-request-ledger.md](47-request-ledger.md), with an issue on GitHub for each row. Nothing that is needed to build a version is outside of the repository.
