# What may break, version by version

What a program that compiled and ran with the version before may have to change. Every version has its text, also when nothing is known.

How a break comes (LumeDesk, 2026-12-20, ledger 345): a change that makes a correct program fail goes in the first delivery of a week, and is told one delivery before; the versions between bring fixes. One kind of fix does break, and it does not wait for the week: a program that was wrong and compiled (a buffer taken for a number, a call to an address that is no function, a secret that decides a branch) is refused in the delivery where the refusal is ready, and its text is here the same day. 2026.51.34 and 2026.51.35 had such refusals in the middle of the week, and this text said they could not: it says the truth now (ledger 987). When a word becomes a form of the language, `lume fix --words` renames it in the code.

## 2026.52.9

- `[W0006]` has a second form, a warning in this version and a refusal from the next one on: a text where one `{` is open and `}}` comes, as in `"{ }}"`. It writes two braces, and the same `}}` in a text with no `{` writes one. Write `}` for one brace and `\}\}` for two (LumeForge 22).
- `lume build --target lumb` writes version 2 of the container (the fifth byte is 2): the whole language, not only integer functions. `lume run` of this version runs the files of version 1 too; a `lume` older than 2026.52.9 does not run the new ones.
- `-o X.wat` writes every function of the file that fits (over whole numbers), with the functions they call and the stops of a native program; it held the first one alone. With no function that fits it is refused.
- A decimal and an integer of the same value are equal now: `5.00 == 5` is true, and so are `[1.50] == [1.5]` and a record that holds them. A program with an `impl Ord` in it answered false to `5.00 <= 5` and `5.00 >= 5`; it answers true. Look at a filter or a `delete` that compares a decimal with an integer: it takes the rows it left out before.
- `lume tv`: the field `finding` of the report comes after `reason`.
- A function of the library that answers an amount has its type written (`str_find`, `strb_len`, `cron_next`, `kv_count`, `dt_offset`, `fs_mtime_ns` and others): in a function with every type written, `if str_find(t, w, 0) then` is refused ([T0601]). It took -1, "not found", for true: write `>= 0`. The functions that answer yes or no go on as they were, in both forms.
- Windows: `os_kill` of a child that called `os_exec` ends the program that took its place. It went on before.
- std/httpd, std/session and std/persist: what a program gives them is checked by type. A list of functions where a list of routes goes, a function where the list of `httpd_app` goes, a number as a cell of `persist_set` are refused by `lume check` (they stopped at run time, or served nothing). A handler is `fn(HttpdRequest) -> HttpdAnswer`.
- `lume check --json` has the warnings in `diagnostics`, with `severity` "warning" and `ok` true: a script that takes every entry for an error must look at `severity` or at `ok`. It answers `"ok":false` where `lume check` ends with an error for [W0006] or for the `[check]` of lume.toml; it said `true`.
- `lume test` refuses what `[check]` of the lume.toml of the project refuses (types, braces, delivery), as check and build do. `lume prove` refuses them too, with status 3.
- A process made by `loop_aside` of std/evloop has the variable LUME_SUPERVISOR and sees when the program that made it ended: `httpd_run` and `jobs_run` in it end then. They went on alone on Windows and macOS. On Linux it gets SIGTERM in the place of SIGKILL.
- A contract or a law over a text, a record, a list or a variant that a value of the code breaks is refused by `lume check` and `lume prove` ([V0001], with the value). It was let through and stopped the program when the value came.
- A comparison of decimals with zero was wrong in a program that uses std/decimal, std/table, std/persist or std/query: `0.00 < 0.05` was false there. It is right now; a filter, `money_cmp` and an order of rows that had a zero in them can answer otherwise than before.
- A `cell[T]`, a signal, a promise or a weak is no longer taken where `T` is asked, nor `T` where one of them is (`[T0001]`, `[T2001]`, `[T2002]`): write `c.get()`, or `.await`. A name that holds a list is refused where a number or a text is asked. What an `async fn` gives is a `promise[T]`. Each of these stopped the program when it ran.
- [W0023] is new: a decimal written with 16 digits or more in a product (`x * 0.7071067811865476`). A warning: past 18 digits such a product stops the program, as before.
- `lume check` tells errors of names and of types in one answer. It told the ones of names first, and the ones of types when those were gone.
- A function of the program or of the library with no result type written, whose body always gives a text or always gives a number, has that type for who calls it: `half(str_trim(s))` with `half(n: int)` is refused with `[T2001]`. It compiled, and stopped at run time. A function that gives 0 or 1 as an answer yes / no keeps both uses.
- `ui_use_theme(0)` gave the theme of the system without being written anywhere; it is refused (`[T0616]`), and `ui_follow_system()` is the name for it.
- What a builtin asks of its arguments is known to `lume check`: `buf_get("a", 0)`, `chr("a")`, `fs_read_file(5)` and about 80 more are refused with `[T0604]`. Each of them stopped the program when it ran. The same is asked of the parameter of a function with no types written that always hands it on, through any number of functions: `fn a(x) = slice(x, 0, 2)`, `fn b(y) = a(y)`, `b(5)`. A function that looks at what it was given first (`if`, `match`) is left alone; `fn f(x: any)` is the way to say that anything may come.
- `ecdsa_verify` of std/tlspki, and so the check of certificates, refuses a signature that is not strict DER (a zero too many in front, a long length, bytes after the end). `lcs_p256_verify` always did.
- An installation signed by a key (`lume package user --sign`) takes no unsigned package: `lume self update --unsigned` does.
- `count`, `slice`, `ord_at` and the other builtins that read a text or a list refuse a parameter written `int` or `bool` with `[T0604]`. It compiled, and stopped at run time.
- std/text, std/csv, std/hash and std/json declare the types of what their functions take and give: `StrBuilder`, `CsvRead`, `JsonRead`. A program with a type of one of these names keeps its own.
- A condition that is wrong in several functions is told for each of them (up to eight), not only for the first. A script that expects one error a run must read them all.
- `lume build` of an example inside the installation leaves out what it does not reach, as anywhere else: the program made is smaller.

- `lume build --cert` of a program with std/deflate or std/http ends with status 0 when the rest is proven, and `lume verify-binary` answers `verified` without `--except`: the two laws of std/deflate that are not proven are marked `@tested(test_name)` and have the status `tested` in the certificate, a new word there. `tested_laws` in the answers names them. A reader of certificates that knows only the old words must learn it, and one that wants proofs only must refuse a certificate with `tested_laws`. A command with `--except=` and their names still works, and answers `verified`.
- `@tested` is a new attribute, above a `law` ([V0025], [K0029]).
- std/web, std/html and std/pgsql declare types: names begun with `Js`, `Web`, `Html` and `Pg`. The node, the attribute and the command of a page carry the type of the program's messages (`WebNode[M]`, `WebAttr[M]`, `WebCmd[M]`), so `h_on("click", 3)` beside `h_on("click", Add)` in one view is refused; the header of a request is `{key, val}`; a value for `$1` of a statement stays free (`[any]`), the text of the statement does not. A program that declares a type of one of these names keeps its own.
- `let a: any = if .. then 5 else "five"` and a function with `-> any` may give two types in two branches. They were refused with [T0001] or [T0606].
- A program built for macOS is position independent (`MH_PIE`): the system places it at another address each time, and its constants cannot be written. A debugger script with a fixed address of the program needs the place of this run.
- Building for Linux or macOS on Windows a program that names a library (`## @link`, std/cabi) works: it stopped with "the assembly has no Windows library list".
- Which function `x.f(a)` and `f(x, a)` call when a name has more than one meaning is written now (manual, "How a name is found"), and three cases change: (1) a function of the program with the name of an operation of the library (`fn get(s: Shelf, k: str)`) serves the type its first parameter declares, and a map, a list or a text keeps the operation of the library (it lost it, in the whole program); (2) after a point the name is never a local variable (`let area = 2` and then `p.area()` stopped with "no field '__fn_id'"); (3) a field that holds a function is called before a function of the same name, whatever number of values that one takes.
- std/uikit, uidraw, uiparts and the other modules of screens declare types: `UiThing`, `UiEvent`, `UiMsg`, `UiWindow` and the other names begun with `Ui`. A program that has a type of one of these names keeps its own; one that gives a screen function something else than it takes is refused with [T0616] where it stopped at run time.
- [T0616] looks inside a list written in place, inside what a `match` or an `if` answers, and at the types with parameters (`Option[int]` given where `Option[str]` is wanted; `lume build` says [T0001]). It compiled, and stopped or answered wrong at run time.
- The message of a type error names the function it is in (`in 'total': ..`), and the one of a `match` with no arm for a value names the constructor, the function and the line of the program. A script that compares the whole text must be changed.
- [W0022] is new and only told by `lume check --no-any`. std/noany is a new module.
- `lume new client`: a function whose body is a form takes a record of the client (`payload: ShopLoginForm`), and no list of `{k, v}`; the client and the bodies have types (`c: ApiClient`), so the client passes `[check] typed = "public"`. A client written before goes on as it is; written again, its calls with a form change.
- [T0616] a list or a record written in place (`f([{a: 1}])`, `f({a: 1})`) is refused where a record, a list or a plain value is wanted and the two can never meet. It compiled, and stopped at run time.
- std/json, std/persist, std/httpd, std/session and std/apiclient declare types: `JsonValue`, `JsonField`, `PersistTable`, `PersistColumn`, `HttpdRequest`, `HttpdAnswer`, `HttpdFile`, `HttpdPart`, `HttpdSpan`, `HttpdSession`, `HttpdSessionStore`, `ApiClient`, `ApiPair`, `ApiPart`. A program with a type of one of these names qualifies it.
- `fs_mode` on Windows answers 384 (448 for a folder) for a path that only its owner, SYSTEM and Administrators reach also when that comes from the folder it is in, as in the folder of a user; it answered 420 (493). `fs_is_private` is as it was: it asks for permissions the path does not take from a folder.
- std/winsys has new names: `ws_readers`, `ws_writers`, `ws_only`.
- std/confine on Windows: what `read:` and `write:` give is of one run, as on Linux. A box that wrote in a folder in one run and does not name it in the next one is refused there now: name the folder in the limits of each run that needs it.
- A type name nobody declared, in the parameters or the result of a function or (begun with a capital letter) in a case of an `enum`, is refused with `[T0619]` and the nearest name. It was taken in silence, and the calls of that function were not checked. A file that names a type of a module it does not import adds the `use`; `list`, `map`, `string` and the like are no types here (`[int]`, `{str: int}`, `str`). A generic kind in small letters that does not exist (`lst[int]`) is still taken.
- A `var` changed only inside an arm of a `match` or a branch of an `if` whose value goes to a name is accepted ([R0209] before). A loop that puts new buffers in the elements of a list (`xs[i].b = buf_new(9)`) is accepted ([O0011] before).
- A field written twice in a record type is told at its own file and line, with the name of the type ([D0002]).
- `asm`: an operand with no register of its own (`a = x`, written `{a}` in the text) is given a register that the text of the `asm` does not name. Before, it could be given `rsi` while the text wrote `mov rsi, ..`, and the value was lost; a program that counted on the register such an operand got (it was never said which) gets another one.
- The note of effects of a program with `@syscall_of` has a seventh line, `names os:N:name ..`; a program without it has the six lines.
- A text or a list given to a parameter whose type is written is refused by that type again: `fn half(x: int) -> int = x / 2` called with `"ten"` answers `T2001` in `lume check` (`T0001` in `lume build` and `lume run`), as every delivery up to 2026.52.5 did. In 2026.52.6 to 2026.52.8 it answered `[T0604]`, the refusal made for a parameter with no type, and its fix-it asked for a type that was written. `[T0604]` stays for a parameter with no type written (`fn half(x) = x / 2`). A script that looked for `T0604` in the typed case looks for `T2001` again.
- `[W0003]` names only the modules the file of the use sees: a module with the same name that the file does not import is no longer in the first line, in `defined at` nor in `sees`. What is refused and what is taken does not change.
- `[W0006]` is refused now: a text of the program with `}}` and no open `{` before it stops `lume check`, `build`, `run` and `test` with status 3 and `lume: error [W0006]` (it was a warning, and the program ran). What those two characters write depends on the rest of the text, so the same text cut at another `+` printed another thing. Write `}` for one brace, `}}}}` for two. To keep a program as it was while it is corrected: `LUME_W0006=warn` in the environment, or `braces = "warn"` under `[check]` of lume.toml (`"off"` says nothing). A file of a package under `lume_modules/` is only told. What a text writes did not change.
- std/regex remembers the places where a search failed. The answers are the same (compared with 2026.52.8 on 6800 patterns made at random, 13 texts each: search, groups, find all, replace, split); a search that took seconds or minutes ends in milliseconds. A program that counted on a search being slow, or that used `re_search_max` to be told `limit` on such a pattern, gets the answer instead.
- The note of `lume build --effects` has six lines of text, it had five: `jumps yes|no` comes after `calls`. `checked` has a third word, `calls` (every `unsafe` of the program is an `asm` of a call of the system). A kernel that reads the note by the number of its lines, or that takes any word but `yes` as `no`, goes on right; one that compares the whole text of the note with a kept one sees a change.
- `at` after the type of a field, inside `@region(n) type T = record { .. }`, is the place of the field. Nothing else reads `at` this way; `@region` was no attribute before.
- A program that calls `lume_build()` and defines no function of that name gets the one the driver writes. A program with its own `lume_build` keeps it.
- A task (`let h = s.spawn f()`) has a type of its own, `task[T]`: `h + 1`, `"n " + h`, `h == 4` and `need(h)`, with `need` written over `int`, are refused at the check ([T0604], [T0616]); they passed and stopped, or answered wrong, when they ran. Write `h.await` (ledger 1115).
- The functions of the library have written types where they had none. A call that gives one of them a value it could not use is refused by `lume check` ([T0604], [T0616], [T2001]); it stopped when it ran (LumeForge 37, ledger 1018, 1044, 1096). A program that ran is not refused by this.
- A function of the program called `cell`, `signal`, `promise`, `rc`, `arc`, `weak`, `panic`, `assert`, `todo`, `sleep`, `len`, `sum`, `range` or `sorted` is that function in the modules that see it. The library, and the other modules, keep the meaning of the language: std/http called the `cell` of the program.
- `"{5..}"` in a text is the range with no end again (2026.52.6 to 2026.52.8 refused it with [P0002]).
- The place of an array `[T; n]` of a layout (`@repr(c)`, `@packed`, `@region`) reached through a pointer is tested when it is no number written in the program: a place below 0 or from `n` on stops with `[T0608]` (it read or wrote the memory after the array). An array of one place or none is left as it was.

