<!-- {% raw %} -->
# Lume Reference (factual; the version is the one `lume --version` names)

This is the reference of what works today. It contains no roadmap and no vision material: that is in
`lume manual vision` and in the other chapters, which mix both. Every example below is run by
`tests/docs/ref_examples_gate.src` (in the test suite) with the installed toolchain; the block under each example
is its exact output.

Status labels: **stable** = Linux x86-64 and Windows x64, same behavior; **linux** / **windows** = that platform
only; **tested** = works, the API may still change (a module marked stable keeps its functions and what they answer: a change is written first in docs/what-may-break.md); **privileged** = needs root (Linux) or an elevated
process (Windows); **kernel** = only inside an `@freestanding` kernel (section 7a).

Every builtin a program can call is listed here (the table `compiler/stage1/builtins_table.src`, column doc, is
checked against this file by the builtins gate); runtime routines no program calls and names only the compiler
produces are left out.

## 1. Programs and commands

A program is a `.src` file. Top-level `print` lines run in order. `lume run f.src [args]` builds and runs it,
`lume build f.src -o out` writes a native executable (`out.exe` on Windows; a name in `.exe` is compiled for Windows on every system), `lume test f.src` runs every
`fn test_*()` that returns a truth value, `lume check f.src` type-checks without running, `lume fmt f.src` formats
in place (`--check`, `--stdout`), `lume manual [chapter]` prints the manual (`--pt` in Portuguese). `lume run --profile f.src` prints per function
the self and total time, calls and allocations, and the GC time, on stderr at exit (inlined functions count in their
caller; `LUME_FL=off` keeps them; a tail loop is one call); with `--flame=f.svg` or `--flame-memory=f.svg` before the source it draws where the time or the memory went. `lume debug [--commands FILE] [-x CMD]... f.src` runs it
under the debugger: breakpoints on a function or FILE:LINE, `step` / `next` / `finish` / `continue` from line to line,
`bt` with each frame's line and arguments, `args`, `locals`, `print NAME` (`NAME.field`, `NAME[0]`), `inside NAME`, `list`, `frame N`, `up`, `down`, `mark` (ends an answer),
`output FILE` (write to FILE, appending), and a stop on a run-time
error; text commands, output on stderr (an AI drives it with `-x`). `lume debug --dap` serves the same debugger over
the Debug Adapter Protocol on stdin / stdout (Content-Length framing or one JSON per line): launch, breakpoints by
line or function, stackTrace, scopes, variables, evaluate, continue, next, stepIn, stepOut; events stopped (breakpoint,
step, exception on a run-time error), output, exited, terminated.

`lume verify [--jobs=N] a.src b.src ...` runs check, test, prove, the format check and certify on many files in N processes
(default 2); a folder in the list means every `.src` and `.lume` under it, as in `lume check --changed` (`lume verify .`);
each file's result is cached by the SHA-256 of its whole bundle and of the tools, so after a change only
the changed module and the files that import it run again. The tests of an imported module run once, with its own
file: they are left out of the files that import it when that module is in the list (or belongs to the library, which
comes tested); a module that is not in the list is tested with the file that uses it. Each line shows the time of every step
(`ok   a.src  (check 0.030 s, test 0.124 s, prove 0.014 s, fmt 0.017 s, certify 0.027 s)`), so a slow step stands out;
a file without contracts has nothing to certify and passes that step (its certificate has no row and says `no row`).

Packages: `lume pkg publish [dir] --store=DIR` runs the package's own checks (`lume test` on every file with a
`fn test_`, `lume prove` on every file with contracts; a package with dependencies is checked beside them, resolved
from the same store) and stores NAME/VERSION immutably with its SHA-256. `lume pkg add NAME@REQ` writes
`name = "REQ"` under `[dependencies]` (REQ: `1.2.3`, `^1.2`, `~1.2.3`, `>=1.2`, `<2`, a comma-joined list such as
`>=1.2, <2`, or `*`). `lume pkg install --store=DIR` resolves the manifest and every package's own dependencies (the
version `lume.lock` names while it still fits, else the highest stored version that meets every requirement; a
conflict names each requirement and who made it), checks each copy against its published hash and the hash in
`lume.lock`, runs each package's own tests and proofs, and only when all pass fills `lume_modules/` and writes the
versions and hashes into `lume.lock`. A refused install changes nothing; `--allow-failing` installs anyway, with a
warning. `--update` ignores the lock and takes the newest versions; `--locked` refuses any change to the lock (CI).
`lume pkg resolve [dir] --store=DIR` prints the versions install would take and changes nothing. `use NAME` finds an
installed package, also from inside another one. The store can also be named by `LUME_PKG_STORE`.

Remote registries: `--registry=https://host/path` (or `[registry] url = "..."` in `lume.toml`, or
`LUME_PKG_REGISTRY`) names an index registry: `lume-index.toml` at its root holds one `[[package]]` table per version
(`name`, `version`, `archive`, the archive's `sha256`, the files' `hash`, `deps = ["util ^1.0"]`). The index and the
archives are fetched with `std/http` (HTTPS: TLS 1.3, the certificate checked against the system roots and the host
name; plain `http://` only to this machine unless `--allow-http`); a directory path works the same way without the
network. Each archive (a ustar `.tar.gz` that `tar` also reads, holding only `lume.toml` and `NAME.src` files) is
checked against the index's SHA-256 BEFORE anything is extracted, kept in the cache (`--cache=DIR`, `LUME_PKG_CACHE`,
default `~/.lume/pkg-cache`), then staged, tested, proved and installed exactly like a store package; `lume.lock`
records each archive's URL and SHA-256, and a published version whose archive changed is refused. `--registry=git+URL`
reads an index registry kept in a git repository and pins its commit in `lume.lock`. A dependency
`name = { git = "URL", rev = "REV" }` (written by `lume pkg add NAME --git=URL [--rev=REV]`) is fetched with the
system `git` (started directly, no shell) and pinned to its commit in `lume.lock` until `--update`. With a complete
`lume.lock` and cache, `--offline` installs without the network. `lume pkg publish [dir] --registry=DIR` runs the
package's checks, writes `DIR/NAME/NAME-VERSION.tar.gz` and adds the version to `DIR/lume-index.toml`; serve DIR with
any static web server, or commit it to a git repository.

Signed packages: `lume pkg keygen [FILE]` makes an Ed25519 signing key (default `~/.lume/pkg-signing.key`, readable by
you only; it is never replaced) and prints the public key, `lume pkg pubkey [FILE]` prints it again. `publish
--registry=DIR` then signs the version (`--key=FILE`, `LUME_PKG_KEY`, or the default file when it exists): name, version,
archive SHA-256, file hash and dependencies. `install` refuses a signature that does not verify. `lume.lock` keeps the
key, and a later version with another key, or with none, is refused unless you pass `--trust-new-keys`. To decide from
the first install on, name the key in `lume.toml`: `[trust]` and `base = "KEY"` (several keys with commas). Without
`[trust]`, the first install believes the index. A local store (`--store=`) is not signed.

Official examples: `examples/topics/*.src` (one file per topic, each run by `lume test`) and
`examples/diagnostics/` (for a diagnostic code, `CODE_name.bad` gives it and `CODE_name.fixed.src` is the corrected
program); `tests/docs/examples_gate.src` runs all of them on every release.

```lume
fn square(x) = x * x
print square(7)
```
```output
49
```

## 2. Syntax

