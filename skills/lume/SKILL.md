---
name: lume
description: How to write, check, test, prove and build programs in the Lume programming language (.src files) with the `lume` command installed on this machine. Use it whenever the user asks to write, read, debug, prove, compile or run Lume code. The installed `lume` is the only source of truth, and this file says how to ask it.
license: MIT OR Apache-2.0
allowed-tools: Read, Write, Edit, Glob, Grep, Bash
---

# Programming in Lume

This file is short on purpose. Lume gets a new delivery often, and no model has it in memory: the installed `lume` knows what is true on this
machine, and this file only says how to ask it. When this file and `lume` differ, `lume` is right.

## 0. The three rules

1. **Ask the installed Lume before you write.** Run `lume version`, then `lume manual ai short` (the builtins and modules of the tasks of every
   day). A name that `lume explain <name>` does not know does not exist here, even if another language or an older Lume has it.
2. **How far each thing can be trusted is written beside it:** `stable`, `tested` or `research`. `lume explain <name>` says it for a builtin or
   a function, `lume manual ai <module>` for a module, `lume <command> --help` for a command. Use `stable` by default. Say so when you use a
   `tested` module, and read what its row says it was run on. Never put `research` in a product (the `sentience` commands, the `lume_*` engines,
   `lconcurrency`, `ai_runtime`, `capsule`): `lume build --profile release` refuses it with [E0221].
3. **`lume manual ref` has only what works today**, with the syntax. Read it before the first program of a session.

## 1. What to ask, and when

| you need | ask |
|---|---|
| which module does a task (HTTP, JSON, a database, a window) | `lume manual ai for <word>`: the module, two functions, what the machine must have, and how far it can be trusted |
| the functions of one module | `lume manual ai <module>` |
| one builtin, one function, one error code | `lume explain <name>` or `lume explain <CODE>`: the wrong program, the right one, the command that tells them apart |
| what a command takes | `lume <command> --help` |
| what changed since the version before | `docs/what-may-break.md` of the installation |

A library module comes in with `use std/NAME` (`use std/http`, `use std/tls`, `use std/httpd`, `use std/json`). The program that is built is one
file and needs no Lume on the machine where it runs. Never invent a dependency: if `lume manual ai for <word>` has no row, say so.

## 2. The loop

```bash
lume check app.src            # until it prints OK; an error names file, line, column and a code
lume test app.src             # runs every `fn test_<name>() = <bool>`
lume run app.src
lume build app.src -o app     # `-o app.exe` makes a Windows program on any system
lume prove app.src            # the contracts and laws: proven, or told which is not
lume fmt app.src
```

`lume build --cert app.src -o app` writes `app.lcert`. **Status 0 means every contract and law is proven.** Any other status means the proof is
not whole, also when the program was written: read the message. `lume verify-binary app` is the check that counts, and it is the one to show.

## 3. The language in one program

Every line below was checked, tested, run and proved with the installed `lume`.

```lume
# A comment begins with #. One file is one program.
use std/json

const LIMIT: int = 100

fn clamp(x: int, lo: int, hi: int) -> int
    requires lo <= hi
    ensures result >= lo and result <= hi
= if x < lo then lo else if x > hi then hi else x

law clamp_stays_inside(x: int) = clamp(x, 0, LIMIT) >= 0 and clamp(x, 0, LIMIT) <= LIMIT

type Shape = enum Circle(r: int) | Square(side: int)

fn area(s: Shape) -> int = match s
    Circle(r)    => 3 * r * r
    Square(side) => side * side

fn total(xs: [int]) -> int = xs.fold(0, fn(acc, x) => acc + x)

fn test_clamp() = clamp(250, 0, LIMIT) == 100 and clamp(0 - 5, 0, LIMIT) == 0
fn test_shapes() = area(Circle(2)) == 12 and total([1, 2, 3].map(fn(x) => x * 2)) == 12

fn main()
    let user = {name: "Ana", age: 31}
    let older = {user with age: user.age + 1}
    print "{older.name} is {older.age}; a literal brace is {{ and }}"
    print match "42".parse_int()
        Some(n) => n + 1
        None    => 0
    let doc = json_parse("{{\"k\": [1, 2]}}")
    print if doc.ok == 1 then json_write(json_get(doc.value, "k")) else doc.err

main()
```

## 4. The mistakes a model makes in Lume

- **A Capitalized name is a constructor, never a variable.** `let Total = 1` is refused; write `total`.
- **Inside a text `{` begins a value.** Write `{{` and `}}` for the braces themselves. `{a, b}` with a comma is plain text.
- **`toint("12x")` answers 12 and `toint("abc")` answers 0.** For a text that comes from outside write `s.parse_int()`: `Some(n)` or `None`.
- **Lists and texts have methods:** `xs.len()`, `xs.map(f)`, `xs.filter(f)`, `xs.fold(z, f)`, `xs.reverse()`, `xs.sorted()`, `s.trim()`,
  `s.lower()`, `s.upper()`, `s.split(sep)`, `s.contains(t)`. There is no `list_len` or `str_trim`: the error message names the right one.
- **A function of the library often answers a record** (`{ok, value, err}`), not the value: `lume explain <name>` shows it. Look before you guess.
- **A parameter called `secret` or `secret_*` is a secret**, and a function whose name begins with `ct_` makes all its parameters secrets: no
  `if`, `match`, `/`, `%` or index on them ([C0009]). Compare with `ct_eq`. Use such a name only on purpose.
- **A buffer is not a number or a text.** `buf_new(n)` given where `int`, `str` or `bool` is written is [T0001]: write `b: buf` or leave the type out.
- **Calls that wait say so** in the sheet (`blocks its caller until ..`). In a task (`scope s`, `s.spawn`) only the task waits.
- **`+`, `-`, `*` stop the program on overflow** (status 3). `+%`, `-%`, `*%` wrap.
- **Reserved words are never names:** `if then else elif let in var mut match not and or own with spawn do defer errdefer comptime quote splice
  scope shard fn pub priv use as type const law print requires ensures true false`.
- **Line endings are LF.** Comments begin with `#`.

## 5. Before you say a module is done

`lume check`, `lume test`, `lume fmt`, and `lume prove` when it has contracts or laws. Say what you ran and what it answered; if a step was not
run, say that too.