## 2026.52.8

- A kernel with threads: `mem.heap_size()` answers the size of the heap (it answered the end of the free stretch in use, a smaller number), and `mem.heap_used()` counts also the values held in place above the point where new ones are made. A kernel that compared the two to know how much is free sees more free memory than before, and the right amount.
- A kernel whose first thread is born inside a `mem.turns` or a `mem.within`: what was made since the outermost of them began is given back afterwards (it stayed for ever). Nothing to change; `mem.heap_used()` goes lower.
- `mem.give_back` is a new name of std/mem. A program with a function `give_back` of its own and `use std.mem` names it `mem.give_back` or its own module, as with any name in two modules.
- `crypto_chacha20_xor`, `crypto_poly1305` and `crypto_sha256_blocks` take a byte buffer as their data. A program that gave a buffer there stopped with "not a str"; it runs now.

## 2026.52.7

- Windows: a private file or folder (made with mode 0600 or 0700: `fs_write_private`, `fs_mkdir_private`, the tables of std/persist) that a program inside a box of std/confine makes has one more row in its list, the application container of that box, so that the program can open again what it made; `fs_is_private` answers 1 for it inside the box. Outside a box nothing changes: the list has the user alone.

## 2026.52.6

- `lume certify` checks the term of a law over a truth value: a file that was `unverified` only for such a law is verified. Nothing that was verified changes.
- The answer of `lume prove --json` may have `"why"` in a law that is `runtime_checked`, and the one of `lume certify` `"not_checked"` and `"reason"`. A reader that refuses a field it does not know must learn them.
- A hole of a text that ends too early (`{n + }`) is told as a hole, at the line of the text. It was a parse error before too, told at the end of the program.
- `LUME_W0006=error` makes the warning of `}}` an error. Without it nothing changes.
- A call that gives a text or a list to a parameter the function always uses in arithmetic (`fn half(x) = x / 2`, `half("ten")`) is refused with [T0604]. The program stopped at that call before. A test that makes such a call on purpose, to see the program stop, gives the value through a parameter written `any`.
- `lume.toml` may have `[check]` with `typed = "public"` or `"all"` ([T0617]) and `braces = "error"`. Without the section nothing changes.
- [W0021] is a new warning: a module found in the folder above the one that has `lume.toml`. The module is used as before.
- std/confine on Windows takes `write: [folder]` (it refused it): the folder gets one row for the container of the box, taken away when the box closes.
- `re_check("a{2,1}")` answers a message (it answered ""), and a pattern with a least above its most is refused where it was taken as one that never matches.
- std/http: a URL with an IPv6 address between brackets is read; the policy `"https+public"` is new.
- The line `calls` of the note of `lume build --effects` has `any` where it had a number, or nothing, for a program whose `asm` writes bytes among its instructions (`.byte 0x0f, 0x05`), uses `int` or `sysenter`, or changes `%rax` between the number and the `syscall` by an instruction that is not a plain one (`xchg`, `mul`, a part of the register). The note of a program without such an `asm` is the same.
- An installation on Windows is made whole beside the one in use and the two folders change places; the folder gets exactly the files of the delivery. Nine files that older deliveries had left in `compiler/stage1` of an installation, and that are not of Lume, are no longer there: `block_native_smoke.src`, `calc_native.src` (its functions `scan`, `expr`, `prog`), `decimal_lumec.src`, `decimal_native.src`, `e1_bad.src`, `query_test.src`, `table_generic_bad.src`, `table_test.src`, `toplevel_let.src` (its functions `shadow`, `inner`, `after`). No module of the library and no command used them.

## 2026.52.5

- Windows: an install adds one row to the list of who may open `bin`, `build/bin`, `compiler` and `stdlib` of the installation: the application containers may read and run what is there (never write). It is what lets a program run by `std/confine` be `lume` itself. To take it away: `icacls FOLDER /remove *S-1-15-2-1`.
- `std/regex`: nothing changes for a program that does not ask for a limit; `re_check`, `re_search_max` and its sisters are new names of the module.
- New modules of the library: `failure`, `mcp`, `appshare`. A program with a module of its own of one of these names keeps its own (a file beside the program comes first).

## 2026.52.4

- A law about a function that branches on a truth value may be `proven` where it was `runtime_checked`; a false one gets its counterexample or stays `runtime_checked`. Nothing that passed fails.
- The note of `lume build --effects` has five lines (the new one, `calls ..`, is the last): a reader that asks for exactly four must take the fifth.
- `std/confine` on Windows: `read: [..]` was refused and is granted now; `write: [..]` is still refused there, with another message.
- A command run from an installation its user cannot write in no longer fails: its work files go to `lume-cache` in the temporary folder of the user.
- The cache of the commands is kept under 2 GiB (`LUME_CACHE_MAX`): an old entry that goes is made again when asked for, so a build that was kept may run again once.
- `--outside=required` is new. Without the word the exit status is as before.
- With `LUME_CACHE_DIR` set, the work files of a command are written under that folder and no longer under `/tmp`.

Since 2026.52.3. Nothing known breaks.

## 2026.52.3

- A function marked secret (a name `secret_*`, `ct_*`, `@secret`) no longer wipes a value that it got from a function which also gave it away under another name (to a cell, a record): the value stays as it is. A program that read zeros there by mistake reads the value now.
- The message of `lume fmt --check` and of `lume verify` for a file that is not in the canonical form is longer: it names the command that writes it. A script that compares the whole line has to change.
- `lume certify --outside` writes one line on the standard error when the judges of `formal/lean` did not run. The exit status is the same.
- `fn f(x) = print x` on one line is refused as before ([P0003]); the message says now that `print` is a statement and what to write.

Since 2026.52.2. Nothing else known breaks.

## 2026.52.2

- A file with `use ../protect/update` that writes `update.Hands(..)` is no longer refused with [W0003] when two other modules define a function `update`: the word names the module there. Nothing that compiled changes.

Since 2026.52.1. Nothing known breaks.

- `lume build --effects` and `lume effects` are new. A program built without the option is the same bytes as before.

## 2026.52.1

Since 2026.52. Nothing known breaks: two things that 2026.52 broke work again.

- A program with `pmap{..}` or `pset{..}` (std/persistent) compiles again: 2026.52 answered [R0200] "call to undefined function 'pmap_of'" (the cut of the library took the function the compiler calls for that form).
- `lume genesis` answers 8 of 8 targets again (`x86_64-windows-pe` was counted as refused in 2026.52).

## 2026.52

Since 2026.51.35. The first delivery of the week.

