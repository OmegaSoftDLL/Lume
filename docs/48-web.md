# 48. Lume in the browser

How `--target wasm32-web-dom` works. How to use it is in `lume manual web` (the same text is in
`docs/LUME_MANUAL_EN.md`); this document is for whoever changes it.

## The pieces

| File | What it is |
|---|---|
| `compiler/stage1/lwasm.src` | The code generator: the tree the x86-64 generator receives becomes a WebAssembly module |
| `compiler/stage1/rt/rt_wasm.src` | The part of the runtime that is assembly or kernel calls on the other systems |
| `compiler/stage1/rt/rt_wasm_vec.src` | The vector intrinsics, as ordinary Lume |
| `compiler/stage1/lwebjs.src` | `lume.js`, the Node host, the service worker and `index.html`, as Lume text |
| `compiler/stage1/web.src` | The application library |
| `compiler/stage1/webserve.src`, `websocket.src` | The server of `lume serve` and of the examples; RFC 6455 |

The front end, the checks and the rest of the runtime (`compiler/stage1/rt/*.src`) are the ones of the native targets,
compiled function by function; only what the program reaches is in the module.

## The module

- One import, `lume.host`: six 64-bit integers in, one out. The numbers are those of Linux system calls, and from 1050 on
  the ones of the page: 1050 arguments and environment, 1051 the stack trace, 1052 sleep, 1060 a batch of requests to the
  page, 1061 its answer.
- Exports: `memory`, `_start` and, for an application, `lume_event(id, n)`.
- Values are the 64-bit words of the native targets. A value that may be a cell is also kept in a second stack in the
  memory of the module, because the collector cannot read the locals of WebAssembly; the slots a function has not
  written yet are zero, and a number (an odd word) is never taken for an address.
- A branch on `os_platform()` for another system is left out when compiling, so a module of the library that has a Windows
  or a Linux side can be used in a page as long as the page's side needs neither.

## Requests to the page

A batch is text, so one call carries many: `G` get, `S` set, `C` call, `N` new, `K` the answer of values, `R` release, `L`
and `U` listen and stop, `P` and `Q` promises, `A` an animation frame, `M` the element of the application. Values: `u` undefined,
`n` null, `t` and `f`, `i` a decimal integer, `d` a number as text, `s` a text, `b` bytes, `a` a list, `o` an object, `k` a name given
by the program, `g` a path from the window, `h` a handle, `c` a function that sends a message, `v` one that draws a video
frame. Handles 0, 1 and 2 are the window, the document and the element of the application.

Text reaches the page as text nodes and attributes, never as HTML. The request text is built by the library from lengths
and bytes, so no text of a user can become a request.

## Tests

- `scripts/web_selftest.src` builds the examples and the pages of `tests/web`, serves them and opens `tests/web/runner.lume`
  in each browser of LUME_TEST_BROWSERS without a window: the runner, itself a Lume page, opens each example in a frame,
  clicks, types, presses keys, reads the colours of the canvas and sends its report.
- `std/webtest` keeps a page in memory: a test presses, types, reads the texts and answers what the program asked of the
  browser (`tests/web/webtest_ok.src`, the two halves of a passkey among them). It runs in plain `lume test`.
- `lume test FILE --target wasm32-web-dom` runs the tests of a file in Node, and in a browser of the machine without a
  window when they start a page (`web_app`). Over the 176 test files of the repository,
  those that need a process, a socket or the hardware are refused when building ([T0902]); the others give the native
  counts.
- Not run in a browser by a test: the clipboard, notifications and passkeys (a person, or a tool that answers for one, must allow them;
  tried by hand with the developer protocol of Chrome and Edge), Safari.