- `fn name(a, b) = expr`, `pub fn` (exported), `priv fn` (private to its module), `const NAME: T = expr`,
  `type T = A(x) | B(x, y)`, `use module`, `use module as alias`, `use module (name, name)`, `use std/NAME` (always the standard library's NAME, even when the project has a NAME.src), `## comment` (to the end of the line).
- Expressions: `let x = e in body`, `if c then a else b`, `match v` with one `Pattern => expr` per line,
  `fn(x) => expr` (a closure; captures variables), `{a: 1, b: 2}` (record), `r.a` (field), `{ r with a: 3 }`
  (a copy with a field changed), `[1, 2, 3]` (a list), `Cons(h, t)` / `Nil`.
- Integers are 64-bit; an overflow stops the program (exit 3). `/` truncates toward zero, `%` has the sign of the
  left operand. `*` `/` `%` bind tighter than `+` `-`. Comparisons and `and` / `or` / `not` give booleans, printed
  as `true` / `false`. A function whose answer is a comparison answers a bool with `-> bool` written or not, with a name or
  without one, and so does a function received as `v: fn(int) -> bool`: arithmetic on it (`fn small(q: int) = q < 3`, then `small(2) + 1`) is `[T0001]`; write `if small(2) then 1 else 0`.
  A name of the top level keeps the type of its value as a name inside a function does: `let b = small(1)` and then `b + 1`, at the top
  level or in a function, is `[T0001]` too.
  What a function gives is known by the result type written for it, whatever the type: a list, a record, an enum, a tuple, a name of a
  type, a function. That holds for a function received as a parameter (`v: fn(int) -> [int]`: `v(1) + 1` is `[T0001]`), also a
  parameter of a function with no name, of a function inside another and of a method; for a function in a field of a record
  (`type Box = {f: fn(int) -> bool}`, `(b.f)(1)`); for a name whose `let` writes the type or binds it to a function of the program, to a
  function written in place or to a call that answers one; and for what a function answers (`fn mk() -> fn(int) -> bool`: `(mk())(1)`, and
  `v: fn(int) -> fn(int) -> bool`: `(v(1))(2)`, are bools). Where no result type is written (`v`, `v: fn(int)`, a type parameter as in
  `fn(int) -> T`, a function taken out of a list or a map) the value is `any`: it is used as it comes and checked when the program runs.
  A tuple is no number, no text, no bool and no list (`[T0001]`), and a name bound to a call keeps the list or the tuple the result type
  says: after `let (a, b) = f()` with `f() -> (int, str)`, `a` is an int and `b` a str.
- Strings are bytes (UTF-8): `count` counts bytes, `+` joins two strings and nothing converts implicitly
  (`str(x)` makes a string, `toint(s)` reads one).

```lume
type Shape = Circle(r) | Rect(w, h)
fn area(s) = match s
    Circle(r)  => 3 * r * r
    Rect(w, h) => w * h
print area(Circle(2))
print area(Rect(3, 4))
let p = {x: 1, y: 2}
print p.x + p.y
let q = { p with y: 10 }
print q.y
print 7 / 2
print 0 - 7 / 2
print 7 % 3
```
```output
12
12
3
10
3
-3
1
```

## 2a. Statements, sequences, errors as values, declared sizes, traits

Since 2026.51.18. These forms work on every system that the native compiler reaches.

| Form | What it is |
|---|---|
| `var n = 0`, `n += 1`, `while c`, `loop`, `for x in xs`, `for i in 0..n step 2`, `break`, `continue`, `return` | statements in a block written by indentation; a `for` goes over a range, a list, a text, a map or a set |
| `outer: for ..` with `break outer`, `break v`, `for .. else` | a loop with a name, a loop that gives a value, and what it gives when no `break` ran |
| `[f(x) for x in xs if c]`, `{k: v for ..}` | a list or a map made from another |
| `xs[a..b]`, `xs[a..=b]`, `xs[-1]` | a part of a list or a text; a negative index counts from the end |
| `x in xs`, `a ** b`, `0 < x < 10` | membership, power, comparisons in a chain (each value is worked out once) |
| `\|x\| x * 2`, `xs.each \|x\| ..`, a `fn` inside a `fn` | closures and inner functions |
| `fn f(x, by = 2)`, `f(by: 5, x: 1)`, `fn g(xs: ...int)`, `g(...list)` | defaults, arguments by name, any number of arguments |
| `Some(n) if n > 5`, `1 \| 2`, `[a, b, ..]`, `{x, y}`, `all @ [a, ..]`, `1..9`, `'a'..='z'` | patterns of `match` |
| `T ! E`, `type E = error ..`, `fail E1`, `f()?`, `f() catch v` | errors as values: `Ok(v)` or `Err(e)` |
| `T?`, `a?.b`, `a ?? b`, `guard let x = e else ..` | a value that may be missing: `Some(v)` or `None` |
| `u8` `u16` `u32` `u64` `u128` `usize` `i8` `i16` `i32` `i64` `i128` `f32` | numbers of a declared size, looked at where they arrive: `let`, fields, arguments, results, the items of a list, an option, a map or a set. Any other value is [T0608]. What `+`, `-` and `*` give has to fit the size too: `u8` 200 + 100 stops the program |
| `e as T`, `e as? T`, `e as! T` | to a number, `str`, `bool`, a range type or a `distinct` one: stops when it does not fit, gives an option, cuts the bits |
| `type Age = int in 0..=150`, `qty: int in 1..5`, `kind: str in ["a", "b"]`, `x: int where x > 0` | range and condition types |
| `type Uid = distinct int` | another type over the same word: `Uid(7)`, `u.raw()`; it does not mix with `int` ([T0604]) |
| `type Hour = mod 24` | numbers that go round: `Hour(23) + Hour(5)` is `Hour(4)` |
| `[T; n]`, `[v; n]`, `fn dot[n: int](a: [int; n], b: [int; n])` | a list of n elements, a list filled with v, a length with a name |
| `prop name: T = e`, or `get = e` and `set(v) requires c = self.f = v` | a property of a record: read and written as a field |
| `@derive(Show, Eq, Ord, Hash, Clone, Default, Serde)` | the usual functions, written by the compiler |
| `@derive(Serde)` | `v.to_json()`, `T.from_json(text)`, `v.to_value()`, `T.from_value(j)` and, for a type of plain fields, `T.from_row(names, cells)`. Reading gives `T ! str`, and the error names the place: `$.lines[2].price: a number is wanted, not a text`. A `T?` may be missing or `null`, a field with a default may be missing, a decimal keeps its digits. `impl Serde for T` writes a form of its own |
| `type Order = schema "shop.sql"`, `schema "shop.sql#orders"` | the type that a file describes: a table of SQL, a message of Protocol Buffers, a JSON Schema or an example in JSON, a CSV with a header. The path is from the folder of the source; the name after `#` picks one of several. The file is read when the program is compiled, and a file that does not fit is [R0211] |
| `decimal`, `decimal(12, 2)` | a number kept digit by digit, as a type of a field, a parameter or a result: more digits than declared are refused, never rounded |
| `text.find(part)`, `xs.find(f)` | the place of a text in a text, or the first item that f accepts: `Some(v)` or `None` |
| `f64[m/s]`, `int[px]`, `unit px`, `unit knot = km/h` | units of measure: the SI ones and their usual multiples are there, others are declared. `*` and `/` make the unit of the answer, `+`, `-` and comparisons want the same one ([T0610]). `x as f64` takes the unit off; nothing is left of it when the program runs |
| `fn sq[u: unit](x: f64[u]) -> f64[u^2]` | a function for every unit |
| `using h = open(p)`, `using h = e with f` | closes h at the end of the block, whichever way the block ends (`return`, `fail`, `break`), the last one first: by `drop` of its type, by a method or a function `close`, or by `f(h)`. A type that nothing closes is [T0611] |
| `impl Drop for T` with `fn drop(self)` | a value of T is dropped once, when the variable, record, list, map or option that holds it ends or gets another value; first its own `drop`, then what it holds. What is answered, stored or given to an `own` parameter moves and is dropped there; any other parameter only reads |
| `-> T ! str`, `fail "text"` | an error that is only a text (or an `int`) |
| `trait T`, `impl T for X`, `impl X`, `trait B: A`, `const N: T`, `type U`, `Self.U` | methods, with a body of their own when the `impl` gives none; constants and types of a trait; a trait that asks for another |
| `impl Add for X` (`Sub` `Mul` `Div` `Rem` `Neg` `RAdd` `RSub` `RMul` `RDiv` `Eq` `Ord` `Index` `Show`) | the operators, `x[i]`, and how `print` and `str` write the value |
| `fn f[T: Ord + Show](a: T)` | a generic function; the bounds are looked at where it is called |
| `r.f(x)` | the function f of the program or of the library called with r first, `f(r, x)`. When r is a record and its field f holds a function, that function is called with x: `ctx.record(1, 2)` is `(ctx.record)(1, 2)`. What the type of r says decides while compiling; when the type is not known and another f is visible, the value decides when the program runs |
| `r"a\n"`, `'a'`, `{x:.2}` | raw text, a character, a value written with two decimals |
| `"a {x} b"`, `"a ${x} b"` | the same text: both forms are the rule, `{x}` is the usual one. What is in the braces is a hole when it begins with a letter, a digit, `(` or `[` right after the brace and can be an expression: `{x + 1}`, `{r.name}`, `{x:>5}`. `{}`, `{ x }`, `{-x}` and `{"a":1}` are text |
| `"{{x}}"`, `"\{x\}"`, `"\${x}"` | the braces themselves: `{x}`, `{x}` and `${x}`. Write `\{` when one brace stands alone and `{{` .. `}}` in pairs. A `}}` that pairs with nothing is refused (`W0006`): what it writes would depend on the rest of the text; one brace alone is `}`, two are `}}}}` |
| `"${secret:"` | text, since no brace closes it; `"${secret:X}"` is a hole and asks for a name `secret` ([R0200]). Write `"$\{secret:X}"`, or raw text |
| `r"${secret:X} {a} \n"` | raw text: no holes and no escapes, for SQL, JSON, regular expressions and the formats of other programs. It has no way to write `"`; `""".."""` takes quotes and several lines, but its holes are holes |
| `let r = 1..5`, `1..=5`, `1..10 step 3`, `5..` | a range is a value: `r.len()`, `3 in r`, `r.to_list()`, `r.map(..)`; it is written with the end outside, `1..=5` as `1..6`. One without an end goes into `for`, `take`, `zip` and the like |
| `Point(x, y: 0)`, `Rect(h: 2, ..)`, `6.. => e` | parts of a record or a variant by name, and a range without an end, in a pattern |
| `for own x in xs` | each item is owned by its turn |
| `list[T]` | the same type as `[T]` |
| `re"(?<year>\d{4})-(?<month>\d\d)"` | a regular expression checked when the program is compiled ([P0005] tells the column). `r.find(s)` gives `Some(m)` with `m.text`, `m.start`, `m.stop` and a field for each named group (`T?` when the group may be missing); `r.find_all(s)`, `r.is_match(s)`, `r.full(s)`, `r.split(s)`, `r.replace(s, "$<year>")`. It is a pattern of `match` too, with the groups as names. The time grows with the text and never explodes |
| `macro unless(cond, body)` with `quote` | a new form of the language: `$name` puts the argument in its place, `body` takes the indented block of the call, and the names the macro makes are its own. An error in it is [P0006]. `lume expand app.src` shows the program that is left |
| `when target.os == "windows"` .. `elif` .. `else` | a choice made when the program is compiled, at the top level, in a function or as a value (`when c then a else b`): the branch not taken is not even read. It knows `target.os`, `target.arch`, `target.bits` and the constants of the program |
| `comptime` and a block | constants, functions and `assert` worked out when the program is compiled; the program holds the values only. `comptime (expr)` and `let x = comptime` with a block are the same in one place |
| `fn vec[T, n: usize]() -> [T; n]`, `vec[int, 3]()` | a value in brackets, known when the program is compiled. Without brackets it comes from the argument: `fn dot[n: usize](a: [int; n], b: [int; n])` refuses lists of different lengths |
| `rule path(x, z) when EDGE(x, y), path(y, z)` | with `use std/rules`: the rules of one name are a function that gives every answer, `path()`. Conditions: another rule, a list of the program, a record by name (`people(name: n, age: a)`), `_`, `not p(x)`, `a > 50`, `let d = a + b`. A name the program does not have is a parameter: `reach(start: [1])` ([P0007]) |
| `run "ls -la" \| lines \| filter it.ends_with(".src")` | with `use std/sh`: programs and stages in one expression. `\| run ".."` joins two programs with a pipe of the system; `< path`, `<<< text`, `> path`, `>> path`; a hole is one argument whatever it holds, and no shell reads the text. Stages: `lines`, `text`, `ok`, `code`, `save path`, `append path` and every function on lists; `it` is the value. A program that fails stops this one, or is an error with `catch` and `?` ([P0008]) |
| `rc(v)`, `arc(v)`, `r.downgrade()` | a value with several owners: the count goes up where the name is given to another name, a list or a record, and down where a name ends; the last one drops the value (`impl Drop`). `r.strong_count()`, `r.get()`, `r.drop()`; `w.upgrade(other)` of a `weak`. Fields, methods, indexes and loops take the value inside |
| `cell(v)` | a place whose value changes: `c.get()`, `c.set(v)`; type `cell[T]` |
| `mutex(v)`, `rwlock(v)`, `atomic(n)` | with `use std/sync`: `using g = m.lock()` then `g.get()`, `g.set(v)`; `m.with(f)`, `m.update(f)`; `l.read()`, `l.write()`; `n.add(1)`, `n.cas(old, new)`, `n.load()`. Types `mutex[T]`, `rwlock[T]`, `atomic[int]` |
| `shared_words(n)` | n whole numbers that processes change together, each operation at once: `load store add sub swap cas max min wait len`. Make it before the processes start |
| `shared_box(bytes, v)` | any value under a lock, for processes: `load`, `store`, `update(f)`, `with(f)`, `lost()`. A process that ends while it has it leaves the last whole value and the next one goes on |
| `weak` (`r.downgrade()`) | a weak reference never keeps the value alive: when the last owner is dropped, or when no rc or arc is reachable any more and a collection has run, `w.upgrade(d)` answers `d`, and it stays that way |
| `b: &buf`, `b: &mut buf`, `&b`, `&mut b`, `own b` | a buffer has one name that changes it or any number of names that read it, in code with and without annotations: [O0011] given twice to a call that changes it, [O0013] used after a change through another name, [O0014] changed through `&`, [O0001] used after `own`. Copy plain data with `buf_slice(b, 0, buf_len(b))`, or use one name |
| `(unsafe f(..))`, `/ {unsafe}`, `unsafe fn` | required for whatever reads or writes at an address, calls the system or calls a function of C ([E0201], at the call). `lume fix --unsafe FILE` writes it, `lume audit unsafe FILE` lists it. In a kernel, `@mmio` and `@port` variables need none; a place outside of the variable stops with [T0608] |
| `/ {global}` | the effect of a function that reads or changes state of the top level (a `cell`, a `signal`, a buffer or an arena in a `let`, or a record, list or closure that holds one), also through what it calls. Inferred when no row is written; `/ pure`, or a row without it, is [E0200]; `shard`, `par for` and `kernel fn` refuse it. A `var` of the top level assigned in a function is [R0209]. Each process has its own copy of the state |
| `with alloc = a in body` | with `use std/arena`: what the body creates belongs to the arena `a` until the body ends; the result of the body is its way out and stays valid, the rest is freed and zeroed at once. A value made in the body and stored in a cell or a global older than the body is [O0020]; one that leaves by a way the text does not show (a function value, a method, a map, an array, a channel) and is still reached lives on. The bytes the body asks for count in the capacity (exit 12 past it). Another value than a live arena stops with 'invalid arena handle' |
| `let secret_k = ..`, `buf_wipe(b)`, `(unsafe text_wipe(s))` | keys: a new text or buffer of a `secret_` name is zeroed at the end of its scope when nothing else has it; the stack and the registers are zeroed after every `crypto_` builtin and after the outermost function that handles a secret. `buf_wipe(b)` zeroes the bytes of b and answers b; `text_wipe(s)` answers 1 when the bytes of the text were zeroed where they are (every other name of the same text sees the zeros), 0 for a literal of the program or a text of up to 7 bytes. `stack_copies(b)` (std/arena) counts what is left in the stack |
| `secret[T]` (T: `buf`, `str`, `int`) | a value that cannot leak by accident: `secret_seal(v)` copies v into locked memory, `secret_take(b)` also zeroes the buffer b. It cannot be printed, put in a text, compared with `==`, computed with, used in `if` / `match` / an index, or stored where the type is not `secret[T]` ([C0013]). `secret_len(s)`, `secret_eq(a, b)` (constant time, 1 or 0), `secret_live(s)` (1 until it is wiped) read it; `(unsafe secret_reveal(s))` gives the bytes in place, still under the constant-time rules [C0009], and `(unsafe secret_declassify(s))` a plain value. It is zeroed by `secret_wipe(s)`, at the end of the scope that made it, when its last name goes, and before the handler of a failure caught by `try`; `secrets_live()` counts the live ones. `LUME_WIPE=off` at the compilation turns off only the wipe at the end of the scope. A value of unknown type is stopped only when the program runs; a `secret[int]` and a text of at most 7 bytes are plain machine words once revealed |
| `resource type`, `using x = e`, `drop(x)`, `defer` | a value of a resource type must be released on every path ([O0004]). `using x = e` releases it at the end of the block, `drop(x)` at once, `defer f(own x)` on every way out; `defer drop(x)` drops once. `pub resource type` is accepted. Resource types of the library: `Arena` (`using a = arena_new(n)`, `arena_destroy(own a)`), the guards of std/sync (`using g = m.lock()`), `LaneSlot` of std/lane. A resource type without `impl Drop`, in a program that catches failures, held over code that may fail is [O0004]. Files, sockets, connections and databases are not resource types |
| `defer`, `errdefer`, `using`, `drop` under a `try` | when a `try` takes a failure, the cleanups of every block between the two run, the last one first, each once; a cleanup that fails does not stop the others. When nobody takes the failure its message is written, the cleanups run the same way and the program ends with status 3 (not for out of memory, an uncaught stack overflow, a memory fault or `os_exit`, nor in a kernel) |
| `spawn(e)`, `shard i in a..b => e` | in a `scope`, `spawn(e)` is a task, waited for where its value is used; `shard i in a..b => e` is the sum of e for a <= i < b, in processes |
| `law l(x: int) requires R = B` | a law assumes its `requires` and the `where` of its parameters when it is proven. `ensures`, `terminates` and a `where` of the result are refused on a law, `requires` on a temporal law ([P0002]) |
| `@tested(test_name)` | above a `law`, on a line of its own: the law is stated and the test runs it, for what is more than the prover follows. What the prover leaves open of it has the status `tested` in a certificate, not `proven`: `proven_count` does not count it, `tested_laws` and the badge name it, and the certificate stands. A law the prover refutes is refused all the same. Without a function of that name: [V0025]; with a certificate that calls a law `tested` where the source has no such mark: [K0029]. |
| `@stack_bound(N)` | the function, with everything it calls, needs at most N bytes of stack, or the build fails with the number ([E0211]). The function is `@no_alloc` as well, and so is everything it calls ([E0210]). x86-64 Linux, Windows, macOS and kernels; [E0212] on other targets and with `--protect`. Signals, interrupts and the path of a program that is ending (its message, its cleanups) are not counted |
| `http.Failed(..)`, `sh.ShError.Failed(..)`, `use m (Failed)` | a constructor belongs to the module that declares it: two modules may declare one name, and inside each the plain name is its own. A use that sees two and chooses none is [W0003]. Printing, messages and JSON show the name as written |
| `query t where a > 1 order by b desc select (a, sum(c) as total) limit 10` | with `use std/data`: over a list, a `table[T]` or a table of a database, the same words: `join u on ..`, `left join`, `where`, `group by`, `having`, `order by`, `select`, `distinct`, `limit`, `offset`. A name is a column of the row, checked against its type; `t.a` says whose ([P0009], [T0612]). The result is a list |
| `table[T]()`, `index t by a, b`, `unique index t by a`, `persist table[T] t at "path" key a` | with `use std/data`: a typed table, its indexes, and a table in a file whose changes are whole or are not there. `table[T].in_db(pgsql_source(db), "name")` is a table of PostgreSQL, SQLite (`sqlite_source`) or DuckDB (`duckdb_source`): a `query` over it runs there |
| `let i = index t by city, balance desc` | an index as a value: the rows in that order, also after a change of `t`. `i.seek(key)` (Some(row) or None), `i.seek_soft(key)` (the first not before it), `i.range(from, to)`, `i.rows()`, `for row in i`; a key of several columns is `(a, b)`, and its first columns alone are a key too. `i.cursor()`: `top`, `bottom`, `skip(n)`, `seek`, `row`, `pos`, `eof`, `bof`, `refresh` |
| `relation placed_by: Order.customer_id -> Customer.id` | two types tied by their columns, `Child.(a, b) -> Parent.(c, d)` for several: `query orders join customers on placed_by`, `placed_by.parent(order, customers)`, `.children(customer, orders)`, `.orphans(orders, customers)`. The columns and their types are checked ([T0612]) |
| `report name(params)` and, under it, `of rows`, `title`, `page n`, `group key` (with `header`, `footer` and groups in it), `column e as "T" width n right sum`, `footer` | with `use std/report`: a function that answers a Report: `.text()`, `.pages()`, `.html()`, `.csv()`, `.write(path)`. A name is a column of the rows, checked ([T0612]); sum, count, avg, min, max, first and last ask over the group. A number too wide for its column is written `***`, never cut |
| `form name for T` and, under it, `title`, `field f as "Label" readonly required width n long hidden choose list check cond else "why"`, `check cond else "why"` | with `use std/ui`: `name.view(row)`, `.html(row, action:, errors:, hidden:)`, `.read(sent, onto: row)` (`T ! [FormError]`: what is not shown, or is readonly, is never taken from what was sent), `.ask(row)` in the terminal |
| `2026-12-20d`, `14:30t`, `1.5h`, `250ms` | with `use std/date`: a day, a time of the day and a length of time, checked when the program is compiled. `d + 3d`, `d2 - d1`, `d + 14:30t`; the types are `date`, `time`, `datetime` and `duration` |
| `let (a, (b, c)) = p`, `for (k, (v, w)) in xs`, `fn((x, y), z) => ..` | a pair inside a pair, taken apart where it is named |
| `pvec[1, 2]`, `pmap{"a": 1}`, `pset{1, 2}`, `atom(v)` | with `use std/persistent`: collections that are never changed (`v.push(x)`, `m.set(k, x)` give a new one), and a place that holds a value: `a.get()`, `a.set(v)`, `a.swap(f)`, `a.cas(old, new)`, `a.watch(f)` |
| `impl Iter for T` (`fn next(mut self) -> X?`), `impl IntoIter for T` (`fn iter(self)`) | `for x in value` and `[f(x) for x in value]` over a type of the program |
| `a / b` of decimals | exact when it ends within 18 digits; if not, 6 places more than the finer operand, rounded half to even: `1.0 / 3.0` is `0.3333333` |
| `fn power(comptime n: int, x: int)` | a parameter that the compiler knows: one copy of the function for each value, with the `if` and the `match` over it already settled. `comptime T: type` takes a type |
| `f[int]`, `T.default()`, `T.zero()` | the function of one type as a value; the function that a trait gives to the type of the parameter |
| `fn big[T](a: T, b: T) -> T where T: Ord + Show` | the bounds of a type parameter after the result |
| `type Ids = [u64]`, `type Table[T] = map[str, T]`, `const Word: type = u32`, `fn Pair(comptime T: type) -> type = ..` | another name of a type |
| `embed "logo.png"` | the bytes of a file of the folder of the source, read when the program is compiled (a buffer). A change of the file builds the program again; [C0271] when it is missing or outside the folder |
| `t.0`, `t.1`, `t[0]` | the parts of a tuple; a place it does not have stops the program as in a list |
| `fn area(w: int, h: int = w)` | a default may use the parameters before it |
| `?`, `_` | a hole: the program does not compile, and the message tells the type that is wanted ([A0001]) |
| `a +% b`, `a +\| b`, `a +? b` (and `-`, `*`) | cut the bits, stop at the edge of the size, or give an option; `@overflow(wrap)` before a function makes its plain operators cut |
| `type Pair[A, B] = {a: A, b: B}`, `Pair[int, str]` | a type with several parameters |
| `fn evens(n: int) -> gen[int]` with `yield i` inside | a generator: the body goes on from the `yield` each time a value is asked for. It goes into `for`, `map`, `filter`, `zip`, `take(n)`, `find`, `to_list()`; `g.next()` gives `Some(v)` or `None`, and `g.send(v)` makes v the value of the `yield` where it stopped |
| `lazy e`, `force(z)`, `z.force()` | a value worked out the first time it is asked for, and kept |
| `scope s` with `s.spawn f(x)` or `s.spawn` and a block | tasks that take turns in one process, without a lock and without a data race; the scope ends when all of them did. `h.await` is the result (`h` itself is of the type `task[T]`, which a parameter may be written with: `h + 1` is [T0604], what is missing is `.await`), `h.cancel()` ends it, `sleep(ms)` lets the others go on |
| `let (tx, rx) = chan[int](capacity: 16)`, `let c = chan[int]()` | a channel, by its two ends or as one value (a field of type `chan[int]` too). `tx.send(v)` waits while it is full, `rx.recv()` gives `Some(v)`, or `None` after `tx.close()`; `for v in rx` goes on until it is closed |
| `select` with `v = rx.recv() => e`, `tx.send(v) => e`, `x = h.await => e`, `after(ms) => e`, `else => e` | the first one that can go on; with `else` it does not wait |
| `250.ms`, `1.s`, `5.min`, `2.h` | a time with its unit: a number of milliseconds |
| `par for i in 0..n`, `xs.par_map(f)`, `xs.par_filter(f)`, `xs.par_reduce(v, f)` | the turns divided among the processors, with the answer of the plain loop: `out[i] = v`, `sum += v`, `best = max(best, v)` and `out.push(v)` come back in the order of the turns. A turn that reads what another one changes is an error |
| `effect Ask {fn ask() -> int}`, `handle f() with` and `ask() => resume(4)` | an effect and who answers it: `resume(v)` goes on from the call with v, once, several times, or never (then the arm is the value of the whole `handle`); `return v => e` works on the result. `with handler Ask {fn ask() -> int = 4} in e` is the short form for an answer without `resume` |
| `todo`, `todo "why"` | a part to be written: the program compiles with a warning that tells the type ([W0100]), and stops where it gets there |

`bool` values are written `true` and `false`, also inside a list or a record and where no type is declared; `str(b)` of one is still `1` or `0`.
`char` is a type of its own: `'a'` is written `a`, `'a'..='e'` is a range of characters, `97 as char` and `c as int` go between the two (a number that is
no character stops). Next to an operator, or where an `int` is asked, a character is its number: `ord_at(s, 0) == 'a'`, `c - '0'`, `let n: int = 'a'`.
A number with a point, `1.5`, is an `f64` where an `f64` is asked and a decimal elsewhere.

```lume
type Age = int in 0..=150
type Uid = distinct int
type Trouble = error
    Empty
    TooBig(int)

@derive(Show, Eq, Ord)
type Point = {x: int, y: int = 3}

impl Add for Point
    fn add(self, o: Point) -> Point = Point(self.x + o.x, self.y + o.y)

fn half(n: int) -> int ! Trouble =
    if n == 0
        fail Empty
    if n > 100
        fail TooBig(n)
    n / 2

fn quarter(n: int) -> int ! Trouble = half(half(n)?)

fn total(xs: ...int) -> int =
    var sum = 0
    for x in xs
        if x < 0
            continue
        sum += x
    sum

print [x * x for x in 1..=5 if x % 2 == 1]
print "lume"[1..3]
print [1, 2, 3][-1]
print total(1, 2, -5, 3)
print quarter(40)
print quarter(500)
print quarter(0) catch 0
print Point(1) + Point(x: 2, y: 4)
print Point(1) < Point(2)
print Uid(7).raw() + 1
print 300 as? u8
print 300 as! u8
print 3.9 as int
print "{3.14159:.2}"
let r = for x in [3, 8, 12]
    if x > 5
        break x
else
    0
print r
print match [1, 2, 3]
    [] => "empty"
    [a, ..] if a > 0 => "starts with {a}"
    _ => "other"
```
```output
[1, 9, 25]
um
3
6
Ok(10)
Err(TooBig(500))
0
Point(x: 3, y: 7)
true
8
None
44
3
3.14
8
starts with 1
```

Generators, tasks and handlers work in native programs; `--target wasm32-web-dom` refuses them by name ([T0902]).

```lume
effect Ask {fn ask() -> int}
fn twice() -> int / {Ask} = ask() * 10 + ask()
fn squares() -> gen[int] =
    var i = 1
    loop
        yield i * i
        i += 1
fn both() -> int =
    let (tx, rx) = chan[int](capacity: 2)
    var sum = 0
    scope s
        s.spawn
            for x in squares().take(4)
                tx.send(x)
            tx.close()
        for v in rx
            sum += v
    sum
let r = handle twice() with
    ask() => resume(4)
    return v => "got {v}"
print r
print both()
print squares().take(3)
```
```output
got 44
30
[1, 4, 9]
```

## 3. Errors at run time

A program stops with exit code 3 and one line on stderr on: integer overflow, division by zero, an index outside a
list, string or buffer, a field a record does not have, a value of the wrong kind for an operation, a `match` with
no arm. `lume test` reports such a stop as a failed test and goes on with the others. After the message come the
calls that led there, innermost first, one `  at NAME (file.src:LINE)` line each (a function inlined into its caller
and a tail call leave no line; `LUME_FL=off` keeps small functions as calls).

```lume
print 9223372036854775807 + 1
```
```output
exit 3
stderr: lume: integer overflow
```

## 3a. Diagnostic codes

Every diagnostic carries a code in brackets (`[T0604]`) or, as JSON (`lume agent check`), the field `"code"`.
"compiler" = `lume build / run / test / check`; "analyser" = `lume check` and `lume agent check`. A code with an
example has, in `examples/diagnostics/`, the program that gives it (`.bad`) and the corrected one (`.fixed.src`),
both checked by the examples gate on every release.

| Code | Means | Reported by | Example |
|---|---|---|---|
| `A0001` | a hole, `?` or `_`: the message tells the type that is wanted and may propose a candidate | analyser | `A0001_typed_hole` |
| `W0100` | warning: a `todo` still to be written, with the type that is wanted | analyser | `W0100_todo` |
| `A0002` | `total fn` whose recursion is not proven to decrease | analyser | `A0002_not_terminating` |
| `A0003` | value of an `extern "c"` function or an `llm fn` reaches a `pub fn` result or a trusted sink unverified (`let n = f(x) in verify(n, n >= 0)`, or an `if` on it) | analyser | `A0003_unverified_ai_value` |
| `A0004` | semantic AST patch names a missing function or a malformed expression | lume agent patch | - |
| `C0001` | internal: a construct without lowering (a call through a value inside a contract) | compiler | - |
| `C0002` | a name with no value where code is generated: the name of a type written where a value is needed (`print int`) | compiler | `C0002_type_name_as_value` |
| `C0009` | branch or match on a secret value (timing leak) | analyser | `C0009_secret_branch` |
| `C0010` | emitted code of a `@secret` function branches, divides or reads outside its frame | ltv (lume tv) | - |
| `C0011` | what a constant-time kernel (`@secret` + `@no_alloc`) cannot lower branch-free | compiler | `C0011_secret_kernel_shift` |
| `C0012` | literal shift count outside 0..63 | compiler | `C0012_shift_count_literal` |
| `C0013` | a `secret[T]` printed, put in a text, compared with `==`, computed with, used in `if` / `match` / an index, or stored where the type is not `secret[T]` | compiler | `C0013_secret_printed`, `C0013_secret_compared`, `C0013_secret_branch` |
| `C0014` | `--check-passes`: the result of a pass of the optimizer is refused by its checker (`--on-refused keep` keeps the form before the pass) | compiler | - |
| `C0271` | `comptime embed`: bad, empty, `..` or missing path | compiler | - |
| `C0430` | capsule opened without its grant, or tampered | lume capsule | - |
| `C1001` | comptime evaluation error (overflow, `unquote` outside `quote`...) | compiler | `C1001_comptime_overflow` |
| `D0002` | two functions with one name | compiler | `D0002_duplicate_function` |
| `D0003` | two types with one name | compiler | `D0003_duplicate_type` |
| `D0004` | a record literal gives one field twice | compiler | `D0004_field_given_twice` |
| `D0273` | `comptime table_schema(T)` of a type that is not a supported record | compiler | `D0273_table_schema_of_int` |
| `D0405` | symbol or address not in the `.lsym` sidecar | lume symbolize | - |
| `E0001` | internal: a compiler error the analyser could not classify | analyser | - |
| `E0002` | internal: an analysis stopped (report it with the program) | analyser | - |
| `E0200` | an effect the signature does not declare (`/ pure`, kernel, ISR, shard, capability), state of the top level (`global`) included | compiler | `E0200_effect_of_pure_fn`, `E0200_state_of_the_top_level` |
| `E0201` | memory at an address, the system or a function of C used outside `unsafe` | compiler | `E0201_address_without_unsafe` |
| `E0210` | `@no_alloc` code that may allocate (an unbounded int, a call that allocates), or a record, tuple or fixed list of the frame used as a whole value; `bit_and(x, MASK)` and a read of 8, 16 or 32 bits have a known range | compiler | `E0210_no_alloc_unbounded` |
| `E0211` | a function needs more stack than its `@stack_bound(N)`, or its stack cannot be told, as for a recursive function on AArch64 or RISC-V (the message has the measured number) | lume build (lstack, lstackw) | - |
| `E0212` | `@stack_bound` where the build has no code it can measure (a target that is not x86-64, AArch64 or RISC-V; `--protect`), or on a function it cannot be measured for | compiler, driver | - |
| `E0220` | a package under `lume_modules` uses `unsafe`, assembly, a function of C, shared memory, memory at an address, the system or foreign code that the `[permissions]` of the project's lume.toml does not grant; or a line of `[permissions]` cannot be read | lume build, check, test, pkg install (driver) | - |
| `E0221` | `lume build --profile release` (or `ship`) of a program that uses a module of research: the program is not left there | lume build (driver) | take the `use` out; `lume manual ai <module>` says how far each module can be trusted |
| `E0231` | `delivery = "2026.52.9"` under `[check]` of the `lume.toml` of the project, and the Lume that runs the command is another delivery (`lume --version` says which). The project is built with one delivery only: a kernel and its programs made by two of them do not agree | lume check / build / run / test (driver) | `lume +2026.52.9 <command>` when that version is kept (`lume channel list`), or install it, or change the line; `LUME_DELIVERY=warn` goes on with a warning. The value is the version, or the first 8 digits or more of the hash of DELIVERY.txt |
| `E0232` | the `lume.toml` of the project has a mistake: `name` or `version` missing, an edition that is not known, a word that a key does not take. The message says which | every command that reads the project (lmod) | - |
| `E0305` | a value used after `chan_send_linear` moved it (immediates copied around it are fine) | compiler | `E0305_linear_used_after_send` |
| `E0306` | locks out of rank order, a lock held at return, or an actor wait cycle | compiler | `E0306_lock_never_released` |
| `I0002` | a WASM-exported function outside the scalar i64 fragment | analyser | - |
| `I0003` | unsupported or duplicate C declaration in a header | lume adapt | - |
| `I0004` | a function exported to C (`pub extern "c" fn`) with more than 6 parameters | compiler | - |
| `I0275` | target-specific interop refusal | ltarget | - |
| `K0005` | physical write into the kernel text/rodata range [32768..458751] | analyser | `K0005_write_into_kernel_text` |
| `K0006` | mutual recursion in a freestanding kernel | analyser | `K0006_kernel_mutual_recursion` |
| `K0007` | a kernel-only builtin (port I/O, MSRs, cli / sti / hlt, CR3, invlpg, IDT, interrupts, AP boot, task switch, `vga_*`) in a hosted program | compiler | `K0007_kernel_builtin_in_hosted` |
| `K0010` | certificate for another source (hash mismatch) | lcert | - |
| `K0011` | source obligation without a certificate entry | lcert | - |
| `K0012` | certificate entry without a source obligation | lcert | - |
| `K0013` | certificate term is not the obligation the source states | lcert | - |
| `K0014` | declaration or expression outside the certifiable fragment | lcert | - |
| `K0015` | source unreadable as a whole | lcert | - |
| `K0016` | obligation kind outside the fragment | lcert | - |
| `K0017` | duplicate declaration or certificate entry | lcert | - |
| `K0023` | a contract whose `requires` can never hold, a contract whose term states its `ensures` on no path (the function never returns), or a law that assumes what can never hold, called proven by a certificate; a row `refused_empty`. Without the source a law whose term begins with a test that can never hold is not refused: the badge is `checked, not verified` and `--check-source` decides | lcert | - |
| `K0018` | the certificate does not list a function of C, or a call of foreign code, that the code under its obligations calls | lcert | - |
| `K0019` | the certificate hides an `unsafe` that the source has | lcert | - |
| `K0020` | the certificate hides a builtin that the code under its obligations calls | lcert | - |
| `K0021` | the certificate hides an obligation that was assumed or left to the run | lcert | - |
| `K0022` | the certificate has two lists `assumed`, or its count is not the number of the entries | lcert | - |
| `K0025` | a certificate of the older form, whose hash does not cover the list `assumed`: make it again with `lume certify` | lcert | - |
| `K0026` | the certificate lists a builtin that the table does not have, or says another thing of it than the table does | lcert | - |
| `K0027` | the compiler puts a call into the program and the certificate does not list it | lcert | - |
| `K0028` | a function that a kernel reaches calls something of an operating system (files, processes, the network, the arguments of a program); `lume check` says it, with the function | compiler | `K0028_system_call_in_a_kernel` |
| `K0029` | the certificate says a test checks a law, and the source has no `@tested(..)` with that test above it | lcert | - |
| `K0024` | a certificate names, in `uses`, a law or a contract that is not proven before the row that uses it | lcert | - |
| `K0400` | a GPU kernel body outside scalar arithmetic, let and if | lume agent kernel | `K0400_kernel_outside_fragment` |
| `L0001` | unterminated string literal | compiler | `L0001_unterminated_string` |
| `L0002` | other lexical error (unknown escape, bad character) | compiler | `L0002_bad_escape` |
| `L0003` | malformed number (digit glued to a name, bad radix, trailing `_`) | compiler | `L0003_digit_glued_to_name` |
| `L0004` | unterminated block comment `#[` | compiler | `L0004_unterminated_block_comment` |
| `L0010` | a symbol defined twice in the assembly | lasm | - |
| `M1001` | payload not printable ASCII | lume mesh | - |
| `M1002` | missing, duplicate or unknown payload field | lume mesh | - |
| `M1003` | unknown transaction operation | lume mesh | - |
| `M1004` | construct outside the semantic protocol fragment | lume mesh | - |
| `M2001` | compiler rejected the canonical AST without a diagnostic | lume mesh | - |
| `M2002` | duplicate, orphan or ambiguous function or signature | lume mesh | - |
| `M2003` | unsupported semantic target | lume mesh | - |
| `M2004` | capabilities outside the negotiated set | lume mesh | - |
| `M2005` | request beyond the negotiated bounds | lume mesh | - |
| `M3001` | acceptance `prove` with an obligation not proven | lume mesh | - |
| `M3002` | contract target missing or ambiguous | lume mesh | - |
| `M3003` | replace of a contract that does not exist | lume mesh | - |
| `M3004` | lineage index that does not exist | lume mesh | - |
| `N0400` | `grad` / `jvp` / `vjp` of a function outside the differentiable fragment | compiler | `N0400_autodiff_division` |
| `O0001` | use of a moved value | compiler | `O0001_use_after_move` |
| `O0002` | move out of a borrowed parameter | compiler | `O0002_move_from_borrowed` |
| `O0004` | a resource never released, returned or passed on: also one given to a parameter that only looks, moved to `_`, put in an rc, arc, cell, signal or a list given away, or an `own` parameter not released on some path. Arenas, the guards of std/sync and the places of a lane are resources. Also a resource type without `impl Drop` held over code that may fail, in a program that catches failures | compiler | `O0004_resource_dropped` |
| `O0010` | immutable binding borrowed as `mut` | compiler | `O0010_immutable_to_mut` |
| `O0011` | one value borrowed `mut` and read in the same call; one buffer given twice to a call that changes it, or changed by a task or a `par for` while something uses it; two elements picked when the program runs, written without names into a call or a record that changes one while it uses the other | compiler | `O0011_conflicting_borrows` |
| `O0012` | an `own` parameter given an argument without `own` | compiler | `O0012_missing_own` |
| `O0013` | a move or mutation while a borrow is live; a buffer used after a change through another name, `buf_addr(b)` included; a circle of functions whose buffers are not settled after 200 rounds | compiler | `O0013_move_while_borrowed` |
| `O0014` | a buffer that may only be read (`&`) is changed | compiler | `O0014_write_through_shared` |
| `O0020` | a borrow of a local escapes its function, also through a helper, a constructor or a container (an rc, arc, cell, signal, a value of the top level, a channel); a value of an arena that leaves its region (a reference answered or used after its arena ended, an arena ended under a kept reference, a value of a `with alloc` body stored in an older cell or global) | compiler | `O0020_borrow_escapes`, `O0020_arena_reference_escapes`, `O0020_with_alloc_value_stored` |
| `O0021` | a `pub fn` returns a borrow without `from PARAM` | compiler | `O0021_borrow_without_origin` |
| `O0030` | heap allocation in `@freestanding` code without `with alloc` | compiler | - |
| `P0001` | a delimiter still open at the end of the file | compiler | `P0001_unclosed_at_end` |
| `P0002` | other parse error | compiler | `P0002_parse_error` |
| `P0004` | `@derive` of a name that cannot be derived | compiler | - |
| `P0003` | two statements or functions on one line | compiler | `P0003_two_functions` |
| `P0004` | unknown attribute (a typo in `@no_alloc`, `@secret`...) | compiler | `P0004_unknown_attribute` |
| `P0005` | a regular expression that cannot be read (an open parenthesis, a repeat of nothing, a group named twice) | compiler | `P0005_regular_expression` |
| `P0006` | a `macro`, `when` or `comptime` written wrong, or with a value that exists only when the program runs | compiler | `P0006_macro_argument` |
| `P0007` | a `rule` written wrong: a name nothing binds, a `not` through the rule itself, or rules of one name with different sizes | compiler | `P0007_rule` |
| `P0008` | a pipeline `run ".." \| ..` written wrong: no program in the text, a program after a stage on values, a stage with no name, or no `use std/sh` | compiler | `P0008_pipeline` |
| `P0009` | a `query`, `table[T]`, `index` or `persist` written wrong: a clause twice, an empty one, an item of `select` without a name, or no `use std/data` | compiler | `P0009_query` |
| `PC0002` | proof cache entry rejected (version, schema or digest) | lproof_cache | - |
| `PC0003` | the prover binary is missing for the missed obligations | lproof_cache | - |
| `PC0005` | cache misses where all hits were required | lproof_cache | - |
| `R0001` | missing or empty component artifact | lume registry | - |
| `R0002` | the independent proof kernel rejected the certificate | lume registry | - |
| `R0003` | registry toolchain incomplete | lume registry | - |
| `R0004` | target other than x86_64-linux-elf | lume registry | - |
| `R0005` | other registry error (message says which) | lume registry | - |
| `R0200` | call to a function that does not exist | compiler | `R0200_undefined_function` |
| `R0201` | a function named with a prefix of the runtime, or like an internal routine it links | compiler | `R0201_builtin_clash` |
| `R0202` | a builtin called with the wrong number of arguments | compiler | `R0202_builtin_arguments` |
| `R0203` | call to an internal routine of the runtime | compiler | `R0203_internal_routine` |
| `R0204` | `f[...]` on a function | compiler | `R0204_index_a_function` |
| `R0205` | a local named like a builtin is called (the call goes to the builtin) | compiler | `R0205_local_named_like_builtin` |
| `R0206` | a capitalized name in a pattern is read as a variable (it is a constructor: the arm never runs) | compiler | `R0206_capitalized_pattern_name` |
| `R0207` | `buf_addr(f(...))`: the address of a buffer nothing holds (the collector may free it) | compiler | `R0207_address_of_unnamed_buffer` |
| `R0208` | a name of a module imported with a list, `use m (a, b)`, that is not in the list (or a listed name the module does not define) | bundler | `R0208_unlisted_import` |
| `R0209` | a name that would hide a variable the block changes, or a name that cannot change there (a `var` of the top level assigned in a function: use a `cell`, or a parameter and a result) | compiler | `R0209_hides_a_variable`, `R0209_var_of_the_top_level` |
| `R0210` | an argument or a part by a name that is not there, given twice, or before one by place | compiler | `R0210_no_such_parameter` |
| `R0211` | `type T = schema "file"` with a file that is missing, does not fit, or holds more than one type | driver | `R0211_schema_file` |
| `R0300` | `lume agent` (and the interactive session) asked about a file that uses a module that cannot be found: there is no program to answer about | lume agent | `R0300_agent_module_not_found` |
| `S0001` | spawn outside a scope, or capturing a non-Send or `var` value (an rc in a task, also inside a record, a list or a closure: use arc) | compiler | `S0001_spawn_captures_var` |
| `T0001` | type error (argument, branch or return of another type); `lume check` says the same error of an argument as `T2001` | compiler | `T0001_type_error` |
| `T0300` | tensor shapes that do not agree | compiler | `T0300_tensor_shape` |
| `T0400` | an impl leaves out a method of its trait | compiler | `T0400_impl_missing_method` |
| `T0401` | a method called on a type with no impl of it | compiler | `T0401_method_without_impl` |
| `T0404` | two impls of a method for types that are the same value when the program runs (`distinct`, `mod N`, their base): a `dyn` value could not be told apart | compiler | `T0404_dyn_same_value` |
| `T0402` | an impl method that is not in its trait | compiler | `T0402_method_not_in_trait` |
| `T0403` | an impl method whose types differ from the trait | compiler | `T0403_method_parameter_type` |
| `T0500` | a generic let function used at an incompatible type | compiler | `T0500_polymorphic_let_misuse` |
| `T0601` | `if` condition that is not a bool | compiler | `T0601_int_condition` |
| `T0602` | bool returned where int is declared, or the reverse | compiler | `T0602_bool_returned_as_int` |
| `T0603` | argument of another type than its parameter declares | compiler | `T0603_argument_type` |
| `T0604` | `+` (and `and`/`or`) between values of different types: `+` never converts; also a call that gives a text or a list to a parameter the function always uses in arithmetic (`fn half(x) = x / 2` and `half("ten")`) | compiler | `T0604_plus_never_converts` |
| `T0605` | a let annotated with one type given another | compiler | `T0605_let_annotation` |
| `T0606` | branches of `if` / `match` of different types | compiler | `T0606_branch_types` |
| `T0607` | a `requires` / `ensures` / law that is not a bool | compiler | `T0607_clause_not_bool` |
| `T0608` | a value outside its declared type: `u8`, `i16`, a range type, `[T; n]` | compiler, or the program when it runs | - |
| `T0609` | `as` to a type there is no conversion to | compiler | `T0609_as_into_record` |
| `T0610` | a unit of measure nobody declared, or two different units in a sum, a comparison, an argument or a result | compiler | `T0610_units_added` |
| `T0611` | `using` with a value that nothing closes | compiler | `T0611_using_without_close` |
| `T0612` | a `query` names a column that its rows do not have, that two of its tables have, or that is also a name of the program; or sums where one row is looked at | compiler | `T0612_query_column` |
| `T0613` | a function declared `-> never` whose last statement may come back | compiler | `T0613_never_comes_back` |
| `T0614` | a variable made `undefined` that may be read before it has a value | compiler | `T0614_undefined_read` |
| `T0615` | a field read from a value that is `Some(..)`, `None`, `Ok(..)` or `Err(..)` | compiler | `T0615_field_of_an_option` |
| `T0616` | the parameters of a type differ: a list or a record written in place where another type is wanted, a `Bx[str]` where `Bx[int]` is wanted, a function of texts where `fn(int) -> int` is, a result inside a generic type | compiler | `T0616_type_parameter` |
| `T0900` | construct outside the fragment of the chosen target | ltarget | - |
| `T0901` | source outside the kernel fragment for a bare-metal target; on `aarch64-linux-elf`: what this target does not have (shared libraries, `--link`, `--protect`, `-g`, `--tv`) | ltarget, lume_driver | - |
| `T0902` | the lumec front end rejected the source (its diagnostic follows); on `wasm32-web-dom`: the program needs what a page does not have (processes, sockets of the system, hardware) | ltarget, lwasm | - |
| `T0903` | lumec is missing | ltarget | - |
| `T1001` | a constructor no type declares, in a program that declares a type of its own | compiler | `T1001_unknown_constructor` |
| `T1002` | a match missing a variant, or a constructor with the wrong arity | compiler | `T1002_match_missing_variant` |
| `T1003` | record type not declared, or a field it does not have | analyser | `T1003_unknown_record_field` |
| `T2001` | argument type differs from the parameter (money currencies included); `lume build` and `lume run` say the same error as `T0001` | analyser | `T2001_money_currency` |
| `T2002` | a function returns another type than it declares | analyser | `T2002_return_type` |
| `T2101` | a field read that the record does not have | compiler | `T2101_missing_field` |
| `T3001` | a `comptime T: type` parameter given a value (warning) | analyser | `T3001_comptime_needs_type` |
| `V0001` | a contract refuted, with a counterexample | prove | `V0001_contract_refuted` |
| `V0002` | over the `@bound(cycles: N)` budget | analyser | `V0002_wcet_budget` |
| `V0003` | an obligation weaker than in the baseline | lume proof-diff | - |
| `V0004` | cross-module contracts or relational laws that do not compose | analyser | - |
| `V0005` | a temporal law (`always`, `eventually`, `until`, `leads_to`) refuted | prove | `V0005_temporal_law_refuted` |
| `V0006` | a contract whose `requires` can never hold (no call can meet it), a contract of a function no path of which returns (every path stops or calls the function again), or a law whose antecedent can never hold: it proves nothing and is refused; the termination and cycle-budget rows of that function say `refused_empty` too. A method of an `impl` is named `op (impl P for T)` | prove, check, certify, verify | `V0006_empty_contract` |
| `V0020` | `@model`: not `fn f(x: T) -> V` over a type of the program, or a second model of the same type | compiler | - |
| `V0021` | a model with an effect or that reads state | compiler | - |
| `V0022` | a model that is not shown to end | compiler | - |
| `V0023` | a model called by code that runs (only contracts, laws, models and tests call it) | compiler | - |
| `V0024` | `model(e)` of a type that has no model | compiler | - |
| `V0025` | `@tested(test_name)` above no law, or the program has no function `test_name` | compiler | `V0025_tested_law` |
| `W0001` | a credential literal in the source (`sk-`, `ghp_`, `AKIA`, PEM) | compiler | `W0001_hardcoded_secret` |
| `W0002` | a secret literal found by the protection scan | lume protect | - |
| `W0003` | a name (a function, a constructor) that two imported modules define is used without choosing one | compiler (error) | `W0003_duplicate_name` |
| `W0004` | f64 and int mixed in one expression | compiler (warning) | `W0004_f64_int_mix` |
| `W0005` | call to a function marked `## Deprecated:` in another module | compiler (warning) | - |
| `W0006` | a `}}` in a text that closes nothing (write one `}`): refused, since what it writes depends on the rest of the text (`LUME_W0006=warn` makes it a warning); or a module that exists as `NAME.lume` and as `NAME.src`: the `.lume` is used | driver (refusal; the second case a warning) | `W0006_brace_that_closes_nothing` |
| `W0007` | with `lume check --undecided`: the check could not tell the type of a value that goes to a declared type, so a wrong value there is found only when the program runs | driver (warning) | - |
| `W0022` | with `lume check --no-any`: a public function whose signature says `any`, or says no type for a parameter or the result; a comment above it with the reason and the word `any` is enough | driver (warning) | - |
| `W0008` | an `ensures` that holds whatever the function returns (`result == result`, `1 == 1`): it says nothing, and a contract made only of such clauses has the status `vacuous`, not `proven`. A law that is true by its shape (`true`, `x == x`) or by cases of its own tests (`x >= 0 or x < 0`, `not (a < b and b <= a)`) is `vacuous` the same way; a law that needs a fact of arithmetic (`x * x >= 0`, `a + b == b + a`) or speaks of a function is a law | prove, check (warning) | `W0008_ensures_says_nothing` |
| `W0009` | a contract that speaks of files (`fs_read_file(p)`, `fs_path_exists(p)`) and is not followed, with the reason: a clause calls another function (`count(fs_read_file(p))`), the body calls one that may change any file (`fs_append_sync`), a file is named by an expression. The contract is `runtime_checked`: the program checks it when it runs | prove, check (warning) | `W0009_files_not_followed` |
| `W0010` | a function drops the answer of a call that changes something outside (`let z = fs_write_sync(..) in "saved"`) and no test that reaches it looks at what it did: the test passes when nothing happened. Read the file, look at the status of the process, let the function answer what the call answers, or give it an `ensures`. The tests run all the same; `LUME_W0010=off` silences it | test, verify (warning) | `W0010_test_looks_at_nothing` |
| `W0011` | a number made from bits (`f64_from_bits`, `buf_f32_get`) is compared and nobody asked `is_nan`: with a NaN there the comparison answers false, so a limit is never passed. `LUME_W0011=off` silences it |
| `W0012` | `s.spawn(fn() => work())`: the task answers a function that nobody calls, so `work` never runs. Write `s.spawn(work())`, or the lines under `s.spawn`. `LUME_W0012=off` silences it |
| `W0013` | `xs.push(4)` as a statement on a parameter, a `let` or the value of a module: the call answers a new list, nothing takes it and `xs` stays as it was. Make it a `var`, or take the answer: `let more = xs.push(4)`. The same for `append`, `insert`, `remove`, `add` and `extend` of the library, never for a function of the program. `LUME_W0013=off` silences it |
| `W0014` | a `match` with the arms of an `enum` over a value that may be a record of another kind, because nothing says its type: write the type of the parameter. `LUME_W0014=off` silences it | compiler (warning) | `W0014_match_over_no_type` |
| `W0015` | `{k: 1}` where `k` is a value of the place: it makes a record with a field named `k`. For a map with the value of `k` as its key write `{(k): 1}`. `LUME_W0015=off` silences it | compiler (warning) | `W0015_field_named_as_a_value` |
| `W0016` | a loop of a kernel makes a value (a record, a text, a variant) at each turn: a kernel has no collector, so the heap fills. Put the loop in `mem.within`, use `mem.turns`, or work on a buffer made once. `LUME_W0016=off` silences it | compiler (warning) | `W0016_kernel_loop_that_allocates` |
| `W0017` | a module of research (`ai_runtime`, `capsule`, `lconcurrency`, the `lume_*` engines) in a program that `lume build` makes: research is a demonstration, not for a product. `lume build --profile release` and `--profile ship` refuse it with [E0221]. `LUME_W0017=off` silences it | build |
| `W0021` | a module named by `use` was found in the folder above the one that has `lume.toml`, outside the project. A module is looked for, in this order, in: the folder of the file that names it, the current folder, the folder above the file, the folder above the current one, then the library of Lume (`use std/NAME` goes to the library at once). | driver |
| `T0617` | `[check] typed = "public"` (or `"all"`) of the `lume.toml` of the project: a function of the project has a parameter with no type written, or `any` in a parameter or in its result. `public` leaves the `priv` functions and the tests alone; the library and the packages are not looked at. In the same section `braces = "warn"` makes `W0006` a warning (by itself it refuses the program; `"off"` says nothing). | driver |
| `T0618` | a field of a `@region(n) type` begins inside the field before it, or ends past the `n` bytes of the region. The message names the field, its place and where the one before ends | compiler | write the fields in the order of their places; each `at` is at or after the end of the field before, and the last one ends at or before the size |
| `T0619` | a type written in the parameters or the result of a function, or (with a capital letter) in a case of an `enum`, that is not declared in the program nor in a module the file uses. The message gives the nearest name | compiler | correct the name, declare the type, or add the `use` of its module |
| `W0018` | `toint` is given a value that is an int, an f64, a decimal or a bool for certain: it reads an int from a str, so the program stops at that call. `f64_int(x)` gives the whole part of an f64. `LUME_W0018=off` silences it | compiler (warning) | `W0018_toint_of_a_number` |
| `W0023` | a decimal written with 16 digits or more is a factor of a product (`x * 0.7071067811865476`). A number with a point is a decimal, a product of decimals is exact, and past 18 digits the program stops. A floating number has an exponent, `0.7071067811865476e0`. `LUME_W0023=off` silences it | compiler (warning) | `W0023_long_decimal_in_a_product` |
| `W0020` | a line of `[permissions]` grants a kind that the package does not use | driver (warning) | - |
| `W0064` | a program without the hosted start-up (a kernel image) for Windows | lumec --win64 | - |
| `W0065` | a program without the hosted start-up (a kernel image) for macOS | lumec --darwin | - |

## 4. Core builtins (stable)

| Builtin | Answer | On a wrong argument |
| --- | --- | --- |
| `count(s)` | bytes of a string, or elements of a list | stops on a value that has no length |
| `at(s, i)` | the byte at i as a one-byte string | `""` when i is outside |
| `slice(s, a, b)` | bytes a..b-1, clamped to the string | — |
| `ord_at(s, i)` | the byte at i as an int (0..255) | stops when outside |
| `chr(n)` | the one-byte string of n (0..255) | stops outside 0..255 |
| `str(v)` | the text of a value | — |
| `toint(s)` | the integer the digits at the start of s write | `0` when s does not begin with an integer, and `12` for `12x`: for a text that comes from outside write `s.parse_int()`, which answers `Some(n)`, or `None` when s is not exactly an integer |
| `print v` / `emit(s)` / `flush()` | write to stdout | — |
| `ord(s)` | the first byte of s as an int (0..255); `0` for `""` | stops on a value that is not a string |
| `utf8_chr(n)` | the UTF-8 bytes (1 to 4) of code point n | n <= 0, a surrogate (U+D800..U+DFFF) or n > U+10FFFF: writes `lume: utf8_chr requires a non-zero Unicode scalar <= U+10FFFF` on **stdout** and exits 3 (no call stack, not caught by a try) |
| `slicen(s, x, a, b)` | `slice(s, a, b)`; x is not used (any value) | as `slice` |
| `lidx(v, i)` | `v[i]`: the item i of a list, or the byte i of a string as a one-byte string | stops on an index outside (`list index out of bounds`), a non-int index, or a value that cannot be indexed |
| `printval(v)` | writes the text of v (as `print` does) and a newline to stdout | its answer is not a Lume value: call it only for the effect, never use what it answers |

```lume
print count("héllo")
print slice("abcdef", 1, 4)
print ord_at("A", 0)
print chr(66)
print str(42) + "!"
print toint("123") + 1
print bit_and(12, 10)
print bit_shl(1, 4)
print at("ab", 5) == ""
print toint("abc")
print slice("abc", 2, 9)
print count([1, 2, 3])
```
```output
6
bcd
65
B
42!
124
8
16
true
0
c
3
```

Bit operations (stable; ints are 64-bit two's complement):

| Builtin | Answer |
| --- | --- |
| `bit_and(a, b)` / `bit_or(a, b)` / `bit_xor(a, b)` | the bitwise and / or / exclusive or |
| `bit_not(a)` | the bitwise complement, `-a - 1` |
| `bit_shl(a, k)` | a shifted left k places; the bits that leave the 64-bit word are dropped (no overflow stop) |
| `bit_shr(a, k)` | a shifted right k places, arithmetic (the sign is kept: `bit_shr(-16, 2)` is -4) |

A shift count outside 0..63 stops the program (`lume: shift count outside 0..63`, exit 3); a literal one is
refused when compiling ([C0012]).

Failing and catching (stable): `ctfail(s)` fails with the program's own message s. Outside a try, s is written to
stderr as it is (no newline added, no call stack: the text is the program's own) and the program exits 3. `(unsafe __lume_try_begin())` opens a try and
answers 0; when a run-time error or a `ctfail` happens before the matching `__lume_try_end()`, control comes back to
that call, which then answers 1, and `__lume_try_msg()` gives the message (`ctfail`'s s as it
is, a runtime error's text with its newline, `""` when nothing failed yet; it is not cleared afterwards).
`__lume_try_end()` closes the innermost try and answers 0 (also with no try open). At most 16 tries can be open at
once; a 17th stops the program. `lume test` runs every test inside such a try.

```lume
fn risky(x) = if x > 3 then ctfail("too big") else x * 2
fn guarded(x) = if (unsafe __lume_try_begin()) == 0 then (let r = risky(x) in let e = __lume_try_end() in str(r)) else "failed: " + __lume_try_msg()
print guarded(2)
print guarded(5)
print ord("A")
print utf8_chr(233)
print lidx([10, 20, 30], 1)
print bit_not(5)
print bit_shr(0 - 16, 2)
```
```output
4
failed: too big
65
é
20
-6
-4
```

## 5. Byte buffers (stable)

`buf_new(n)` (n bytes, all zero), `buf_len(b)`, `buf_get(b, i)` (0..255), `buf_set(b, i, v)` (answers b),
`buf_get_u64le(b, off)` / `buf_set_u64le(b, off, v)` (8 little-endian bytes at off as a signed 64-bit int),
`buf_copy(dst, d_off, src, s_off, n)` (src a buffer or a string: a frame that arrives as a string goes into an
existing buffer without a new one), `buf_slice(b, off, n)`, `buf_from_str(s)`, `buf_to_str(b, off, n)`,
`buf_addr(b)` (the address of byte 0, for system calls). An index outside the buffer or a value outside
0..255 stops the program. `buf_shared(n)` is a buffer in memory shared with the processes `os_fork` starts
afterwards (what one writes, all read). With `use par`: `par_pool(n, fn(k, job) => ...)` starts n worker processes
once, `par_run(pool, job)` runs the function in all of them at the same time and answers the sum of their answers
(their writes into shared buffers are then visible), `par_slice(k, n, total)` is worker k's first item, `par_queue()` /
`par_reset(q)` / `par_take(q)` hand out item numbers one at a time to whichever worker asks (faster cores take more),
`par_close(pool)`
stops them.

```lume
let b = buf_new(4)
let s = buf_set(b, 0, 255)
print buf_len(b)
print buf_get(b, 0)
print buf_get(b, 1)
```
```output
4
255
0
```

Paint builtins (BGRA pixels, 4 bytes each; each answers the pixels it went over, or -1 for a wrong argument):
`buf_bgra_fill(dst, doff, n, color, rows, stride)` writes one colour over n pixels of each of `rows` rows;
`buf_bgra_cover(dst, doff, mask, moff, n, color, rows, dstride, mstride)` lays a colour through a mask of one byte a
pixel; `buf_bgra_over(dst, doff, src, soff, n, opacity)` lays n pixels of src over dst. std/uiraster paints with them.

Video and codec builtins (stable; arguments are buffers, byte offsets and strides; each answers -1 on a wrong
argument): `buf_bgra_to_i420`, `buf_i420_to_bgra`, `buf_bgra_to_i420_rows(src, stride, w, h, dst, r0, r1)` (only the
rows r0 .. r1 - 1, r0 even, written where the whole conversion puts them: each worker of a pool converts its own band
into one shared I420 buffer), `buf_sad16x16 / buf_sad8x8 / buf_sad4x4 (a, ai, sa, b, bi, sb)` and
`buf_satd4x4 / buf_satd16x16 (same)` (SSE2), `buf_h264_fdct4x4 / buf_h264_idct4x4 (src, si, dst, di)` (int16 blocks),
`buf_h264_quant4x4 (src, si, qp, intra, dst, di)` (answers the nonzero levels), `buf_h264_dequant4x4 (src, si, qp,
dst, di)`, `buf_h264_sub4x4 (a, ai, sa, pred, pi, dst)`, `buf_h264_recon4x4 (pred, pi, res, ri, dst, di)`,
`buf_h264_intra4x4 / buf_h264_intra16x16 (frame, fi, fs, mode, avail, dst)` (avail bits: 1 left, 2 top, 4 top-right,
8 top-left). With `use h264`: `buf_h264_cavlc4x4 (coef, ci, nc, maxc, out, pos)` codes one block of maxc
(16, 15 or 4) int16 coefficients in zigzag order with CAVLC (nC -1: chroma DC) into out from bit pos and answers
{pos, total} (the new bit position, -1 on a wrong argument or a full buffer, and TotalCoeff).
`buf_h264_mb_i4 (src, si, ss, rec, ri, cfg)` encodes a whole Intra4x4 macroblock in one call: for each of its 16
blocks (luma4x4BlkIdx order) the 9 predictions its neighbours allow, cost SATD + lambda x (1 for the predicted mode,
else 4), the cheapest is transformed, quantized and reconstructed into rec. cfg (at least 592 bytes, int32 little
endian) gives rs, qp, lambda, the macroblock neighbours (1 left, 2 top, 4 top-right, 8 top-left) and the neighbour
modes (bytes 16..23, 255 = none); it returns the modes (32..47), nonzero levels (48..63), the zigzag levels ready
for CAVLC (64 + 32 x block) and the mode codes (576..591, 255 = predicted). Answers the total cost or -1. Same
result as the block builtins; a 1080p luma frame takes about 120 ms (screen content) to 230 ms (textured).
`buf_h264_mb_p (src, si, ss, ref, rec, cfg)` codes a whole inter 16x16 macroblock with one motion vector: the
quarter-sample prediction from ref (as `buf_h264_luma_mc`, into cfg bytes 640..895), then each 4x4 block is
subtracted, transformed, quantized with the inter rounding and reconstructed into rec (ref and rec: luma plane at
offset 0, rows rs apart). cfg (at least 896 bytes, int32): rs, qp, picture width and height, macroblock x and y,
mvx and mvy (quarter samples, signed); out the nonzero levels per block (32..47), zigzag levels (64 + 32 x block)
and the luma coded_block_pattern (int32 at 576). Answers the total of nonzero levels (0: a P_Skip candidate) or
-1. Same result as `buf_h264_luma_mc` plus the block builtins; about 8 us per macroblock.
`buf_h264_mb_pc (src, si, ss, ref, rec, cfg)` codes one chroma plane (8x8) of an inter macroblock with the luma
vector: eighth-sample prediction (as `buf_h264_chroma_mc`, into cfg 256..319), the 4 blocks transformed, the DC
coefficients through the 2x2 Hadamard and the chroma DC quantization, the AC through the 4x4 one, and the
reconstruction into rec; qPc from QPY + chroma_qp_index_offset (table 8-15). cfg (512 bytes): rs, QPY, offset,
plane width, height, block x, y, mvx, mvy; out AC counts (40..43), DC count (44), the 4 DC levels (48..55), the
zigzag levels per block (64 + 32 x block, DC slot 0: CAVLC from + 2 with maxc 15) and the plane's cbp part (200:
0, 1 DC, 2 AC). About 4 us per plane and macroblock.
`buf_h264_me16 (src, si, ss, ref, cfg)` finds the vector of a 16x16 macroblock: (0, 0) and the predicted vector,
a small diamond on SAD + lambda x vector bits within the range, then (level 1 / 2) the 8 half and quarter
neighbours on SATD of the interpolated prediction. cfg (1088 bytes): rs, width, height, macroblock x, y, predicted
pmx, pmy (quarter samples), range, lambda, level; out mvx, mvy (40, 44), the cost (48) and the prediction for the
vector (640..895). About 1 us per macroblock at whole samples when the predicted vector is right, 2 us with quarter.
`buf_h264_mb_i16 (src, si, ss, rec, ri, cfg)` codes a whole Intra16x16 macroblock: the mode (vertical, horizontal,
DC, plane, as the neighbours allow) of least SATD, then unless the decide-only flag is set the 16 blocks are
transformed, their DC coefficients go through the 4x4 Hadamard and the luma DC quantization, the AC through the 4x4
one, and the decoding of 8.5.10 is written to rec. cfg (896 bytes): rs, qp, flags (1 = decide only: answers the cost
and leaves rec alone, to compare with `buf_h264_mb_i4` first), neighbours (1 left, 2 top, 8 top-left); out the mode
(16), DC count (20), the 16 DC levels in zigzag order (24..55), AC counts per block (64..79), zigzag levels per
block (96 + 32 x block, CAVLC from + 2, maxc 15), cbp (608: 0 or 15) and the prediction (640..895). Answers the SATD.
`buf_h264_mb_ic (srcu, srcv, recu, recv, cfg)` codes the intra chroma of a macroblock: the intra_chroma_pred_mode
(0 DC with the per-block rules of 8.3.4, 1 horizontal, 2 vertical, 3 plane) of least SATD over Cb and Cr together,
then both planes as `buf_h264_mb_pc` does but with the intra rounding (unless decide only). cfg (1344 bytes): rs,
ss, QPY, chroma offset, si, ri (both planes), neighbours (1 left, 2 top, 8 top-left), flags (1 decide only); out
the mode (32) and cost (36), Cb outputs at 512 + the offsets of `buf_h264_mb_pc` (prediction 768..831), Cr at 1024 +
the same (prediction 1280..1343). Answers the cost.
`buf_h264_cavlc_luma (lev, ctx, out, pos)` / `buf_h264_cavlc_chroma (lev, ctx, out, pos)` write the residual of a
whole macroblock with CAVLC, from the levels as the macroblock builtins leave them: nC of each block from 9.2.1
(inside the macroblock from the blocks already written, at the edges from the neighbour macroblocks' TotalCoeff in
ctx, 255 = not available), the order and the coded_block_pattern of 7.3.5.3. Luma ctx (64 bytes): mode (0: 16 blocks
of 16, 1: Intra16x16 DC then 15 AC per block), cbp (4), offset of block 0 (8), offset of the DC (12), left (16..19)
and top (20..23) TotalCoeff; out each block's TotalCoeff (32..47). Chroma ctx: cbp (0..2), Cb and Cr output bases
(4, 8), left (16..19: Cb 2, Cr 2) and top (20..23) TotalCoeff; out the AC TotalCoeff (32..39). Answer the new bit
position or -1.
The decoder's half. `buf_h264_ue (bits, pos)` reads an Exp-Golomb code at a bit position: newpos * 2^32 + value (an odd
value v of se(v) is (v + 1) / 2, an even one -(v / 2)); positions below 2^30. `buf_h264_cavlc_read (bits, pos, nc, maxc, lev, li)`
reads one residual block (maxc 16, 15 or 4 levels, int16 in zigzag order at lev + li; nc -1 for chroma DC, nc + 4096 for
the long levels of the High profiles): newpos * 32 + TotalCoeff. `buf_h264_cavlc_luma_read (bits, ctx, lev, pos)` /
`buf_h264_cavlc_chroma_read (bits, ctx, lev, pos)` read the residual of a whole macroblock, ctx and levels as the two
writers above have them (mode or cbp + 4096 for High; a block of TotalCoeff 0 leaves its levels as they were): the new
bit position. Input that no encoder writes, or that ends too soon, answers -1 and nothing outside lev is touched.
Then the residual is added in place, to a plane that already holds the prediction: `buf_h264_add_luma (lev, ctx,
plane, di, stride)` (QP'Y in ctx byte 28), `buf_h264_add_chroma (lev, ctx, u, v, di, stride)` (QP'c of Cb in byte 28, of
Cr in 29), `buf_h264_add4x4 (lev, li, qp, plane, di, stride)` for one block, and `buf_h264_rec_i4 (lev, ctx, plane, di,
stride)`, which predicts and rebuilds the 16 blocks of an Intra4x4 macroblock (the modes in bytes 48..63, in block
order, the neighbours in byte 30: 1 left, 2 top, 4 top-right, 8 top-left). They answer 0, or -1 for what cannot be right: then the slice is refused, for the picture lacks that residual.
`buf_h264_deblock_mb (y, u, v, cfg)` deblocks a whole macroblock in place (8.7, 4:2:0 frame macroblocks), as a
decoder does once it and everything before it in raster order are reconstructed: luma vertical edges left to right,
horizontal edges top to bottom, then Cb and Cr. bS per 4-sample segment (8.7.2.1): 4 on a macroblock edge with an
intra macroblock on either side, 3 inside an intra macroblock, 2 when the 4x4 block of p0 or q0 has coefficients, 1
when their reference pictures differ or a vector component differs by 4 quarter samples or more, else 0; the chroma
edges use the bS of luma edges 0 and 2. alpha / beta / tC0 from tables 8-16 / 8-17 with indexA / indexB = qPav +
FilterOffsetA / B (qPav: QPY inside, the rounded mean of both macroblocks on the left / top edge; chroma the same with
QPc of table 8-15). Edges on the picture border are skipped, slice borders too with disable_deblocking_filter_idc 2,
everything with idc 1. y, u, v hold the three planes. cfg (at least 400 bytes, int32 little endian): luma offset of
the picture (0), luma stride (4), Cb offset (8), Cr offset (12), chroma stride (16), mbx (20), mby (24), width (28)
and height (32) in macroblocks, idc (36), FilterOffsetA (40) and FilterOffsetB (44) (signed: slice_alpha_c0 /
beta_offset_div2 x 2), chroma_qp_index_offset (48, signed), flags (52: 1 the left, 2 the top macroblock is in another
slice); then 112 bytes for this macroblock (64), the left one (176) and the top one (288): intra (int32, nonzero =
intra), QPY (int32 at 4), coefficient flags (bytes 8..23), reference picture identities (bytes 24..39, e.g. ref_idx
in a P slice), motion vectors (int16 mvx, mvy at 40 + 4 x block, quarter samples), all per 4x4 block in
luma4x4BlkIdx order (the order of `buf_h264_mb_p`'s block counts). Answers 0, or -1 on a wrong argument. Every edge
runs in SSE2 (16 lines at once, the strong filter too); about 1.7 us per macroblock on 1080p content, inter or intra
(h264_dbkmb_ok.src checks it against the standard's procedure written in ordinary Lume).

Packed forms behind `use h264` (stable; at most six arguments each, so the module packs its integers; a program can
call them directly; each answers -1 on a wrong argument): `buf_h264_lmc6(ref, dst, a, b, g, q)` /
`buf_h264_cmc6(ref, dst, a, b, g, q)` are the luma (quarter-sample) / chroma (eighth-sample) motion compensation with
a = ri x 65536 + rs, b = di x 65536 + ds, g = rw + rh x 2^16 + w x 2^32 + h x 2^40 and q = (qx + 2^29) + (qy + 2^29) x
2^30 (qx, qy: the position in quarter or eighth samples); 0 on success. `buf_h264_dbk5(buf, q0, a, b, cp)` filters one
edge: a = across + 2^24 + (along + 2^24) x 2^25, b = lines + 256 (chroma) + alpha x 65536 + beta x 2^24, cp the bS
(4 bits per segment, at bit 4k) and tC0 (8 bits per segment, at bit 16 + 8k) values; 0 on success.
`buf_h264_cavlc6(coef, ci, nc, maxc, out, pos)` codes one block as the module's CAVLC function does and answers
pos x 32 + total (the new bit position and TotalCoeff), or -1.

Bit writing (stable; most significant bit first): `buf_bits_write(b, pos, v, n)` writes the low n bits of v (1..32)
at bit pos and answers pos + n, `buf_bits_read(b, pos, n)` answers them, `buf_bits_ue(b, pos, v)` / `buf_bits_se(b,
pos, v)` write Exp-Golomb codes and answer the new pos; each answers -1 on a wrong argument.

## 5a. Floating point (stable)

`f64` is an IEEE 754 double: `f64(x)` makes one from an int, a decimal, another f64 or text (`f64("1e-9")`,
`f64("inf")`, `f64("nan")`); `+ - * /` and `< > <= >=` work on it (an int or decimal operand is converted), `==`
compares by value. `print` / `str` give the shortest text that reads back to the same double. Functions:
`f64_sqrt`, `f64_abs`, `f64_floor`, `f64_ceil`, `f64_round` (half away from zero), `f64_int` (toward zero, to an
int), `f64_sin`, `f64_cos`, `f64_tan`, `f64_atan2(y, x)`, `f64_exp`, `f64_log`, `f64_log10`, `f64_pow(x, y)`,
`f64_is_nan`, `f64_str(x, decimals)`, `f64_bits` / `f64_from_bits`. A literal with a point (`1.5`) is an exact
decimal, not an f64: write `f64(1.5)` or `f64("1.5")`. **A comparison with NaN answers false**: see
below. A parameter declared `x: f64` converts what it receives with `f64(x)` on entry, so a decimal literal
works there: `fn hyp(a: f64, b: f64) -> f64 = sqrt(a * a + b * b)` and `hyp(3.0, 4.0)`. `use math` gives `sqrt exp log
log10 pow sin cos tan atan2 floor ceil round abs_f fmin fmax tofloat is_nan is_inf`, `f32(x)` (nearest single
precision, ties to even) and `buf_f32_get(b, off)` / `buf_f32_set(b, off, x)` (4 bytes, little endian). `lume check`
warns [W0004] where an int meets an f64 (it is converted at run time); `lume prove` marks a contract over f64
`runtime_checked` with the reason (the integer prover does not decide floating point).

```lume
fn hypot(a, b) = f64_sqrt(a * a + b * b)
print hypot(f64(3), f64(4))
print hypot(f64(3), f64(4)) == f64(5)
print f64(1) / f64(3)
print f64_str(f64("2.5"), 2)
print f64_is_nan(f64("nan"))
print f64_int(f64_floor(f64("-2.5")))
print f64_pow(f64(2), f64(10))
```
```output
5.0
true
0.3333333333333333
2.50
1
-3
1024.0
```

**Numbers from outside.** `f64(text)` and `toint(text)` stop the program when the text is no number. For a text that comes from a file, a
database or the network use `parse_f64(text) -> f64?` and `parse_int(text) -> int?` of std/math: `Some(x)`, or `None` when it is no number.
`NaN`, `Infinity`, `-Infinity`, `inf` are read in any case (PostgreSQL writes them so). A number made from bits (`f64_from_bits`,
`buf_f32_get`) can be NaN too. Each of `< > <= >= ==` with a NaN answers false and `!=` answers true, as IEEE 754 says, and the program goes on
(it stopped until 2026.51.33). So `if x > limit then alarm()` gives no alarm for a NaN: ask first with `is_nan(x)`. The check and the build
warn, [W0011], where a number made from bits is compared and nobody asked. A sort of a list with a NaN in it has no order to keep.
```lume
use std/math

fn level(text: str) -> str = match parse_f64(text)
    Some(x) => if is_nan(x) then "no reading" else if x > f64(10) then "high" else "fine"
    None    => "not a number: " + text
print level("12.5")
print level("NaN")
print level("abc")
print greater(f64("nan"), f64(1))
```
```output
high
no reading
not a number: abc
false
```


## 5b. Bit vectors, constant time and SIMD

Byte-sized bit vectors (stable; the byte arithmetic `lume certify` models; any int argument):

| Builtin | Answer |
| --- | --- |
| `bv_u8(a)` | `a` masked to 8 bits (0..255; `bv_u8(-1)` is 255) |
| `bv_not_u8(a)` | the complement of the low 8 bits (0..255) |
| `bv_add_u8(a, b)` / `bv_sub_u8(a, b)` / `bv_mul_u8(a, b)` | the sum / difference / product modulo 256 (0..255) |
| `bv_and(a, b)` / `bv_or(a, b)` / `bv_xor(a, b)` | as `bit_and` / `bit_or` / `bit_xor` (64 bits, not masked) |
| `bv_shl(a, k)` / `bv_shr(a, k)` | as `bit_shl` / `bit_shr` (64 bits, the same 0..63 count check) |

Constant time (stable): `ct_eq(a, b)` answers 1 when a == b, else 0, and `ct_select(m, a, b)` answers, bit by bit,
the bit of a where m has a 1 and the bit of b where m has a 0 (`ct_select(-1, a, b)` is a, `ct_select(0, a, b)` is b);
both are computed without a branch on their arguments. Inside a constant-time kernel (`@secret` and `@no_alloc`) they,
`bit_*` and `bv_and` / `bv_or` / `bv_xor` / `bv_shl` / `bv_shr` lower to straight-line code (shift counts must be
literals: 0..62 for `bit_shr`, 0..61 for `bit_shl`); anything else there is [C0011].

SIMD probes (tested; AVX2 instructions, so on a processor without AVX2 the program faults with an illegal instruction):
`simd_add4_i64(a, b)` puts a and b in all four 64-bit lanes of two vectors, adds them lane by lane and answers the
sum of the four lanes, `4 * (a + b)`, wrapping at 64 bits (`simd_add4_i64(9223372036854775807, 0)` is -4);
`simd_sub4_i64(a, b)` answers `4 * (a - b)` the same way; `simd_xor4_i64(a, b)` answers `bit_xor(a, b)` (lane 0).

```lume
print ct_eq(5, 5)
print ct_select(12, 10, 5)
print bv_add_u8(200, 100)
print bv_u8(0 - 1)
print simd_add4_i64(1, 2)
```
```output
1
9
44
255
12
```

## 6. Files and the operating system (stable)

| Builtin | Answer |
| --- | --- |
| `fs_read_file(p)` | the content, `""` when it cannot be read |
| `fs_write_sync(p, s)` / `fs_append_sync(p, s)` | 1, or 0 on failure |
| `fs_path_exists(p)` / `fs_remove(p)` / `fs_mkdir(p)` / `fs_copy(a, b)` | 1, or 0 |
| `os_getenv(name)` | the value, `""` when unset |
| `os_platform()` | `"linux"` or `"windows"` |
| `os_arg_count()` / `os_arg_at(i)` | the program's arguments |
| `os_monotonic_ns()` | a monotonic clock in nanoseconds |
| `os_exit(code)` | ends the program |

```lume
print fs_write_sync("ref_probe.txt", "hi")
print fs_read_file("ref_probe.txt")
print fs_remove("ref_probe.txt")
print fs_path_exists("ref_probe.txt")
print fs_read_file("no_such_file.txt") == ""
print os_getenv("LUME_SURELY_UNSET_VAR") == ""
```
```output
1
hi
1
0
true
true
```

Directories, ranges, renames and modes (stable unless the row says otherwise; a path is relative to the current
directory; on Windows `/` and `\` both separate, and the answer is the same as on Linux unless the row says so):

| Builtin | Answer | Platforms |
| --- | --- | --- |
| `fs_current_dir()` | the absolute current directory, `""` when it cannot be read | stable; Windows writes it as `/c/Users/...` (drive letter as the first component, `/` separators) |
| `fs_chdir(p)` | 1, or 0 (no such directory); later relative paths and the programs started afterwards use the new directory | stable |
| `fs_read_dir(p)` | the names in the directory, each followed by `"\n"` (files, subdirectories and hidden names; never `.` / `..`), `""` for an empty directory, a missing path or a file | stable; order: Linux the file system's own (not sorted), Windows the NTFS order (sorted) |
| `fs_rmdir(p)` | 1, or 0 (missing, not empty, or a file) | stable |
| `fs_read_byte(p, off)` | the byte at offset off (0..255), -1 when off is negative or past the end, or the file cannot be read (a directory too) | stable |
| `fs_read_range(p, off, n)` | up to n bytes from off without reading the whole file; shorter at the end of the file; `""` past the end, for n <= 0, a negative off or an unreadable file | stable |
| `fs_files_equal(a, b)` | 1 when both files hold the same bytes, 0 when they differ (length included), -1 when one cannot be opened or read (a directory too) | stable |
| `fs_truncate(p, size)` | 1 after cutting the file to size bytes (a larger size extends it with zero bytes), 0 when size < 0 or the file does not exist (it is not created) | stable |
| `fs_rename(a, b)` | 1, or 0 (a missing, or across volumes); an existing b is replaced | stable |
| `fs_rename_noreplace(a, b)` | as `fs_rename`, but 0 when b already exists (atomic; Linux file systems without the no-replace flag use link + unlink, or mkdir + rename for a directory, which refuse the same way) | stable |
| `fs_write_hex_file(p, hex)` | writes the bytes the hex text spells (`0-9 a-f A-F`, an even count; `""` makes an empty file), synced to disk: 1, or 0 for an odd count or a bad digit (the file is then not created) or a failed write | stable |
| `fs_mode(p)` | the permission bits (0..4095, e.g. 420 = 0644, 493 = 0755), -1 when the path cannot be read | stable; Windows derives them: 493 for a directory, 420 for a file, 448 / 384 when only its owner, SYSTEM and Administrators reach it, also when that comes from the folder it is in, the read-only attribute removes the write bits (a file never shows execute bits) |
| `fs_chmod(p, mode)` | 1, or 0 for a mode outside 0..4095 or a missing path | stable; Windows: the owner write bit is the read-only attribute, a mode without group and other bits makes the DACL owner-only, one with them restores the inherited entries; execute bits have no meaning |
| `fs_make_executable(p)` | `fs_chmod(p, 493)`: 1, or 0 | stable; on Windows the extension decides what runs, so it only drops owner-only protection (`fs_mode` then answers 420) |

Owner-only files (stable; for secrets: Linux mode 0600 / 0700 owned by this user, Windows a protected DACL that
grants the running user alone):

| Builtin | Answer |
| --- | --- |
| `fs_create_private(p, s)` | creates p with the string s, owner-only, synced to disk: 1, or 0 when p already exists or cannot be written (a half-written file is removed) |
| `fs_write_private(p, s)` | replaces p atomically with an owner-only file holding s (written to `p.~` + 16 hex digits of the process id beside it, then renamed): 1, or 0 |
| `fs_mkdir_private(p)` | an owner-only directory (0700); an existing directory is set to 0700: 1, or 0 (a file, or a missing parent) |
| `fs_is_private(p)` | 1 when this user owns p and nobody else is granted anything, 0 when not, -1 when p cannot be read |

OS keychain: `os_keychain_put(name, secret)` stores secret (up to 2560 bytes) under name and answers 1, else a
negative error; `os_keychain_get(name)` answers `"+"` followed by the secret (so an empty secret is `"+"`), `""` only
when there is no such entry, and `"-"` followed by the error number for any other failure (a locked or refused store
is never read as an absent secret); `os_keychain_delete(name)` answers 1 when removed, 0 when there was no such entry,
else a negative error; `os_keychain_available()` is 1 when the store can be used (0 in a Windows logon session without a
vault, as one opened by ssh: put answers -101312 there). **windows**: the Credential Manager
(a generic credential that persists for this user on this machine); a Win32 failure e is -(100000 + e) (an empty name
gives -100087) and a secret over 2560 bytes -22. On Linux there is no OS keychain: `os_keychain_available()` is 0,
put and delete answer -38 and get `"-38"`; `use keychain` falls back to owner-only files there.

Standard input (stable): `read()` is one line without its `"\n"` (a `"\r"` before it is kept), read a byte at a time
so nothing after the line is consumed, `""` at the end of input (also for an empty line: test the end with
`io_read_byte()` or `readall()`); `readall()` is all of the remaining input, `""` when none; `io_read_byte()` is the
next byte (0..255), -1 at the end of input. All three block while the input is a terminal or pipe with nothing yet.

```lume
print fs_write_hex_file("ref_a_hex.bin", "48690a")
print fs_read_range("ref_a_hex.bin", 0, 2)
print fs_read_byte("ref_a_hex.bin", 2)
print fs_truncate("ref_a_hex.bin", 1)
print fs_read_file("ref_a_hex.bin")
print fs_rename_noreplace("ref_a_hex.bin", "ref_a_hex2.bin")
print fs_files_equal("ref_a_hex2.bin", "ref_a_missing.bin")
print fs_remove("ref_a_hex2.bin")
```
```output
1
Hi
10
1
H
1
-1
1
```

```lume
print fs_mkdir("ref_a_dir")
print fs_write_sync("ref_a_dir/one.txt", "1")
print fs_read_dir("ref_a_dir")
print fs_rmdir("ref_a_dir")
print fs_remove("ref_a_dir/one.txt")
print fs_rmdir("ref_a_dir")
```
```output
1
1
one.txt

0
1
1
```

### Environment and system information (stable)

| Builtin | Answer | Platforms |
| --- | --- | --- |
| `os_cpu_count()` | the processors this process may run on (the CPU affinity mask on Linux, NUMBER_OF_PROCESSORS on Windows), at least 1 | stable |
| `os_fd_write(fd, s)` | writes the bytes of string `s` to file descriptor `fd` (2 is standard error, 1 standard output), after flushing buffered output so it stays ordered; returns the byte count. A short write continues, `EINTR` retries, any other failure ends the program with exit 3 | stable |
| `os_env_has(name)` | 1 when the variable is set (also to `""`), else 0; 0 for `""` | stable; Windows compares names without regard to ASCII case |
| `os_setenv(name, value)` | 1; 0 when name is `""` or holds `=` (or memory cannot be mapped). The new table is this process's environment from then on (`os_getenv`, `os_env_has`) and every child started afterwards inherits it | stable; see the note on case below |
| `os_unsetenv(name)` | 1, also when the variable was not set; 0 when name is `""` or holds `=` | stable |
| `os_unix_time()` | seconds since 1970-01-01 UTC (the real-time clock), 0 when the clock cannot be read | stable |
| `time_unix_ms()`, `time_unix_us()`, `time_unix_ns()` (`use std/time`) | the hour of the day since 1970-01-01 UTC in milliseconds, microseconds and nanoseconds, on Linux, Windows (steps of 100 ns) and macOS; it follows the corrections of the clock. `time_iso_ms()` is it as `2026-12-23T01:10:57.123Z`, `time_iso_of_ms(ms)` writes a given moment. `time_ms()` is another clock: the one that never goes back, counted from a moment the system chooses, for how long something took | stable |
| `os_local_offset()` | the machine's current UTC offset in minutes (local = UTC + offset; e.g. `-180` for UTC-03). Windows `GetTimeZoneInformation`; Linux the current offset of `/etc/localtime` (TZif) | stable |
| `os_uname_field(i)` | 0 system (`"Linux"`, `"Windows_NT"`), 1 host name, 2 release (the kernel release; `"10.0.26200"` style on Windows), 3 version (the kernel build text on Linux, `""` on Windows), 4 machine (`"x86_64"`); `""` for i outside 0..4 | stable |
| `os_getpid()` | this process's id | stable |
| `os_self_maxrss_kb()` | the peak resident memory of this process so far, in KiB (getrusage on Linux, the peak working set on Windows) | stable |
| `os_dns_servers()` | one line `nameserver ADDR` per DNS server of every network adapter that is up (an adapter's IPv6 servers keep their `%scope`; a server listed by two adapters appears twice); `""` when none | windows; on Linux it always answers `""` (read `/etc/resolv.conf`, as `use dns` does) |

Names compare exactly on Linux. On Windows `os_getenv` / `os_env_has` find a name in any ASCII case (`Path` is
`PATH`), but `os_setenv` and `os_unsetenv` replace or remove only an entry written in the same case: after
`os_setenv("LUME_X", "a")`, `os_setenv("lume_x", "b")` adds a second entry and `os_getenv("LUME_X")` still answers
`"a"`; use one spelling. All of these are for hosted programs; an `@freestanding` kernel image has none of them.

### Processes (stable)

A child's **status** is the raw wait status: exit code x 256 for a normal exit (`os_exit(7)` gives 1792), the signal
number for a child that a signal ended (9 after `os_kill(pid, 9)`, 15 after `os_kill(pid, 15)`), or -errno when there
is nothing to wait for (-10, ECHILD). A child that cannot start (no such program, an output file that cannot be
created) exits with 127: status 32512. Launchers take `path` (a path, or a name
found through PATH: see below) and `args`, a list of strings that become argv 1, 2, ... (argv 0 is path; at most 39
arguments, extra ones and anything after a non-string element are dropped; an empty string is passed as an empty
argument). The child inherits the environment as `os_setenv` left it, and stdin unless stated.

How a program is named, for every function here, `os_run_capture_limit` and `os_spawn_pipes` of std/process, `sprc_*`,
and `hio_*` of std/hostio, on every system:

- a name with a slash is a path (`build/tool`, `/usr/bin/env`; on Windows also `C:\x\tool.exe`, `C:/x/tool` and
  `/c/x/tool`, the form `os_arg_at(0)` and `fs_current_dir()` answer);
- a bare name (`git`) is looked for in the folders of PATH in their order, and in the current folder only when none of
  them has it; an empty entry of PATH is passed over;
- on Windows the ending may be left out: in each folder `.exe`, `.com`, `.bat` and `.cmd` are tried in this order (the
  kinds the system starts by itself; a `.ps1` or `.js` is an argument of its program). `npm` is `npm.cmd`;
- a `.bat` or `.cmd` is read by cmd.exe. An argument that cmd.exe would run or change (a quote, a new line, `%NAME%`, or
  one of `& | < > ^` in a word without blanks) is refused: status 32512 (127), and the standard error says why;
- nothing with that name: status 32512 (127).

`hio_which(name)` tells the path, `hio_native(path)` the form a call of Windows takes, `hio_cmdline(line)` the line for
CreateProcessW; std/pty and std/evloop use it, so `pty_run("npm test", 80, 25)` works too.

| Builtin | Answer | Platforms |
| --- | --- | --- |
| `os_fork()` | 0 in the child, the child's id in the parent, -errno on failure. The child is a copy of the process (Windows: the layer copies the address space, the child continues at the same point); `buf_shared` buffers stay shared. It asks `unsafe`: `(unsafe os_fork())`. The child begins with none of the cleanups (`defer`, `Drop`) and tries that waited in the parent, so a failure in the child ends the child (status 3) and runs nothing the parent wrote; end the child with `os_exit(..)`, never by coming back | stable |
| `os_exec(path, args)` | replaces the process with the program and does not return; on failure answers -errno (-2: no such file) and the process goes on | stable |
| `os_run(path, args)` | runs the program with this process's stdin, stdout and stderr, waits, answers its status (-errno when no child can be created) | stable |
| `os_run_capture(path, args, out, err)` | as `os_run`, with stdout written to file out and stderr to file err (each created or truncated, mode 0644; the same path for both gives one file with both streams) | stable |
| `os_run_capture_timeout(path, args, out, err, ms)` | as `os_run_capture`, but after ms milliseconds the child and its whole process group (it gets its own; on Windows a job) are killed: status 9 and `os_last_timed_out()` 1 | stable |
| `os_run_input_capture_timeout(path, args, inp, out, err, ms)` | as `os_run_capture_timeout`, with stdin read from file inp (a missing inp: status 32512) | stable |
| `os_spawn_capture(path, args, out, err)` | starts the program as `os_run_capture` does and answers its id at once, without waiting (-errno on failure); reap it with `os_waitpid_status` | stable |
| `os_waitpid(pid)` | waits for that child, answers pid (its status is not kept), or -errno (-10 when it is not a child or was already reaped) | stable |
| `os_waitpid_status(pid)` | waits for that child, answers its status, or -errno | stable |
| `os_kill(pid, sig)` | sends the signal: 0, or -errno (-3, ESRCH: no such process). Signal 0 only checks that the process exists | stable; on Windows any nonzero sig ends the process at once (its parent reads it as that signal); -1 (EPERM) when it belongs to another user |
| `os_stop_catch()` | from here on SIGTERM and SIGINT (Ctrl-C) do not end this program; answers 1. On Windows: Ctrl-C, Ctrl-Break, the end of the window, of the session and of the system (Windows gives it some seconds). A signal already ignored (nohup) stays ignored | tested |
| `os_stack_limit(bytes)` | calls inside calls may take that much memory in this process from here on (every program may take 4 GiB); past it the program ends with `stack overflow`; 1 when it was set. Windows: 0, use `stack_limit` of `std/sysinfo`, which works on every system | tested |
| `os_stop_asked()` | 0, or the signal that asked this program to stop (2 or 15) after `os_stop_catch()`: end when the work is done | tested |
| `os_sleep_ms(ms)` | sleeps ms milliseconds, answers 1 (`0` returns at once) | stable; a negative ms sleeps practically for ever on Linux and returns at once on Windows |
| `os_last_timed_out()` | 1 when the last `os_run_capture_timeout` / `os_run_input_capture_timeout` killed its child, 0 when it ended in time; the other launchers leave it unchanged | stable; read it right after the call (see the note below) |
| `os_last_child_maxrss_kb()` | the peak resident memory, in KiB, of the last child waited for by `os_run*`, `os_waitpid_status` (0 before any) | stable; Linux reports 0 for a small child (a Lume program measured 0, a 50 MB Python child 58468); Windows reports the child's peak working set |

Pipes and shared memory (stable): `os_pipe_new()` creates a pipe and answers `rfd * 10000 + wfd` (read end
`p / 10000`, write end `p % 10000`; both ends are inherited by `os_fork` children, and on Windows by the programs
they exec). `os_pipe_write_int(fd, n)` writes n as 8 bytes and answers 1 (also when the write fails).
`os_pipe_read_int(fd)` reads 8 bytes (one read, blocking until data arrives) and answers the integer; at end of file or on an error it answers
whatever the runtime's 8-byte slot held, so send a count or a sentinel first. `os_shm_map(n)` maps n bytes of
read/write memory shared with every child `os_fork` starts afterwards and answers its address (-22 for n = 0,
-errno on failure); the address is for `--raw` code and system calls, `buf_shared(n)` is the same memory as a buffer.
Not in `@freestanding` kernel images.

io_uring (tested): `os_io_uring_setup(entries, flags)` answers a ring descriptor or -errno (-22 for 0 entries;
-38 or -1 where the kernel disables io_uring); `os_io_uring_enter(fd, submit, wait)` submits up to submit entries
and, when wait > 0, waits for that many completions; answers the number submitted or -errno (-9: not a ring);
`os_io_uring_register(fd, opcode, nargs)` passes a null argument and answers what the kernel answers (-14 for
opcode 0). No builtin maps the rings, so a Lume program can create, enter and close a ring (`net_close(fd)`) but
not fill its queues: these are for probing the kernel. Linux: the real system calls; Windows: an emulation that
validates setup (1..32768 entries) and answers like Linux 6.18, where enter submits nothing and, asked to wait,
blocks for ever; macOS: -38 from all three (XNU has no io_uring, the answer of a kernel that disables it).

The runtime keeps the last wait status, `os_last_timed_out()` and the pipe integers in the 32-byte scratch area
that `print` uses to write numbers: printing an integer of 9 or more digits, or calling `os_pipe_new()`, between a
timed launch and `os_last_timed_out()` changes what it answers. Name the answer with `let` right after the call.

```lume
print os_setenv("LUME_REF_VAR", "on")
print os_getenv("LUME_REF_VAR")
print os_env_has("LUME_REF_VAR")
print os_unsetenv("LUME_REF_VAR")
print os_env_has("LUME_REF_VAR")
let pid = (unsafe os_fork())
let w = if pid == 0 then os_exit(7) else 0
print os_waitpid_status(pid)
print os_run("/no/such/tool", Nil)
```
```output
1
on
1
1
0
1792
32512
```

```lume
let p = os_pipe_new()
let pid = (unsafe os_fork())
let w = if pid == 0 then os_exit(os_pipe_write_int(p % 10000, 42)) else 0
print os_pipe_read_int(p / 10000)
print os_waitpid_status(pid)
```
```output
42
256
```

Network (stable): `net_udp_bind_addr(ip, port)` (a socket, -1 on failure), `net_udp_send_to(fd, ip, port, data)` (a socket on `::` also sends to an IPv4 address, on every system)
(bytes sent), `net_udp_recv_from(fd, max)` (the datagram, `""` when none), `net_last_peer_ip()`,
`net_last_peer_port()`, `net_tcp_connect_addr(ip, port)` (a socket, -1 when refused), `net_close(fd)` (1 when it closed the descriptor, 0 when fd is none: a negative number, or one closed before);
`use netctl` adds timeouts and non-blocking I/O with epoll.

Loopback sockets and epoll (stable; hosted programs on Linux and Windows, where the Win64 layer gives Winsock
sockets the same numbers and answers; effect `net`, epoll `io`). The forms that take only a port work on 127.0.0.1;
a port is used modulo 65536, it is not checked. A failure answers a negative number: -1 where noted, else the
negated system error (`-9` a closed descriptor, `-17` an fd already watched).

| Builtin | Answer |
| --- | --- |
| `net_tcp_listen(port)` | a TCP socket listening on 127.0.0.1:port (address reuse on, backlog 8), or -1 (the port is taken) |
| `net_tcp_listen_addr(ip, port)` | the same on the IPv4 (`"0.0.0.0"`, `"127.0.0.1"`) or IPv6 (`"::1"`) address ip, backlog 128; -1 on a malformed address, a port outside 0..65535 or a failed bind (the socket is closed) |
| `net_tcp_connect(port)` | a TCP socket connected to 127.0.0.1:port, or -1 when refused |
| `net_tcp_accept(fd)` | the socket of the next connection on the listening fd (waits for one), or a negative error (Linux `-9` on a closed fd, Windows `-88`) |
| `net_send_str(fd, s)` | writes the bytes of s; answers the count written, or a negative error (`-9` closed) |
| `net_recv_str(fd, max)` | one read of at most 4095 bytes (max is not used: every call reads up to 4095); `""` at end of stream or on an error |
| `net_shutdown_write(fd)` | ends the sending direction (the peer reads end of stream); always answers 1 |
| `net_udp_bind(port)` | a UDP socket bound to 127.0.0.1:port, or -1; a second bind to a port in use succeeds on Linux (address reuse) and answers -1 on Windows |
| `net_udp_sendto(port, s)` | sends s as one datagram to 127.0.0.1:port from a fresh socket it then closes; answers the bytes sent (with no receiver too) |
| `epoll_create_fd()` | a new epoll descriptor (close it with `net_close`), or a negative error |
| `epoll_add_in(ep, fd, data)` | watches fd for input, level-triggered; data (any int) is what `epoll_wait_one` answers for it; 0, or a negative error (`-17` already watched, `-9` a bad fd) |
| `epoll_wait_one(ep, ms)` | waits up to ms milliseconds (-1 = no limit, 0 = poll) and answers the data of one ready fd, 0 on a timeout or an error (so give data other than 0); end of stream counts as ready |

```lume
let l = net_tcp_listen(47540)
let c = net_tcp_connect(47540)
let a = net_tcp_accept(l)
print net_send_str(c, "ping")
let ep = epoll_create_fd()
print epoll_add_in(ep, a, 7)
print epoll_wait_one(ep, 1000)
print net_recv_str(a, 4096)
print net_shutdown_write(c)
print net_recv_str(a, 4096) == ""
print net_close(a) + net_close(c) + net_close(l) + net_close(ep)
print net_tcp_connect(47541)
```
```output
4
0
7
ping
1
true
4
-1
```

Crypto primitives (stable; the bulk routines of `lcrypto_tls`, linked into a program only when it names one of
them; keys, nonces and points are strings of bytes, little endian as in the RFCs). A key of the wrong size, an output
that is not a buffer (`buf_new`) or a range outside the data stops the program with exit 3 and a `lume: crypto: ...`
line; X25519 and Ed25519 fail closed instead.

| Builtin | Answer |
| --- | --- |
| `crypto_x25519(k, u)` | X25519 of RFC 7748 (k clamped, u the 32-byte u-coordinate; constant time): 32 bytes; a k or u that is not 32 bytes gives 32 zero bytes. Public key: u = `chr(9)` + 31 zero bytes |
| `crypto_shake(rate, domain, data, n)` | the sponge of Keccak (FIPS 202): n bytes for the text data. SHA3-256 is `crypto_shake(136, 6, data, 32)`, SHAKE256 is `crypto_shake(136, 31, data, n)`; std/hash has them by name |
| `crypto_mlkem(op, k, x)` | ML-KEM (FIPS 203), k 2, 3 or 4: op 0 makes a pair from d and z, op 1 encapsulates, op 2 decapsulates; "" when a length or a key is refused. Use std/pq |
| `crypto_mldsa(op, p, x)` | ML-DSA (FIPS 204), p 44, 65 or 87: op 0 makes a pair from a seed, op 1 signs the 64 bytes mu, op 2 verifies ("1" or ""). Use std/pq |
| `crypto_sha2(bits, data)` | SHA-256, SHA-384 or SHA-512 (FIPS 180-4) of a text, by the number of bits: the bytes of the digest. std/hash has them by name |
| `crypto_slhdsa(op, p, x)` | SLH-DSA (FIPS 205), p 0 to 11 (SHA2-128s 128f 192s 192f 256s 256f, then SHAKE): op 0 makes a pair, op 1 signs, op 2 verifies ("1" or ""). Use std/pq |
| `crypto_ed25519_base(s)` | the packed Ed25519 point [s]B of RFC 8032 for the 32-byte little-endian scalar s (constant time): 32 bytes; another size gives 32 zero bytes |
| `crypto_ed25519_vpt(pk, k, s)` | the packed point [s]B + [k](-A), A the point packed in pk (variable time: inputs are public); a signature (R, S) is valid when it equals R. `""` when pk is not a point or an argument is not 32 bytes |
| `crypto_bcrypt_eks(state, key, salt, rounds)` | the key schedule of bcrypt (EksBlowfish) on the buffer state, which it answers: 1042 words of 32 bits in places of 8 bytes (the 18 of P, then the four boxes of 256), filled by the caller, and two working places after them (8352 bytes); key and salt are buffers of 18 places with their words going round; rounds is how many times the pair of plain schedules runs after the first (2^cost). A buffer too short stops the program. `password_verify` of `std/password` is what uses it |
| `crypto_chacha20_xor(out, data, key, nonce, counter)` | ChaCha20 of RFC 8439 (32-byte key, 12-byte nonce, 32-bit block counter): writes data XOR the key stream into bytes 0..count(data)-1 of the buffer out (bytes after them unchanged) and answers out; stops when out is smaller than data; data is a text or a byte buffer, and may be out itself |
| `crypto_aes_ctr(key, block, data)` | AES of FIPS 197 in counter mode (key of 16 or 32 bytes): data XOR the key stream of block, block + 1, .., the last 4 bytes of block being the counter; with 16 zero bytes as data, one block encrypted; "" for a wrong size (constant time) |
| `crypto_ghash(h, data)` | the 16 bytes of GHASH (SP 800-38D) over data, its end filled with zeros; h has 16 bytes (constant time). AES-GCM itself: `lcs_aes128_gcm_seal` / `_open` and `lcs_aes256_gcm_seal` / `_open` of `lcrypto_tls` |
| `crypto_modexp(b, e, m)` | `b^e mod m`, numbers as bytes with the most significant first, the answer as long as m; "" when m is even or below 3 or e is empty (constant time: the sizes are seen, the values are not) |
| `crypto_mont_mul(out, a, b, m, minv)` | the product of Montgomery: `a * b / 2^(30 k) mod m` into the buffer out, which it answers; numbers are k limbs of 30 bits, 8 bytes each, out has 2 limbs more, minv is -1 / m mod 2^30 (constant time). `bn_modexp` of `bignum` is written on it |
| `crypto_p256_mul(k, q)` | k * Q on the curve P-256 (constant time): the 32-byte big-endian number k and a point of 64 bytes, x and y, or "" for the base point; 64 bytes. `""` when a size is wrong or q is not a point of the curve; 64 zero bytes for the point at infinity |
| `crypto_p256_sign(d, k, e)` | ECDSA (FIPS 186-5): r and s in 64 bytes for the hash e, the key d and the number k, used once and secret, both from 1 to n - 1 (constant time). `lcs_p256_sign` of `lcrypto_tls` checks the key and chooses k by RFC 6979 |
| `crypto_p256_verify(q, e, rs)` | 1 when the 64 bytes rs are a signature of the hash e by the key q (its point), else 0 |
| `crypto_poly1305(key, msg)` | the 16-byte Poly1305 tag of RFC 8439 for the 32-byte one-time key; msg is a text or a byte buffer |
| `crypto_sha256_blocks(state, data, from, to)` | runs the SHA-256 compression (FIPS 180-4) over data bytes from..to-1, a whole number of 64-byte blocks (from = to does nothing), on the state buffer (at least 32 bytes: the eight words H0..H7, each a 32-bit little-endian int) in place, and answers state; padding and the final big-endian digest are the caller's (`lcrypto_tls` does both); data is a text or a byte buffer |
| `crypto_argon2id(pwd, salt, m_kib, t, tag_len)` | the Argon2id memory-hard password hash (RFC 9106, parallelism 1, version 0x13, no secret or associated data): derives a tag_len-byte tag (4..1024) from the pwd and salt strings using m_kib KiB of memory (>= 8) and t passes (>= 1), and answers it as a string; bit-exact with the OpenSSL ARGON2ID KDF |

```lume
fn hd(n) = slice("0123456789abcdef", n, n + 1)
fn hex(s, i) = if i >= count(s) then "" else hd(ord_at(s, i) / 16) + hd(ord_at(s, i) % 16) + hex(s, i + 1)
fn zeros(n) = if n == 0 then "" else chr(0) + zeros(n - 1)
let nine = chr(9) + zeros(31)
print hex(crypto_x25519(nine, nine), 0)
print hex(crypto_ed25519_base(chr(1) + zeros(31)), 0)
print count(crypto_poly1305(zeros(32), "msg"))
let out = crypto_chacha20_xor(buf_new(3), "abc", zeros(32), zeros(12), 0)
print hex(buf_to_str(out, 0, 3), 0)
```
```output
422c8e7a6227d7bca1350b3e2bb7279f7897b87bb6854b783c60e80311ae3079
5866666666666666666666666666666666666666666666666666666666666666
16
17da83
```
Loopback forms and system calls (the same answers on Linux and Windows): `net_tcp_listen(port)`,
`net_tcp_connect(port)`, `net_udp_bind(port)` (127.0.0.1; a socket, or -1 when the port is outside 0..65535 or a
step fails, and then the socket is closed; a UDP port already bound is refused), `net_udp_sendto(port, data)`
(bytes sent, -1 on a bad port or socket), `net_recv_str(fd, max)` (at most `max` bytes, clamped to 1..65536; `""` on
an error or at the end), `net_send_str(fd, data)`, `net_tcp_accept(fd)` (a socket, or minus the Linux errno: -9 for a
descriptor that is not open, -88 for one that is not a socket), `net_shutdown_write(fd)` (1, or -1). `epoll_create_fd()`,
`epoll_add_in(ep, fd, data)` (0 or minus the errno), `epoll_wait_one(ep, ms)` (the `data` of a ready descriptor, -1
when the timeout expires, -2 on an error; give non-negative data). `os_pipe_new()` (`rfd * 10000 + wfd`, or -1 when
pipe fails or a descriptor is 10000 or more), `os_pipe_write_int(wfd, n)` (1, or -1 when the 8 bytes are not
written), `os_pipe_read_int(rfd)` (the int, or -1 at the end of the data or on an error: send -1 only as a stop
mark). `os_sleep_ms(ms)` (1; a negative or zero `ms` returns at once). `os_setenv(name, value)` / `os_unsetenv(name)`
find the old entry as `os_getenv` does: exactly, and on Windows without regard to ASCII case. `printval(v)` prints
`v` and a newline and answers `v`. `utf8_chr(n)` with n <= 0, a surrogate or n > 0x10FFFF is a runtime stop (stderr,
exit 3, catchable). `mem_crc64(addr, len)` is the 64-bit FNV-1a hash (offset basis 14695981039346656037, prime
1099511628211, wrapping) as a signed 64-bit int (a hash of 2^63 or more reads negative). `krn_slot_write(i, v)` /
`krn_slot_read(i)`: a 1024-slot table of its own (`i` modulo 1024; 0 for a slot never written).
`simd_add4_i64(a, b)` / `simd_sub4_i64(a, b)`: four equal 64-bit lanes of `a + b` / `a - b` summed, that is
`4 * (a op b)` modulo 2^64 as a signed int (SSE2, every x86-64 CPU); `simd_xor4_i64(a, b)` is one lane, `a xor b`.
Builtins that need ring 0 (port I/O, MSRs, cli / sti / hlt, CR3, invlpg, the IDT, interrupts,
AP boot, task switch, `vga_*`) are refused in a hosted program with [K0007].

## 7. Standard library modules

| Module | What it gives | Status |
| --- | --- | --- |
| `h264` | `buf_h264_luma_mc(ref, ri, rs, rw, rh, x, y, mx, my, w, h, dst, di, ds)` (quarter-sample 6-tap luma, 8.4.2.2.1), `buf_h264_chroma_mc(...)` (same arguments, eighth-sample bilinear, 8.4.2.2.2), `buf_h264_deblock_edge(buf, q0, across, along, lines, bs, alpha, beta, tc0, chroma)` (8.7.2.3 / 8.7.2.4; bs and tc0 lists, one value per 4 luma / 2 chroma lines); 0, or -1 on a wrong argument; coordinates clamped to the picture | stable |
| `hash` | `crc32`, `adler32`, `md5`, `sha1`, `sha224`, `sha256`, `sha384`, `sha512` (strings; `*_buf` for buffers), `hash_hex` / `hash_raw(name, s)`, `hmac_md5` / `hmac_sha1` / `hmac_sha256` / `hmac_sha384` / `hmac_sha512(key, msg)` and `hmac_hex` / `hmac_raw(name, key, msg)` (RFC 2104), `pbkdf2_sha256` / `pbkdf2_hex` (RFC 8018), `crc32c`, `fnv1a32`, `fnv1a64` (16 hex digits), `hex32`; checked against the FIPS 180-4, RFC 4231 / 2202 / 2104 / 7914 / 6070 vectors. Digests, HMAC and PBKDF2 take the same time for every key and text of one length: a parameter `secret_key` goes into them under [C0009]; the checksums are not for secrets | stable |
| `encoding` | `hex_encode` / `hex_decode`, `base64_encode` / `base64_decode` (RFC 4648 section 4, strict padding and trailing bits), `base64url_encode` / `base64url_decode` (section 5, padding optional), `base64_decode_mime` (white space ignored), `base32_encode` / `base32_encode_nopad` / `base32_decode` (section 6; the decoder takes either case, padding optional); decoders answer `{ok, bytes}` | tested |
| `json` | the type `JsonValue` names a value; `json_parse(text)` -> `{ok, value, err, pos, line, col}` (strict RFC 8259: number grammar, every escape, `\u` surrogate pairs, lone surrogates and ill-formed UTF-8 refused, depth 512), values `{k, s, items, fields}` (numbers keep their exact text), `json_get` / `json_has` / `json_at` / `json_len` / `json_keys` / `json_pointer` (RFC 6901), `json_str` / `json_int` / `json_f64` / `json_bool` / `json_is_null`, builders `jv_*`, `json_set` / `json_remove` / `json_push`, `json_write` / `json_write_ascii` / `json_pretty` / `json_quote` | tested |
| `csv` | `csv_parse(text)` (RFC 4180: quotes, separators and line breaks inside fields), `csv_format(rows)`, `csv_parse_sep` / `csv_format_sep`, `csv_parse_checked` / `csv_parse_checked_sep` (strict: `{ok, rows, err, line}` on an unterminated quote or text after a closing quote), `csv_field`, `csv_index` / `csv_get(header, row, name)` | stable |
| `utf8` | `utf8_len`, `utf8_decode` / `utf8_encode` / `utf8_encode_cp`, `utf8_char`, `utf8_cp`, `utf8_slice`, `utf8_offset`, `utf8_next` / `utf8_fold` (walk by code point without a list), `utf8_valid` / `utf8_check` (offset of the first ill-formed byte) / `utf8_sanitize` (U+FFFD), `utf8_to_utf16` / `utf8_from_utf16`, `utf8_upper` / `utf8_lower` (ASCII, Latin-1, Latin Extended-A, Greek, Cyrillic), `utf8_reverse` (strings are bytes; these count characters) | stable |
| `date`, `data` | the literals of time, and tables with `query` (section 2a) | tested |
| `datetime` | `dt_from_unix`, `dt_to_unix`, `dt_iso`, `dt_parse_iso`, `dt_parse` (ISO 8601 / RFC 3339 extended and basic forms, nanoseconds, the written offset), `dt_format(t, off, pattern)` (strftime subset), `dt_weekday`, `dt_yday`, `dt_iso_week`, `dt_add_days` / `dt_add_months`, `dt_offset(zone, t)` / `dt_local` / `dt_iso_local` (fixed offsets, US / EU / Sydney daylight rules) | stable |
| `tz` | `tz_zone(spec)`: a fixed offset, a POSIX TZ rule (`EST5EDT,M3.2.0,M11.1.0`, Jn / n / Mm.w.d dates) or an IANA name read from tzdata; `tz_load(name)` (TZif files, RFC 8536 versions 1-4, the footer rule; `$TZDIR`, `/usr/share/zoneinfo`, ...), `tz_from_tzif(bytes, name)`, `tz_offset`, `tz_abbr`, `tz_is_dst`, `tz_local`, `tz_iso`, `tz_from_local` (gaps and overlaps resolved) | tested; Windows has no tzdata: `tz_load` needs `TZDIR` there (fixed offsets and POSIX rules work everywhere) |
| `regex` | `re_match`, `re_search`, `re_find`, `re_find_all`, `re_find_all_groups`, `re_groups`, `re_named`, `re_group_names`, `re_replace` (`$1`), `re_split`, `re_check(p)` ("" or the message of a pattern that is not one), `re_search_max(p, s, steps)` and its sisters (`limit` true: the search was left after that many steps): classes (ranges across UTF-8 lengths), `\d \w \s`, `\xHH`, anchors, `\b \B`, groups, named groups `(?<n>...)`, backreferences `\1`..`\9`, lookahead `(?=...)` `(?!...)`, alternation, greedy and lazy quantifiers, `(?i)` (ASCII); no lookbehind. A place where the search failed is not tried again, so a search does not double with each letter (`(a+)+$` on 20000 letters: under a second); a pattern with a backreference is matched the plain way, and the sisters `_max` are its limit | stable `re_check` refuses a repetition whose least is above its most (`a` with 2,1 between braces). |
| `deflate` | `inflate_buf` (refuses what zlib refuses), `deflate_level(b, off, n, level)` (zlib's algorithm and parameters for levels 1-9: hash chains, lazy matching from level 4, a block every 16383 symbols written in the smallest of stored / fixed / dynamic Huffman; 0 = stored), `deflate_buf` (level 6), `zlib_decompress` / `zlib_compress` / `zlib_compress_level`, `gunzip` / `gzip` / `gzip_level`, `gunzip_str` / `gzip_str` (Adler-32 / CRC-32 checked); with a limit on the decompressed size, `inflate_buf_max(b, off, n, max_out)`, `zlib_decompress_max(b, n, max_out)`, `gunzip_max(b, n, max_out)`, `gunzip_str_try(s, max_out)` -> `{ok, text, err}`: ok 0 and err "output larger than the limit" as soon as the output would pass `max_out`, and no more than `max_out` + 259 bytes are ever allocated for it (use these on data you did not write; `gunzip_str` and `gunzip_str_max` answer the text itself and stop the program on bad or too large data); sizes within 0.1 % of zlib at the same level | stable |
| `deflate` (as the data comes) | `inflate_stream(kind)` (gzip, zlib or the blocks alone), `inflate_stream_step(z, data, max_out)` -> `{z, out, k, err}` with k need, more, end or error: a step writes at most `max_out` bytes and waits for no end of a block; `inflate_stream_done(z)` | tested |
| `depperm` | the permissions of dependencies: what `[permissions]` of the project's lume.toml grants to each package under `lume_modules` and what each package uses ([E0220], [W0020]); the driver asks it at every build, check and test, and `lume audit unsafe` lists it | tested |
| `userpkg` | makes and checks the installation of a person who writes programs (`lume package user`, `lume self update --from <package>`), signed or not (`delivery`): MANIFEST.sha256 and VERSION.sha256 over every file | tested |
| `uiaccent`, `uiemoji`, `dbus`, `uidraw_ime`, `uidraw_a11y` | parts of the interface library: the accent colour of the system, colour emoji from a system font, the D-Bus wire protocol in Lume, IBus input on X11, the AT-SPI tree for screen readers | tested: Linux parts run under Xvfb and against test peers only |
| `zstd` | `zstd_decompress(b, n)` -> `{ok, buf, n, err}` (RFC 8878: every frame, raw / RLE / compressed blocks, Huffman and FSE, repeat offsets, skippable and concatenated frames, content size and XXH64 checksum checked; dictionaries refused), `zstd_compress_level(b, n, level)` / `zstd_compress` (level 3: one frame with the content size and the checksum, raw / RLE / compressed blocks of up to 128 KiB; `zstd -d` reads it), `zstd_decompress_str` / `zstd_compress_str`, `xxh64_buf` / `xxh64` -> `{hi, lo}`, `xxh64_hex` | stable |
| `http` | `http_get`, `http_post`, `http_request(method, url, headers, body, ms)`, `http_header`: chunked, gzip, redirects, deadlines; `https://` through `tls`. `http_request_policy(method, url, headers, body, http_policy(ms, max_bytes, transport))` (a policy with the field `tls12: true` also takes a server that has only TLS 1.2): an answer larger than max_bytes is refused on the wire and after gzip; transport `"https"` (every hop, redirects included), `"https+loopback"` or `"any"`. A method, address or header carrying a line end is refused before anything is sent | stable The policy `"https+public"` (`http_request_policy`, or `transport` of the options) is `https` and, besides, connects to public addresses only: the name is asked once, every address it has must be public (no loopback, private, link-local, shared, multicast or reserved range, IPv4 or IPv6, an IPv4 inside an IPv6 too), and the socket goes to the address that was checked, so a name that changes its answer cannot lead inside; a redirect is checked the same way. A URL may have an IPv6 address between brackets, with or without a port. |
| `http` (an answer by pieces) | `http_open(method, url, headers, body, ms)` answers when the headers came: `{ok, status, headers, why, err}`. `http_read(s, ms)` gives the next piece: `{k, data, why, err}` with k `"data"`, `"none"` (nothing came in that time; ms 0 does not wait), `"end"` or `"error"`. `http_close(s)` at any time. Plain and TLS. A stream uses HTTP/2 when the server chooses it (ALPN; one stream per connection, no h2c, no trailers) and opens gzip and deflate bodies as they come (br and zstd are refused). `http_open_with(method, url, headers, body, o)` takes the options: start from `http_options()`, whose fields `protocols` (`"h2,http/1.1"`; `"http/1.1"` for the old behaviour) and `encoding` (`"gzip, deflate"`; `"identity"` for none) are new. `http_protocol(s)` says `"h2"` or `"http/1.1"`. Over HTTP/2 header names come in lower case and there is no reason phrase. A slow reader holds the server: memory does not grow. The head of an answer has at most 262144 bytes, at most 5 redirects are followed, the body has no limit. In a task of the language (`s.spawn`) `http_read`, `sse_next` and `net_wait` let the other tasks go on. Not run on macOS | tested |
| `sse` | a stream of events read as it comes (Server-Sent Events): `sse_open(method, url, headers, body, sse_options())`, `sse_next(s, ms)` -> `{k, event, data, id, err, why}` with k `"event"`, `"none"`, `"end"` or `"error"` (ms 0: do not wait, -1: as long as it takes), `sse_close(s)`. `again` in `sse_options()`: how many times in a row the connection is made again, with the header Last-Event-ID (leave it at 0 for a request that costs or changes something). Bytes from anywhere: `sse_new(max)` / `sse_in(p, bytes)`; JSON in lines: `lines_new(max)` / `lines_in(q, bytes)`, `json_lines_in(q, bytes)`. An event, and a line, has at most max bytes (1048576 in `sse_options()` and for a max of 0): a longer one is k `"error"` with why `"limit"`. Tested against local servers, no real provider; not run on macOS | tested |
| `evloop` | one loop for a program that does many things at once, in one wait: `loop_new()`, then the sources, each with `f(state, event) -> state` and each answering its number: `loop_sse`, `loop_http`, `loop_child` / `loop_child_with`, `loop_pty`, `loop_every(l, ms, f)`, `loop_after`, `loop_lane`, `loop_window`, `loop_door`, `loop_listen`, `loop_conn`, `loop_fd`, `loop_aside`, `loop_post`. `loop_write(l, id, text)`, `loop_shut`, `loop_cancel`, `loop_stop`, `loop_run(l, state)` (answers the last state), `loop_close(l)`. An event is `{id, k, data, code, event, last, why, err, headers}`. When f fails the state stays as it was, that source is cancelled and the others go on (`loop_errors(l)`). For a loop of your own: `loop_turn(l, st, ms)`, `loop_due(l)`, `loop_handles(l)`. Work for the processor goes to `std/lane`, never in f. `loop_new()` starts one or two helper processes. A stream may be 262144 bytes ahead of the program, then it waits; a turn gives at most 16384 bytes of each source. Not run on macOS | tested |
| `uikit` | native desktop screens written in Lume: a state, a function that answers the next state and a function that shows it as a tree; `uikit_run(title, w, h, init, update, view)` opens the window (with `use std/uidraw`), and only what changed is laid out and drawn again. Themes: `uiparts`, `uitext`, `uilist`, `uicode`, `uimd`, `uidiff`, `uiterm`, `uicanvas`, `uichart`, `uiboard`. Tests without a window: `ui_test`, `ui_click_at`, `ui_keys`, `ui_said`; `ui_press`, `ui_keys` and `ui_type` also drive an app opened with `ui_open` on a real window. `uimd` reads links by reference and footnotes; `uidiff` gives the shortest difference up to 4000 changes, keys n and p move between changes; `uiterm` writes the clipboard on OSC 52 (reads only after `ui_term_clip_read`), flows its lines again on a new width and follows the size of its box (`ui_term_follow`); marked text may cross the rows of a long list; the default theme takes the accent of the system (`ui_theme_accent`, `ui_system_accent` of std/uiaccent); `ui_source` without handles is asked every 16 ms, `ui_source_every` sets the time | stable: Windows and Linux (X11), the same tests pass on macOS; a real input method and a screen reader were not tried |
| `uicanvas` | a canvas of nodes and edges for `uikit`: `ui_canvas(attrs, nodes, edges, opts)` with `ui_cnode(id, x, y, w, h, title)` and `ui_cedge(from, to, label)`; selection, dragging, zoom, a small map, the keys | stable |
| `uidraw` | the windows of `uikit`: Direct2D, WARP or GDI on Windows; X11 written in Lume on Linux (under Wayland through XWayland) and AppKit on macOS, both painted by `uiraster`. On Linux and macOS a draw of everything paints only where the list differs from the last one. Colour emoji from a system font (std/uiemoji: COLR version 0, CBDT, sbix). On X11 keys go first to IBus (`LUME_IME=off` turns it off; std/uidraw_ime) and `a11y` publishes the tree through AT-SPI (std/uidraw_a11y over std/dbus); `drag_start` answers 0 on X11 and macOS, `a11y` and `ime_at` answer 0 on macOS; `theme()` answers accent 0 on Linux and macOS | tested: not run on a Mac; no real ibus-daemon, Fcitx or Orca was tried |
| `sync` | locks, and memory the processes of a program change together: `mutex(v)`, `rwlock(v)`, `atomic(n)`; `shared_words(n)` (whole numbers, each operation one locked instruction) and `shared_box(bytes, v)` (any value a `par for` can send, under a lock), both made before the processes start. A guard (`m.lock()`, `l.read()`, `l.write()`) is a resource: `using g = m.lock()` or `drop(g)`, else [O0004] | tested |
| `yaml` | `yaml_parse(text)` -> `{ok, value, err}`, the value being a `json` value: block mappings and sequences, flow `[a, b]` / `{a: b}`, plain and quoted scalars, block scalars; anchors, aliases, tags, complex keys and a second document are refused with the line number | stable |
| `dbf` | dBase, Clipper, Harbour and FoxPro tables (.dbf) with their memo files (.dbt of dBase III and IV, .fpt), read and written in Lume, no foreign library: `dbf_open(path)` -> a table value `{ok, err, rows, fields, ...}` (each field `name, kind, size, dec`), `dbf_get(t, i, name)` (C without the padding, N / F the digits, L `"T"` / `"F"` / `""`, D `"YYYYMMDD"`, M the memo text, I a whole number, Y four decimals), `dbf_get_int`, `dbf_row(t, i)`, `dbf_names(t)`, `dbf_has_field`, `dbf_deleted(t, i)`, `dbf_find(t, name, value, start)`; changes answer a new table value: `dbf_new([dbf_col("NAME", "C", 20, 0), ...])` (kinds C N F L D M), `dbf_append(t, [values as text])`, `dbf_put(t, i, name, text)`, `dbf_delete`, `dbf_recall`, `dbf_pack`, `dbf_set_codepage(t, 850)`; `dbf_save(t, path)` -> `{ok, err}` writes the table and its memo file under another name and renames them over (a memo file already beside the table keeps its name; a new one is `.dbt` / `.fpt` in lower case, the name Harbour opens on Linux). Nothing is rounded or cut: a text longer than its field, a number wider than its field or with more decimals, an impossible date and a damaged file are refused with the reason. Text of the DOS and Windows programs: `dbf_to_utf8(text, 437|850|1252)`, `dbf_from_utf8(text, cp)` -> `{ok, err, text}`, `dbf_codepage(t)` | stable |
| `bits` | the word operations the `bit_` builtins leave out (`bit_shr` is arithmetic): `bits_shr_u(x, n)` shifts right opening zeros (n 0..63), `bits_rotl(x, n)` / `bits_rotr(x, n)` rotate the 64-bit word (any n), `bits_shr_u32`, `bits_rotl32`, `bits_rotr32` work on the low 32 bits; nothing allocates |
| `confine` | a foreign program with the least permissions, Linux, macOS and Windows: a program in a box may keep private files of its own there (std/persist, `fs_write_private`) and open them again; `confine_limits(timeout_ms)`, `confine_run(prog, args, stdin_text, limits)`, `confine_run_in(box, ...)` with `confine_box()` / `confine_box_close(box)`, `confine_supported()` On Windows a folder of `write` (and of `read`) gets one row for the container of the box alone, taken away at the next run of the box that does not name it, or when the box is closed; nothing is left on the folder. What `limits` gives is of one run, on every system (on Windows a program begun with `confine_start` keeps what the box has until `confine_stop`). |
| `appshare` | Windows: `app_share(folder)` lets every application container read and run what is in a folder (the row `icacls FOLDER /grant *S-1-15-2-1:(OI)(CI)RX` writes), `app_shared(folder)` says whether it has it; what a program run by `confine` needs of a folder of a user. Linux and macOS: nothing to do |
| `cmem` | the memory a C caller hands to a Lume callback, Linux, Windows and macOS: `cmem_read(addr, n)`, `cmem_write(addr, buf)`, `cmem_u8` / `cmem_u32` / `cmem_i32` / `cmem_u64(addr)`, `cmem_put_u8` / `cmem_put_u32` / `cmem_put_u64(addr, v)`, `cmem_str(addr, max)`, `cmem_put_str(addr, s)`; an unreadable address answers 0 or empty |
| `acme` | Certificates of Let's Encrypt or another authority of ACME (RFC 8555, 9773), asked for and renewed by the program itself: `httpd_run({httpd_options("0.0.0.0", 443) with acme: [acme(names, mail, dir)]}, app)`; `acme_with({acme_options(names, mail, dir) with ..})` (url, kind `tls-alpn-01` `http-01` `dns-01`, dns, eab_kid, eab_key), `acme_http(a, token)`, `acme_renew(a)`, `acme_staging()`; docs/51-http-server.md | tested |
| `tlsd` | The server side of TLS 1.3 as a state machine without a socket: `tlsd_key(cert, key)`, `tlsd_new(keys, protocols)`, `tlsd_in(t, bytes)` -> `{t, out, data}`, `tlsd_out(t, data)`, `tlsd_end(t)`; EC P-256, RSA (RSA-PSS signatures, in constant time) or ML-DSA 44 / 65 / 87 keys; `tlsd_clients(t, roots, required)` asks for the certificate of the client (`t.peer`), `tlsd_crls(t, lists)` looks for it in lists of revoked certificates, `tlsd_staple(k, der)` gives the answer of the authority (OCSP) with the certificate. `httpd` uses it; take it for a protocol of your own | tested |
| `crl` | Lists of revoked certificates (CRL, RFC 5280): `crl_read(texts)` -> `{ok, err, lists}`, `crl_verify(chain, anchors, host, now, purpose, lists)` -> "" or the reason, `crl_serial(der)`, `crl_count(l)`. The signature and the dates of a list are checked; with no current list of its authority a certificate is refused. Not there: delta lists and lists of a part of the certificates | tested |
| `ocsp` | The answer of an authority about one certificate (OCSP, RFC 6960), as a TLS server brings it: `ocsp_look(der, c, i, now)` -> "" or the reason, `ocsp_until(der, c)`, `ocsp_must(c)`. It does not ask an authority over the network | tested |
| `tls` | `tls_request(host, port, data, ms)`: TLS 1.3 client (TLS 1.2 only when it is asked for, below) (X25519MLKEM768, X25519 or P-256, AES-128-GCM / ChaCha20-Poly1305; certificates signed with ECDSA, RSA or ML-DSA); the server certificate is checked against the system roots (`SSL_CERT_FILE`, the Linux bundle, the Windows stores through `lchameleon`) and the host name. A conversation (SMTP, IMAP, any protocol where both sides speak in turns): `tls_open(host, port, ms)` -> `{ok, err, conn}` (the same checks, no data sent), `tls_send(conn, data)` -> `{ok, err}`, `tls_recv(conn, n, ms)` -> `{ok, err, data, closed, timed_out}` (up to n bytes, waiting at most ms; `timed_out` 1 when nothing came, `closed` 1 when the server ended), `tls_close(conn)` (close_notify, then the socket); `tls_upgrade(fd, host, ms)` -> `{ok, err, conn}` does the handshake over a TCP connection already open (STARTTLS) and takes the connection. A server that asks for a client certificate gets an empty one, or the one of `tls_identity(cert, key)` (PEM texts, EC P-256 or RSA) given to `tls_open_id(host, port, ms, alpn, roots, id)` / `tls_upgrade_id(fd, host, ms, alpn, roots, id)` (roots "": the system's); KeyUpdate is followed. `tls_open_alpn(host, port, ms, alpn)` / `tls_upgrade_alpn(fd, host, ms, alpn)` ask for one application protocol by its ALPN name (`"h2"` is HTTP/2) and fail unless the server names it. A host written as an address (`127.0.0.1`, `::1`) is checked against the certificate's iPAddress names only and gets no server name in the hello. `tls_open_with(host, port, ms, opt)` / `tls_upgrade_with(fd, host, ms, opt)` take `{tls_options() with ..}`: `alpn`, `roots`, `id`, `crls: [text of a PEM file, ..]` (lists of revoked certificates: every certificate below the root then needs a current one, `crl`), `staple: "take"` or `"demand"` (the answer of the authority the server brings, `ocsp`) and `tls12: true` (a server that has only TLS 1.2 is taken: ECDHE with AES-GCM or ChaCha20-Poly1305 and extended_master_secret, nothing older; off by default). `tls_peer(conn)` is the certificate of the server (DER), `tls_peer_chain(conn)` all it sent, `tls_version(conn)` `"TLSv1.3"` or `"TLSv1.2"` | stable |
| `lane` | Work on other processors: `lane_open({lane_options(size) with out: n, workers: w}, fn(job, a, b) => int)`, `lane_slot(l)`, `lane_in(l, s)`, `lane_send(l, own s, job)`, `lane_next(l, ms)`, `lane_out(l, s)`, `lane_free(l, own s)`, `lane_busy`, `lane_close`; `lane_none(l)` is the place that holds nothing; a place (`LaneSlot`) is a resource; `lane_all([fn() => text])`; docs/57-work-on-several-processors.md | tested |
| `grpc` | gRPC, HTTP/2 and Protocol Buffers in Lume, no foreign library (`use std/grpc`). gRPC client: `grpc_open(url, ms)` -> `{ok, err, conn}` (`https://host:port` is TLS 1.3 with ALPN h2 and the system's roots, `http://host:port` is HTTP/2 without TLS), `grpc_call(conn, path, message, metadata, ms)` -> `{ok, err, conn, status, message, data, messages, headers, trailers}` (path `/package.Service/Method`; metadata a list of `{k, v}`; `status` is the grpc-status, 0 = OK; `data` the first message of the answer, `messages` all of them: unary and server-streaming calls), `grpc_call_many(conn, path, messages, metadata, ms)` (client streaming), `grpc_call_gzip` / `grpc_call_many_gzip` (the same with every request message compressed, `grpc-encoding: gzip`), `grpc_close(conn)`. Every call accepts compressed answers (`gzip`, `deflate`) and opens them; one message never opens to more than `grpc_max_message()` bytes (64 MiB), and a message that does not open is status 13 of that call. Use the `conn` of each answer for the next call. HTTP/2 client (RFC 9113, HPACK with Huffman, CONTINUATION, flow control both ways, one request at a time per connection): `http2_open(url, ms)`, `http2_request(conn, method, path, headers, body, ms)` -> `{ok, err, conn, status, headers, data, trailers}`, `http2_header(resp, name)`, `http2_close(conn)`. Protocol Buffers wire format: `pb_int`, `pb_bool`, `pb_sint` (zigzag), `pb_str`, `pb_bytes`, `pb_msg(field, bytes)`, `pb_fixed32`, `pb_fixed64`, `pb_double` each give the bytes of one field (a message is their concatenation); `pb_decode(bytes)` -> `{ok, fields}` with `pb_get_int(fields, n, default)`, `pb_get_bytes(fields, n)`, `pb_get_all(fields, n)` (repeated), `pb_unzigzag(n)`. Both sides speak when they want: `grpc_stream(conn, path, metadata, ms)` -> `st` (ms 0: no limit), `grpc_stream_send(st, message)` -> `{ok, err, st}`, `grpc_stream_recv(st, ms)` -> `{got, data, st}` (got 1 a message, 0 none within ms, -1 no more), `grpc_stream_shut(st)`, `grpc_stream_end(st)` (as `grpc_call`; gives the `conn` back), `grpc_stream_cancel(st)`, `grpc_stream_gzip`; use the `st` of each answer for the next step. The server is `grpcd` | stable |
| `grpcd` | A gRPC server on `httpd` (`use std/grpcd`): `grpcd_routes(services)` gives routes for `httpd_app`; `grpcd_service(name, methods)`, `grpcd_unary(name, f)`, `grpcd_server_stream(name, f, next)`, `grpcd_stream(name, {grpcd_handler() with msg: ..})` (start, msg, done, tick, drop), `grpcd_health(f)`; replies `grpcd_ok`, `grpcd_fail(status, text)`, `grpcd_say(st, messages)`, `grpcd_go(st)`, `grpcd_end(messages)`, `grpcd_in(reply, ms)`, `grpcd_head`, `grpcd_trail`; docs/51-http-server.md | tested |
| `tlspki`, `bignum` | RSA (PKCS #1 v1.5, PSS), ECDSA P-256 / P-384, ML-DSA in certificates (RFC 9881), SHA-384 / SHA-512, X.509 parsing and chain validation, PEM; integers of any size with Montgomery `bn_modexp` | stable |
| `testing` | `skip_test(why)` as the answer of a test that cannot run here (no server, another system): it is told as `skip` with the reason, not as `ok`; `skip_without(name)` gives the value of an environment variable, or "" and the test is skipped. `lume test --changed` asks it again | stable |
| `seq` | `seq_map`, `seq_filter`, `seq_fold`, `seq_loop(a, b, acc, f)` (a loop over a..b-1 without a list), `seq_while`, `seq_nth`, `seq_range`, `seq_concat` | stable |
| `arena` | `heap_stats()`, `gc_collect()`, `gc_count()`, `gc_library()`, `arena_new / alloc / reset / destroy`. An arena is a resource of type `Arena`: `using a = arena_new(n)`, `arena_destroy(own a)` or `drop(a)`; `arena_handle(a)` gives its number, `(unsafe arena_adopt(h))` and `(unsafe arena_release(own a))` are for a handle that C owns. `gc_pause_limit(ms)` (0: whole collections; answers the old limit) makes the collector work in pieces of about that long, as `LUME_GC_PAUSE_MS` does; `gc_pause_longest()` and `gc_pause_total()` answer nanoseconds, `gc_pause_count()` the pauses since the limit was set | stable |
| `arena` (references) | `arena_take(a, n)` gives a reference to n zero bytes; `arena_u8(r, i)` .. `arena_i64`, `arena_put_u8(r, i, v)` .., `arena_put_buf`, `arena_get_buf`, `arena_put_text`, `arena_text`, `arena_fill`, `arena_sub(r, i, n)`: every use is checked (status 12 after `arena_reset` or `arena_destroy`, or past an end; the compiler refuses with [O0020] the uses after the end that the text shows); `arena_alive(r)` says 1 or 0. The key of a reference is a seal only the arena makes: a record written by hand stops with status 12. `arena_alloc` answers a raw address and is called inside `unsafe`. `arena_mark_secret(a)`, `heap_copies(b)`, `stack_copies(b)`. A frozen arena counts in `LUME_HEAP_CAP`, and `arena_freeze` answers 0 when it does not fit | tested |
| `netctl`, `dns` | TCP with timeouts, non-blocking sockets, epoll, DNS; `net_peer_addr(fd)` (who is on the other side), `net_files(n)` (room for n descriptors: macOS gives a program 256) | stable |
| `rawnet` | Raw Ethernet frames (layer 2) on a chosen interface, for GOOSE, Sampled Values, PTP: `rawnet_open(iface, ethertype, dst)` with a filter in the kernel, `rawnet_read(h, ms)` with the arrival time (the adapter's clock on Linux when it has one), `rawnet_send`, multicast groups, one 802.1Q tag or two. Linux: needs CAP_NET_RAW. Windows: needs the Npcap driver already installed (Lume never installs it; that path is not run yet); the interface list needs nothing. macOS: /dev/bpf, written and not run yet | tested |
| `httpd` | A server for production (HTTP/1.1, HTTP/2, TLS 1.3 with `tls: [httpd_cert(chain, key)]` or `httpd_cert_stapled(chain, key, ocsp)`, `clients_crl` for the revoked certificates of clients, HTTP/3 with `http3: 1`; `next: file`: another program takes its place without a pause): `httpd_run(options, app)`, `httpd_options(ip, port)`, `httpd_app(routes, uses)`, `httpd_route(method, pattern, f)`, `httpd_json_in(shape, f)`, `httpd_upload(method, pattern, max, f)`, `httpd_form_upload`, `httpd_stream`, `httpd_talk`, `httpd_param`, `httpd_int`, `httpd_query`, `httpd_form`, `httpd_header`, `httpd_peer`, `httpd_text`, `httpd_html`, `httpd_json`, `httpd_answer`, `httpd_redirect`, `httpd_with`, `httpd_health`, `httpd_ready`, `httpd_metrics`, `httpd_obs`; WebSocket routes on the same port, plain and under TLS (RFC 6455; over HTTP/2 and HTTP/3 the address answers that HTTP/1.1 is needed): `httpd_websocket(pattern, h)` with `h` = `httpd_ws()` and its members `open`, `msg`, `tick`, `cast`, `close`, `max`, `idle`, `ping`, `queue`, `origins`; replies `httpd_ws_says(state, messages)`, `httpd_ws_text(s)`, `httpd_ws_binary(s)`, `httpd_ws_end(reply, code, why)`, `httpd_ws_in(reply, ms)`, `httpd_ws_join(reply, channel)`, `httpd_ws_leave`, `httpd_ws_refuse(answer)`, `httpd_ws_proto(reply, name)`; to the connections of every process: `httpd_ws_hub(bytes)` in the option `hub`, `httpd_ws_cast(hub, channel, message)`, `httpd_ws_hearers(hub)`, `httpd_ws_lost(hub)`; option `backlog` (4096); docs/51-http-server.md | tested The description of a service from its routes (OpenAPI 3.0): `httpd_openapi(app, title, version)` gives the JSON text; `httpd_json_route(method, pattern, shape, fn(q, v) => answer)` is a route whose body is the JSON object of `shape`, kept as the body of the request in the description; `httpd_described(route, summary, gives)` adds the line that says what the route does and what a 200 answers: the words of an object, a named form (`Gap`), a list (`[Gap]`, `[int]`) or a type of content (`text/csv`). `httpd_gives(route, 201, "Made")` is another status, `httpd_named(route, "gap_add")` the name of the operation, `httpd_hidden(route)` leaves a page out, `httpd_open(route)` asks for no key. `httpd_form_route(method, pattern, shape, fn(q, v) => answer)` is a route whose body is a form, checked, with its members in `v`; `httpd_json_route_of(forms, ..)` checks named forms inside a JSON body too. `httpd_describe(app, {httpd_about(title, version) with url: .., forms: [httpd_shape("Gap", "number:int title:str")], sign: "bearer"})` gives the description with the named forms and how a call is signed. Types to write: `HttpdRequest`, `HttpdAnswer`, `HttpdFile`. |
| `kv` | persistent key/value text store: `kv_open`, `kv_get`, `kv_has`, `kv_set`, `kv_del`, `kv_keys`, `kv_count`, `kv_save` (atomic) | stable |
| `failure` | a failure taken without ending the program: `failure_take(fn() => work)` answers `{ok, value, err}` (err: the message the work stopped with), `failure_message(work)`; what the work had opened is closed as at any failure | tested |
| `mcp` | the tools of a program served over the Model Context Protocol (JSON-RPC 2.0: `initialize`, `ping`, `tools/list`, `tools/call`, notifications): `mcp_tool(name, description, schema, run)`, `mcp_server(name, version, tools)`, `mcp_serve_stdio(server)` (one message a line on the standard input and output), `mcp_handle(server, text)` (one message to its answer), `mcp_http(server, body)` (`{status, content_type, body}` for a route of `httpd`); a tool that fails answers `isError` and the server goes on | tested |
| `serial` | serial ports (RS-232, RS-485, USB adapters) with one interface: `serial_open(name, line)` answers a port `{ok, err, name, line, took}` (name `COM3`, `/dev/ttyUSB0`, `/dev/cu.NAME`; the line from `serial_line(baud, bits, parity, stop, flow)`, `serial_8n1(baud)`, `serial_8e1(baud)`, `serial_8o1(baud)`: any rate, 5 to 8 data bits, parity none / even / odd / mark / space, 1 or 2 stop bits, flow none / rtscts / xonxoff; `port.line` is what the port reports after it was set and `port.took` is 1 when that is the line asked for). `serial_read(port, max, total_ms, gap_ms)` and `serial_read_frame(port, max, first_ms, silence_us)` answer `{n, data, err, gap_us}`; the second ends a frame by a silence in microseconds, measured with the monotonic clock (`serial_rtu_silence_us(line)`: the 3.5 characters of Modbus RTU; Windows measures a silence below 30 ms by asking the port again and again). `serial_write`, `serial_write_wait`, `serial_drain`, `serial_drain_wait`, `serial_flush`, `serial_flush_input`, `serial_flush_output`, `serial_available`, `serial_wait`, `serial_lines`, `serial_set_rts`, `serial_set_dtr`, `serial_break`, `serial_errors`, `serial_set_line`, `serial_get_line`, `serial_close`, `serial_ports()`. The port is raw: a byte with a wrong parity is delivered and counted. RS-485: `serial_rs485(port, on, rts_send, before_ms, after_ms)` answers `{ok, how, err}`, how `driver` (TIOCSRS485 on Linux, the RTS toggle of the DCB on Windows) or `module` (RTS moved around each write, with a drain); `serial_rs485_state(port)`. In a loop of `evloop`: `loop_fd(l, serial_fd(p), epoll_in(), f)` on Linux and macOS, `loop_window(l, events, [serial_event(p)], f)` on Windows, where the event is set while bytes wait. In the tasks of the language a wait lets the others go on. The card: `lume manual ai serial` | linux + windows + macos. Run on pseudo-terminals (Linux) and on a quiet real port (Windows); no data has gone over a real port yet, and macOS, written from the headers of the system, has not run on a Mac |
| `tun` | TUN interfaces: `tun_open`, `tun_read`, `tun_write`, `tun_wait`, `tun_set_ipv4`, `tun_set_mtu`, `tun_set_up`, `tun_close`; IPv4 routes `route_add`, `route_del`, `route_list` | linux + windows, privileged; Windows loads Wintun only through `lchameleon` |
| `lchameleon` | foreign boundaries: `chameleon_c_open(path)` (Windows: a signed DLL inside System32 / Program Files), `chameleon_c_sym`, `chameleon_c_call` (answer `unverified[int]`), `chameleon_c_call_sig(fp, sig, args)` (sig letters i w u d f v, a dot before variadic arguments, `{..}` a struct by value), `chameleon_door()`; isolated door on any system: `chameleon_run`, `chameleon_call` (python node javascript typescript dotnet java perl ruby php lua r go wasm), sessions `chameleon_session_open(lang)` / `chameleon_session_call(s, target, function, args_json, timeout_ms)` / `chameleon_session_close(s)`, library builds `chameleon_build(lang, source, out, timeout_ms)` (rust c cpp go java cobol fortran pascal zig nim d lume); `chameleon_verify_boundary` | `chameleon_c_*`: windows; isolated door: linux and windows; guards: stable |
| `persist` | a table that lives in a file: typed columns, a key, changes that happen whole or not at all, several programs over one file, no server: `persist_table(path, schema, keys)` -> `t`, a `PersistTable` (`t.ok`, `t.err`), `persist_set(t, row)`, `persist_remove(t, key)`, `persist_change(t, body)` with `persist_put` / `persist_del` / `persist_refuse` inside, `persist_get(t, key)` -> `{ok, row}`, `persist_rows(t)`, `persist_count`, `persist_refresh`, `persist_to_table(t)` (queries of `table`), `persist_compact`, `persist_repair(path)`. docs/49 has an example beside PostgreSQL | tested |
| `disktable` | a table on the disk with an index, over the same file as `persist`, for tables larger than the memory: it opens at once and reads one key without the others; a program that reads does not wait for one that writes; an index that is lost or damaged is made again: `disktable_open(path, schema, keys)` -> `t`, `disktable_get(t, key)` -> `{ok, row, err}`, `disktable_next(t, key, n)` and `disktable_from` (rows in the order of the key), `disktable_each(t, f)`, `disktable_count(t)`, `disktable_set(t, row)`, `disktable_change(t, body)` with `disktable_put`, `disktable_del`, `disktable_refuse`; `disktable_hold(t)` keeps the files open for many reads, `disktable_release(t)` | tested |
| `tablenet` | one table for programs on several machines: a machine keeps the file of `disktable` and lends it, the others are known by key and nothing travels open: `tablenet_serve(options, [tablenet_kind(name, path, schema, keys)])`, `tablenet_there(name, key, [cells_at(host, port, public)])`, `tablenet_here(path, schema, keys)`; `tablenet_get`, `tablenet_next`, `tablenet_count`, `tablenet_change(t, body)` -> `{ok, err, known}` (the body runs again when another program changed what it read; `known` 0: the connection ended before the answer); over `tablenet_shared()`: `tablenet_lock` / `tablenet_extend` / `tablenet_unlock` (one owner, an end, a token that grows), `tablenet_push` / `tablenet_take` / `tablenet_done` (a queue), `tablenet_keep` / `tablenet_kept` (values with an end: sessions), `tablenet_cell(kind, open)` (a cell that goes on from its state when its machine is gone). The machine that keeps the table is one: while it is off, nobody reads or writes | tested |
| `pgschema` | migrations of a PostgreSQL database with a way back that is tried, and the queries of a program checked against its schema (`lume db`): `pgschema_up(db, dir, limit)` (`pgschema_up_from(db, files, limit)` for migrations held by the program as `{name, text}` records) / `pgschema_down(db, dir, n)` / `pgschema_check(db, dir)` -> `{ok, done, err}`, `pgschema_status(db, dir)` -> `{ok, rows, err}`, `pgschema_queries(db, dir, sources)` -> `{ok, checked, unchecked, problems, err}`, `pgschema_load(dir)` | tested |
| `webhook` | signed webhooks, checked over the exact bytes of the body: `webhook_github(header, body, keys)`, `webhook_stripe(header, body, keys, now, tolerance)`, `webhook_standard(id, time, header, body, keys, now, tolerance)` -> `{ok, err}` (several keys, so that one can be changed; old and future messages refused), and `webhook_github_sign`, `webhook_stripe_sign`, `webhook_standard_sign` for the ones a program sends | tested |
| `s3` | object storage (AWS S3 and what speaks its protocol): `s3_open(address, region, id, pass, token)`, `s3_put(c, key, body, type)`, `s3_get`, `s3_head`, `s3_delete`, `s3_list(c, prefix, after)`, `s3_link(c, method, key, seconds)` (an address for a browser), `sigv4_headers` (the AWS signature 4 for any service) | tested |
| `smtp` | sending mail over TLS 1.3 (465) or STARTTLS (587), with login, HTML, files and text in any language: `smtp_server(host, port, how, user, pass)`, `mail_new(from, to, subject, text)`, `mail_html`, `mail_file`, `smtp_send(server, m)` -> `{ok, code, err, refused, id}` | tested |
| `pgtenant` | one PostgreSQL database for many customers, kept apart by the server: `pgtenant_run(db, tenant, body)` -> `{ok, out, err, code}` (a transaction of that tenant), `pgtenant_sql(table, column, type, role)` (what the migration of a table says), `pgtenant_check(db, column, shared)` -> `{ok, tables, problems, notes, err}` (`lume db tenants`): ok 1 when nothing the role can reach goes around the policies | tested |
| `pgsql` | PostgreSQL, the wire protocol in Lume (no libpq), on every system: `pgsql_open(conninfo, ms)` -> `{ok, db, err}`, `pgsql_exec(db, sql)`, `pgsql_query(db, sql, params)` -> `{ok, cols, rows, changed, err, code}`, `pgsql_query_typed`, `pgsql_query_args` and `pgsql_prepared` (args `pgsql_null()` `pgsql_text` `pgsql_int` `pgsql_bool` `pgsql_bytes`), `pgsql_describe(db, sql)` (types and columns; nothing runs), `pgsql_each(db, sql, args, acc, f)`, `pgsql_many(db, sql, rows)`, `pgsql_copy_rows(db, table, cols, rows)`, `pgsql_copy_in` / `pgsql_copy_out`, `pgsql_tx(db, body)` and `pgsql_tx_level(db, level, tries, body)` -> `{ok, out, err, code}`, `pgsql_listen` / `pgsql_notify` / `pgsql_wait(db, ms)`, `pgsql_cancel`, `pgsql_pool(conninfo, size, ms)` and `pgsql_with(pool, f)`, `pgsql_reopen`, `pgsql_close`, `pgsql_bytea`, `pgsql_array`, `pgsql_ident`. Outside this computer TLS 1.3 with the certificate and the host name checked whatever `sslmode` says, except `disable`; `sslrootcert=FILE` for a private authority; SCRAM-SHA-256 (tied to the TLS connection when the server can), MD5 | tested |
| `mysql` | MySQL and MariaDB, the wire protocol in Lume, on every system: `mysql_open(address, ms)` -> `{ok, db, err}`, `mysql_query(db, sql, params)` with `?` -> `{ok, cols, rows, changed, id, err, code, num}`, `mysql_query_typed`, `mysql_query_args`, `mysql_prepared`, `mysql_each`, `mysql_many`, `mysql_exec`, `mysql_tx`, `mysql_tx_level`, `mysql_cancel`, `mysql_pool`, `mysql_with` (docs/49) |
| `pty` | pseudo-terminal: `pty_open`, `pty_spawn` / `pty_run`, `pty_write`, `pty_read`, `pty_read_wait`, `pty_resize`, `pty_close` | linux + macOS + windows |
| `qr` | QR codes, ISO/IEC 18004, versions 1 to 40: `qr_encode(text, level)` with the level `"L"`, `"M"`, `"Q"` or `"H"` answers `{ok, err, version, level, mask, size, cells}` with the smallest version and the best mask; a text that does not fit is `ok` false and `err` says how much it holds. `qr_encode_as(text, level, version, mask)` fixes the version (0 the smallest) and the mask (-1 the best). `qr_svg(q, px)` is the picture with its light margin, `qr_path(q)` the attribute `d` of a `<path>` in a `viewBox` of `size + 8` (for std/web), `qr_rows(q)` the rows as texts of 1 and 0, `qr_at(q, x, y)` one square. One mode for the whole text (digits, capitals and signs, or bytes); UTF-8 without an ECI mark. Works with `--target wasm32-web-dom` | stable |
| `winsys` | displays, capture, input, windows (own and other programs'), transparent overlay, game controller (XInput), Windows Hello, registry, services, sessions, named pipes. `win_com_start()` starts COM on the thread in the single-threaded form (1; 0 when the thread was already multithreaded; -1): every module of the library that needs COM starts it this way | stable, windows |
| `audio` | PCM audio through WASAPI: `audio_capture_open(source, rate, channels)` (source "loopback" = what the computer is playing, "mic") -> `{ok, h, err}`, `audio_capture_read(h, frames)` (never blocks), `audio_capture_read_wait(h, frames, timeout_ms)`, `audio_capture_close(h)`; `audio_play_open(rate, channels)`, `audio_play_write(h, pcm)` -> frames, `audio_play_queued(h)`, `audio_play_close(h)`; `audio_set_mute(on)`, `audio_get_mute()`; signed 16-bit interleaved samples, any rate and 1-8 channels (Windows converts) | stable, windows |
| `cabi` | Linux and macOS run-time C ABI door: `cabi_open(path)`, `cabi_open_pinned(path, sha256_hex)`, `cabi_open_pinned_set(pins)` with `cabi_pin(path, sha256_hex)` (a library and the libraries of its folder it needs), `cabi_sym(lib, name)`, `cabi_call(fp, sig, args)` (sig letters i w u d f v, a dot before variadic arguments, `{..}` a struct by value), `cabi_prepare(sig)` / `cabi_invoke(cif, fp, args)`, `cabi_cstr(s)`, `cabi_str_at(addr, max)`, `cabi_bytes_at(addr, n)`, `cabi_last_error()`; any .so through dlopen and the system libffi. Virtual game controller in `winsys`: `xinput_virtual_open()` -> `{ok, h, err}`, `xinput_virtual_set(h, st)` (st as `xinput_get_state` answers), `xinput_virtual_close(h)`. |
| `sqlite` | the system's SQLite through a chameleon door (`cabi_door()` / `chameleon_door()`): `sqlite_open(door, path)` -> db, `sqlite_open_lib(door, lib, path)`, `sqlite_exec(db, sql)`, `sqlite_query(db, sql, params)` -> cols and rows of strings (`?1 ?2` bound each as what it is, see `dbvalue`), `sqlite_query_typed` (cells with their type), `sqlite_changes`, `sqlite_last_id`, `sqlite_version`, `sqlite_close` | linux (libsqlite3.so.0), macOS (libsqlite3.dylib), windows (winsqlite3.dll) |
| `dbvalue` | what a Lume value is to a database, for the parameters of `sqlite`, `postgres`, `pgsql`, `mysql` and `duckdb`: `[18, "Ana", true, None]` goes as a number, a text, a bool and NULL. An int, a float, a decimal, a bool, a buffer (bytes), `None`, a `Date` / `Time` / `DateTime` (its text, in UTC) and a text; a list, a record or a decimal with more digits than the database keeps is refused by its place. A number written as a text stays a text, and in SQLite no number is greater than a text: `n + 0 > ?1` with `"18"` is false for every n. `dv_of(v)` -> `{k, v, s}` is for who writes another binding | tested |
| `cpython` | CPython inside the process through a chameleon door: `python_open(door)` / `python_open_pinned(door, path, sha256_hex)`, `python_run`, `python_eval`, `python_import`, `python_attr`, `python_call(py, f, args)`, `python_call_method`, values in (`python_int float str bytes bool none list tuple`) and out (`python_to_int float str bytes`, `python_len`, `python_item`), `python_memoryview` and `python_dlpack` (zero copy over a Lume buffer), `python_error`, `python_free` | linux (libpython3.x), windows (python3NN.dll) |
| `jvm` | the JVM inside the process through a chameleon door (JNI): `jvm_open(door, options)` -> vm (one per process; `jvm_lib_path(door)` finds the JDK), `jvm_class(vm, "java/lang/Math")`, `jvm_call_static(vm, cls, name, descriptor, args)`, `jvm_call(vm, obj, name, descriptor, args)`, `jvm_new`, `jvm_string` / `jvm_to_string`, `jvm_bytes` / `jvm_to_bytes`, `jvm_array_len`, `jvm_array_item`, `jvm_direct_buffer(vm, buf)` (a ByteBuffer over a Lume buffer, no copy), `jvm_free`, `jvm_error(vm)` (the Java exception as text); a double or float is its bits | stable |
| `clr` | .NET inside the process through a chameleon door (the CoreCLR of an installed .NET 8 or newer, no SDK): `clr_open(door, options)` -> {ok, clr, err} (one runtime per process; `clr_lib_path(door)` finds it, `clr_open_lib(door, lib, root, options)` takes a pinned one), `clr_type(c, "System.Math")`, `clr_load(c, path)` + `clr_type_in(c, assembly, name)` for a .dll of C#, F# or VB, `clr_call_static(c, type, method, args)`, `clr_new(c, type, args)`, `clr_call(c, obj, method, args)`, `clr_get` / `clr_set` (and `_static`: properties and fields), in: `clr_int` `clr_long` `clr_double` `clr_bool` `clr_str` `clr_bytes` `clr_ptr` `clr_array`, out: `clr_to_int` `clr_to_double` `clr_to_str` `clr_to_bytes`, `clr_free`, `clr_error(c)` (the .NET exception as text) | stable |
| `embed` | Lume as the language of scripts of another program: `lsi_new`, `lsi_load`, `lsi_call`, functions of the host, limits of steps and memory. `embed_c` is the same for C: a library with a header (`lume_new`, `lume_load`, `lume_call`, `lume_fn`, ..). |
| `hotswap` | Functions of a running program changed for new ones: `hsw_open`, `hsw_call`, `hsw_check` (looks at the file and takes the new code), `hsw_back`, `hsw_close`. A change of the types of a function is refused and the old one goes on. |
| `replay` | A program that goes back in time: `rpl_load`, `rpl_step`, `rpl_run`, `rpl_goto`, `rpl_break`, `rpl_back_to_change` (`lume debug --replay`). |
| `napi` | Lume inside a Node.js process: a native addon written in Lume (Node-API; no C++, no node-gyp). The library's `pub extern "c" fn name(env: int, info: int) -> int` functions become JavaScript functions: `unsafe node_open(door, env)`, `node_export(n, exports, names)` in `napi_register_module_v1`, `node_args(n, info)` / `node_arg(args, i)`, in: `node_to_int` `node_to_double` `node_to_str` `node_to_bool` `node_to_bytes` `node_len` `node_item` `node_get` `node_type` `node_memory` (a Buffer in place), out: `node_int` `node_double` `node_str` `node_bool` `node_bytes` `node_null` `node_undefined` `node_array` `node_object` `node_set`, `node_call(n, function, args)`, `node_throw(n, message)`; build with `-o x.so` / `-o x.dll` and name the file `x.node` | stable |
| `lbind` | the binding generators of `lume adapt`: `lbind_generate(eco, path, text)` -> `{ok, module, count, skipped, err}`, `lbind_ecosystems()` | stable |
| `ocimage` | a container image in one tar (OCI image layout and the form of `docker save`), made without Docker: `oci_image({name, files, entry, env, ports, user})` -> `{ok, err, data, id}`, `oci_file(path, mode, data)`, `oci_dir(path)`; the same files give the same bytes; `lume package docker` uses it | tested |
| `observe` | metrics for Prometheus, traces and logs in JSON for a program of one or many processes: `obs_new(service)`, `obs_count(o, name, labels, n)`, `obs_gauge`, `obs_gauge_add`, `obs_time(o, name, labels, us)`, `obs_help`, `obs_metrics(o)` (the page), `obs_log(o, level, message, fields)`, `obs_hide(o, names)`, `obs_span(o, name, fields, fn(o2) => v)`, `obs_trace(o, traceparent)`, `obs_header(o)`, `obs_flush(o)`; a field or label is `obs_s(name, text)` or `obs_n(name, int)` | tested |
| `otlp` | `otlp(o)`: the handle of `observe` sends its traces, metrics and logs to an OpenTelemetry collector (OTLP over HTTP, JSON), told by the `OTEL_*` variables; nothing is sent without them | tested |
| `redact` | secrets out of a text before it is logged: `redact(s)`, `redact_url(address)`, `redact_json(value, names)`, `redact_name(k)`: by name (password, token, api_key, cookie) and by form (Bearer, JWT, keys of known services, PEM private keys, cards) | tested |
| `cookie` | cookies, safe by default: `cookie_set(name, value, options)` (for the header Set-Cookie), `cookie_options()`, `cookie_clear`, `cookie_get(header, name)` | tested |
| `session` | a session in a sealed cookie, or in a store of yours, that every process of the server reads: `session_new(name, keys)`, `session_start` (login), `session_get`, `session_put`, `session_keep`, `session_end`, `session_key()`, `session_keys(text)`; `session_same_site(origins)` refuses what pages of other sites send | tested |
| `jwt` | JSON Web Tokens: `jwt_verify(token, keys, jwt_rules(issuer, audience))`, `jwt_issue(key, iss, aud, sub, seconds, more)`, `jwt_sign`, `jwt_new("ES256", kid)`, `jwt_hmac`, `jwt_jwks(text, alg)`, `jwt_public(keys)`; verifies HS, RS, PS, ES256, ES384, EdDSA and ML-DSA-44 / 65 / 87, signs HS, ES256, EdDSA and ML-DSA | tested |
| `password` | passwords kept as Argon2id hashes in the PHC form (19 MiB, 2 passes, as OWASP gives): `password_hash(pw)`, `password_hash_with(pw, m_kib, passes)` for other settings (they are written in the text, and `password_needs_rehash_with` compares with them), `password_verify(stored, pw)` (a comparison of constant time; a text that asks for more than 256 MiB or 16 passes is false), `password_needs_rehash(stored)`, `password_dummy()` for the time of a login without such a user; checked against Node (OpenSSL). `password_verify` also reads a bcrypt hash of another system (`$2a$`, `$2b$`, `$2y$`; the password and a zero byte, 72 bytes at most; the published values in the tests) and `password_needs_rehash` answers true for it: at the first right login store `password_hash(pw)` in its place. No bcrypt hash is made. A bcrypt of cost 12 takes about 0.35 s (the C libraries take 0.25 s), each cost more twice as long, and the cost is written in the stored text: `password_verify` refuses a cost above 16 (`password_bcrypt_cost()`, about 6 s) without computing it, `password_verify_max(stored, pw, cost)` names another limit (4 to 31) and `password_bcrypt_cost_of(stored)` tells the cost of a hash (-1 when it is not bcrypt), to tell a refused hash from a wrong password. The schedule is the runtime routine `crypto_bcrypt_eks`, written in Lume | tested |
| `totp` | the codes of a second factor: `totp_key()`, `totp_code(key, unix, step, digits)` (RFC 6238, SHA-1; `totp_code_by(hash, ..)` for sha256 and sha512), `totp_verify(key, code, unix, step, digits, window)` answers `{ok, count}` (keep count and refuse one that is not above the last: a code is good once), `hotp_code(key, counter, digits)` (RFC 4226), `totp_uri(issuer, account, key, step, digits)` for the QR code. The key is bytes; `base32_encode_nopad` shows it | stable |
| `pq` | post-quantum cryptography: `mlkem_keygen(bits)`, `mlkem_encaps(bits, ek)`, `mlkem_decaps(bits, dk, ct)` (ML-KEM, FIPS 203; bits 512, 768 or 1024), `mldsa_keygen`, `mldsa_sign`, `mldsa_verify` (ML-DSA, FIPS 204), `slhdsa_keygen`, `slhdsa_sign`, `slhdsa_verify` (SLH-DSA, FIPS 205), `pq_kat()` (the vectors of the standards, run on this machine) | stable |
| `oauth` | the account of a person at a service, for a program on their computer (OAuth 2.0): `oauth_app(name, login_url, token_url, id, key, asks)` or `oauth_app_of(name, issuer, ..)`, `oauth_login(a, who, ms)` (browser, PKCE, an address of this computer), `oauth_device` / `oauth_device_end` (a code typed elsewhere), `oauth_token(a, who)` (from the keychain, renewed when it ends), `oauth_bearer(t)`, `oauth_forget` | stable |
| `apibase` | what `apiclient` and `webclient` have in common: the client, its addresses and forms, the reading of an answer; it sends nothing | tested |
| `apiclient` | what a client of `lume new client` stands on: `api_client(url)` (field `tls12: true` for a server that has only TLS 1.2), `api_bearer`, `api_basic`, `api_key`, `api_send(..) -> ApiAnswer ! ApiError`, `api_read(answer, f)`, multipart and form bodies (a form is a record of the client: its members are typed), the types `ApiClient`, `ApiPair`, `ApiPart`, `ApiJson` | tested |
| `ocr` | the text of a picture, read by Windows itself, with no key and no network: `ocr_file(path, lang)`, `ocr_pixels(b, w, h, lang)` -> `{ok, err, text, lines, angle}` (a line has words with their place), `ocr_languages()`, `ocr_max()`; `err` is "absent" on Linux and macOS | stable, windows |
| `oidc` | log in with Google, Microsoft, Keycloak and others (OpenID Connect) or GitHub (OAuth 2.0): `oidc_new(session, issuer, id, key, back)`, `oauth_new`, `oidc_login`, `oidc_back`, `oidc_done`, `oidc_userinfo`, `oidc_refresh`, `oidc_client`, `oidc_bearer` (the tokens of an API), `oidc_logout_url`; docs/52-login-and-sessions.md | tested |
| `xml` | XML from strangers: `xml_parse(text)` -> `{ok, err, line, col, root}` (namespaces, no DTD and no entities of its own, limits in `xml_parse_with(text, {xml_limits() with ..})`), `xml_child(e, uri, name)`, `xml_all`, `xml_deep`, `xml_text`, `xml_get(e, attr)`; to write: `xml_el(name, attrs, kids)`, `xml_at`, `xml_t`, `xml_write`, `xml_write_doc`; `xml_c14n(e, options)`: Canonical XML 1.0 and exclusive; docs/65-xml-and-signatures.md | tested |
| `xmldsig` | signatures inside XML (XML-DSig, enveloped): `xmldsig_verify(doc, e, keys)` -> `{ok, err, signed, id, ..}` (believe `signed`, which is read again from the signed bytes, and not the document), `xmldsig_keys(pem)`, `xmldsig_signer(key, cert)`, `xmldsig_sign(text, id, signer, after)`; RSA and ECDSA with SHA-256 and up, SHA-1 refused; docs/65-xml-and-signatures.md | tested |
| `xmlenc` | what was encrypted inside XML (XML Encryption 1.1, as in SAML): `xmlenc_open(e, keys, signed)` -> `{ok, err, text}`; AES-GCM with the key by RSA-OAEP; AES-CBC only when a checked signature covers it (`signed`), RSA PKCS #1 v1.5 refused; one answer for every failure of the numbers; docs/65-xml-and-signatures.md | tested |
| `saml` | log in with the company by SAML 2.0 (Entra ID, AD FS, Okta, Keycloak): `saml_provider(metadata, entity, keys)`, `saml_new(session, entity, acs, provider)`, `saml_login`, `saml_back`, `saml_done`, `saml_attr(r, name)`, `saml_metadata_answer`, `saml_same_site`; `decrypt: [xmldsig_signer(key, cert)]` opens encrypted assertions; single logout both ways, by redirect and by POST, with `{o with signer: .., slo: address}`: `saml_who(r)` into the session at login, `saml_logout(o, q, who, to)`, `saml_slo(o, q)` for what the provider sends, `saml_end(o, r)`, `saml_slo_answer(o, r, done)`, and `saml_ended(o, who)` at each request; `saml_logout_why(o, who)` says what is missing; docs/52-login-and-sessions.md | tested |
| `html` | pages made by a server, as functions that answer a tree: the nodes of `web` and `h_tr`, `h_td`, `h_textarea`, `h_select`, `h_href`, `h_name` ..., `html_each(list, f)`, `html_when`, `h_css`, `html_data(id, value)`, `h_trusted(html)`, `html_head(title)`, `html_page(head, kids)`, `html_text(node)`, `html_nonce()`, `html_csp(nonce)`; no value can become an element, an attribute or a program; docs/53-html.md | stable |
| `config` | the settings of a program, with types: `config_load(sources, f)`, `config_try`; `config_text`, `config_int`, `config_port`, `config_bool`, `config_one`, `config_list`, `config_seconds`, `config_bytes`, `config_url`, `config_secret`, `config_json`, `config_as`, `config_maybe`; from `config_env(prefix)`, `config_dir`, `config_file`, `config_file_if`, `config_dotenv`, `config_of`; all that is wrong is told at once, a secret never; docs/54-settings-and-secrets.md | tested |
| `vault` | HashiCorp Vault and OpenBao: `vault_open`, `vault_approle`, `vault_kubernetes`, `vault_login`, `vault_get`, `vault_put`, `vault_config`, `vault_read`, `vault_renew`, `vault_revoke`, `vault_token_renew`, `vault_encrypt`, `vault_decrypt` | tested |
| `kms` | AWS KMS and Secrets Manager: `aws_credentials(region)`, `kms_open`, `kms_encrypt`, `kms_decrypt`, `kms_data_key`, `kms_seal`, `kms_unseal`, `aws_secret`, `kms_config` | tested |
| `jobs` | durable jobs, schedules and actors in PostgreSQL: `jobs_sql()`, `jobs_put(db, jobs_new(name, body))`, `jobs_on(name, f)`, `jobs_ok`, `jobs_fail(why)`, `jobs_stop(why)`, `jobs_once(db, j, body)`, `jobs_beat`, `jobs_at(name, spec, zone, body)`, `jobs_actor(kind, f)`, `jobs_tell(db, kind, key, body)`, `jobs_state(s)`, `jobs_run(jobs_options(address), handlers)`, `jobs_count`, `jobs_dead`, `jobs_again` | tested |
| `pgshare` | what programs of several machines share, in PostgreSQL: `pgshare_sql()`; `pgshare_lock(db, name, seconds)` (its token grows at each change of hands), `pgshare_extend`, `pgshare_unlock`, `pgshare_alone(db, name, body)`; `pgshare_get`, `pgshare_put`, `pgshare_del`, `pgshare_fetch(db, key, seconds, f)` (made once), `pgshare_count(db, key, by, seconds)`; `pgshare_sessions(pool)`, a store for `session` | tested |
| `redis` | Redis and Valkey: `redis_open(address, ms)`, `redis_call`, `redis_many`, `redis_all` (a transaction), `redis_script`, `redis_pool`; `redis_get`, `redis_put`, `redis_fetch`, `redis_count`, `redis_lock` (its token grows), `redis_sessions`; `redis_publish`, `redis_subscribe`, `redis_wait` (docs/56) |
| `nats` | NATS: `nats_open`, `nats_publish`, `nats_subscribe`, `nats_wait`, `nats_request`, `nats_reply`; streams that stay: `nats_stream`, `nats_put`, `nats_consumer`, `nats_take`, `nats_ack`, `nats_nak`, `nats_term` (docs/56) |
| `amqp` | RabbitMQ (AMQP 0-9-1): `amqp_open`, `amqp_queue`, `amqp_exchange`, `amqp_bind`, `amqp_publish` (ok when it is kept in a queue), `amqp_publish_many`, `amqp_consume`, `amqp_wait`, `amqp_take`, `amqp_ack`, `amqp_back`, `amqp_reject` (docs/56) |
| `kafka` | Kafka 2.4 or later: `kafka_open`, `kafka_topic`, `kafka_send`, `kafka_send_many`, `kafka_join`, `kafka_poll`, `kafka_commit`, `kafka_leave`, `kafka_read`, `kafka_ends`; gzip, zstd, snappy and lz4 are read (docs/56) |
| `wasmrun` | WebAssembly 2.0 without vectors, with tail calls and exceptions that carry no value, run inside the program by a machine written in Lume: `wasm_load(bytes)` -> {ok, err, at, mod} (the module is checked whole), `wasm_new(mod, imports, {wasm_limits() with fuel: .., ms: .., pages: .., table: .., depth: ..})` -> {ok, err, kind, inst}, `wasm_call(inst, "add", [I32(2), I32(3)])` -> {ok, err, kind, code, used, vals, bits} (kind trap, host, exit, throw: the instance may be called again; fuel, time: it is dead), `wasm_call_bits`, `wasm_call_ref`; imports `wasm_import(module, name, wasm_fn("ii:i", fn(m, vals) => [..]))`, `wasm_fn_bits`, `wasm_memory`, `wasm_table`, `wasm_global`, `wasm_export`; memory `wasm_mem_get`, `wasm_mem_text`, `wasm_mem_put`, `wasm_mem_put_text`, `wasm_mem_u32`, `wasm_mem_set_u32`, `wasm_mem_set_u64`, `wasm_mem_size`; `wasm_global_get`, `wasm_global_set`, `wasm_table_size`, `wasm_exports(mod)`, `wasm_imports(mod)`, `wasm_store` and `wasm_new_in` (linked modules), `wasm_exit`, `wasm_charge`, `wasm_dead`; programs of WASI preview 1, and those that Lume builds with --target wasm32-web-dom, `wasi_run(mod, {wasi_options() with args: [..], stdin: ".."}, limits)` -> {ok, kind, code, err, out, errs, cut, used}, `wasi_new`, `wasi_imports`, `wasi_out`, `wasi_errs` (docs/66) | linux, windows, macos on x86-64 |
| `wire` | a connection for who writes the client of a protocol: `wire_url`, `wire_open`, `wire_tls`, `wire_send`, `wire_read(w, n)`, `wire_line`, `wire_ready` |
| `cron` | the five fields of cron in a time zone: `cron_parse(text)`, `cron_next(c, zone, t)`, `cron_prev(c, zone, t)` | tested |
| `cells` | a program made of cells: `cells_kind(name, init, take)`, `cells_reply(state, answer)`, `cells_open(cells_options(), kinds)`, `cells_ask(body, name, message, ms)` -> `{ok, v, err}`, `cells_call(body, kind, message, ms)` (the check refuses a message the cell does not take), `cells_send`, `cells_next`, `cells_forget`, `cells_look`, `cells_close`. Each cell is a process with its own state; one that ends is started again from init and who waited gets the reason. `takes`, `gives`: contracts of the messages; `most`: the time of one message; `box: confine_limits(ms)`: the cell lives in a box the system enforces, and the program begins with `cells_main(kinds)`. `cells_kind_with(name, init, make)`: `make(0)` runs inside the cell at each start and answers its `take` (a connection or a loaded module that lives there) (docs/67) | tested |
| `cells` (replace, place) | `cells_replace(body, kind, cells_replace_options())` -> `{ok, err}` puts another version in the place of a cell while the others work: refused when it asks for more or promises less than the old one (`cells_compare`, over examples; `lume prove --replace=OLD_TAKES,OLD_GIVES,NEW_TAKES,NEW_GIVES FILE` for every value), it goes on from the state of the old one (`moves` changes its form), and for the first `watch` messages the old one comes back when the new one ends or breaks a contract. `far: cells_there(..)` puts the cell on another machine | tested |
| `cellnet` | cells on other machines, known by key: `cells_serve({cells_serve_options() with key: .., port: .., allow: [..]}, kinds)` lends the machine, `cells_there(key, [cells_at(host, port, public)])` is the field `far` of a cell, `cells_find(ms)` hears who announces itself in the local network. When the machine is gone the cell begins again, from init, at the next place that answers | tested |
| `cellplug` | a cell that is a WebAssembly plugin: `plug_cell(name, wasm, plug_options())` (written with `plug`), `plug_text(name, wasm, plug_options())` (a WASI program of another language, with texts), `plug_look(wasm)` -> `""` or why it cannot be one, `plug_run(wasm, state, message, options)` one message without a cell. No file, no network, limits of work, time and memory for each message; its state is given and taken back (docs/67) | tested |
| `plug` | the inside of such a plugin: `plug_main(init, take)` with `plug_reply(state, answer)`, built with `--target wasm32-web-dom` | tested |
| `membrane` | what comes back from another language or machine is checked at each call: `membrane(name, door, write, read)` with `takes` and `gives`, `membrane_call(m, a)` -> `R ! str`, `membrane_look`, `membrane_int` `membrane_text` `membrane_bool`; `graft(name, old, new)`, `graft_call`, `graft_look`, `graft_back`, `graft_save`, `graft_load`: a foreign function and the one in Lume side by side until they agree | tested |
| `noise` | a connection between two programs that know each other by key (Noise_IK_25519_ChaChaPoly_SHA256): `noise_keys()`, `noise_public`, `noise_hex`, `noise_unhex`, `noise_connect(fd, key, their_public, ms)`, `noise_accept(fd, key, allowed, ms)`, `noise_send`, `noise_receive`, `noise_beat`, `noise_silent`, `noise_close` | tested |
| `lumewire` | a value as bytes that another program reads: `wire_bytes(v)` -> `{ok, b, err}`, `wire_value(b, limit)` -> `{ok, v, err}`; constructors and fields go by name, a function is not sent | tested |
| `discover` | finds out what a thing is and writes the module that uses it, as `lume adapt THING`: `discover(thing, ms)` -> `{ok, kind, name, said, module, count, err}` | tested |
| `supervise` | processes started again when they end: `supervise_run(supervise_options(), children)`, `supervise_child(name, f)`, `supervise_alone()` | tested |
| `opus` | Opus audio codec through the chameleon (libopus, not reimplemented): `opus_lib_open(path)` / `opus_lib_open_pinned(path, sha256_hex)` -> lib, `opus_encoder_open(lib, rate, channels, kind)` (kind voip, audio, lowdelay), `opus_encoder_set(enc, what, value)` (bitrate, complexity, fec, packet_loss, dtx, vbr), `opus_encode(enc, pcm, frames)` -> packet, `opus_decoder_open(lib, rate, channels)`, `opus_decode(dec, packet, max_frames)` -> PCM, `opus_decode_lost`, `opus_decode_fec`, `opus_encoder_close`, `opus_decoder_close`; 16-bit interleaved PCM as in `audio`. Windows. |
| `web` | Applications in a web page, `--target wasm32-web-dom` (`lume manual web`): `web_app(selector, init, update, view)`, `web_do(state, commands)`; nodes `h_*`, events `h_click` `h_submit` `h_input_to` `h_key_to` `h_on` `h_on_with` `h_on_keys` (prevents the usual action of the keys it names only), commands `web_after` `web_every` `web_frame` `web_get` `web_post_json` `web_fetch` `web_socket` `web_events` `web_listen` `web_go` `web_on_route` `web_store` `web_stored` `web_copy` `web_paste` `web_notify` `web_offline` `web_worker` `web_video` `web_passkey_create` `web_passkey_get` `web_ask`, components `web_field` `web_dialog` `web_tabs` `web_live`, `web_styled`, `web_page`, and the browser at once with `js_get` `js_set` `js_call` `js_new` | tested |
| `webtest` | A page of `std/web` in a test, without a browser: `web_test(init, update, view)`, `web_press(t, name)`, `web_type(t, name, text)`, `web_check(t, name, on)`, `web_key(t, name, key)`, `web_fire(t, name, event, vals)`, `web_said(t)`, `web_shown(t)`, `web_there(t, name)`, `web_state(t)`; what the program asks of the browser: `web_asked(t)`, `web_told(t)`, `web_answer(t, name, vals)`, `web_answer_fetch(t, status, body)`, `web_refuse(t, name, kind, message)` | tested |
| `webclient` | what a client of `lume new client .. --target web` stands on, in a page: `api_ask(c, method, path, query, heads, kind, body, read, to)` gives a command for `web_do`; the client and its parts are those of `apiclient` (`api_client`, `api_bearer`, `api_part`); an address that is `""` is the service the page came from | tested |
| `webserve` | A server of files, answers and WebSockets for this computer only: `web_serve(port, dirs, tick, st)`, `web_serve_with(port, dirs, answer, tick, st)`, `web_serve_live(port, dirs, answer, sock, ms, tick, st)` (WebSockets), `web_header(head, name)` | tested |
| `websocket` | The WebSocket protocol, RFC 6455, for both sides and any connection: `websocket_reply(head)`, `websocket_new(max)` / `websocket_client(max)`, `websocket_feed(w, data)` -> `{w, events, bad}`, `websocket_frame(kind, data)`, `websocket_mask(kind, data, key)`, `websocket_request(host, path, key)`, `websocket_agrees(head, key)` | tested |
| `webauthn` | FIDO2 / WebAuthn: client through Windows' webauthn.dll, `webauthn_make_credential(rp_id, rp_name, user_id, user_name, challenge)`, `webauthn_get_assertion(rp_id, challenge, allow_ids)` (security key or Windows Hello; both block while the dialog is open), `webauthn_api_version()`, `webauthn_platform_available()`; relying party in Lume on any system, `webauthn_verify_attestation(rp_id, challenge, origin, attestation_object, client_data_json)` (what `web_passkey_create` gives in the field `data`; the statement of the maker of the key is named, not checked), `webauthn_verify_registration` (the authenticator data alone), `webauthn_verify_assertion(public_key, rp_id, challenge, origin, auth_data, client_data_json, signature)`, `webauthn_parse_auth_data`, `webauthn_client_data` (ES256) | client: windows; verification: all |
| `webauthn_plugin` | A passkey plugin authenticator for Windows 11 (24H2 / 25H2, build .6725 or later): the machine shows an authenticator of yours in every WebAuthn dialog and hands each request to your program, so the answer can come from a security key on another computer. The plugin program (packaged: MSIX or sparse package that declares the class as a COM server; Windows starts it) calls `webauthn_plugin_serve(clsid, pipe_name, idle_ms)`; the agent takes each request with `webauthn_plugin_next(pipe_name, sddl, timeout_ms)` (kind `make` / `get` / `cancel`, the CTAP2 CBOR request, the transaction, Windows' signature) and answers with `webauthn_plugin_reply(req, hr, response)`. Registration: `webauthn_plugin_supported()`, `webauthn_plugin_info(aaguid)`, `webauthn_plugin_register(clsid, name, rp_id, info)` (hr 0x80073D54 without package identity), `webauthn_plugin_state(clsid)`, `webauthn_plugin_op_public_key(clsid)`, `webauthn_plugin_add_credential(...)`, `webauthn_plugin_remove(clsid)`, `webauthn_plugin_verify(op_public_key, request, signature)` (the signature Windows puts on every request, an ECDSA P-384 key on the machines measured). `webauthn_plugin_manifest(m)` writes the package manifest (AppxManifest.xml: identity, the plugin executable as COM server of the class, a command name that starts the application with the package identity, which registering needs). The user turns the authenticator on once in Settings > Accounts > Passkeys > Advanced options. A Lume executable that defines `pub extern "c" fn` exports those functions (the program finds its own callback with GetProcAddress): that is how the COM methods are Lume code. |
| `cbor` | CBOR (RFC 8949): `cbor_decode(bytes)` -> {ok, v, next}, `cbor_encode(v)`, `cbor_get(v, name)`, `cbor_get_int(v, n)`, `cbor_bytes(v)`, `cbor_text(v)`; values `CbInt`, `CbBytes`, `CbText`, `CbArr`, `CbMap`, `CbBool`, `CbNull`. Not taken: fractions, tags, lengths not known in advance | tested |
| `ctap` | FIDO2 security keys spoken to directly, CTAP2 over USB HID, for a ready-made request whose client data is already hashed (one that came from another computer): `ctap_devices()`, `ctap_open(path)`, `ctap_get_info(dev)`, `ctap_pin_retries(dev)`, `ctap_pin_token(dev, pin)` (PIN protocol one), `ctap_request(dev, "make" or "get", request, token, timeout_ms)`, `ctap_cbor(dev, message, timeout_ms)`, `ctap_close(dev)`; the CBOR of the messages is `std/cbor`, `ctap_aes256_cbc_encrypt` / `_decrypt`, `ctap_ecdh_x`. Linux: `/dev/hidraw*` (access to the node); Windows: hid.dll, and Windows lets only an elevated process open a FIDO key. Not yet run against a physical key. |
| `lcrypto_tls` | AES-GCM, ECDSA P-256, X25519, Ed25519, SHA-256 | stable |
| `quantum` | Qubits with one owner, and an exact machine that runs them on this computer (a simulation, at most 20 qubits; no quantum computer is asked): `quantum_new(seed)`, `q_new(m)` -> `Qubit`, a resource: copied or used after `q_measure(m, own q)` is [O0001], forgotten is [O0004]; gates `q_x` `q_y` `q_z` `q_h` `q_s` `q_sdg` `q_t` `q_tdg` `(m, q)`, `q_rx` `q_ry` `q_rz` `(m, q, angle)`, `q_cx` `q_cz` `q_swap` `(m, a, b)`, `q_ccx(m, a, b, c)`; `q_prob(m, q)`, `quantum_amplitude(m, k)`, `quantum_qasm(m)` (OpenQASM 3.0) | tested |

A QR code. The second factor of an account, in a page made by the server:
```lume
use std/qr
use std/totp

let q = qr_encode(totp_uri("Lume SCADA", "ana@x.io", totp_key(), 30, 6), "M")
let svg = if q.ok then qr_svg(q, 4) else q.err
print slice(svg, 0, 64)
```
```output
<svg xmlns="http://www.w3.org/2000/svg" width="228" height="228"
```
In a page of std/web the picture is made of its path:
```lume
use std/qr
use std/web

fn code(q) =
    let w = str(q.size + 8) in
    h_el("svg", [h_attr("viewBox", "0 0 " + w + " " + w), h_attr("width", "232"), h_style("background:#fff")], [h_el("path", [h_attr("d", qr_path(q))], [])])
let q = qr_encode("https://lume.example", "M")
print slice(web_html(code(q)), 0, 61)
```
```output
<svg viewBox="0 0 33 33" width="232" style="background:#fff">
```
The background must stay light and the squares dark, also in a dark theme. The code of a second factor is as secret as its key: do not log it or keep it. A text under a `secret_` name is refused by `qr_encode` ([C0009]): what is drawn is shown, so give it another name.

```lume
use seq
print seq_loop(0, 5, 0, fn(i, acc) => acc + i)
print seq_map([1, 2, 3], fn(x) => x * 10)
print seq_fold([1, 2, 3], 0, fn(acc, x) => acc + x)
```
```output
10
[10, 20, 30]
6
```

## 7a. Freestanding and hardware builtins

These builtins are for `@freestanding` kernels (ring 0, booted from the image `lasm` writes) and for low-level
runtime and library code. Every one has the effect `sys`, except `cpu_rdtsc` (`time`) and `hw_scratch_addr`,
`static_arena_addr`, `static_arena_cap` (pure). Integer arguments are machine words; an address is a plain int
(in a hosted program, take it from `buf_addr(b)`).
The ones that read or write at an address (`port_*`, `mmio_volatile_*`, `mem_copy`, `mem_set`, `mem_crc64`, `atomic_xadd64`,
`vga_puts`, `vga_fill_row`, `vga_scroll_up`) are called inside `unsafe` ([E0201]). A kernel uses its `@mmio` and `@port`
variables without it; a place outside of the variable stops with [T0608].
With `use std.mem`: `mem.turns(state, step)` is the loop of a kernel that never ends (`step(state)` answers `Some(next)` or
`None`; what a turn made and did not leave in the state is given back); a full kernel heap stops the kernel with a message;
`unsafe mem.settle(v)` keeps only v; `mem.ring(n)` takes 1 to 8188 numbers.

Where they run: **kernel** = only inside an `@freestanding` kernel; in a hosted program (Linux or Windows) the
instruction is privileged or touches physical memory the process does not have, and the program stops with
`lume: invalid memory access` and exit code 139, the same on both systems. **stable** = also works in a hosted
program, the same on Linux and Windows.

| Builtin | Answer | Where |
| --- | --- | --- |
| `cpu_rdtsc()` | the time-stamp counter (64 bits, `rdtsc`) | stable |
| `cpu_pause()` | 1, after a spin-wait hint (`pause`) | stable |
| `cpu_mfence()` | 1, after a full memory barrier (`mfence`) | stable |
| `cpu_cli()` / `cpu_sti()` | 1, after masking / enabling interrupts | kernel |
| `cpu_hlt()` | 1, after the processor wakes from `hlt` on an interrupt | kernel |
| `cpu_rdmsr(msr)` | the 64-bit model-specific register msr | kernel |
| `cpu_wrmsr(msr, v)` | v, after writing it to msr (high half from v / 2^32) | kernel |
| `cpu_read_cr3()` | CR3 (the page-table root) | kernel |
| `cpu_write_cr3(v)` | v, after loading it into CR3 (flushes the TLB) | kernel |
| `cpu_invlpg(va)` | 1, after dropping the TLB entry of the page at va | kernel |
| `cpu_idt_init()` | 1, after installing interrupt gates 14 (page fault) and 32 (timer) and loading the IDT | kernel |
| `cpu_trigger_irq32()` | the timer tick count, after raising interrupt 32 by software (`int $32`) | kernel |
| `cpu_wait_timer_irq()` | the timer tick count, after `sti; hlt; cli` (waits for one hardware interrupt) | kernel |
| `cpu_irq32_count()` | the timer tick count (0 until interrupt 32 has run) | stable (0 outside a kernel) |
| `cpu_pf14_count()` / `cpu_pf14_addr()` | page faults taken by the vector-14 handler / the last faulting address (CR2) | stable (0 outside a kernel) |
| `cpu_run_2tasks(v)` | 2031 + v: v goes through a spinlocked ring to a second task on its own stack, which adds 31 and switches back (two context switches x 1000 + the answer) | kernel |
| `cpu_smp_boot_ap(v)` | 1012 + 2 x v when CPU 1 starts (INIT + SIPI through the local APIC, a 16-to-64-bit trampoline at 0x7000; the AP computes 2 x v + 12 under a spinlock), 0 when it does not answer in time | kernel (`qemu -smp 2`) |
| `port_in8(port)` / `port_in16(port)` / `port_in32(port)` | the byte / word / dword read from the I/O port | kernel |
| `port_out8(port, v)` / `port_out16(port, v)` / `port_out32(port, v)` | v, after writing its low 8 / 16 / 32 bits to the port | kernel |
| `mmio_volatile_read8(a)` / `mmio_volatile_read16(a)` / `mmio_volatile_read32(a)` / `mmio_volatile_read64(a)` | the 1 / 2 / 4 / 8 bytes at address a, little endian, unsigned except the 64-bit read; an `mfence` comes first | stable |
| `mmio_volatile_write8(a, v)` / `mmio_volatile_write16(a, v)` / `mmio_volatile_write32(a, v)` / `mmio_volatile_write64(a, v)` | v, after storing its low 1 / 2 / 4 / 8 bytes at a, then `mfence`; an address in 32768..458751 (the kernel text) is not written: a literal one is error [K0005] inside a function, a computed one is skipped | stable |
| `mem_set(a, byte, n)` | n, after writing the low 8 bits of byte into n bytes from a (nothing when n <= 0) | stable |
| `mem_copy(dst, src, n)` | n, after copying n bytes forward, one at a time (nothing when n <= 0) | stable |
| `mem_crc64(a, n)` | the 64-bit FNV-1a hash of the n bytes at a, as a signed int (not a CRC) | stable |
| `atomic_xadd64(a, d)` | the old value of the 64-bit word at a, after adding d to it atomically (`lock xadd`) | stable |
| `spinlock_acquire(a)` / `spinlock_release(a)` | 1, after taking (`xchg` loop with `pause`) / freeing (store 0) the lock word at a | stable |
| `krn_slot_write(i, v)` / `krn_slot_read(i)` | v / the value stored in slot i mod 1024 (0 when never written) of a table that needs no heap | stable, see the note |
| `hw_scratch_addr()` | the address of the 8 KiB scratch area behind the slots | stable |
| `static_arena_addr()` / `static_arena_cap()` | the address / the size (65536) of a 64 KiB zeroed static area | stable |
| `vga_puts(row, col, attr, s)` | 1, after writing s with colour attr into the 80x25 text screen at 0xB8000 | kernel |
| `vga_fill_row(row, attr, ch)` | 1, after filling one row with character ch | kernel |
| `vga_scroll_up(top, bottom, attr)` | 1, after moving rows top+1..bottom up one row and blanking row bottom | kernel |
| `vga_set_cursor(row, col)` | 1, after moving the hardware cursor (CRT ports 0x3D4 / 0x3D5) | kernel |
| `sys_call(nr, a1, a2, a3, a4, a5)` | the operating-system call nr with Linux x86-64 numbers (sixth argument 0); the raw answer, -errno on failure (-38 for an unknown number); on Windows the runtime answers the same numbers; a non-integer argument stops (`lume: type error: this needs an integer`); in `--raw` runtime code it is an intrinsic over raw words | stable, not in a kernel |

Notes: the slots of `krn_slot_write` / `krn_slot_read` share the scratch area the runtime itself uses for sleeping, process, network
and SIMD builtins, so in a hosted program only slots 160..1023 keep their value across those calls (a low slot can
be overwritten, and reading it back can then stop the program). Interrupt gates, task stacks and the SMP mailbox
sit at fixed low physical addresses of the kernel image. The kernel start-up programs COM1 for `print`, and a kernel
ends through the isa-debug-exit port 0xF4 and `cli; hlt`.

```lume
let b = buf_new(24)
let a = buf_addr(b)
print (unsafe mem_set(a, 65, 3))
print (unsafe mem_copy(a + 8, a, 3))
print buf_to_str(b, 8, 3)
print (unsafe atomic_xadd64(a + 16, 5))
print (unsafe atomic_xadd64(a + 16, 2))
print (unsafe mmio_volatile_read8(a + 16))
print krn_slot_write(1000, 42)
print krn_slot_read(1000)
print static_arena_cap()
```
```output
3
3
AAA
0
5
7
42
42
65536
```

## 8. Contracts

`requires` / `ensures` after the parameters; `lume prove` proves them where it can, the rest is checked at run
time (a violation stops the program, exit 3). `result` is the returned value, `old(x)` the value at entry.

```lume
fn half(x) requires x >= 0 ensures result >= 0 = x / 2
print half(10)
```
```output
5
```

Builtin contracts: the prover knows what some builtins answer, when the call's result is named with `let` or is
the function's result: `buf_bits_write(b, p, v, n)` is `p + n` or `-1`; `buf_get(b, i)` is 0..255 (an index
outside the buffer stops the program); `buf_len(b)` and `count(s)` are >= 0; `buf_sad*` / `buf_satd*` are >= -1;
`buf_h264_quant4x4` is -1..16. A clause the prover proves must not trap itself: `p + n` can overflow, so bound
p and n in `requires`.

A law may have `requires` and an inline `where` on its parameters; they are assumed when it is proven. Only a function shown to
be pure is mathematics in a proof: a call of a function of state, or of one that changes its buffer, is a new value at each place
it is written (`next() == next()` is `runtime_checked`), and `x - x == 0` over f64 is not proven.

```lume
fn put3(b: buf, p: int, v: int) -> int
    requires p >= 0 and p <= 1000000000
    ensures result == p + 3 or result == 0 - 1
    = buf_bits_write(b, p, v, 3)
print put3(buf_new(4), 0, 5)
```
```output
3
```

## 9. Conventions and reserved names

Reserved words (complete; none can name a variable, a parameter or a function, [P0002]): `if then else let in var mut
match not own with spawn do defer errdefer comptime quote splice scope shard fn`. Words such as `type law effect handle
and or true false` have a meaning where the grammar expects them and are ordinary names elsewhere. A capitalized name is a
constructor. The prefixes `__rt_` / `__lume_` cannot name a function ([R0201]); a builtin's name can (it then means your function in that file and in the files that `use` it). `ct_` at the
start of a function name makes its parameters secrets ([C0009] on a branch over them); parameters named `secret`
/ `secret_*` are secrets anywhere. `test_*` functions are what `lume test` runs. A comment
`## Deprecated: <message>` directly above a function marks it: a call from another module warns [W0005] with the
message, and it keeps working for at least one whole MINOR release (versions, deprecation and the long-term-support
line: `docs/STABILITY.md`). `grad`, `value_and_grad`, `jvp`,
`vjp` are autodiff operators. A name defined in two modules and used unqualified where both are visible is an error [W0003].

## 10. Known limits

Sizes that were measured (Windows, 2026.52.9; a computer of an office):

- The compile time of a function grows with its size, whatever it holds: 40 `match` with `?` in their arms, 80 `?` one after the other, 32 inside one
  expression, 64 loops with `push` each add a part of a second (`tests/regress/lumeforge/many_tries.src` keeps it so).
- Calls inside calls: 60 million deep for a function of one number (4 GiB of stack for every program; `stack_limit` of std/sysinfo changes it). In a page of the browser about 8 000.
- `std/persist` holds its whole table in memory. 100 000 rows of 3 columns: 2.3 s to write in one change, 1.1 s to open, 103 MiB; one key is read in 14 us
  and a change of one row takes 3 ms with one program writing, with 1 000 rows and with 100 000. For more rows than that use `std/disktable`:
  10 million rows (a Mac with an i7-6820HQ, 164 MiB of memory) open in 1 ms, one key is read in 0.2 ms, a change of one row takes 5 ms; writing them took 22 minutes, in changes of 100 000.
- A decimal has 18 digits, an int 64 bits: past them the program stops ([W0023] for a long decimal in a product).
- One text or buffer may take all the memory there is; `LUME_HEAP_CAP=2G` sets a limit for a process.

What is not there:

- A program has one thread. Work on other processors runs in processes with shared buffers: `use std/lane` (a place changes
hands without a copy, and the compiler refuses to use it after that), `use std/par`.
- One thread at a time runs Lume code. A callback C makes on another thread runs while the main thread is inside a function of C or
  in a call that waits; a loop that waits for a callback calls `os_sleep_ms`. A text an exported function returns to C stays valid
  until C gives it back with `lume_text_free(p)` (every library that returns a text exports it, with `lume_texts_free()`; a caller that never frees makes the library grow). A failure caught by `try` may leave a call of C; C's own
  cleanup does not run.
- The rule of one owner that changes a buffer does not see: two places without names, both inside larger values, given to a
  function that changes a buffer deep in one parameter and uses one deep in another; a function with more than 12 parts. Two
  buffers picked when the program runs and held under names are compared when it runs.
- The collector reads the stack word by word (no stack maps yet): a word there that looks like an address keeps one object.
  The step of a collection in pieces that reads the roots is not cut, so `LUME_GC_PAUSE_MS` can be passed.
- Files, sockets, connections and databases are numbers, not resources: one that is never closed is not reported.
- The UEFI image of a kernel is started by OVMF under QEMU in Lume's tests; real hardware and Secure Boot were not tried.
- `lume build --incremental` builds whole, and says so, when a module has cleanups or when two modules have function values.
- No battery has run this version on any system; each text above says where its own tests ran.
- `std/sse`, `std/evloop` and the answers of `std/http` read by pieces were not run on macOS.
- At most 6 parameters in `--raw` runtime code; ordinary functions take any number.
- Constant list and record literals (nested ones too) are shared static data: they are never mutated (Lume values are immutable).
- Record flattening inlines small functions; `LUME_FL=off` turns it off (for measuring allocation or reading the
  call shape in the assembly).
- macOS on Intel (x86_64) runs the native toolchain: Mach-O programs, dylibs and objects, C FFI through dyld, Swift
  through a generated `.modulemap`; Apple Silicon (AArch64) covers the verified core only (write / exit); `winsys`
  exists only on Windows. `lume build` signs a macOS executable ad hoc (`codesign -s -`, identifier `lume`;
  `LUME_CODESIGN=0` leaves it unsigned) and `lume build -g` keeps DWARF v4 in it for lldb, atos and dwarfdump. A library
  build (`-o libNAME.so`, an MH_DYLIB) also writes libNAME.h, libNAME.modulemap and libNAME.swift (`enum Lume`: one
  static func per C export over Int / Double / Float / String) for `swiftc main.swift libNAME.swift -Xcc -fmodule-map-file=libNAME.modulemap -L .`.

## 11. Changed in this version

Which delivery an installation is: `lume --version` prints `lume 1.3.0 (edition 2026)` and, in an installation, a second line `delivery 2026.51.27 (41b4e212), channel daily` (the version of the store whose DELIVERY.txt is this one, the hash, the channels that name it; only the hash when no version is known; no second line in a source tree). `lume version --json` gives the fields `version`, `edition`, `delivery`, `release`, `release_from` (store or docs), `channels`, `prefix`.
This is 2026.51.28. `docs/what-may-break.md` lists every change that can refuse or change a program that worked; CHANGELOG.md lists the rest.
Changed in 2026.51.29, one owner of a buffer and borrows: an element of a list written on the spot is a name of the buffer (`[b]`, `([b])[0]`); a function value called where it is written (`(fn(x) => ..)(b)`) and the arms and the answer of `with handler` are followed as any call; `r[i] = v` through a `borrow` or a `&` of a buffer is [O0014]; a `mut` parameter borrows its argument mutably whether or not the call writes `mut`, two `mut x` in one call are seen inside records, constructors and lists ([O0011]); a function that answers its `mut` parameter answers a mutable borrow, and `x = v` while a borrow of x is still used is [O0013]. At the top level `let c = b` is a second name of the buffer, as in a function ([O0013] when c is used after a change through b). A function value called by the name of its `let` is judged by what it does itself: another one of the program that keeps its argument, or a handler, no longer makes `f(&b)` [O0020].
Changed in 2026.51.29, contracts: a contract of a function that only calls itself is refused ([V0006]); a law true by cases of its own tests is `vacuous` ([W0008]); the other rows of a refused function say `refused_empty`; a method of an `impl` is named as written; `lume verify-cert` without the source refuses a contract whose term states its `ensures` on no path ([K0023]) and gives no `Lume Verified` to a law whose term begins with a test that can never hold.
Added in 2026.51.27: the type `secret[T]` and its nine builtins ([C0013]); arenas, lock guards and lane places as resources; the region rule of arenas ([O0020]); collections in pieces (`LUME_GC_PAUSE_MS`, `gc_pause_limit`); `[permissions]` for the unsafe code of a dependency ([E0220], [W0020]); checks left out where the certificate kernel proved them (`LUME_PF`, `--profile release|ship`); `@stack_bound` on AArch64 and RISC-V; records and fixed lists in the frame of `@no_alloc` code; the UEFI image of a kernel (not yet started by a firmware); `lume package user`, `lume self update --from <package>`; `lume verify <folder>`; HTTP/2 and gzip / deflate in streams, `inflate_stream`, `tls_alpn`; `win_com_start`; `buf_bgra_fill`, `buf_bgra_cover`, `buf_bgra_over`; `LUME_CHECK_KEEP`.
More of 2026.51.27 (names, resources, proofs, certificates, builds):
Names. A name that begins with `__` is [P0002] in every file, except the names a module may ask the compiler for. `__lume_try_begin()`, `__lume_p_vpack`, `__lume_p_vunpack`, `__lume_p_cotop`, `os_fork()`, `cpu_cli`, `cpu_sti`, `cpu_hlt`, `cpu_read_cr3`, `cpu_trigger_irq32`, `cpu_wait_timer_irq` and `vga_set_cursor` ask `unsafe` ([E0201]); `__lume_p_tbody(f)` is the safe form of a try (a program writes `failure_take` of `std/failure`), and `lume fix --unsafe FILE` writes the word. A function with the name of a label of the runtime is [R0201] at `lume check` too; `_start` is written only by a kernel.
Resources. `drop(x)` of a resource type without `impl Drop` is [O0004], and a use after `drop(x)` is [O0001]. An `own` parameter that receives a resource has a resource type. A record type written in the parameter (`own r: {a: H, b: H}`) is followed field by field. What is read through a guard, a cell or a field of a resource (`let v = g.get()`) is a part of it and goes with it; with a written plain type (`let v: int = g.get()`) it is a copy and lives on. A resource is never copied and is not kept in an rc, arc, cell, promise, list, array or map; a type with a resource field is a resource type. A resource crosses a channel only with `ch.send(own h)` ([S0001]). A borrow of a local is followed through fields, patterns, indexes, closures and handlers ([O0020]). The worker of `lane_open`, `lane_all` and `par_pool` holds no rc, cell, signal or address.
Addresses and C. An address is a number: it does not keep its buffer alive, and a function may not answer or store the address of a buffer only it holds ([R0207]): keep the buffer in the same record. A text an exported function returns to C stays valid until `extern_text_free(addr)` or `extern_texts_free()`; `extern_text_keep(s)` gives such an address and `extern_texts_held()` counts them. The caller in C frees with `void lume_text_free(const char*)` (one text) or `void lume_texts_free(void)` (all), which every library that returns a text exports and the C header declares; an address the library did not give, or one freed before, is ignored. A library whose texts are never freed grows by each text: watch `extern_texts_held()`. An address that goes through a function of plain arithmetic (`fn off(p) = p + 4`) is still an address, and a helper that stores the address of its parameter in a cell, a list or an array is seen at its call ([R0207]). What goes to a task. What a value is (an rc, a resource, a place of this process) follows the value through calls: through a parameter that has no type, and out of a function that makes or answers it, however many calls there are between ([S0001]). Where the compiler cannot follow a value it refuses and names the parameter whose type is to be written. A fork. `(unsafe os_fork())` makes a copy of the process: the child ends with `os_exit(..)` and never comes back into the code of the parent, whose cleanups and resources are the parent's; `lume fix --unsafe` writes the word and says the rule. `par for`, `shard`, std/lane, std/par, std/process, std/supervise and `httpd` need no `unsafe`.
Contracts. A contract whose `requires` can never hold, or a law that assumes what can never hold, is refused ([V0006]; [K0023] in a certificate); an `ensures` that says nothing is the warning [W0008]. A function with `requires` and no `ensures` has no obligation of its own. `@model` above `fn f(x: T) -> V` makes f the mathematical value of T, and `model(x)` in `requires`, `ensures` and `law` is that value ([V0020] to [V0024]); a build gives a model no code. In an `ensures`, `fs_read_file(p)` is the file when the function returns and `old(fs_read_file(p))` the file when it was called (axioms FS1 to FS8).
Proofs. A proven law, and the proven contract of a function, is a fact for the laws declared after it: declare the lemma first. `lume certify` names it in `uses`, and `lume verify-cert --check-source` finds the proof again ([K0024]); `LUME_LAW_USE=off` turns it off. A `total fn` is accepted only when every call it can reach is seen and ends ([A0002]); `@bound(cycles: N)` is refused when the cost has no bound, whatever the number ([V0002]).
Certificates. `lume certify` lists what its result rests on: `assumed` and `assumed_count` (functions of C, `unsafe`, builtins, obligations not proven, cycle budgets), and the badge is `Lume Verified (N assumed: see assumed)` with the mark; `lume certify --assumed FILE` prints the list as text and `lume verify` prints `[N assumed]`. `lume verify-cert --check-source` refuses a certificate that hides one of them ([K0018] to [K0022], [K0026], [K0027]). Since 2026.51.29 the list holds what the compiler puts in by itself too (`by: expansion`), it is under the hash of the certificate (`hash_version` 2; an older certificate is refused, [K0025]: make it again) with the version and delivery of Lume, `--tv` brings the facts of the translation check, and `--outside` runs the judges of formal/lean (Lean 4.14.0, found by LUME_LEAN or PATH; without it the reply says `not run (no Lean)`, never a pass).
Builds. A release build says in one line how many places the optimizer left in a slower form; `--report` lists each function, its place, the pass and the reason, and `--report-json` writes the same as JSON. `--check-passes` checks the result of each pass with a checker that does not use the pass ([C0014]; `--on-refused keep`); it takes 4 to 5 times the compile time. `--target x86_64-uefi-pe` writes a UEFI image of a kernel with a loader written in Lume; OVMF under QEMU starts it in Lume's tests (`scripts/uefi_boot_selftest.src`); real hardware and Secure Boot were not tried, and under UEFI there is no text screen at 0xB8000.
Texts and commands. A text has the escapes `\n \t \r \b \f \0 \xHH` and the escaped backslash, quotes, dollar and braces; there is no `\u`: write the bytes or the character itself; a bad escape is [L0002] with file, line and column, from `lume check`, `lume build` and `lume fmt` alike (fmt changes nothing in such a file). `lume run FILE [args] -- [args]`: after `--` every word is the program's, and `--` itself is no argument. `lume debug FILE -- [args]` is the same. `lume test FILE... -- [args]` gives the words to every test program of the run (`os_arg_at(1)` on), also with `--jobs`, `--together`, `--changed` and `--watch`; the driver reads none of them. `lume debug --replay FILE -- [args]` gives the words to the program that is replayed, and an editor gives them in the `args` of its launch request (`lume debug --dap`). `lume pkg publish|install [dir] -- [args]` and `lume evolve apply|grow BUNDLE -- [args]` give the words to the `lume test` they start for each file. `lume test FILE` of your project runs the tests of FILE and of your modules; the library's come with the toolchain (`lume test <library file> --own`). The type of a function takes any type in what it is given (`fn(list[int]) -> int`), and a comparison inside a function with no name is a bool.
Open in 2026.51.27: a borrow or a resource that passes through a function the rule cannot see (ledger 542); arithmetic tautologies in a law count as proven (563); HMAC and the hashes of std/hash are not constant time in the key (571).
Changed in 2026.51.27: `arena_destroy(own a)` and the type `Arena`; `lane_none(l)`; a guard of a lock not given back is [O0004]; buffers picked when the program runs are compared when it runs or refused ([O0011], [O0013]); a number inside a list, record or array never keeps memory alive; `--target` decides the file format on every system; a function with `requires` and no `ensures` has no obligation; `lume test` of a kernel runs nothing on the host; std/vault keeps its token in a `secret[str]`.
In 2026.51.26:
Added: `unsafe` blocks and `lume fix --unsafe`; the effect `global`; `arena_take` and the arena readers and writers; `with alloc = a in body`; `buf_wipe`, `text_wipe`; std/sharedmem (`shared_box`, `shared_words`); cleanups that run when a `try` takes a failure; `mem.turns` and `@stack_bound(N)` for kernels; `http_open` / `http_read`, std/sse, std/evloop; std/uikit, std/uidraw, std/uiraster; constructors that belong to their module (`module.Name`); `MANIFEST.sha256` in the package of a user.
Changed: a call that reads or writes at an address, calls the system or a function of C is [E0201] outside `unsafe`; a buffer has one owner that changes it ([O0011], [O0013], [O0014]); a function with an effect row that touches top-level state names `global` ([E0200]); a law that takes a function of state for mathematics is `runtime_checked`; `tls_close` zeroes the connection; an array has 0 to 2^40 places.
Removed in 2026.51.26: the UEFI image of a kernel (written again in 2026.51.27) and a kernel for a machine that is not x86-64 are refused by name (the files written before could not run).

<!-- {% endraw %} -->
