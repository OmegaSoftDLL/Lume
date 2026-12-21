# What may break, version by version

What a program that compiled and ran with the version before may have to change. Every version has its text, also when nothing is known.

How a break comes (LumeDesk, 2026-12-20, ledger 345): a change that makes a correct program fail goes in the first delivery of a week, and is told one delivery before; the versions between bring fixes only. When a word becomes a form of the language, `lume fix --words` renames it in the code.

## 2026.51.26

Since 2026.51.25.

- `os_keychain_available()` answers 0 in a Windows logon session without a vault (one opened by ssh, a service account without its profile); it answered 1 and the put failed. `use keychain` answers "unavailable" there, as before.
- Arenas. `arena_alloc` asks `unsafe` ([E0201]). Use `arena_take` and the `arena_*` readers and writers, or `(unsafe arena_alloc(..))` when a function of C needs the address. The handle of an arena is no longer 1 to 4: do not compute or store it as a slot number. A destroyed handle always stops. Blocks begin at multiples of 8, so many small odd-sized blocks fill an arena sooner. `LUME_ARENA_COLD` no longer freezes an arena that gave an address with `arena_alloc`.
- Memory shared between processes. `Atomic.update(f)` may call f more than once. `Atomic.words` and `par_queue()` are not buffers any more: they cannot be sent between processes, nor be the result of a `par for` body. A guard used after `close()` stops the program. `oidc.mem` is a shared_box; the observe handle has a new field `mk`, `ob_read` lost a parameter.
- `with alloc = x`: x must be a live arena of std/arena; any other value (0, or the record of std/ownership's arena_new) now stops with 'invalid arena handle', exit 12. The body is held to the arena's capacity. @freestanding code is unchanged.
- `heap_stats().used` right after an allocation that made the collector run now counts that allocation (it was too small). An invalid LUME_GC_VERIFY stops the program with exit 12.

## 2026.51.25

Since 2026.51.24.

- The functions of `std/text` (`str_find`, `str_join`, `str_split` ...) need no `use`: a program that calls one and does not define it gets the module by itself (`lume run`, `build`, `check`). A program that defines a function of that name keeps its own. `lumec` alone still asks for the `use`.
- The collector zeroes every slot it finds dead, and `arena_reset` zeroes a secret arena; `lume audit unsafe` lists more kinds (the chameleon, `cabi_*`, `cmem_*`, `buf_shared`, `load*` / `store*`, `sym_addr`), so a program has more lines in its report than with 2026.51.24.
- `--profile release` and `ship`: the key of the protection is the standard SHA-256 of the assembly (it was an arithmetic digest that agreed with SHA-256 on printable ASCII, tabs and line ends only, and took 6 minutes for a 90 MB assembly; now seconds). A program whose texts hold other bytes (UTF-8, accents) gets other bytes in its protected binary than with 2026.51.24; it behaves the same. A program of ASCII texts gets the same bytes.
- The prover proves more: the range of a sized parameter (`x: u8`) and the clauses of a `T ! E` function. A contract that was `runtime_checked` may be `proven` now; one that was proven stays proven.

## 2026.51.24

Since 2026.51.23.

- A range error [T0608] of a written number and an undefined name written in a hole of a text ([R0200], `"{got}"`) are placed where they are written; they were placed past the end of the file, or at a binding of the same name in another module. Tools that read the place of these messages see another line.
- The command table lists `lume audit unsafe` and its `--all`.
- `lume fix --words` renames a name that became a form of the language (`when`, `macro`, `embed`).

## 2026.51.23

Since 2026.51.22.

- `lume build --profile release` (and `ship`) of a program with `pub extern "C" fn` keeps the names of those functions; it failed to link before ([L0001]).
- `lume certify`: a law on `count` of a written text is proven, and so is one that needs `count(p) >= 0` of a parameter; certificates of such programs change from `runtime_checked` to `proven`.
- A Linux or macOS program with exported functions no longer ends at its start (2026.51.22 read the thread register there).
- `gc_library()` answers 0 and leaves the collector off when it is called from a stack the library does not know.
- A kernel: `mem.settle` keeps its values from 8 to 12 MiB (it was 4 to 8, which a kernel with `@interrupt` had partly taken) and copies a shared part once; the boot sector makes the whole BSS zero and the build refuses a BSS past 0x9F000; `mmio_volatile_write*` refuses the whole image (0x8000 to 0x70000).

## 2026.51.22

Since 2026.51.21.

- `dyn Trait`: a program with `impl`s of one method for two types that are the same value when it runs (two `distinct int`, or a `distinct int` and `int`, or a `mod N` and `int`) is refused, [T0404]; before, a `dyn` value of one of them called the `impl` of the other. Make one of them a record.
- `dyn Trait`: `true` and `false` in a list of `dyn` values find the `impl` for `bool`, no longer the one for `int`.
- A function that a program exports and C calls from another thread holds the collector while it runs.

## 2026.51.21

Since 2026.51.20.

- `@soa`: `let snap = ps` and then `ps[i] = p` leave `snap` as it was (a column was shared). A program that counted on the change being seen through the copy sees it no longer.
- `b"..."[a..b]` is a buffer of its own, `b[i] = n` writes the byte and `.bytes()` of a buffer is its list of bytes (all three stopped the program).
- `lume debug --replay` counts a statement of the top level that is not a `let` (a loop, a `print`) as a step: the step numbers of such a program are larger by those statements. `-x` may come after the file, and a program with `use` is replayed with its modules.
- A Windows library (`.dll`) frees its heap and its argument area when it is unloaded, and binds its `extern "c"` functions before its first call.
- A field named `undefined`, or `p.x` beside a variable `x` given `undefined`, no longer refuse a correct program.
- A macOS library named `.dylib` exports its functions (only `.so` did). `lume doc -o=DIR` is `-o DIR`.

## 2026.51.20

Since 2026.51.19.

- `save`, `load` and `export_onnx` of a `type M = model`, and `accuracy`, `dropout`, `clip_grad`, the losses and the functions of a layer in `std/nn`, say that they allocate: a function that
  declares its effects and calls them needs `alloc` in its row ([E0200] tells the row to write).
- Reading the environment is the effect `env`; a row with `io` allows it, so only a row with neither is told another word.
- A function imported from C may have more than 6 parameters; [I0004] is left for the functions exported to C.
- `lume check` refuses what is wrong in the forms of the language ([T....] told while the program is read); it said OK and `lume build` refused it.
- A library (`.dll`, `.so`, `.dylib`) runs the top level of its modules at the first call of one of its functions, prints too. Before, the top level never ran, and
  a constant that is worked out stopped with "top-level value read before its definition ran".
- `impl X` with `fn index` works on values of unknown type too. Own methods with an `own` parameter work on them ([O0012] before).
- `count(b)` and `b[i]` of a buffer answer its length and its byte.
- `lume pkg publish` refuses a version number that does not tell the change: something gone or changed asks for a new major version, something new for a minor one.
- An image of a kernel over 416 KiB, and an ISO over 60 KiB, is refused; a part of it was left out without a word.
- A module that the program names wins over one of the same name that only a library uses.

## 2026.51.19

Since 2026.51.18.

- `/ {}` after a signature is a promise to do nothing, as `/ pure`, and is checked; it was read and forgotten.
- `shard(f)` without numbers is the function divided among the processors, as `vmap(f)`; `shard(f, a, b)` with a function of ints is what it was.
- A function and a method of one name are two: a method `step(mut self)` no longer makes `step(x)`, a function that changes nothing, a call that changes its argument ([T0606]).
- A function that reads or writes tensors has no effect of its own; `rand` and files have theirs. `.+ .- .* ./`, `sum` and `**` on values of a type use its `impl Add`, `Mul`, `Pow`.
- A method may be written in the body of its type. `1e3`, `2.5e-7` are literals of `f64`; they were refused. `{a @ b}`, `{grad(f)(x)}` in a text are worked out.
- `sum(f)` and `product(f)` take a function. A sum of floats in a tensor is made in pieces (pairwise), so its last digits may differ from the sum one by one. `exp` of a tensor is worked
  out by vectors, within one unit of the last place.
- `grad` of a record answers a record of the same fields; `value_and_grad` answers `{val, grad}`.
- Tensors of shapes that do not go together stop with [T0300]; `tensor_matmul_` and others answered a wrong or an empty tensor.
- `csv` tells the line and the column of what is wrong (`col`, `loc`, `csv_err_text`).
- A quotient of written numbers where an `f64` is asked (`let a: f64 = 1.0 / 3.0`, an argument, a result) is worked out as `f64`: 0.3333333333333333. It was the exact
  quotient of seven places, 0.3333333.
- A type may have a method with the name of a builtin and another number of parameters (`meter.read()`); the call was [R0202].
- `sample`, `observe`, `infer` in a program with `use std/prob`, and `with llm.handler = e`, `test llm` in one with `use std/llm`, begin the forms of those libraries.
- `m[-1]` where `m` is a map reads the key -1; it read from the end. An index with several parts reaches `index` of a type of the program as a tuple, and a piece `a..b` in it as `{from, to, ends, step}`.
- In a program with `use std/tensor`, a value that enters a parameter, a field, a result or an annotated `let` of type `tensor[..]` is a Tensor of that number type and shape: another shape stops there with
  [T0300], another number type with [T0604]. A list of numbers becomes a Tensor.
- A field `decimal` or `f64` of a constructor takes only a number: a record, or a Duration as `10.00d`, was accepted there without a word and is [T0001] now. An int goes into an `f64` field.
- `customer_id == 3` in a `query` over a column that may be None is true for `Some(3)`; it was never true.
- `name(x)` where `name` is a parameter or a `let` is always the call of that value, also when some type has a method `name`.
- A bool inside a list, a record or a map, or from a function without a declared type, is written `true` / `false`; it was `1` / `0`. It is still equal to 1 or 0 and `str(b)` still
  gives `1` / `0`. The same for a bool given to a closure.
- `'a'` is written `a`; it was written `97`. Next to an operator, or where an `int` is asked, it is the number, as before. `'a' as int` is the number anywhere else.
- A hole `{c == 'a'}` in a text is worked out; with a quote inside it was left as it is written.
- `_` as the body of a function without `ensures` is refused ([A0001]); it answered 0.
- `f64("3.0") == 3.0` and `f64("3.0") == 3` are true; they were false. The other comparisons do not change.
- `count(m)` of a map or a set is how many it holds; it was 0.
- The count of an `rc` or `arc` goes up where the name is given to another name, a list or a record, and down where a name ends; before only `.clone()` and `.drop()` changed it. `a == b` of
  two of them compares the values inside. `cell(v)` is a word of the language when the program has no function `cell`.
- A quotient of decimals is no longer cut at the places of its operands: `1.0 / 3.0` is `0.3333333` (it was `0.3`), `1.0 / 8.0` is `0.125` (it was `0.1`). With `use decimal` a quotient that does not
  end is rounded in the same way; it stopped the program. `decimal_div_exact` still refuses. For a fixed number of places: `decimal(p, s, v)`.
- `pvec[`, `pmap{` and `pset{` are literals in a program with `use std/persistent`.
- `using` and `unit` at the start of a statement are words of the language when a name follows; a variable may still have these names.
- A type with a trait `Drop` of the program's own is dropped by the compiler now.
- A value of type T where a `T?` is asked becomes `Some(value)`; before it went in as it was, and a `match` on it stopped the program.
- A record written without its type, `{a: 1}`, where a declared type is asked, is looked at field by field: a missing field, one too many or a value of another type is refused.
- `decimal` is a type: an `f64` or a text is not accepted where one is asked.
- `macro` at the start of a line, `when` with a condition, `comptime` with a block and `embed "file"` are forms of the language; `$name` inside `quote` is an argument of the macro.
- `re".."` is a regular expression; a name `re` next to a text was an error before.
- `f[int](x)` on a function with type parameters chooses the type; `t.0` is the first part of a tuple.
- `type A = [B]` is another name of the list; it declared a type that nothing could have.
- A value inside a list, a record or a variant is written by its `impl Show`, as it is alone; it was written field by field there.
- `query`, `table[T]`, `index t by ..`, `unique index` and `persist table` are forms of the language in a program with `use std/data`.
- `(a, (b, c))` is a pattern; it was a parse error.

## 2026.51.18

Since 2026.51.17.

- `prove` and `certify` gave as proven some contracts and laws over texts, `f64` and values without a type (`a + b == b + a` for two texts). A certificate made by a version from 2026-12-14 on
  (2026.51 to 2026.51.17) over such values must be made again; some of them are `runtime_checked` now. `lume agent check` gives [A0001] only for a hole without a contract.
- `print` and a hole `{x}` write lists as `[1, 2]`, tuples as `(1, 2)`, maps as `{a: 1}`, and a value known to be a bool as `true` / `false`. They were `Cons(1, Cons(2, Nil))`, `{_0: 1, _1: 2}`
  and `1` / `0`. A test that compares such a text changes. `str(b)` of a bool is `1` / `0`, as before. This is silent: to see where a program writes a bool into a
  text, build it once with `LUME_TELL_BOOLS=on` in the environment: the compiler names every such function and stops. `str(b)` in the place of `b` gives the old text.
- `{x:.2}` rounds a number to two decimals; it cut the text.
- `0 < x < 10` means `0 < x and x < 10`; it was an error or a comparison with a bool.
- A value outside a range type (`type Age = int in 0..=150`) is refused in a `let`, a field, an argument and a result ([T0608]); it was looked at in fewer places.
- A program whose only top-level code is functions, one of them `main` without parameters, runs `main`.
- `u8`, `u16`, `u32`, `i8`, `i16`, `i32`, `usize` and `f32` are types; a type of the program with such a name is not possible.
- `confine` gives the box its own access to the window station on Windows; a Java older than 11 counts as not installed for the chameleon.
- `lume help` and `lume --help` show a short list; the whole text is `lume help --all` (and `lume help --json` is the same as before).
- `lume check` refuses a shift by a literal outside of 0..63 ([C0012]); only `lume build` and `lume check --full` did.

## 2026.51.17

Since 2026.51.16.

- Nothing known.

## 2026.51.16

Since 2026.51.15.

- `lasm.src` no longer has the function `layout`, an inner step of the assembler: the text is read in blocks now. The command and its options are the same.
- `os_kill_tree(pid)` (`std/process`) answers 0 and does nothing for a process that is not a child of the caller, and for the caller itself. On Linux and macOS that is also so for a
  child whose status was already taken: end the tree before `os_wait_child`. A program that used it for any process of the user calls `os_kill`.
- The crypto and colour builtins use more of the processor; the results are the same.
- A loop over buffers that read outside of one, or overflowed, for a value it then did not use went on without a word; it stops with the error now.
- `lume build --target wasm32-web-dom` works again: the versions from 2026.51.9 to 2026.51.15 refused every program for it.

## 2026.51.15

Since 2026.51.14.

- A text of several lines (`"""`) keeps every line and every space at the end of a line in a program that uses modules. Before, lines that begin with `use ` became empty,
  `priv ` was taken off, and spaces at the ends were cut. A test that compares such a text with what the old version gave has to change.
- `lume fmt` leaves a declaration with a text of several lines as it is written. Look at files the old version formatted: a text in them (a certificate, for example) may have been changed.
- `lume lsp --stdio`: the answer of `initialize` no longer has `protocol`, and `inlayHintProvider` is gone (it was announced and never answered).

## 2026.51.14

Since 2026.51.13.

- `lume build -g`: the line table names the sources as they were written, no longer the one file `<out>.bundled.src`. A script that looked for that name finds the modules.
- `lume build --critical` keeps every function of the source, also those nothing calls, so that `lume tv` can look at each one: the program is larger.
- `-g` together with `--protect`, `--incremental` or a wasm target is refused. Before it was refused with other words or not written.
- Windows: `fs_real_path` of a relative path answers the whole path, as on the other systems.
- `lume debug`: `step` and `next` stop at every line, not only where a function starts or returns, and `break FILE:LINE` stops at that line, not at the start of its
  function. A list is written `[a, b]`, a text between quotes, and `locals` names the variables without a value in one last line. A script that reads the
  answers of the debugger sees the new form.
- `lume debug --dap`: the event `initialized` comes after the answer of `launch` (the program is built then and takes its breakpoints), no longer after `initialize`.
- Windows: the descriptor `dup2(fd, 0..2)` makes stays open when `fd` is closed, as on the other systems. Before, the standard output was closed with it.

## 2026.51.13

Since 2026.51.12.

- The line of a stack trace is the one where the statement begins, no longer that of the `fn`. A program that reads these lines by a machine sees other numbers.
- A contract that does not hold writes the calls after its message, as the other stops do. The message and the exit status are the same.
- A command in a terminal opened by `pty_run` no longer ignores Ctrl-C when the program that opened it does.
- `httpd` with `http3` and `next`: both programs must have `http3`, or neither.

## 2026.51.12

Since 2026.51.11.

- Windows: `os_kill(pid, sig)` ends a process that is not a child of the program, where it answered -3 before. A program that used it on an
  old process number relied on nothing happening.

## 2026.51.11

Since 2026.51.10.

- `lume run --profile` takes `--flame=<file>` and `--flame-memory=<file>` before the source. Without them the profile is what it was.

## 2026.51.10

Since 2026.51.9.

- A program that was refused with [O0001] for using a record or a list which holds a number, a text or a truth value read from a resource consumed since is
  accepted now. No program that was accepted is refused.
- `lume manual ai` and `lume explain` say how far each module can be trusted: each line of a module has one more word, between brackets. The modules of the
  toolchain itself are no longer in that sheet.

## 2026.51.9

Since 2026.51.8.

- `lume check --undecided` and its warning [W0007] are new. Nothing else says it, and no program is refused for it.
- `win_window_live_move` is new and off until it is called.
- `lume channel add` refuses a version that lost a function of the manual when this file does not name it.
- The calls after an error: a line that would repeat the one above it is counted (`  (the line above, 261935 times more)`), and they are written also after a
  stack overflow, an invalid memory access and the heap cap. Who reads stderr of these three finds more lines than before. The exit status is the same.
- `LUME_CRASH_FILE` is a new variable; without it nothing is written to a file.
- The installer waits while a command runs from the folder it would change, and stops with status 3, nothing changed, when that command does not end in
  600 s. `LUME_INSTALL_WAIT=<seconds>` is another limit; `LUME_INSTALL_WAIT=no` writes at once, as before. It applies from the version after this one:
  a command of 2026.51.8 does not look at the mark.

## 2026.51.8

Since 2026.51.7.

- `@capability` in an imported module no longer limits the program, and no longer lets another module `comptime embed`: the module that embeds (or the
  program) has to have the line. A program that counted on the line of a module to limit itself has to write it in its own file.
- `for NAME in ..` begins a loop. `for` is no reserved word: a variable or a function may still have that name.
- `lume check` says the same message at the same place once.
- `lume test --together` is new; without it nothing changes.

## 2026.51.7

Since 2026.51.6.

- `http_parse_url` answers `ok` 0 for a port past 65535 (it answered 1, or stopped with an overflow).
- `yaml_parse`: `\x41`, `\U0001F600`, `\0`, `\a`, `\b`, `\e`, `\f`, `\v`, `\N`, `\_`, `\L`, `\P` and `\ ` between double quotes are the characters they name; they
  stayed as they were written.
- The compiler's [T2101] begins with the function: `[T2101]: in 'name': this value has no field ..`, and is told where the field is read.
- `lume fuzz` is a new command; functions named `fuzz_..` mean nothing to the other commands.

## 2026.51.6

Since 2026.51.5.

- `lume test`: when a test is skipped (only with `skip_test` of `std/testing`) the last line has one more part: `5 passed, 0 failed, 2 skipped`, and
  `--json` has `"skipped"` and the status `"skip"`. Without skipped tests the text is the same as before; `--json` always has `"skipped"`.
- `skip_test`, `skip_without` are names of `std/testing`: only a program that imports it meets them.

## 2026.51.5

Since 2026.51.4.

- `grpc`: the texts of the errors about a message that does not open are shorter ("a compressed message does not open: .."); the status is the same.
  A program that compares them has to change.

## 2026.51.4

Since 2026.51.3.

- `acme`: a certificate may be renewed earlier or later than at a third of its life, when the authority says so; there is one more file beside it
  (`NAME.pem.renew`).

## 2026.51.3

Since 2026.51.2.

- Nothing is known to break. `httpd`: a new connection may wait 2 ms more when every process with fewer connections is at work in a request.

## 2026.51.2

Since 2026.51.1.

- Nothing is known to break. Programs that were refused with [C0012] because of a shift in a branch that never runs compile now.

## 2026.51.1

Since 2026.51.

- Nothing is known to break. A buffer of more than 32 KB begins at another place of its page than the one before it: its address was always 80 past a
  4096 boundary, and no program may count on that. It is a multiple of 16, as before.

## 2026.51

Since 1.2.0.

- `http`: after a 301 or 302 answer to a POST the next request is a GET without the body, as in a browser. Who counted on the body going again
  asks the new address by hand.
- `lume build --target` refuses the `print` of a text on the targets that print integers only ([T0900]). It compiled, and printed 0.
- A name that two visible modules define is refused also inside the hole of a text, `"{f(x)}"` ([W0003]); a name that `use m (a, b)` does not list
  is refused there too ([R0208]). Write `module.name`, or add it to the list.
- A `+` between a text and a number is refused ([T0604]) where the types show it, also without annotations: write `str(n)`.
- The word of a pattern or of a parameter that starts with a capital letter is refused ([P0002], [R0206]): it always meant a constructor, and stopped
  the program when it ran.
- `buf_addr(f(x))`, where `f` makes the buffer, is refused ([R0207]): give the buffer a name first, or its memory may be taken back too early.
- `fs_path_exists` answers 1 for a path that is there and cannot be opened. It answered 0.
- `pty_spawn_as` on Windows refuses to start a shell for another user. It started it as the user who called.
- A handler of `httpd` that calls itself very deep (more than 256 MiB of calls) ends its process. Give more with the option `stack`.
- `lume verify` runs the tests of a module once, in the file that covers it: the number of tests of a file is smaller than before.
- `http` does not send `Authorization`, `Cookie` and the API keys on after a redirect to another scheme, host or port. Ask the new address with them
  by hand when that is what you want.