- A file named `.lume-version` in the folder of a command, or in a folder above it, now chooses the version of Lume that runs the command. A project that had a file of that name for another use has to rename it.
- The message of a product of two decimals that does not fit is "lume: decimal error: the product of two decimals does not fit .." (it was "lume: integer overflow"). The status is 3 as before.
- A kernel without threads: `mem.turns` gives back what the turns made when half of what was free is taken, and now also when what is left is less than twice the largest turn so far. The bytes of a text or of a buffer made before the loop no longer keep a turn from being given back (they did when they looked like an address of the turn, and the heap filled). A kernel whose loop passed only because nothing was given back, and that reads a value of a turn through an address it kept as a number, reads memory that was given back.
- `toint` of a value written as `int` or `f64` gets the warning [W0018] (`toint` reads a text; of a number it stopped at run time with "integer overflow"). The build goes on.
- A program of a system that calls a function of std/kernel, or the kernel side of std/mem, stops there with "a call of std/kernel runs in a kernel only" (it did not link: [L0001] undefined symbol `__lume_kcpu`).
- `lume build --cert` ends with status 3 when a contract or a law is not proven, also when all that is not proven is of the library of Lume (it ended with 0 there since 2026.51.29). The program and `<out>.lcert` are written as before. A 0 was read as "proven" by scripts and by AI agents that did not ask `lume verify-binary`. To take the unproven ones of the library by name: `lume build --cert --except=NAME,NAME`, which ends with 0 and whose certificate `lume verify-binary --except=NAME,NAME` answers `verified-except`. A program that imports std/http, std/httpd or std/uikit has two today, of std/deflate: `--except=inflate_gives_the_bytes_of_the_stream,deflate_stands_for_its_input`. `lume cert-attach` answers `"ok":false` in the same case.
- `lume build --profile release` and `--profile ship` refuse a program that uses a module of research (`ai_runtime`, `capsule`, `lconcurrency`, the `lume_*` engines) with [E0221]. Any other build says [W0017] once and goes on; `LUME_W0017=off` silences it.
- The middle word of how far a thing can be trusted is `tested` (it works and has a test or a gate of its own). A script that read the old word in `lume --help --json`, in `lume <command> --help` or in the status cell of the reference reads `tested`.
- Inside a text, `{a, b}` with a comma outside parentheses and brackets is plain text; it was [P0002]. `{f(a, b)}` and `{xs[i, j]}` are values as before. A text that relied on the error has none.
- A function or a law of the library that nothing in the program names is left out of the bundle every tool reads (`lume check`, `build`, `test`, `prove`, `certify`): its lines are empty there, the line numbers are the same. A certificate lists the obligations of what the program reaches, no longer those of every function of every imported module: a script that counted the obligations of a certificate counts fewer. `LUME_PRUNE=off` gives the old bundle. A file of the tree of Lume itself (the installed tree or a clone) is read whole as before, since `lume test` of one runs the tests of the modules it imports; `LUME_PRUNE=on` cuts there too.
- The rows of `lume manual ai for <word>` have one more cell, how far each module can be trusted.
- `skills/lume/SKILL.md` is a short text that sends the reader to the installed `lume`; the long one is gone. `skills/lume/references` stays.

## 2026.51.35

Since 2026.51.34.

- [T0001] a buffer given where a number, a text or a truth value is written is refused: `fn f(a: int) = a` with `f(buf_new(4))`, `let n: int = b`, also through a function without types, a field or a closure. It compiled, and what came back was a second name of the buffer that the rule of one owner did not see. Write the type of what it is (`a: buf`), or leave the type out. A number that stands beside a buffer in a record is a number, as before.
- [T0616] an argument whose parts are of another type than the written ones is refused: a list of texts for `[int]`, a `Box[str]` for `Box[int]`, a function of texts for `fn(int) -> int`. It compiled, and failed later or gave a wrong answer.
- [T0615] a field read from an option (`Some(..)`) is refused: take the value out with `match` first. It had the code [T0607] in some places.
- A word that `lume adapt` does not know as the name of a system is taken for a thing to look at (a file, an address). A script that waited for the old error gets another one.
- `wasm_load` takes modules with exceptions and tail calls that it refused, and `wasm_call` may answer the new kind `throw`.
- `lume tv` tells more functions `validated` or `rejected` that it told `unsupported`: those that call themselves, and those that read or write a device. A script that counts the unsupported ones finds fewer.
- Kernels with threads: `mem.turns`, `mem.within` and `mem.settle` give memory back after `kernel.ctx_new`; `mem.settle` stopped the kernel there. An address of a value that a kernel keeps as a number in memory that is not its own (a page, a device) does not hold the value, as it never did without threads.
- The first sector of a kernel image has a written format now (the top of std/bootslots.src). It had changed in 2026.51.34 without a word here: the sector where the program begins is at byte 244 and the one of the second stage at byte 280.
- Windows: a call by address (`ws_vcall`, `sys_call(1011, ..)`, a callback given to the system) must name the first byte of a function: one of a library, one the program exports, or code the system was told of. Any other address ends the program with the status 0xC0000409; before, the processor ran what was there. Code that a program writes itself, in memory of `VirtualAlloc` with the right to run, may be called as before.
- `aarch64-linux-elf`: a program is `ET_DYN` and stands at a place the system chooses. A tool that looked for its code at 0x400000 must read the headers.
- macOS: the constants and the code of a program are read-only; a write there stops the program.

## 2026.51.34

Since 2026.51.33.

- A comparison with a NaN no longer stops the program: `< > <= >= ==` answer false, `!=` answers true. A program that counted on the stop asks `is_nan(x)` first; [W0011] shows where a number made from bits is compared and nobody asked.
- `t[0]` on a tuple reads its first part. It stopped the program.
- A line that begins with `(`, `{` or `-` after a complete `let` is a line of its own. If it was meant to go on with the line before, put the operator or the open parenthesis at the end of that line.
- An executable of Linux (x86-64) or Windows stands at another address in each run. `readelf -h` says `DYN`, no longer `EXEC`. An address written down in one run (a log, a script of a debugger) means nothing in the next: build with `-g` and give the debugger the file. A tool that asks for 0x400000 in the file does not find it.
- Its code can no longer be written, nor its data run (Linux). A program that wrote over its own code with `unsafe` ends with a fault.
- std/web has the new name `h_on_keys`. A program that imports it and has a function of that name writes which one it means ([W0003]).
- A place of std/pgsql, std/redis, std/nats, std/amqp, std/kafka and std/mysql that only begins with `127.` (`127.evil.com`) is no longer taken for this computer: TLS is asked for.
- [T0605] a function kept in a record is called with the number of arguments it has. A wrong number compiled, and stopped the program or gave a wrong answer.
- [T1001] and the names of constructors: two modules may each have a constructor of one name, and `module.Constructor` says which one, in patterns too.
- [D0002] a `let` or a `const` and a `fn` of one name in one file is an error. The function was used, or the value, with no word of it.
- `get(0)`, `at(0)` and the like call the function a `let` of the place named so, not the function of the library.
- New warnings, each silenced by `LUME_<CODE>=off`: [W0014] a `match` over names that no type has, [W0015] `{k: 1}` where `k` is a value of the place, [W0016] a loop of a kernel that makes a value at each turn.
- The field `fix` of `lume check --json` is empty when there is nothing concrete to say (it repeated the message). `edit` holds the change to make, when there is one.
- `lume prove` writes `proven` and `not_proven` after `ok`, and the names without a proof on the error output. The status is the same; `--strict` makes it fail.
- Kernels: `mem.current_pages().install(page, at)` stops for an address below 512 GiB (`0x80_0000_0000`): since this version a kernel sees the whole memory and the devices there, each at its own address. Give a page of your own an address from there on, as `examples/future/14_kernel_freestanding.lume` does
- Kernels: an exception that nothing catches writes its name, the address and the calls, and stops (the machine started again without a word). Writing to the code of the kernel, or running its data, is a page fault. A write to an address inside the image of the kernel is [K0005] or a stop. What asks an operating system is [K0028] in `lume check`, with its line; it was a name missing at the link. [K0006] refuses only the recursion a kernel reaches, and takes it in the last place.
- `Cons(x, none)` in a pattern gives the rest of the list the name `none`. It was the constructor `None`, which never matched.

## 2026.51.33

- Nothing is refused that 2026.51.32 takes. [W0013] is a new warning: a statement such as `xs.push(4)` on a parameter or a `let` changes nothing, since `push` answers the
  new list. Write `let ys = xs.push(4)`, or make the name with `var`. `LUME_W0013=off` leaves the warning out.
- On Linux `lume build` prints the warnings [W0100] and [W0013], which only `lume check` printed. The status of the command is the same.

## 2026.51.32

Since 2026.51.31.

- std/tls has new names: `tls_options`, `tls_open_with`, `tls_upgrade_with`, `tls_peer`, `tls_peer_chain`, `tls_version`. A program that imports it and has a function of the same name writes which one it means ([W0003]). What was there does what it did: no list, no OCSP and no TLS 1.2 unless `tls_options` asks.
- The text of the refusals with the alerts 40 and 70 names the option of TLS 1.2 now. A program that compares the whole text of `err` looks at its beginning.
- std/tlsd has `tlsd_crls` and `tlsd_staple`; std/httpd has `httpd_cert_stapled` and the option `clients_crl`. The options of httpd come from `httpd_options` and a certificate from `httpd_cert`: a program that wrote the record `{cert: .., key: ..}` by itself uses `httpd_cert(cert, key)`.
- std/crl, std/ocsp and std/tls12 are new modules. A file of a program with one of these names is found first by `use crl`, as always; `use std/crl` is the one of the library.
- `inflate_buf_max` of std/deflate has no `ensures` of its own: what it said (no more than `max_out` bytes when `ok` is 1) is proven in `ib_fits`, through which each answer goes. A contract of a program that was proven from that `ensures` is checked when the program runs.
- `lume verify-binary` answers as before; `--except=` is new.

## 2026.51.31

Since 2026.51.30.

- Secrets, [C0009], told in 2026.51.29. A read or a write at a place that a secret tells is refused also in `ord_at(t, s)`, `list[s]`, `buf_get(b, s)`, `buf_set(b, s, v)` and their forms of 8 bytes, `buf_slice`, `buf_to_str`, `buf_copy` and `atomic_xadd64`, as `at(t, s)` and `slice` are. Go over all the entries and keep the one that is wanted with arithmetic. `base64_encode`, `base32_encode`, `lcs_hex` and `password_hash` take a secret as before.
- Buffers, [O0013]. A function that gives a buffer to a function value it was handed and then uses the buffer by another name (`fn tw(f, b) = let c = b in let z = f(b) in buf_get(c, 0) + z`) is refused where it is called with a function that changes the buffer. Use one name, or make the second with `buf_slice(b, 0, buf_len(b))`.
- `lume test FILE` of a file with no test of its own checks the file: it ends with 1 when the program does not compile. It ended with 0 and did not look.
- std/qr is a new module, with the names `qr_encode`, `qr_encode_as`, `qr_at`, `qr_rows`, `qr_svg` and `qr_path`: only a program that imports it sees them. A file of a program named `qr` is found first by `use qr`, as always; `use std/qr` is the one of the library.
- std/winsys has new names (`svc_options`, `svc_install_with`, `svc_config`, `svc_recovery`, `svc_set_recovery`, `svc_set_account`, `svc_allow_logon`, `svc_account_sid`, `svc_set_status_preshutdown`, `win_account_sid`, `win_user_sid`, `fs_acl_sddl`, `fs_service_access`, `fs_write_service_for`, `fs_mkdir_service_for`). A program that uses it and has a function of the same name writes which one it means ([W0003]). `svc_install`, `svc_set_status`, `fs_write_service` and `fs_mkdir_service` do what they did.
- std/saml has new names: `saml_who`, `saml_logout`, `saml_logout_why`, `saml_logout_request`, `saml_logout_response`, `saml_slo`, `saml_slo_check`, `saml_slo_answer`, `saml_end`, `saml_ended`. A login works as before; nothing of the logout is on until `slo` is set. `saml_new` takes 1 MiB more of shared memory.
- `?` in a loop of a function that is not declared to fail is [T0605]. It was taken, and the program stopped when it ran and the call failed. Declare the failure (`-> int ! str`) or look at the answer with `match`.
- `module.name`, where a local variable or a parameter has the name `name` too, is the value of the module. It was the local variable, without a word.
- `main` is not run again at the end of a program that calls it in a `let` at the top (`let x = main()`): it ran twice.
- `+` on a list that began as `[]` and grew with `push` is [T0604] when it compiles; it stopped when it ran. `+` never joins lists: `use seq` and `seq_concat(xs, ys)`.
- `jv_f64(x)` of std/json takes an `f64`. An `int` is converted, as for each parameter declared `f64`.
- std/math has new names: `parse_f64`, `parse_int`, `less`, `less_eq`, `greater`, `greater_eq`. A function of that name in the file that imports it is the one that is meant there, as before; one in another module that both are used from is [W0003].
- Two new warnings, which stop nothing: [W0012], a task given a function that nobody calls (`LUME_W0012=off`), and [W0011], a number made from bits compared without asking `is_nan` (`LUME_W0011=off`).

