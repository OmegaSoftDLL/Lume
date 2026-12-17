# An HTTP server: `use std/httpd`

A server for production written in Lume: HTTP/1.1, typed routes, middlewares, checked JSON, uploads that never sit whole in memory,
compression and several processes. It needs no library of another language.

```lume
use std/httpd
use std/json

fn order(id, qty) = "\{\"id\":" + str(id) + ",\"qty\":" + str(qty) + "\}"
fn shop() =
    httpd_app([
        httpd_route("GET", "/orders/<id:int>", fn(q) => httpd_json(200, order(httpd_int(q, "id"), 1))),
        httpd_route("POST", "/orders", httpd_json_in("item:str qty:int note:str?", fn(q, v) => httpd_json(201, order(10, json_int(json_get(v, "qty")))))),
        httpd_upload("PUT", "/files/<name:str>", 1073741824, fn(q) => httpd_text(200, str(q.size) + " bytes\n"))
    ], [
        fn(q, next) => if httpd_header(q, "authorization") == os_getenv("SHOP_KEY") then next(q) else httpd_text(401, "who are you?\n")
    ])

print httpd_run(httpd_options("127.0.0.1", 8080), shop())
```

`httpd_run` does not come back while the server runs. When it cannot start (the port is taken, the address is not of this machine) it
answers a text that says why.

## Routes

A part of an address between `<` and `>` has a name and a type: `int`, `str`, `uuid`, or `path` for what is left of the address
(never with `..`). An address whose part is not of the type is another address: 404. A GET route answers HEAD too, and the server
itself answers OPTIONS, and 405 with the methods an address has.

| What the handler reads | |
|---|---|
| `httpd_param(q, name)`, `httpd_int(q, name)` | a part of the address |
| `httpd_query(q, name)`, `httpd_form(q, name)` | a value of the query or of a form; `""` when it is missing |
| `httpd_header(q, name)` | a header, in any case |
| `httpd_peer(q)` | the address the connection came from (behind a proxy, the proxy) |
| `q.body`, `q.env` | the body; what `setup` answered in this process |

Answers: `httpd_text`, `httpd_html`, `httpd_json` (status, text), `httpd_answer(status, type, bytes)`, `httpd_redirect(status, to)`;
`httpd_with(answer, name, value)` adds a header and refuses one with a line end inside.

## Checked JSON

`httpd_json_in(shape, fn(q, v) => answer)` runs the function only for a JSON object with the members of the shape: `name:type`, with
`?` after the type when the member may be missing; the types are `str int num bool list obj`. Anything else has its answer already:
415 (another type of body), 400 (not JSON) or 422, with `{"error": ..}` naming the member.

## Bodies that are large

| | the body |
|---|---|
| `httpd_route` | whole in memory, up to `body` bytes (1 MiB); more is 413 |
| `httpd_upload(method, pattern, max, f)` | in a private file: `q.file`, `q.size`. The file is removed after the answer unless it was moved |
| `httpd_form_upload(method, pattern, max, f)` | a form of a browser with files: `q.files`, each `{name, filename, type, file, size}`; the fields by `httpd_form` |
| `httpd_stream(method, pattern, max, {start, piece, done, drop})` | handed over as it arrives; `drop` runs when it did not come to the end |

The middlewares of these routes run before the body is read: a client that may not send has its 401 without sending 1 GB.

## Options

`{httpd_options(ip, port) with workers: 4, log: 0}`:

| | | default |
|---|---|---|
| `workers` | processes; 0 is one for each processor | 0 |
| `body`, `head` | the longest body kept in memory, the longest head | 1 MiB, 32 KiB |
| `wait` | ms for a request to arrive or an answer to be taken; a body must also come at 1 KB a second | 20000 |
| `idle`, `conns` | ms a connection may stay silent; connections of each process | 60000, 10000 |
| `drain` | ms the open requests have when the first process ends | 10000 |
| `gzip`, `log` | compress the answers; a line for each request on the standard output | 1, 1 |
| `setup`, `ready` | `fn(k) => value` once in each process (a connection to the database: `q.env`); `fn(port) => 0` when it listens | |

## What happens when something goes wrong

- A handler that stops with an error (overflow, index, contract, `ctfail`) is a 500 of that request only. The message goes to the
  standard error, never to the client.
- A process that dies is started again. When the first process ends, the others give the open requests their answers and end.
- A request with two meanings is refused and the connection ends: two lengths, a length and chunks, an odd line end, a space
  before `:`. That is what request smuggling through a proxy uses.
- A client that sends or reads too slowly loses its connection after `wait`.

## What it does not do

- TLS, HTTP/2 and HTTP/3: put a proxy that has the certificate in front (Caddy, nginx, a load balancer).
- A handler that waits (a slow query, a call to another service) holds the other requests of its own process. Use more `workers`.
- SIGTERM ends the first process at once; the workers then finish what is open within `drain`.
- WebSocket and answers sent in pieces are not there.
- Its speed against other servers was not measured yet.
