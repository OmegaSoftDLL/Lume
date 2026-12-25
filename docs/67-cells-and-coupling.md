# Cells and coupling: the plan

Asked for by the owner on 2026-12-25: Lume has to couple with every system, understand it, take its shape, and work as an organism of many cells.
This page is a plan. A row says "there is" only for what is in the repository; the rest is ledger 885 to 890 and is not written yet.

## The four abilities

| Ability | There is | Missing |
|---|---|---|
| Understand: read what a system offers | `lume adapt` (C, Rust, Go, Python, Java, JavaScript, TypeScript, .NET, SQL, OpenAPI), one file at a time; `lume chameleon` tells the doors of this machine | one command that is pointed at a thing nobody described (a library, a `.jar`, an address, a database that runs) and finds out what it is (885) |
| Couple: use it | the doors of docs/59; clients of databases and queues; gRPC, HTTP, serial port, raw Ethernet | what comes back from outside is believed. A membrane checks it against a written contract at each call (886) |
| Take its shape: become part of it | `lume morph` translates functions of nine languages; Lume runs inside Node, as a library of C, in a browser, in a kernel | replacing a living system one function at a time, the old and the new side by side, until they agree (887) |
| Many cells: one program, many bodies | lanes, `std/supervise`, `std/jobs` (actors), `std/confine`, `std/wasmrun`, the change of program of `std/httpd` while it serves | one idea that joins them: the cell (888 to 890) |

## The cell (888)

A cell is a part of a program with a memory of its own, a list of what it may touch, and a contract for each message it takes and gives.

- The compiler knows the messages of every cell. A message nobody takes, or an answer of another type, is an error of `lume check`.
- Where a cell lives is chosen when the program is built or started, and its source does not change: a lane, a process, another machine, a WebAssembly plugin.
- A cell that breaks takes nothing with it: its supervisor starts it again, and who waited for it gets an error, never silence.
- What a cell may touch is enforced by the system (`std/confine`), not only by the compiler.

## A body that changes while it lives (889, 890)

- 889: a cell is replaced by its next version while the others work. The two contracts are compared first: a version that asks for more, or promises less, is refused before it starts.
- 890: cells on several machines find each other, know each other by key, and go on when one machine is gone.

## The order

1. 888, the cell in a lane and in a process of one machine: everything else stands on it.
2. 886, the membrane: the contract of a cell is the same thing as the contract of a foreign function.
3. 889, the change of a living cell.
4. 887, the replacement of a foreign function: a cell whose old version is in another language.
5. 885, finding out what a thing is.
6. 890, several machines.

## When an item is done

Each has a test that breaks something on purpose, on Linux, Windows and macOS: a cell is killed in the middle of an answer, a foreign function lies
about its result, a new version promises less, a cable is pulled. A demonstration in which nothing fails proves nothing.