## 2026.51.30

Since 2026.51.29.

- Nothing that is known. The proofs of the 80 files with contracts or laws of the repository are the same, one by one, and no source that 2026.51.28 takes is refused.

## 2026.51.29

Since 2026.51.28.

- `lume morph` of Go, C, Rust, Java and C#: a module made again may differ from the one made before. An overflow of a Go `int` / `int64` and of a Java / C# `long` wraps, as it does there; it stopped the program. A C `int` has 32 bits and stops past them; it had 64. A parameter out of the range of its type stops the program. A list or a structure that a function changes comes back in its result. Refused now, by name, because the answer before was wrong: a constant or a function the file gives twice (also under `#if` and `#else`), a change of a variable of the file, a C variable read before it has a value, a write in an array the source sees through a second name too (`b := a`, a part of a slice given to two names, a structure given by value whose array is written), a second name for a pointer, a Rust `&mut` kept in another value. Python, JavaScript, Pascal and Clipper give the same bytes as before.
- A program started by a bare name, `os_run("tool", ..)` and every other start: the folders of PATH come first now and the current folder last; before, only the current folder was looked at. Where both have a `tool`, write `./tool` for the one of the current folder.
- Windows: an argument given to a `.bat` or `.cmd` that cmd.exe would run or change (a quote, a new line, `%NAME%`, or one of `& | < > ^` in a word without blanks) is refused with status 32512; before, cmd.exe ran what came after the `&`. std/pty, std/process and std/winsys import std/hostio.
- `lume build --cert` writes `<out>.lcert` also when something is not proven, and ends with 0 when all of that is of the library of Lume (it ended with 3 and wrote nothing). A script that took the file, or the 0, for "all proven" asks `lume verify-binary`, which refuses it.
- std/oauth, std/apiclient and std/ocr are new modules: a file of a program with one of these names is found first, as always; write `std/oauth` for the one of the library.
- `lume test FILE` of a program keeps the compiled test program and uses it again while no file of it changes. The program itself runs each time.
- std/dbvalue is a new module: a function of a program whose name begins with `dv_` keeps its name. A parameter given as a text to std/sqlite, std/pgsql, std/postgres, std/mysql or std/duckdb is bound as before. A value that is not a text stopped the program before; it is bound under its own type now.
- `buf_len` of a buffer that was given away with `own` is refused, [O0001], also under a second name of it (`let c = id(b)`), and so is that name given to a function of the program. Ask the length before, or use the buffer that comes back.
- Buffers at the top level, [O0013]. `let b = buf_new(4)`, `let c = b`, a change through b (written there, or made by a function that names b) and then a use of c is refused, as it was inside a function. Use one name, make the second name after the change, or copy: `buf_slice(b, 0, buf_len(b))`.
- Buffers and function values kept in a record. `(r.go)(a, b)` is followed as `go(a, b)` is, where `go` is a parameter: when a and b may be one buffer and one is changed or its address is taken while the other is used, the program looks when it runs, and stops with "'a' and 'b' of 'f' are the same buffer" if they are. A program that gave the same buffer twice through a function in a field ran before and stops now; one that gives two buffers is not changed.
- `--target aarch64-linux-elf` is another code generator: the whole language, in a static program of 200 KB or more (it was a small encoder for integer functions, with files of a few hundred bytes, and refused `match` with [T0900]). It keeps the name `aarch64-linux`; `arm64-linux` is one more. `lume targets` says `full-core` for it. `ltarget` itself answers [T0903] for a request `@compile aarch64-linux-elf` and names `lumec` and `la64`; the Android, iOS and Apple targets are not changed.
- `@stack_bound` on that target: the number is measured on another assembly, so it is another number. Run the build once and take the number it says.
- std/httpd: an answer of HTTP/2 or HTTP/3 that nobody takes is ended after `wait` as before when the connection is silent, and after up to 5 times `wait` when the client goes on sending on it. Over HTTP/3 `wait` is kept now: before, a late request was never answered 408 and an answer nobody took was never ended.
- `lume package docker` settles `when target.os == ..` for Linux on every system. On Windows and macOS it took the branch of that system, and the image held it.

