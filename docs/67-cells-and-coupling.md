# Cells and coupling

Asked for by the owner on 2026-12-25: Lume couples with every system, understands it, takes its shape, and works as an organism of many cells. This page says what
is written for it (ledger 885 to 891), how the parts fit, and what each one does not do. The first lines of each module have all its functions.

| Ability | Where |
|---|---|
| Understand: find out what a thing is, and write the module that uses it | `lume adapt THING`, `std/discover` |
| Couple: what comes back from another language or machine is checked at each call | `std/membrane` |
| Take its place: a function of another language is replaced by one in Lume while the system lives | `graft` of `std/membrane`; `lume morph` translates the function |
| Many cells: parts that share no memory, take messages and may end without taking the others with them | `std/cells` |
| A cell in another place: a process, a box the system enforces, another machine, a WebAssembly plugin | `std/cells`, `std/confine`, `std/cellnet`, `std/cellplug` |
| A cell that goes on from its state when its machine is gone | `tablenet_cell` of `std/tablenet`: the state is in a table that another machine keeps |
| A cell that changes while it lives | `cells_replace` |

## Understand: `lume adapt THING`

```
lume adapt ./libz.so -o zlib.src          a native library: what it exports, with the types of a header that stands beside it
lume adapt app.jar                        a Java archive or class: the static methods, with their types
lume adapt Tool.dll                       an assembly of .NET: the public static methods
lume adapt filter.wasm                    a WebAssembly module
lume adapt shop.db                        a database of SQLite: a module for each table
lume adapt postgres://user@host/base      a PostgreSQL or MySQL server that runs
lume adapt https://host                   an address: OpenAPI is looked for where it usually is
lume adapt 10.0.0.7:5672                  an open port: which protocol answers there, and the module of the library that speaks it
lume adapt python:math                    a module of Python, or of Node (`node:path`)
```

The thing is told by its content, not by its name. A port is only listened to, and asked the first question of a protocol; no password is tried. What nothing recognizes is said so,
with what was seen. `--json` gives the same for a program.

## The membrane

A foreign function with a contract for what goes in and one for what comes out. A result of another type, or one that breaks the contract, is an error with the side that is to blame,
never a value that goes on through the program. A side that breaks its word too often is left alone for a while.

```lume
let price = {membrane("price", door, |n: int| "[{n}]", |t| membrane_int(t)) with takes: |n| n > 0, gives: |n, p| p >= n}
match membrane_call(price, 3)
    Ok(p)    => ..
    Err(why) => ..       ## "price: the other side broke the contract: .."
```

`graft(name, old, new)` runs the old function and the new one side by side. The old one answers until so many calls agreed one after the other; then the new one does. A difference
seen later gives that call the answer of the old one, and goes back. Both run for one call, so it is for functions that compute or read.

## The cell

A memory of its own, a list of what it may touch, and a contract for each message it takes and gives.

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

- A cell that ends takes nothing with it: who waited gets the reason, the message is not sent again, what had not reached it goes to the next one, and that one starts from `init`.
  What `init` holds is kept as it was at `cells_open`.
- A message or an answer that breaks its contract is an error. What a cell says is checked word by word, and never becomes an address.
- `cells_call(body, kind, message, ms)` takes the kind in the place of its name: `lume check` then refuses a message that the cell does not take ([T0616]) and knows the type of the answer.

## Where it lives

The source of the cell is the same in each place; one field says where.

| Place | How | What it may touch |
|---|---|---|
| a process | nothing to write | what the program may |
| a box | `box: confine_limits(ms)` | its own folder, and no network but what the box grants |
| another machine | `far: cells_there(my_key, [cells_at(host, port, public)])` | what that machine gives it (`may`, `allow`, a box there) |
| a WebAssembly plugin | `plug_cell(name, wasm, plug_options())` in the place of `cells_kind` | its own state, the clocks and random bytes |

A lane is a process too, so it is not another place.

**Another machine.** The machines know each other by key; the connection is Noise IK (`std/noise`), and who has no key that is allowed gets no answer. The values go with the names of
what they are made of (`std/lumewire`), so the two programs may be different ones that share the types of the messages. When the machine is gone, who waits is told, and the cell begins again
at the first place of the list that answers. There is no copy of the state on two machines: what a cell held goes with its machine, unless `cells_replace` moved it before.

**A plugin.** The module is a program in Lume (`std/plug`, built with `--target wasm32-web-dom`) or in another language (WASI preview 1, taken with `plug_text`). It runs from its beginning for each
message, and its whole state is given to it and taken back: it keeps nothing the program does not see, and a message that fails changes nothing. The machine that runs it is `std/wasmrun`,
in Lume, inside a cell. The price is time: the start of a module for each message.

## A cell that changes while it lives

`cells_replace(body, kind, cells_replace_options())` puts another version in the place of a cell while the others work. The two contracts are compared first, over the messages the cell has
seen and values near them: a version that asks for more or promises less is refused, and nothing changes. The new one goes on from the state of the old one (`moves` changes its form), and
what waited goes to it. For the first messages the old version stays asleep: when the new one ends or breaks a contract, the old one comes back and does those messages again.

The comparison `cells_replace` makes uses examples: it finds a contract that differs on one of them. For every value there is the prover:
write the four contracts as functions and ask

```
lume prove --replace=old_takes,old_gives,new_takes,new_gives cells.src
```

It answers `proven, for every value` for each of the two questions (the new version takes every message the old one takes; it promises no less of its
answers), or the value for which it is not so, and ends with status 0 only when both are proven. What the prover does not decide (contracts over texts,
products of two variables) is said so, and the examples stay the check.

## How it is tested

Each test breaks something on purpose: a cell is killed in the middle of an answer, a foreign function lies about its result, a new version promises less, a machine goes silent, a stranger knocks,
a plugin never ends. The files are `cells_ok`, `cellnet_ok`, `cellplug_ok`, `noise_ok`, `lumewire_ok`, `membrane_ok`, `discover_ok` and `discover_sqlite_ok` of `compiler/stage1`; `scripts/cells_selftest.src` for the box, `scripts/cellplug_selftest.src` for the plugins and
`scripts/adapt_selftest.src` for the command `lume adapt`.
