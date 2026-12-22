# The description of the repository on GitHub

Prepared for ledger 391. Nothing here is published: the description, the topics and the release are changed on GitHub only by the
owner's order, after the battery of the three systems (ledger 417). Each sentence below is held to the repository the way the README is:
what it names is in [docs/61](61-memory-safety.md), with the test beside it.

## Description (the "About" line, at most 350 characters)

Lume v1.2.0: a self-hosted language (100% Lume, no C) with contracts proven and re-checked by an independent kernel. Memory safety by a
collector and run-time checks, with compile-time rules for buffers, resources, secrets and unsafe code; every claim names its test
(docs/61). Native on Linux, Windows and macOS.

## Topics

`programming-language` `compiler` `self-hosted` `formal-verification` `memory-safety` `systems-programming` `constant-time`
`windows` `linux` `macos`

## The paragraph on memory safety for a release note

What keeps the values of a Lume program correct is its collector and the checks of its runtime: an index, the kind of a value, a
reference into an arena and an addition that does not fit 64 bits stop the program with a message. On top of that the compiler refuses a
buffer with two writers, a `resource type` that is not released, an rc given to a task, an address outside `unsafe`, and a branch on a
secret. Against Rust, row by row and with the test of each row (docs/61, section 10): Rust is stronger in 9 rows, because it decides when
it compiles what Lume decides when the program runs and because it needs no collector; the two are equal in 9; Lume is stronger in 6
(overflow checked in every build, resources that cannot be forgotten, secrets wiped from the heap, the stack and the registers, no time
that depends on a secret, the unsafe code of a dependency refused unless the project grants it, memory shared between processes); one is
mixed. Kernels and WebAssembly were not shown in that run. Not there yet: programs without the collector, maps of the stack for the
collector, files and sockets as resources, a UEFI kernel started by a firmware.

## What the description must not say

- "zero-GC" or "no garbage collector": every ordinary program has the collector.
- "Rust-grade" or "as safe as Rust" without the table: the comparison is the table, row by row.
- a count of tests, gates or applications that `tests/docs/claims_gate.src` does not derive from the repository.
- the qualification result without its version: the signed dossier is of v1.1.0.