- A name the file defines (a function, a type, a constructor) is its own there when an imported module defines it too. Before, using it without a module was [W0003]. A program that compiled is not changed; `use m (name)` of a name the file defines too is still refused.
- `r.f(x)` where the field `f` of `r` holds a function calls that function, also when a function named `f` can be seen: before, it was read as `f(r, x)`. A program with both ran the function of the module; it runs the field now. Write `f(r, x)` for the function.
- A parameter with no type that a function counts with (`i + 1`) and that is given a buffer stops the program at the start of the function with a message; before, the program was refused by [O0011] or went on.
- A program that takes more than 20 s to compile has lines on stderr that begin with `lume: still compiling`; a script that wants stderr empty sets `LUME_NOTES=off`.
- std/pq, std/tlskx and std/totp are new modules, `crypto_mlkem`, `crypto_mldsa` and `crypto_slhdsa` new builtins: a function of a program with one of these three names is refused ([R0201]): give it another name. A TLS client offers X25519MLKEM768 first: its first message is about 1200 bytes longer.
- std/jwt takes keys of the kind `AKP` (ML-DSA) in a JWKS; before, they were passed over.
- `use ../x/y` names the file at that place from the folder of the module and nothing else: it is no longer looked for inside `lume_modules` or the library.
- std/xml, std/xmldsig and std/saml are new, and `rsa_sign_pkcs1` is a new name of std/tlspki.
- `wasm_*` and `wasi_*` are new names of std/wasmrun, with the constructors `I32`, `I64`, `F32`, `F64`, `FuncRef` and `ExternRef`: only a program that imports it sees them.
- `lume verify-cert` refuses a certificate with a term marked `"checked":false` beside a status that says proven. `lume certify` writes none; one made by hand or by another tool is made again with `lume certify`.
- `password_needs_rehash_with`, `password_hash_with`, `base32_*`, `serial_drain_wait` are new names of std/password, std/encoding and std/serial.
- A fork. The child of `os_fork()` begins with none of the cleanups (`defer`, `errdefer`, `Drop`) and none of the `try` that waited in the parent. A failure in the child that nobody of the child takes ends the child with status 3 and its message; before, it ran the cleanups of the parent a second time, in the child, or was taken by a `try` of the parent, and the child went on inside the parent's code. A program that counted on that must take the failure in the child. `lume fix --unsafe FILE` writes `(unsafe os_fork())` and says the rule: end the child with `os_exit(..)`. `os_fork` is Lume source of the runtime now (rt_fs.src), in the group of the system calls that a `@freestanding` kernel does not get: a kernel that named it (it could never work there) no longer links.
- Texts returned to C. Every shared library that exports a function returning a text also exports `void lume_text_free(const char *p)` and `void lume_texts_free(void)`: a name of yours with one of these two names in such a library is refused by the link ([R0201]): rename it. The caller in C frees each text with `lume_text_free`; before 2026.51.27 a text was dropped after 64 others (a use after free in C), and since 2026.51.27 a library whose caller frees nothing grows by each text (`extern_texts_held()` counts them). An address the library did not give, and one freed before, are ignored. The generated C header declares both.
- What goes to a task, [S0001]. What a value is (an rc, a resource, a place of this process) follows it through any number of calls: through parameters with no type and out of functions that make or answer it. Refused now, and wrong before when it ran: an rc made or passed more than three calls away from the `spawn`, `par for`, `shard`, channel, lane or `cross` that takes it; a resource made by one function and sent or captured by another through a parameter with no type. Use arc, give the resource with `own`, or write the type of the parameter the message names.
- Addresses, [R0207]. Refused now: the address of a buffer only the function holds that leaves through a helper of plain arithmetic (`fn off(p) = p + 4`, `fn same(p) = p`), and one that a helper stores in a cell, a list or an array (the address it was given, or the address of the buffer it was given). Keep the buffer where the address goes.
- A certificate made by an older `lume certify` is refused by `lume verify-cert` and `lume verify-binary` with [K0025]: the certificate says `"hash_version":2` now, and its hash covers the list `assumed`. Make the certificate (and the `.lcert` of a binary) again. A program that worked out `certificate_hash` by itself hashes `lume-certificate-v2|<source_hash>|<proof_terms>|<obligations>|<assumed>`.
- In `assumed` of a certificate, `at`, `text` (of `extern`, `foreign`, `unsafe`) and `imported` (of `not_proven`) moved to the new object `assumed_where`, beside it; the entries of `assumed` keep `line`. `count` and the N of the badge are larger for most programs: what the compiler puts in by itself (the `ctfail` of a contract, the library behind a `for`, a decimal sum, a closure) is in the list now.
- The badge of a certificate with a cycle budget reads `Lume Verified ✓ (N assumed, B of them cycle budgets counted by a cost model and not proven: see `assumed`)`: a script that compared the whole badge compares its start, `Lume Verified ✓ (`.
- Certificates. A program that declares a function named `buf_len`, `count`, `buf_get` or `buf_bits_write` and has a contract or a law gets no `Lume Verified` from `lume certify` (the kernel answers [K0014] for the row): the kernel now knows what the builtins of these names answer, and a function of the program with one of the names would be read as the builtin. Give the function another name. `lume build`, `lume check` and `lume test` are not changed by this.
- Certificates. The term of a function whose body ends in a call of `buf_len`, `count`, `buf_get` or `buf_bits_write` is written `(let ?bi.result (call) clause)`; a tool that reads the terms of a certificate sees the new form. The rows, their names, their order and the hash rule are the same.
- `use std/lume_llm_core` (`use lume_llm_core`). Five functions ask more of who calls them: `llm_binary_1bit_mac` and `llm_ternary_158bit_mac` want `acc` between -2000000000 and 2000000000 (`LLM_ACC_MAX`), `llm_dspark_accepted_step` wants `draft_k <= 65536` (`LLM_DRAFT_MAX`), `llm_cegis_repair_price_cents` wants both prices up to 1000000000000 cents (`LLM_PRICE_MAX_CENTS`). Without the bounds the sums could pass 64 bits, which is why their clauses were not proven. A call outside them stops with the contract error where it returned a number before. `examples/apps/sovereign_llm_router` has the same bounds.
- `examples/apps/omniroute_guard`: `omniroute_retry_delay_ms` wants `base_delay_ms <= 3600000` (one hour).
- A contract or a law that `lume prove` reported `runtime_checked` may now be `proven`, and its run-time check is then left out of a release build as for every proven clause. Nothing that was proven is reported otherwise (87 sources compared row by row).
- Certificates. A program with no `ensures`, law, measure or bound (a `requires` alone adds no row: it is checked at run time where the function is called) had a certificate with `"ok":false` and the badge `unverified` (0 obligations); it is `"ok":true` now, `kernel_verified` true, and the badge reads `Lume Verified ✓ (no row: this program has no ensures, law, measure or bound to prove; a requires is checked at run time where the function is called; 0 obligations; N assumed: see `assumed`)`. A tool that took `ok:false` with `total_obligations` 0 for "nothing to certify" reads `total_obligations` alone now (`lume verify` does). A program the compiler refuses is still not verified.
- Certificates. A recursive function with an `ensures`, typed parameters and `-> int`, for which a measure is found, has one more row: `termination`, `proven`. The count of obligations of such a file grows by one for each such function; no `terminates` clause is needed for it.
- Certificates, `lume verify-cert`. The kernel used a contract for a call written anywhere in a comparison; it uses it now only for a call that always runs there (not under the `then` / `else` of an `if`, not after the first part of an `and` / `or`, not under a binder). A certificate made by an older `lume certify` whose row rested on such a use is refused: make it again.
- Certificates. In a term, a written text with a blank or a parenthesis in it (`" "`, `"("`) is read as one atom up to its closing quote. A term that compared with such a text was not read before (its row was never proven), so no proven row changes.
- Certificates. The `termination` row of a recursion on a part of a parameter (`Cons(h, t) => .. f(t)`) and of a function that does not call itself has the status `proven`; it was `structural_checked`. Its term is the same (`(structural f (measure ..) (call ..))`, `nonrecursive(f)`), and `proven_count` counts it where `budget_checked_count` did. A tool that looked for `structural_checked` reads `proven` over one of these two terms. `lume verify-cert` still reads a certificate made before.
- Certificates. A recursive function that tests `i >= count(s)` and has an `ensures`, typed parameters and `-> int` may get a `termination` row with the measure `count(s) - i`; a `call_requires` row of a call of a function inside itself may be gone (it is proven, and a proven call has no row).
- `lume test FILE -- x` and `lume debug FILE -- x`: the driver stops reading at `--`. Before, `lume test` read the words after `--` as its own (files and options), and `lume debug` gave the program `--` as its first argument. A script that wrote an option of the driver after `--` must write it before.
- `lume pkg ... -- x` and `lume evolve ... -- x`: the driver stops reading at `--` there too; the words go to the tests these commands start.
- `lume fmt FILE` of a file with a lex or parse error writes one line `FILE:LINE:COL: CODE: message` on stderr and nothing on stdout. A script that read the JSON reply it printed before (`{"ok":false,"diagnostics":[..]}`) gets it from `lume check --json FILE`.
- `lume test compiler/stage1/confine.src --own` and the confined tests of lchameleon.src count as skipped what they counted as passed on a machine that cannot run them; with `--no-skip` such a test fails.
- An `_ok` program with no `fn test_` needs its expected output: `NAME.expected` beside it, or an `@expected` line in `tests/EXCEPTIONS.txt`. Without one the battery fails and names the file ("a program with no test function and no expected output"); before, it was enough that some line of `run.sh` named it.
- `@covered GLOB | RUNNER` for a file a gate or a self-test runs is now `@ran GLOB | RUNNER`, and the runner must write `  ran PATH` (two spaces in front) for every such file it really ran, or `  not run PATH (why)`. A runner that names a file only in its text fails: "it is the runner of files it did not say it ran".
- `tests/harness/discover.src` answers 2 and runs nothing when a line of its request (`LUME_BATTERY`, or standard input) is not one of its words; before, such a line was passed over.
- `run.sh memory` and `run.sh base` no longer build `value_matrix_ok`, `value_edges_ok`, `values_ok`, `int_wrap_ok`, `fn_values_ok`, `closures_ok`, `list_index_ok`, `arena_nopin_ok`, `gc_frag_cap_ok`, `arena_cap_ok`, the nine programs of the old `for ok_t` loop and `freestanding_values_ok` themselves: a script that counted the `ok` lines of those sections sees them under `== part memory` instead. `kernel_memory_gate` left the loop of gates of the older sections for the same reason.
- Arithmetic on the answer of a comparison is [T0001] for a function with a name and no result type written too: `fn small(q: int) = q < 3` and then `small(2) + 1`, also through another function, a `match`, a `let`. Write `if small(2) then 1 else 0`. 2026.51.28 compiled it and counted true as 1 and false as 0 (`small(2) + 1` printed 2, a loop with `acc + small(i)` counted), so a program that ran right is refused here: it is the rule the same function with `-> bool` written had already. Giving such an answer to a parameter or a result written `int` is accepted as before. `print (fn(q: int) => q < 3)(2) + 1`, alone in a file with no other type written, is refused too.
- A name of the top level keeps the type of its value: `let b = small(1)` at the top level and then `b + 1` anywhere is [T0001]; the same lines inside a function were refused already. (2026.51.28 printed 2, also with `-> bool` written on `small`.)
- What a received function gives has the type written for it: with `v: fn(int) -> bool`, `v(x) + 1` is [T0001]; with `v: fn(int) -> str`, a function declared `-> int` that answers `v(x)` is [T0001], and `f(v(x))` where `f` waits for an int is refused. The same for a function in a field of a record, for a name bound to a function (`let g = small` and then `g(1) + 1`), for a `let` with a function type written, and for what a function answers (`fn mk() -> fn(int) -> bool`, `(mk())(1) + 1`). Before, such a call gave a value of no known type and all of these compiled; the program ran by what the function really gave: `v(x) + 1` counted true as 1, and a function received as `fn(int) -> str` that gives a number worked as one. Write `if v(x) then 1 else 0`, and correct a result type that is not what the function gives.
- A tuple is no longer accepted where a number, a text, a bool or a list is waited for: `fn f() -> (int, str)` and then `f() + 1`, and `let (a, b) = f()` followed by `a + b` are [T0001] (they stopped when they ran), and so is a function declared `-> (int, str)` that answers `5` (it ran as long as nobody took the answer apart). A name bound to a call that gives a list (`let xs = f()` with `f() -> [int]`) keeps the list: `xs + 1` is [T0001].
- The effect row after the type of a parameter that receives a function (`v: fn(int) -> int / pure`) is read and checked; it was a parse error ([P0002]) before. A call that gives such a parameter a function that does more than the row, or a function that is not known (a parameter with no row, a value out of a record), is [E0200]. A row written where it is not checked (a method, an operation of a trait or of an effect, a function with no name, a function inside another, a law, inside another function type: 2026.51.28 passed over that last one) is [P0002]: take it out, or move the function to the top level. A row that names an effect that does not exist is refused.
- A function type in the parameters or in the result of a `pub extern "c"` function is [P0002]: C has no value for a function of Lume. It compiled before, and such a parameter could only be left unused or passed on by Lume code; take an address as an `int`.
- A function that calls an answer it can follow may now do less than before: `(mk())(x)` no longer counts as `io` when `mk` answers a pure function. Nothing breaks by that; a function whose row was written wider than needed keeps compiling.
- `-> (fn(..) -> T / row)` on a function of the program is checked against what the function answers: a body that answers something that does more than the row, or something not known, is [E0200]. (The form was a parse error before.)
- Every research command: a file that is not there is `lume CMD: cannot read PATH` and status 3 (several answered from a built-in text); an answer with `"ok":false` is status 3 (several ended with 0); an empty input is refused. The fields that were the same for every input are gone: `constitution` / `intrinsic_constitutional_laws`, `constitutional_core_guard_verified`, `zero_mocks`, `real_jsonl_sum_verified`, `single_pass_on_scanner`, `anti_tamper_sha256_seal_verified`, `voice_language`, `code_language`, `wave`, `status`, `approval_status`, `github_publication`, `capsule_cid`, `memory_episodes_learned`, the greeting in `voice`, and the `*_verified` fields that restated a gate of the toolchain. What a command cannot compute on the machine is `null` and named in `unavailable` with what it needs.
- A failure whose answer is JSON is written once, on the standard output; the standard error has the one line `lume: the command failed; its JSON answer is on the standard output`. It was written on both: a script that parsed the standard error of a failed command reads the standard output now.
- `lume neural-kernel`: the field with the second value a program prints is `second_value`; `backward_grad_dx` is now the derivative the tool computes with `grad` for the first `print NAME(integers)` (it was the program's second printed value, or `null`). A program whose second printed value is not that derivative fails with status 3, and so does a program with no such first print. A failure of the tool is status 3 (it was 0 with `"ok":false`).
- `lume synapse FILE` of a program with nothing to prove ends with status 0, as `lume certify` (above); it ended with 3. It has new fields (`input`, `organs`, `kept_in_memory`, `bus_written`) and lost `orchestrator`, `cross_organ_omni_warming`, `organs_status`, `inspected_contracts`; its `ok` is false, status 3, when the prover or the certifier refuses the file, when it does not build or when a test of it fails: `synapse` now also builds the file, asks lprotect for the symbols of that build and runs its tests (`organs.build`, `organs.protect`, `organs.test`), so it takes longer. A name that ends in `.src`, `.lume` or `.lme` and is no file is refused with status 3; it was read as a text.
- `lume genesis`: `proof_status` is what the oracle answered for the generated source (`proven`, `checked, N of M proven`, `refused`), with `obligations` and `obligations_proven`; `targets_ready` counts the targets that compiled it (`targets_built` has each), it was the literal 8. The web target is compiled by lwasm, as `lume build --target wasm32-web-dom` does; `lume triad-orchestrate` counts it the same way (it was listed as refused).
- `lume repl FILE` starts the loop with the definitions of FILE and runs none of its prints; a file that is not there is an error. `lume patch-fn FILE FN PATCH` reads PATCH as a file when one exists by that name.
- The memory folder of the research commands is never a folder shared by the users of the machine: with no `~/.lume` the vault is `~/.lume_sovereign_memory/private/lume_memory.jsonl` (it was `/tmp/lume_memory.jsonl`, which is no longer read), and where the home folder cannot be made the commands use a private folder of the user under the temporary folder or stop with an error. The engines of `pingora`, `opentpu`, `quantum-nexus` and `reverse-engineer` write under `~/.lume_sovereign_memory/sanctuary/`, no longer in `/tmp`, Downloads or a project folder.
- `self-build`, `hot-evolve`, `evolve-all`, `replicate` write only under `~/.lume_sovereign_memory/sanctuary/`: none of them writes into `compiler/stage1` of a tree or of an install any more, and none promotes a module the oracle did not accept. With no FILE the first three take `compiler/stage1/bits.src`.
- `lume reverse-engineer TARGET`: `target_sha256` is the SHA-256 of the whole file (for a binary it was a digest of three windows of 256 bytes, so the value changes). The reconstructed module no longer prints `QF_LIA=PROVEN | P33_AntiREA=MAX_ENCRYPTED | Tests=6/6 PASS`.
- `lume pingora`, `lume quantum-nexus`, `lume unified-field` (and their other names), `lume gfx`, `lume wireshark`, `lume crypto-engine` read their argument as a file of requests, gates, measures, frames or transactions; a file with none of them is status 3. `lume unified-field` of a plant whose measures fail a check is `"ok":false`, status 3.
- `lume qwenputer` (also `lumeputer`, `lumepu`) with no FILE compiles a small kernel it shows; 21 fields named `*_verified` are gone, `machine_checks` has the seven checks it runs.
- An installation is larger: it holds the tools of the gate commands (`lume tv-gate`, `lume soak`, `lume cli-parity` and the others) and, in `build/bin`, four `NAME.bundled.src` and `native_driver_gate.tree.tgz`, which the gates read; the manifest lists them. `native_installer` and `lume package user` stop when one of these texts is not beside the gate tools.
- `lume safety-envelope`: the `detail` of `a_unparsable_output` is no longer empty.
- `lume mir TARGET FILE`: `ssa_ir` is the SSA form of the program (it was one fixed line with the length of the source as its constant). The fields `perceus_rc` and the four `*_lowered` that were read off words of the source are computed: `heap_values` is 0 and `adt_lowered`, `record_lowered`, `closure_lowered` are false, since the fragment the targets compile has none of them; `string_lowered` is true when the program prints a text. `ok` is false when the form run by the tool does not print what the reference evaluator prints. A program with a function named `main` is refused ([T0900]).
- `lume heal FILE`: the rewritten function uses the name `healed` (it wrote `__h`, a name the compiler refuses, so no healed source was ever proven); `counterexample_resolved` is true only when the rewritten source is proven (it was always true); `rewritten` says whether a function was changed.
- `lume capsule seal FILE -o OUT` refuses a program whose certificate does not verify (it sealed any program that ran). `lume capsule replay` builds and runs the sealed program again and compares the output (it compared the sealed output with itself and always answered `proof_verified: true`): it needs the toolchain, takes the time of a build, and fails for a capsule whose program imports a module that is not of the library. `lume capsule open FILE.lcaps CAPABILITY` prints the sealed program (it answered [C0430] for every capsule made by `seal FILE -o OUT`).
- `lume equiv SPEC CANDIDATE` asks the prover (it compared the two functions at nine fixed numbers and called that a proof, without reading the `requires` of the spec). Two functions that differ somewhere the nine numbers do not reach are no longer called equivalent; two that differ only outside the `requires` of the spec are equivalent now. When the prover cannot decide the answer is `"equivalent":null`, `"ok":false` and status 3 (it was `true` and 0 whenever the nine numbers agreed). New fields `law`, `precondition`, `proof_status`, `sample_points_agree`; `proof_method` is another text; a pair whose parameter counts differ is refused.
- `lume diff-semver OLD NEW` compares the contracts with the prover (it counted the `requires` and `ensures` lines): a `requires` made stronger with the same number of lines, or an `ensures` made weaker, is MAJOR_BREAKING now, with a counterexample in `reason`; one more `requires` line that the old one implies, and one `ensures` line fewer that the others still give, are no longer breaking. New field `contracts_compared_by_the_prover`. A contract change the prover cannot decide counts as breaking.
- `lume trace FILE` builds and runs the program after the oracle's answer, so it takes the time of a build and runs the program's effects; the answer has the new object `execution` (exit status, output, calls of each function, the functions of the file never entered).
- A buffer taken out of a list written on the spot is a name of that buffer: `let xs = [b] in let c = xs[0]` then `buf_set(c, ..)` where `b` is a `&` parameter is [O0014], and `clash(x, Holder{b: ([x])[0]})` where `clash` takes its first parameter with `&mut` is [O0011]. Give a copy: `buf_slice(b, 0, buf_len(b))`.
- `(fn(x) => buf_set(x, 0, 9))(b)` and an arm of `with handler` that changes a buffer the function may only read are [O0014]; what `with handler .. in b` answers is `b`.
- `var r = borrow(g)` then `r[0] = 7`, where `g` is a buffer made at the top level or a parameter that receives a buffer, is [O0014]. On a list the same lines still make a new list and change nothing.
- `fn both(mut a: str, b: str)` called as `both(s, t)` after `let t = s` is [O0011]: the `mut` of the parameter is the borrow, with or without `mut` at the call. `take2({v: mut x}, {v: mut x})` is [O0011].
- `fn id_mut(mut x: int) -> int = mut x` answers a mutable borrow: `let r = id_mut(mut x) in let y = x in r + y` is [O0013]. `x = 99` between `let r = borrow_mut(x)` (or `borrow(x)`) and a later use of `r` is [O0013]: use `r` first, or `clone(x)`.
- `fn f(x: int) -> int ensures result > 0 = f(x)` (every path calls `f` again or stops) is the error [V0006]; `lume check`, `prove`, `certify` and `verify` fail for the file.
- A law such as `law t(x: int) = x >= 0 or x < 0` is `vacuous` and warned with [W0008]: `lume certify` counts it in `budget_checked_count`, not in `proven_count`, and the file is `checked, not verified`, not `Lume Verified`.
- The rows of kind `termination` and `wcet` of a function whose contract is refused say `refused_empty` (they said `proven`, `structural_checked` or `budget_checked`).
- `lume verify-cert CERT` without `--check-source` refuses with [K0023] a certificate that calls proven a contract of a function that never returns, and gives the badge `checked, not verified` to one with a law whose term begins with a test that can never hold; a script that looked for `Lume Verified` in that answer finds it only after `--check-source`.
- std/saml: `saml_check` has other words for an encrypted part: "the assertion is encrypted (EncryptedAssertion), and there is no key to open it: ..", and an `EncryptedID` or `EncryptedAttribute` the same way. A program that compares the text of the message compares its start. std/xmlenc is a new module; `rsa_encrypt_oaep` and `rsa_decrypt_oaep` are new names of std/tlspki, `lcs_aes_cbc_encrypt` and `lcs_aes_cbc_decrypt` of std/lcrypto_tls.
- `lume test` and `lume verify` may say [W0010] on stderr, and `lume prove` and `lume check` [W0009]. Both are warnings: the answer and the status are the same. `LUME_W0010=off` silences the first.
- `lume manual`, `lume manual --pt` and `lume manual ai` begin with a few lines that begin with `#` and name the version: a program that reads the first line of one of them reads another.
- The labels of the runtime in the assembly of a program that were common words begin with `__` now. The builtins keep their names.

Told now, for a later version:

- [C0009] will refuse a read at a place that a secret tells also in `ord_at(table, s)`, `buf_get(b, s)` and `list[s]`, as it refuses `at(table, s)` and `slice` now (ledger 754): it does since 2026.51.31. Make the choice with arithmetic over all the entries.

## 2026.51.28

Since 2026.51.27.

- `lume test` writes `  note: a process made by <test> .. ends here, with status 3` where it wrote `  FAIL <test> .., in a process made by the test`: a script that counted the lines starting with `FAIL` counts one less for such a test.
- `-> dyn D ! E` is now a function that may fail with E. Before, the type after `dyn` took the `! E`; a function written so that only returned plain values compiled, and now its callers get `Ok(..)` / `Err(..)`.
- `net_wait` of a closed socket number answered 32 on Linux (the system's own bit for a number that is no descriptor); it answers `epoll_err()` now. `net_tcp_accept_now` of a negative number answers -9 (it was -11, "no connection now", on Linux, and -22 on Windows): a loop that went on for ever on -11 ends now.
- `net_close(fd)` and `net_tcp_abort(fd)` answer 0 when fd is no open descriptor (a negative number such as the -1 of a refused connection, or a number closed before); they answered 1 for anything. A program that added the answers up, or tested `== 1` after closing twice, sees the 0.
- `password_verify` answers false for a bcrypt hash of cost 17 to 31 without computing it (such a hash was computed, in minutes to days). Where hashes of such a cost are real, call `password_verify_max(stored, pw, 31)`.
- `lume --version` prints a second line in an installation (`delivery <version> (<hash>), channel <names>`). The first line is as it was; a script that compared the whole output with one line reads the first line now.
- A record of options of `std/httpd` written whole by hand, without `httpd_options(ip, port)`, needs the new members `backlog`, `hub` and `wks`; a route record written without `httpd_route` needs `ws`. Programs that start from `{httpd_options(..) with ..}` and the `httpd_*` route functions change nothing.
- `net_tcp_listen_addr` asks the system to hold 4096 connections that wait to be taken, not 128. A program that counted on the 129th connection being refused or delayed (a test of an overload, a limit made with the backlog) now gets it: use `net_tcp_listen_backlog(ip, port, 128)`, or limit the connections where they are taken.
- In a program with tasks, `net_tcp_accept`, `net_recv_str` and `net_udp_recv_from` come back only with something: a task woken while another task took the connection or the bytes waits again. Before, it went into the blocking call and held the process; no correct program can have counted on that.

## 2026.51.27

Since 2026.51.26. This version brings breaks outside the first delivery of a week: the owner ordered phases 2 to 4 of the memory audit at once.

- Arenas are resources. `arena_destroy(a)` is now `arena_destroy(own a)`. An arena that is bound and never ended is [O0004]: write `using a = arena_new(n)`, or `defer arena_destroy(own a)` after the let, or `drop(a)`. A use after the destroy is [O0001]. The arena functions take an `Arena`, not a number: where a number was given write `unsafe arena_adopt(h)`, where the number is wanted (to compare, to give to C) write `arena_handle(a)`. `arena_mark_secret(arena_new(n))` becomes `let a = arena_new(n)` and then `arena_mark_secret(a)`. A parameter typed `a: int` that receives an arena becomes `a: Arena`.
- Regions of an arena, new [O0020]. Refused now: a function that answers or uses a reference after `arena_reset` / `arena_destroy` of its arena (it stopped with status 12 when it ran, or did nothing when the reference was never used); ending an arena while a cell of the caller, a global or a running task holds a reference into it; `cell_set(c, v)` inside `with alloc` where v is made in the body and c is older than the body. Copy the bytes out first (`arena_text`, `arena_get_buf`), leave the arena to the caller, or answer the value as the result of the body and store it after. A record with a hand-written arena key stops with status 12: the key is a seal only the runtime makes.
- Locks and lanes. `let g = m.lock()` (also `l.read()`, `l.write()`) that is not given back is [O0004]: write `using g = m.lock()` or `drop(g)`. `LaneSlot` has two more fields and is made by `lane_slot` only; `lane_none()` is `lane_none(l)`.
- A resource type of yours without `impl Drop`, in a program that catches failures, held over code that may fail, is [O0004]: write `defer close(own h)` right after it is bound, or give the type a `Drop`. `defer drop(x)` drops once (it dropped twice). Cleanups written under a `let`, `if` or `match` run when a failure is caught (they did not when the function had no cleanup at the top of its body).
- One owner of a buffer. A program that changes `xs[i]` (or uses it with `&mut`, `own` or in a task) while another element of the same list is held under a name is refused: name both, or copy. Two names that turn out to be one buffer when the program runs, one changed while the other is used, now stop the program. `buf_addr(b)` while a second name of `b` is used after it is [O0013]. Two elements of a list written straight into a record that is given to a function which changes one while it uses the other are refused [O0011]: give each a name with `let`, and the program looks when it runs. A top-level record with two fields holding one buffer, given to a function that copies between them, is refused [O0011].
- Secrets. `v.token` of a std/vault client is a `secret[str]`, not a text: compare with `secret_eq(v.token, secret_seal(t))`, test for none with `secret_len(v.token) == 0`; `{v with token: ..}` needs a secret. `vault_forget` no longer zeroes the text given to `vault_open` (`text_wipe` it yourself). `buf` is a type name. The builtin names `secret_seal`, `secret_take`, `secret_reveal`, `secret_declassify`, `secret_len`, `secret_eq`, `secret_live`, `secret_wipe`, `secrets_live`, `buf_bgra_fill`, `buf_bgra_cover`, `buf_bgra_over` are new: a function of yours with one of these names means your function in its file and in the files that `use` it.
- The collector. A runtime routine or a C library that hid an address inside a Lume list, record or array as a number, or as an address that is not a multiple of 8, no longer keeps that object alive: hold the value itself. On Windows the private bytes of a process fall after a collection. A function of yours named `gc_pause_limit`, `gc_pause_longest`, `gc_pause_total` or `gc_pause_count` in a program that uses std/arena now clashes. An empty `LUME_GC_VERIFY` is the same as unset (it was exit 12). In a WebAssembly module the names of the environment are matched exactly (they were matched without case, as on Windows).
- Packages. A project with a package in `lume_modules` that uses `unsafe`, assembly, C, shared memory, memory at an address, the system or chameleon no longer builds, checks or tests until its lume.toml has the `[permissions]` line that the error [E0220] shows; `lume pkg install` of such a package is refused until then. A package whose `use` leaves its folder with `..` is refused. `lume audit unsafe --json` has three more keys.
- Builds. `lume build --profile release|ship` writes `<out>.facts` beside the program, takes longer (one more compiler pass and one lcert run) and does not use the build cache; `LUME_PF=off` gives the old behaviour. `--target` wins over the output name on every system: `-o x.exe --target x86_64-linux-elf` writes an ELF, and a library name that contradicts the target is refused. `--target x86_64-uefi-pe` and `lume package uefi` of a kernel write an image instead of refusing (OVMF under QEMU starts it in Lume's tests; real hardware and Secure Boot were not tried). Fragments of `--incremental` have a new flag: old ones are compiled again once. lmod and the driver must be of the same version.
- `@stack_bound`. A program built for AArch64 or RISC-V was refused with [E0212]; it is now measured and may fail with [E0211]. Functions with contracts, and functions that can fail, build again under `@stack_bound` (2026.51.26 refused them). The [E0210] texts for records in `@no_alloc` changed. A function called from an interrupt handler runs as a second, no-heap form of itself: a number past 63 bits, or a `str`, stops there with a message.
- Tests and proofs. `lume test` of a `@target(freestanding)` file with `fn test_` stops with status 3 and a message (it was status 127, silent). `total_obligations` no longer counts functions that have `requires` only; a certificate of an older version that carries such a row is refused against the source with [K0012]. `lume verify` takes folders. The [T2001] warning for a `-> Table` argument given to a `Table[T]` parameter is gone. build/cache/check gains files `imp-*`.
- HTTP streams. The options record of `http_open_with`, `sse_open`, `loop_http` and `loop_sse` has two new fields, `protocols` and `encoding`: start from `http_options()` / `sse_options()`. A stream sends `Accept-Encoding: gzip, deflate` and gives the opened text (a gzip answer was the error "encoding"); `http_header(s, "content-encoding")` still says gzip. An https stream may be HTTP/2: header names come in lower case and there is no reason phrase. `tl_h_size()` is 110240. On Windows `os_setenv` changes the Win32 environment of the process too.
- Windows. std/winsys, std/audio and std/webauthn_plugin start COM in the single-threaded form (`win_com_start()`); `win_shortcut_create` no longer ends COM when it returns; a program that calls `CoInitializeEx(0, 0)` itself after one of them gets RPC_E_CHANGED_MODE.
- The interface library. `ui_source(name, Nil, f)` wakes the loop every 16 ms. The default theme's `tk_accent`, `tk_select`, `tk_focus`, `tk_on_accent` follow the system, and `theme().accent` is 0 on Linux and macOS (it was a fixed blue). Markdown lines `[label]: url` and `[^n]: text` are no longer shown, and `[label]` is a link when defined. `ui_diff` may give another, equally short, list for the same texts. A terminal changes its lines on a new width. The records of `ui_md_doc`, `ui_md_opts` and `ui_term` have new fields. New prefix `ua_`. Edge pixels of sloped shapes cut by a painted part change by 1/255.
- Installations. `lume self update --from X`: when X is a `.tgz` / `.tar.gz` file or a folder with MANIFEST.sha256 it is installed as a package (X was always a folder of tools). `lume channel` in an installation that has VERSION.sha256 and MANIFEST.sha256 keeps its versions in `<installation>/versions`. On macOS a confined program can read `/Applications/Xcode.app`, `/Library/Ruby`, `/Library/Perl`, `/Library/Python` and two files of `/Library/Preferences` (in 2026.51.26 no confined program started there).
- More of the same subjects. `lume self verify` hashes the files itself and no longer starts `sha256sum` or `lsha`. The list of `ui_diff` is a tab stop (keys n and p move in it). A back end of std/uidraw may skip painting when the list of commands is the same as the last one. The names `buf_bgra_fill`, `buf_bgra_cover` and `buf_bgra_over` are builtins: a function of yours with one of these names is found by the rule of builtin names. The key of an arena reference is a seal, not a number: code that read or wrote the key field of a reference stops with status 12.
- Values of one name (386, 412), only in a build with `LUME_VS=on` (off by default in this version). Executables are about 7 % larger. Function names that start with `__vsu_` or `__vst_` are the compiler's. `heap_stats().used` now falls between collections and `gc_count()` may stay 0 where it grew: a test that expects a number of collections must be built without `LUME_VS=on` or use `heap_released()`.
- Names. A name that begins with `__` is [P0002] in every file, except the open list: rename it. `__lume_try_begin()` asks `unsafe`: write `(unsafe __lume_try_begin())` or use `__lume_p_tbody(f)`; `lume fix --unsafe FILE` writes it. `os_fork()` asks `unsafe` ([E0201]) and the child must end with `os_exit`. `cpu_cli`, `cpu_sti`, `cpu_hlt`, `cpu_read_cr3`, `cpu_trigger_irq32`, `cpu_wait_timer_irq` and `vga_set_cursor` ask `unsafe` ([E0201] where [K0007] was). A function named like a label of the runtime is [R0201] at `lume check`; `_start` only in a kernel. Names that begin with `c__asm_`, `c__out_`, `c__adr_`, `c__va_` are refused.
- Resources. `drop(x)` of a resource type without `impl Drop` is [O0004]; after `drop(x)` a second drop or a use is [O0001]. An `own` parameter that receives a resource must have a resource type. A resource cannot be kept in an rc, arc, cell, promise, list, array or map, and cannot be cloned. A type with a resource field is a resource type. `match h { _ => .. }` and reading a number do not release. A resource sent through a channel must be given: `ch.send(own h)` ([S0001]); a resource a task of a scope only looks at cannot be given up before the scope ends. The worker of `lane_open`, `lane_all` and `par_pool` may hold no rc, cell, signal or address. A borrow of a local that leaves through a field, a pattern, an index, a closure or a handler is [O0020].
- Addresses. A function may not answer or store the address of a buffer only it holds ([R0207]): keep the buffer in the same record. A text returned to C by an exported function is no longer freed after 64 others: call `extern_text_free(addr)` or `extern_texts_free()` when C is done, or memory grows.
- Contracts and proofs. A contract whose `requires` can never hold and a law that assumes what can never hold are refused ([V0006]); an `ensures` that says nothing is the warning [W0008]. A `total fn` that recurses under `scope`, a lambda, a handler or through a function value is [A0002]. A `@bound` on a recursive function, on a `while`, or on code that calls a closure, an effect operation or an extern function is [V0002], whatever the number. A law may now be `proven` where it was `runtime_checked` (its run-time check goes away). `@model` is an attribute. `old(e)` over `fs_read_file` / `fs_path_exists` in an `ensures` means the value at the call; before, it was read as e.
- Certificates. The badge is `Lume Verified ✓ (N assumed: see `assumed`)`: a tool that compares the exact text `Lume Verified ✓` breaks; compare the prefix or read `ok`. Rows may have the new key `uses`. `lume verify-cert --check-source` refuses a certificate without the list of what is assumed ([K0018] to [K0022]), one with an empty contract ([K0023]), one that names a law not proven before ([K0024]), and one with `structural_recursion(f)` in the old form: certificates made before this version must be made again.
- Commands. A release or ship build prints one more line on stderr when the optimizer kept a slower form. `lume run f -- x` no longer gives `--` as argument 1, and the driver reads nothing after `--`. A plain `lume test` outside the Lume tree runs the tests of the file and of the user's modules only (`lume test <library file> --own` for the library's). The [L0002] text gained the place and a fix-it.
- Types. The result of a function with no name whose body is a comparison is a bool: arithmetic on it (`v(2) + 1`) is [T0001]; write `(if v(2) then 1 else 0) + 1`.
- Found by the tests of the join (573). An `own` parameter whose type is a record written there (`own r: {a: H, b: H}`) must release every field that holds a resource, as a named record type already had to: [O0004] names the field. A call of a local name (`f(v)` where `f` is a parameter) no longer takes the result type of the program's function `f`: a program that was refused with [T0001] "incompatible branch types" because it had an `impl Drop` and a function of that name compiles now. `s.spawn f(own h)` and `ch.send(own h)` are accepted; a resource sent without `own` is [S0001].
- A value read through a guard, a cell or another part of a resource (`let v = g.get()`) is a part of it: used after the resource is given up or dropped it is [O0001]. Write its plain type (`let v: int = g.get()`), which makes it a copy, or `clone` it (582).
- Known open in this version: a borrow or a resource through a function the rule cannot see is not refused (542); arithmetic tautologies in a law count as proven (563). Reported by LumeClaw on 2026.51.26 and not corrected in this version (574 to 581, with 546, 564, 571): `lume test` runs the tests of the library modules a file imports and is slow; `os_run*` does not find a bare name like `git` on Windows; `sqlite_query` binds every parameter as text (write `CAST(?1 AS INTEGER)` for a number until 576); `lume build --cert` may stop with [K0014]; the password glyph and narrow layouts in `uisoft`.
- Nothing that compiled stops compiling because of the rule of constructors (392): a program that uses a library module with types no longer gets "constructor 'X' is not declared".

## 2026.51.26

Since 2026.51.25.

- `os_keychain_available()` answers 0 in a Windows logon session without a vault (one opened by ssh, a service account without its profile); it answered 1 and the put failed. `use keychain` answers "unavailable" there, as before.
- Arenas. `arena_alloc` asks `unsafe` ([E0201]). Use `arena_take` and the `arena_*` readers and writers, or `(unsafe arena_alloc(..))` when a function of C needs the address. The handle of an arena is no longer 1 to 4: do not compute or store it as a slot number. A destroyed handle always stops. Blocks begin at multiples of 8, so many small odd-sized blocks fill an arena sooner. `LUME_ARENA_COLD` no longer freezes an arena that gave an address with `arena_alloc`.
- Memory shared between processes. `Atomic.update(f)` may call f more than once. `Atomic.words` and `par_queue()` are not buffers any more: they cannot be sent between processes, nor be the result of a `par for` body. A guard used after `close()` stops the program. `oidc.mem` is a shared_box; the observe handle has a new field `mk`, `ob_read` lost a parameter.
- `with alloc = x`: x must be a live arena of std/arena; any other value (0, or the record of std/ownership's arena_new) now stops with 'invalid arena handle', exit 12. The body is held to the arena's capacity. @freestanding code is unchanged.
- `heap_stats().used` right after an allocation that made the collector run now counts that allocation (it was too small). An invalid LUME_GC_VERIFY stops the program with exit 12.
- `unsafe`. A call that reads or writes at an address, calls the system or calls a function of C is refused outside `unsafe` ([E0201], at the call): `mmio_volatile_*`, the ports, `mem_copy`, `mem_set`, `sys_call`, `buf_shared`, `atomic_xadd64`, `cmem_*`, a function of C (also a `pub extern` function without a body), `vga_puts`, `vga_fill_row`, `vga_scroll_up`, the routines `__lume_pack`, `__lume_unpack`, `__lume_co_open`, `__lume_co_done`, `__lume_co_suspend`, and a variable of `@mmio` in a hosted program. To fix it, run `lume fix --unsafe FILE` (it writes `(unsafe name(..))` around each such call; with `--check` it changes nothing and ends with status 1) and review each line; or write `/ {unsafe}` after the parameters of the function, and then its callers are asked the same. In a kernel, `@mmio` and `@port` variables need no `unsafe`. Bindings made by `lume agent bind` and `lume adapt c` before this version call the function of C without `unsafe`: make them again.
- The address of a buffer that a helper made and returned is [R0207] (it was only refused for `buf_addr(f(..))` written in one place): return the buffer and take the address where it is used. `buf_bits_ue` / `buf_bits_se` answer -1 for a number past 32 bits.
- Buffers have one owner that changes them. A program that changes a buffer through one name and then uses it through another no longer compiles ([O0011], [O0013]), without annotations too; a change through a `&` parameter is [O0014]. The usual case is a connection kept in a record and used by its own name as well: `let s = {db: db}`, then `db` and `s.db`. Use one name everywhere (`s.db`). Do not follow the `buf_slice` hint of the message for a connection: a copy of its state is another connection. For plain data, copy with `buf_slice(b, 0, buf_len(b))`. `bn_lbsubm` of std/bignum has one parameter less.
- Borrows, resources and tasks. New refusals: [O0004] for a resource given to a parameter that only looks, moved to `_`, put in an rc, arc, cell, signal or a list that is given away, or taken with `own` and not released on some path (release it, or pass it with `own`); [O0020] / [O0021] for a borrow kept by a helper or a container (keep the value or clone it); [S0001] for an rc used by a task, also inside a record, a list or a closure (use arc); [E0305] / [E0306] also through named closures and methods.
- Cleanups run when a `try` takes a failure: the `defer`, `errdefer`, `using` and `drop` of every block between the failure and the `try`, the last one first, each once. Code that did the same work again after the `try` (closed the file, released the lock) now does it twice: remove it there. Naming `__lume_cu_push` or `__lume_cu_off` in a program is [E0201]. With `--incremental`, a module with cleanups is compiled with the whole program.
- `shard i in a..b => e` gives the sum of e over the range, in processes; it gave one evaluation. Without a range it is [P0002]. `spawn(e)` in a `scope` is a task: its effects come in the order of the tasks, not where it is written.
- Weak references. After the last `drop` of an rc or arc its value is released even while a weak reference exists, and `w.upgrade(d)` answers `d`. A program that kept only a weak reference to an rc that was never dropped could still read the value; it now gets the default after the next collection. Keep the rc while the value is needed.
- Checked builtins. A routine for signals, promises or weak references that is given another kind of value stops with a message. An array has 0 to 2^40 places. `buf_sad16x16` answers -1 for a stride out of range (some answered 0). The H.264 block routines refuse a context, block or description buffer that is also the one they write: give them another buffer. A failure after a function returned with its `try` open goes to the next open `try`, or stops the program.
- Keys. `buf_wipe` and `text_wipe` are builtin names now: a function of yours with one of these names means your function in its file and in the files that `use` it; rename it if another module should get the builtin. A program that uses `crypto_` builtins or secrets clears its stack after them, about 0.1 microsecond each time. `tls_close` zeroes the connection, received bytes not yet read included: read what you need before closing. A TLS client whose connection is reset gets an error; it never came back before.
- C and threads. One thread at a time runs Lume code: a callback C makes on another thread waits while the main thread runs Lume code, so a loop that only looks at a flag must call `os_sleep_ms`. A text an exported function returns to C is valid until 64 more texts have been returned: copy it in C to keep it longer. A frozen arena counts in `LUME_HEAP_CAP`, and `arena_freeze` may answer 0: test its answer. A call of C with a struct by value at address 0 answers 0.
- The effect `global`. A function `/ pure`, or with a row without `global`, that reads or changes a cell, a signal, a buffer or an arena of the top level is [E0200]: add `global` to its row, or remove the row (the effect is then inferred). A function that is given a cell, or gives one out, has `alloc`: add it to its row. `shard`, `par for` and `kernel fn` refuse `global`: take the value before the loop and give the result out. A `var` of the top level assigned in a function was already [R0209]; the message now says to use a `cell`, or a parameter and a result.
- Proofs. A law or contract that takes a function of state for mathematics (`next() == next()`), or cancels f64 values (`x - x == 0`), is `runtime_checked`, no longer `proven`; a certificate that says `proven` for it is rejected. A law assumes its `requires` and the `where` of its parameters: a law with `requires` that was refuted may now be proven. `ensures`, `terminates` and a `where` of the result on a law, and `requires` on a temporal law, are [P0002]: state it in the body, or in the first argument of the temporal law. std/apidiff, which `lume pkg publish` asks whether the version number tells the change, counts a function that became `unsafe` as a major change.
- Kernels. A kernel whose heap fills now stops with a message: use `mem.turns(state, step)` for the loop that never ends, or `unsafe mem.settle(v)`. The stack of a kernel is 64 KiB and its BSS at most 172032 bytes. Writes with `mmio_volatile_write*` and [K0005] cover 32768..458751 (0x8000..0x6FFFF). `mem.ring` takes 1 to 8188 numbers. `turns` is a new name in std.mem. `lume stack` gives no bound to a routine that indexes the stack. `@stack_bound(N)` is new: a function that needs more is [E0211], and the attribute on a target without x86-64 code, or with `--protect`, is [E0212].
- Network. On Windows `net_send_str` inside a task now really sends (it answered -1). `localhost` no longer asks the name server. `loop_new()` of std/evloop starts one or two helper processes; on Windows a child program does not see variables set with `os_setenv`: give them in `env` of `loop_child_with`.
- Tools and output. `lume run X.lumb` runs the bytecode again; a contract that does not hold ends with status 3, and a file that cannot be read is [T0902]. `lume agent eval` shows a list as `[1, 2]` and a bool as `true` / `false`: a script that read the old form must change. A whole number given to a `decimal(p, s)` parameter takes its places also without std/decimal (`1` is `1.00`); the scale was lost there.
- Constructors belong to their module. Constructors of the same name in two modules are now two constructors. Before, they were one, so `use std/sh` with `use std/http` (both declare `Failed`) did not compile, and constructors of the same name and number of parts were silently the same value. Now `==` across them is a type error, and an unqualified use that sees both is [W0003]: write `module.Name` (`http.Failed(..)`, `sh.ShError.Failed(..)`), or list the one you use in `use m (Failed)`. Inside the module that declares it the plain name is its own. `Cons`, `Nil`, `Some`, `None`, `Ok` and `Err` stay of the language. Printing, messages and JSON show the name as written.
- Cleanups and resources. These programs compiled before and are now refused: a global holding a resource that no later statement releases, or that a function gives up ([O0004], [O0002]); a resource used as a statement, or a fresh one given to a closure call ([O0004]); a resource lost from a `[H]`, `H?` or `H ! E` that a call returned ([O0004]); an `rc` in an argument of an enum, or read from a global, inside a task ([S0001]); a linear value sent through a function passed as an argument ([E0305]). A parameter without a type that always receives an `rc` now counts its clones, so `strong_count` may answer another number. A failure nobody takes now runs the cleanups after its message and before the program ends with status 3: their output comes after the message.
- Kernels and targets. `x86_64-uefi-pe` and `lume package uefi` of a kernel wrote a file that could not run and now refuse by name. `--target x86_64-none-ihex` of a kernel is now its disk image from address 0 (it was a fragment at 0x10000). A kernel built for `aarch64-*` or another machine refuses. `--target x86_64-none-raw|mbr` of a program that is no kernel refuses (it wrote a program of the host). In `@interrupt` and `@no_alloc` functions and in the handlers of a kernel, a number that needs more than 63 bits, and `+ - *` on a value that is no number, now stop the program with a message (they made a heap cell before); those functions are no longer inlined.
- Certificates. A certificate made by 2026.51.26 keeps `if a and b` as one conditional: the new kernel binds old and new certificates, an older kernel does not bind the new ones. `lume check` no longer reports [C0009] inside the implementations of a trait for `+`, `-`, `*`, `==` of a secret (the compiler never did); `/` and `%` stay refused.
- Native screens. `use std/uidraw` now brings in the names of std/uikit: a program that defines `ui_*` names of its own gets [W0003]. `uidraw_backend()` on Linux opens real X11 windows (before, `open` answered 0); on macOS it gives the AppKit back end, which has not run on a Mac yet.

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
