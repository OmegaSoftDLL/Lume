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

A cell is a part of a program with a memory of its own, a list of what it may touch, and a contract for each message it takes and gives. The library is
`std/cells`; the first lines of the module have all its functions.

```lume
use std/cells
use std/confine

type Msg = enum Add(n: int) | Total

fn take(total, m) = match m
    Add(n) => cells_reply(total + n, total + n)
    Total  => cells_reply(total, total)
fn kinds() = [{cells_kind("count", |z| 0, take) with gives: |m, a| a >= 0, box: confine_limits(3600000)}]
fn go() =
    let body = cells_open(cells_options(), kinds()) in
    let r = cells_ask(body, "count", Add(5), 30000) in
    let z = cells_close(body) in
    if r.ok then str(r.v) else r.err

let served = cells_main(kinds())
print go()
```

- Where a cell lives is one field: without `box` it is a process with the rights of the program; with it, the program is started again inside a box the
  system enforces, and reaches no file but its own folder and no network but what the box grants. A lane is a process too, so it is not a third place.
- A cell that ends takes nothing with it: who waited gets the reason, the message is not sent again, what had not reached it goes to the next one, and that one starts from `init`.
  What `init` holds is kept as it was at `cells_open`.
- A message or an answer that breaks its contract is an error. What a cell says is checked word by word, and never becomes an address.

Missing: the compiler does not know the messages of a cell yet. A message nobody takes, or an answer of another type, has to be an error of `lume check`;
today the `match` of the cell finds it, while the program runs. The places "another machine" and "WebAssembly plugin" are not written either: they need a form of the messages that does not
depend on the program (today both sides are the same program).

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
