# An HTTP server: `use std/httpd`

A server for production written in Lume: HTTP/1.1, HTTP/2 and HTTP/3, TLS 1.3, WebSocket, typed routes, middlewares, checked JSON, uploads that never sit whole in memory,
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
| `workers` | processes; 0 is one for each processor the program may use (`cpu_limit()`: the limit of the container counts) | 0 |
| `body`, `head` | the longest body kept in memory, the longest head | 1 MiB, 32 KiB |
| `wait` | ms for a request to arrive or an answer to be taken; a body must also come at 1 KB a second; over HTTP/2 and HTTP/3 up to 5 times as long for an answer while the client is still sending on the same connection | 20000 |
| `idle`, `conns` | ms a connection may stay silent; connections of each process | 60000, 10000 |
| `backlog` | connections the system holds for the server before a process takes them (Linux holds at most `net.core.somaxconn`) | 4096 |
| `hub` | `[httpd_ws_hub(bytes)]`: what `httpd_ws_cast` writes to, for WebSockets in every process (below) | none |
| `drain` | ms the open requests have when the server is asked to stop | 10000 |
| `stack` | bytes that calls inside calls may take in a process; a request that goes past them ends its process, which is started again | 268435456 |
| `linger` | ms the server still takes connections after it was asked to stop, while `/readyz` answers 503 | 0 |
| `next` | a file whose text is the path of the program that serves: write another one there and the server changes to it without a pause (below) | none |
| `tls` | `[httpd_cert("chain.pem", "key.pem")]`: the server speaks TLS (below) | none |
| `acme` | `[acme(names, mail, dir)]`: the server asks for its certificate and renews it (below) | none |
| `http2` | 0: only HTTP/1.1 | 1 |
| `gzip`, `log` | compress the answers; a line for each request on the standard output (2: JSON) | 1, 1 |
| `obs` | `[otlp(obs_new("shop"))]`: metrics, traces and the log of `observe` | none |
| `setup`, `ready` | `fn(k) => value` once in each process (a connection to the database: `q.env`); `fn(port) => 0` when it listens | |

## HTTPS and HTTP/2

```
let o = {httpd_options("0.0.0.0", 443) with tls: [httpd_cert("/etc/shop/fullchain.pem", "/etc/shop/privkey.pem")]}
print httpd_run(o, shop())
```

`fullchain.pem` has the certificate first and then the ones that sign it, as `certbot` writes it. The key is an EC P-256 key (`BEGIN PRIVATE KEY`, `BEGIN EC PRIVATE KEY`; with certbot, `--key-type ecdsa`, its
default) or an RSA key of 2048 bits or more (`BEGIN PRIVATE KEY`, `BEGIN RSA PRIVATE KEY`), which signs with RSA-PSS in constant time; an RSA key
costs about 6 ms of processor a connection, an EC key less than 2. An ML-DSA key (FIPS 204, RFC 9881; OpenSSL 3.5 makes one with `openssl genpkey -algorithm ML-DSA-65`) is taken too: for clients that know
these signatures, beside an EC certificate for the others. With several certificates the one is taken that has the name the client asks
for, among those whose signature the client takes: an EC and an RSA certificate for the same names serve every client. A missing file, or a key that is not the one of the certificate, is said before the server starts.
When the files change, the server reads them again within 5 seconds: a renewal needs no restart, and files that cannot be read leave the old
certificate in its place, with a line on the standard error.

### A certificate by itself (ACME)

```
use std/httpd
use std/acme

let a = acme(["shop.example", "www.shop.example"], "ops@shop.example", "/var/lib/shop/acme")
print httpd_run({httpd_options("0.0.0.0", 443) with acme: [a]}, shop())
```

The server asks Let's Encrypt for the certificate when it starts, proves the names on its own port 443 (`tls-alpn-01`: port 80 may stay
closed), and asks for another when the authority says, or when a third of its life is left. No restart, no second program, no task of the system. Until the first one
arrives, in seconds, a browser is told that there is none yet. To use an authority is to agree to its terms.

- Everything is in the directory (made for the user of the server only): the key of the account, and one file with the certificate and its key,
  which the server looks at every 5 seconds. Keep it between two versions of the program: a new certificate at every start ends in the limits of
  the authority. One server for each directory.
- A failure is written to the standard error with the words of the authority, and tried again after 1, 5, 30 and 60 minutes and then every 6
  hours, or when the authority says; a restart does not begin again at once. The certificate there is stays in use meanwhile.
- `acme_with({acme_options(names, mail, dir) with ..})`: `url: acme_staging()` to try (its certificates are not trusted by browsers) or the
  directory of another authority (https; its root in `SSL_CERT_FILE` when it is your own); `eab_kid`, `eab_key` for one that wants an account
  made before; `kind: "http-01"` with a route that answers `acme_http`, or `kind: "dns-01"` with `dns: [fn(name, value, add) => err]`,
  which writes the record: the only one for `*.shop.example`.
- `acme_renew(a)` is one look without `httpd`, for a program that has its own hours.
- The authority is asked when to renew (RFC 9773), at least once a day: a certificate it must take back is replaced before that. The order says which
  certificate it replaces. One that does not say, or does not answer, changes nothing: then a third of the life left is the time, as it is when the
  answer makes no sense. Whatever it says, the last tenth of the life is never waited for.

Certificates of clients (TLS with a certificate on both sides): the option `clients` names the PEM file of the authorities whose
certificates are taken (read once, at the start; a file that holds none, or `clients` without `tls`, keeps the server from starting). A client must give one that leads to one of them, is in its time and, when it names its uses, names the use
of a client (extended key usage); its signature over the handshake is checked (ECDSA P-256 / P-384, RSA-PSS). `clients_required: 0`
lets a client without one in too. `httpd_client_cert(q)` is the certificate the client gave (DER, `x509_parse` of `tlspki` reads it), ""
when it gave none. A client in Lume gives its own with `tls_identity(cert, key)` and `tls_open_id` / `tls_upgrade_id`.

Certificates taken back before their end: the option `clients_crl` names a PEM file with the lists of revoked certificates (CRL) of those
authorities, all of them in one file. Every certificate of the chain of a client, below the root, then needs a current list of the authority
that made it: signed by it, begun, and before its next update. A certificate that is in the list is refused, and so is one whose authority has
no current list, since what is not known is not good. The file is read again within 5 seconds of a change; one that cannot be read leaves the
old lists in place, which count until their next update. A connection that is already open is not cut when the list changes. HTTP/3 has the same.

The answer of the authority about the certificate of the server (OCSP stapling): `httpd_cert_stapled(chain, key, file)` in the place of
`httpd_cert(chain, key)`. The file is what `openssl ocsp -issuer int.pem -cert cert.pem -url .. -respout file` writes; somebody (a timer of the
system) writes it again before it ends, and the server reads it within 5 seconds. A client that asks for it gets it. A file that is not there, is
about another certificate, says "revoked" or has ended is not sent: a line on the standard error tells it when the file is read, and the site goes on.

- TLS 1.3 only, with ChaCha20-Poly1305 or AES-128-GCM and X25519MLKEM768 (and the two other hybrid groups with ML-KEM), X25519 or P-256. Every browser since 2020 has it; an older client gets the alert
  that says so. Session tickets and early data are not there.
- A browser chooses HTTP/2 by itself (ALPN). Without TLS, HTTP/2 is for a client that knows it beforehand, as a proxy or
  `curl --http2-prior-knowledge`.
- The program does not change: routes, middlewares, uploads and limits are the same code for both protocols. `httpd_secure(q)` says whether
  the request came by TLS.
- One connection has at most 100 open requests; each may take as long as `wait` between two pieces. A client that makes and cancels
  requests, pings or sends empty frames without end loses the connection (1000 at once, then 100 a second), and so does one whose headers
  have no end. A request with a header that could mean two things ends alone; the others of its connection go on.
- Checked by `httpd2_ok.src`: more than 100 conversations in raw frames, each with the code it must get, and the clients of Node, OpenSSL and
  Lume.
- A new connection costs one P-256 signature and one key agreement, about 3 ms of processor together. The key is used without a branch or an
  address that depends on it.

## WebSocket

A WebSocket route lives on the port of the server, beside the API, plain and under TLS (`ws://` and `wss://`). The server does the protocol
(RFC 6455): the program says who may open a connection and what to do with each message.

```lume
use std/httpd
use std/cookie

fn tags_open(q) = if cookie_get(httpd_header(q, "cookie"), "sid") == "" then httpd_ws_refuse(httpd_text(401, "no session\n")) else httpd_ws_join(httpd_ws_says(0, [httpd_ws_text("hello")]), "tags")
fn tags_msg(st, m) = if m.kind == "text" and m.data == "bye" then httpd_ws_end(httpd_ws_says(st, Nil), 1000, "bye") else httpd_ws_says(st + 1, [httpd_ws_text("got " + str(count(m.data)) + " bytes")])

fn scada(hub) = httpd_app([
    httpd_websocket("/live", {httpd_ws() with open: fn(q) => tags_open(q), msg: fn(st, m) => tags_msg(st, m)}),
    httpd_route("POST", "/tags/<name:str>", fn(q) => httpd_text(200, str(httpd_ws_cast(hub, "tags", httpd_ws_text(httpd_param(q, "name") + "=" + q.body)))))
  ], Nil)

let hub = httpd_ws_hub(4194304)
print httpd_run({httpd_options("0.0.0.0", 8080) with hub: [hub]}, scada(hub))
```

`httpd_websocket(pattern, h)` is a route as the others are: the middlewares run first (their headers go in the answer `101`), and `h` is
`httpd_ws()` with the members the program changes:

| member | | default |
|---|---|---|
| `open` | `fn(q) => reply`: the request, before the connection exists. The reply is `httpd_ws_says(state, messages)`, or `httpd_ws_refuse(answer)` with any HTTP answer (401, 403) | everyone is taken |
| `msg` | `fn(state, m) => reply`: a whole message, `m.kind` `"text"` or `"binary"`, `m.data` its bytes | nothing |
| `tick` | `fn(state) => reply`: the time asked with `httpd_ws_in(reply, ms)` has passed | nothing |
| `cast` | `[fn(state, m) => reply]`: a message of the hub for a channel this connection joined; `Nil` sends it on as it is | `Nil` |
| `close` | `fn(state, code, why) => 0`: the connection ended, once for each: 1000 and the others the client said, 1005 when it gave no code, 1006 when the connection was cut, 1001 at the stop of the server or after `idle`, 1011 when the program stopped with an error, 1008 when the client did not read | nothing |
| `max` | bytes of the longest message; a longer one ends the connection with 1009 | 1 MiB |
| `idle`, `ping` | ms without a byte of the client before the end with 1001; ms of silence before the server sends a ping (0: none). An answer to a ping counts | 60000, 20000 |
| `queue` | bytes that may wait for a client that does not read; with more after a broadcast the connection is cut (`close` gets 1008) | 4 MiB |
| `origins` | the sites whose pages may open it: `Nil` is the site of the server itself and whoever names no `Origin` (a program, not a browser); `["https://panel.example"]` adds sites; `["*"]` is any | `Nil` |

A reply is made with `httpd_ws_says(state, [httpd_ws_text(s), httpd_ws_binary(s)])` and changed with `httpd_ws_end(reply, code, why)` (end after
the messages; codes 1000 to 1003, 1007 to 1014, 3000 to 4999), `httpd_ws_in(reply, ms)` (call `tick` in ms), `httpd_ws_join(reply, channel)`,
`httpd_ws_leave(reply, channel)` and, in `open` only, `httpd_ws_proto(reply, name)`, one of the protocols the client offered in
`Sec-WebSocket-Protocol`. The state is a value of the program, one for each connection.

What the server does by itself:

- The handshake: 426 with `Sec-WebSocket-Version: 13` for a request that is no WebSocket request, 403 for a page of another site, 503 while the
  server stops. A browser sends the cookies of the site with the request: check the session in `open` (`std/cookie`, `std/session`); the check of
  `Origin` is what keeps the page of another site from using that session.
- A message in pieces is put together; a ping is answered with its bytes; a pong is taken.
- What the protocol forbids ends the connection with its code: a frame without a mask, bits or kinds that do not exist, pieces out of
  order, a control frame of more than 125 bytes or in pieces, a length written longer than needed (1002); a text that is not UTF-8 (1007); a
  message over `max` (1009). A text the PROGRAM sends that is not UTF-8 is an error of the program: that connection ends with 1011 and the
  line is in the log.
- An error in `open` is 500; an error in `msg`, `tick` or `cast` ends that connection with 1011 and is written to the log. The other
  connections go on.
- When the server is asked to stop, every WebSocket gets a close with 1001 and has `drain` ms to answer it.

### To all: the hub

The processes of the server (`workers`) share nothing, and a connection lives in one of them. `httpd_ws_hub(bytes)` makes a ring of shared
memory before `httpd_run`; given in the option `hub`, every process reads it. `httpd_ws_cast(hub, channel, message)` writes a message for
every connection that joined the channel, in whichever process: from a handler, from `setup`, from a task or a process the program started
after it made the hub. It answers `false` for a message longer than a quarter of the hub, a channel name over 255 bytes or a text that is not
UTF-8. `httpd_ws_hearers(hub)` is how many connections have joined a channel; `httpd_ws_lost(hub)` how many times a process found that
messages it had not read were written over.

Its limits, as measured and as built:

- A message reaches a process within a millisecond when the process is idle (it is woken through a UDP socket of the loopback); a process
  that is inside a handler sees it when the handler ends. Without the wake a process looks every 200 ms.
- The ring holds `bytes`. A process that falls further behind than that loses the messages written over: they are counted, not sent
  again. Size the hub for the longest handler: 1000 messages a second of 200 bytes with handlers of at most 1 s write 224 KB in that second: the 4 MiB above hold 18 of them.
- A connection that joins hears what is written after it joined, nothing from before: send the present state in `open`.
- It is for the processes of one server on one machine. Two machines, or two programs, need a broker (`std/redis`, `std/nats`).
- With the option `next` the program that takes the place has a hub of its own; the WebSockets of the old one are ended with 1001 as it
  drains, and the clients connect again.
- The server sends each message in one frame and never compresses (`permessage-deflate` is not offered: a client that asks for it gets
  the connection without it).

### HTTP/2 and HTTP/3

A WebSocket is an HTTP/1.1 connection. The server does not offer the CONNECT of RFC 8441 (it does not send `SETTINGS_ENABLE_CONNECT_PROTOCOL`),
so a browser that speaks HTTP/2 with the site opens a second connection for the WebSocket and asks for `http/1.1` in the TLS handshake:
nothing to set. A client that asks for a WebSocket address inside HTTP/2 or HTTP/3 anyway has that request ended with `HTTP_1_1_REQUIRED`
(`H3_VERSION_FALLBACK` in HTTP/3), and the rest of its connection goes on.

Checked by `httpd_ws_ok.src`, each scene plain and under TLS: the handshake and its refusals, who may open, text and binary, 100 KiB in seven
pieces with a ping between them, pings and silence, the codes of an end, 18 conversations the protocol forbids, a broadcast to connections in
two processes (from a connection, from an HTTP route, from a process outside the server), 300 broadcasts in order, a client that does not read,
the stop of the server, HTTP/2, and the WebSocket of Node.

## HTTP/3

```
let o = {httpd_options("0.0.0.0", 443) with tls: [httpd_cert("fullchain.pem", "privkey.pem")], http3: 1}
```

The same routes over QUIC (RFC 9000, 9001, 9002, 9114 and 9204), on the UDP port of the same number: open it in the firewall too. A browser
comes by HTTP/2 first, reads the header `Alt-Svc` that every answer then has, and uses HTTP/3 from there on. It helps on roads that lose
packets and for phones that change of network; on a good road HTTP/2 over TCP costs less processor. With `tls` or `acme` only.

- All the processes of the server share the port. A packet says in its first byte whose it is, and goes to that process wherever it was read.
- A client whose address changes (a phone, a router that forgot it) goes on with the same connection once the new address is proven.
- When 64 connections of a process have not proven their address, the next ones must do it before anything is kept of them (Retry). Until an
  address is proven at most three times what came from it is sent to it. A packet of a connection that is gone is answered with its reset.
- No early data (0-RTT), no server push, no dynamic table of QPACK (which a server may leave out), congestion control NewReno.
- Checked by `httpd3_ok.src` and `httpd3_win_ok.src` (Linux, Windows) with the QUIC of OpenSSL as client: requests, bodies of megabytes, 24 ways of being wrong each with its
  code, a road that loses 4 % of the packets, repeats and turns them round, a change of address, four processes, the end of the server.

## Being watched

```
use std/httpd
use std/observe
use std/otlp

fn buy(q) =
    let o = httpd_obs(q) in
    let id = obs_span(o, "db.insert", [obs_s("db.system.name", "postgresql")], fn(o2) => insert(q.env, q.body)) in
    let c = obs_count(o, "orders.made", [obs_s("kind", "new")], 1) in
    let l = obs_log(o, "info", "order made", [obs_n("id", id)]) in
    httpd_json(201, order_json(id))
let routes = [httpd_route("POST", "/orders", buy),
              httpd_health("/healthz"),
              httpd_ready("/readyz", fn(q) => if database_answers(q.env) then "" else "no database"),
              httpd_metrics("/metrics", os_getenv("METRICS_KEY"))]
print httpd_run({httpd_options("0.0.0.0", 8080) with log: 2, linger: 5000, obs: [otlp(obs_new("shop"))]}, httpd_app(routes, Nil))
```

- **Health**: `/healthz` is 200 while the process answers; `/readyz` is 200, or 503 with the reason. Asked to stop, the server says 503 there
  and takes connections for `linger` ms more: the time a balancer needs to see it. Neither writes a line in the log when all is well.
- **Prometheus**: one page for all the processes, whichever of them answers it. Every request is in
  `http_server_request_duration_seconds` by method, route (the pattern, never the address) and status; your own are `obs_count`,
  `obs_gauge`, `obs_time`. The page is not for everyone: give it a key (Prometheus sends it with `authorization: {credentials: ..}`).
- **OpenTelemetry**: with `OTEL_EXPORTER_OTLP_ENDPOINT=http://collector:4318` traces and metrics go to the collector from a process of
  their own, so that a slow collector never holds a request; without the variable nothing is sent. A request goes on with the trace of
  who called (`traceparent`), `obs_span` measures a part, `obs_header(o)` is the header for the next service. The other variables are at
  the head of `otlp.src`. It is OTLP over HTTP with JSON bodies, not gRPC.
- **Logs**: `log: 2` and `obs_log` write one line of JSON each, with `trace_id` and `span_id`.
- **Secrets**: what goes to the log, to a span or to the text of an error loses passwords, tokens, keys, cookies, cards and the passwords
  inside addresses (`use std/redact`), by their names and by their forms; `obs_hide(o, ["cpf"])` adds names. A secret with no name beside it
  and no known form cannot be recognized: do not write it.

`scripts/observe_selftest.src` runs all of it: three processes, a collector that is busy at first, a server that is asked to stop.
`scripts/observe_real_selftest.src` does it with the real ones (2026-12-17, Linux): the OpenTelemetry Collector 0.167.0 takes the traces, the
metrics and the logs and gives the metrics to Prometheus 3.17.0 through its OTLP receiver, and Prometheus reads `/metrics` of the three
processes with the key; the spans keep the trace of who called, the counts agree, no secret reaches either.

## Stopping

SIGTERM (what Docker, Kubernetes and systemd send) and Ctrl-C ask the server to stop: it takes no new connection, gives the open
requests their answers within `drain`, ends its processes, and `httpd_run` returns `"stopped"`; the program then ends with status 0. On
Windows the same happens with Ctrl-C and when the window closes; the events of a log off and of a shutdown take the same path, but those
two were not run in a test. Kubernetes waits 30 s and Docker 10 s
before they kill: keep `drain` below that.

Another program that stays running does it with `os_stop_catch()` once and `os_stop_asked()` in its loop (0, 2 or 15).

## Another program in its place, while it serves

```lume
print httpd_run({httpd_options("0.0.0.0", 8080) with next: "/srv/shop/current"}, app)
```

`/srv/shop/current` is a small file with one line, the path of the program that serves. A deploy puts the new program beside the old one, under
another name, and then the line, written to a file beside and renamed:

```
echo /srv/shop/shop-42 > /srv/shop/current.new && mv /srv/shop/current.new /srv/shop/current
```

- The first process starts that program with the same arguments and hands it the socket it listens on. The socket is never closed, so no
  connection is refused.
- When a process of the new program has done its `setup` (the database answers), the old processes take no more connections and finish the
  answers they began. A connection that is silent is not cut either: its next request has its answer, which says that the connection ends. They
  are gone after `drain` ms at most.
- HTTP/2 and HTTP/3 clients are told (GOAWAY) and the requests that were under way for 1.5 s more are still answered. With HTTP/3 both programs have
  connections on one UDP socket meanwhile: a packet finds the program of its connection by the identifier in it.
- A program that is missing, that ends, or that is not ready in 60 seconds changes nothing: the one before goes on and the standard error says why.
  To go back, write the old path.
- The first process stays for as long as the server lives: for systemd or a container it is one service, with one process number. It starts again a
  program that breaks, and asked to stop it stops whichever serves.
- Started again later, the server looks at the file first: it is always the program named there that serves.
- The new program must listen on the same address: another address is a stop and a start. The same for `http3`: on in both or off in both. It does not go inside `supervise_run`.
  Whoever may write in that file chooses what runs: keep it, and its folder, for the account that deploys.

While you write it, `lume run --watch server.src` does the same by itself: a source is written, the program is built beside, and the server changes
to it; a mistake is shown and the server goes on as it was.

`scripts/httpd_next_selftest.src` does it under four clients that ask without a pause (Windows, Linux, macOS): no request is lost.

## gRPC

`use std/grpcd`: a gRPC server on this one, so that TLS, middlewares, processes, limits, log and metrics are the same, and other routes may be beside it.

```
let app = httpd_app(grpcd_routes([
  grpcd_service("shop.Orders", [
    grpcd_unary("Get", fn(q, m) => grpcd_ok(find(m))),
    grpcd_server_stream("List", fn(q, m) => grpcd_go(first(m)), fn(st) => next(st)),
    grpcd_stream("Chat", {grpcd_handler() with msg: fn(st, m) => grpcd_say(st, [answer(m)])})]),
  grpcd_health(fn(name) => if db_is_up() then 1 else 0)]), [])
print httpd_run(httpd_options("0.0.0.0", 50051), app)
```

| | |
|---|---|
| `grpcd_unary(name, f)` | one message, one answer: `grpcd_ok(bytes)` or `grpcd_fail(status, text)` |
| `grpcd_server_stream(name, f, next)` | one message, many answers; `next(st)` is called when the client has taken what it was given, so an endless answer does not fill the memory |
| `grpcd_stream(name, {grpcd_handler() with ..})` | many messages, many answers, in any order: `start`, `msg`, `done`, `tick`, `drop` |
| `grpcd_say(st, messages)`, `grpcd_go(st)`, `grpcd_end(messages)` | answers now, nothing now, the end; `grpcd_in(reply, ms)`: `tick` is called then |
| `grpcd_head`, `grpcd_trail` | metadata before and after the messages; what the client sent is `httpd_header(q, name)` |
| `grpcd_health(f)` | `grpc.health.v1.Health`, which Kubernetes asks (`grpc:` in a probe) |

- A message is bytes; the `pb_*` functions of `grpc` read and write Protocol Buffers. There is no generator from `.proto` files.
- Without TLS the client must speak HTTP/2 from the first byte, as gRPC clients do ("plaintext", "insecure"). An address of gRPC asked with HTTP/1.1 is 505.
- The time the client gives (`grpc-timeout`) is kept by the server too: status 4. A message over `max` (4 MiB) is 8, a method or a service that is not
  there 12, a method that stops with an error 13, and only that call ends.
- A quiet call has no time limit. A connection that is silent for `idle` ms with calls open gets a ping; without an answer in `wait` ms it ends.
- What a client does not take stops what it may send: 1 MiB waits for it, not more than about 2.
- Binary metadata (`name-bin`) comes and goes in base64, as it is on the wire.
- The client is `grpc`: `grpc_stream`, `grpc_stream_send`, `grpc_stream_recv`, `grpc_stream_end` for calls where both sides speak.
- Checked by `grpcd_ok.src` with the client of Lume and with one written for Node's `http2`, and the client against a public server (grpcb.in).

## In a container

```
lume package docker app.src -o app.tar --name shop:1.0 --expose 8080 --env PORT=8080
docker load -i app.tar
docker run -p 8080:8080 shop:1.0
```

The image is made in Lume, on Linux, Windows or macOS, without Docker. It holds the program (compiled for Linux, x86-64), the trusted
certificates, `/tmp` and a user that is not root: no shell, no package, nothing else. The server above is about 220 KB. The listening
address must be `0.0.0.0`, not `127.0.0.1`.

| option | |
|---|---|
| `--name` | name and tag; by default the name of the file, `latest` |
| `--expose`, `--env NAME=value` | a port, a variable; given again for more |
| `--add FROM:TO` | a file or a folder of this machine, and its place in the image: `--add migrations:/migrations` |
| `--user` | `65532:65532` by default; a port below 1024 may need `0:0` |
| `--certs FILE`, `--certs none` | another PEM file, or none; by default the roots of the machine that makes the image |

Keys and passwords do not belong in `--env`: whoever has the image reads them. Give them when it starts (`docker run -e`).

- The same files give the same bytes, on the three systems, when the certificates are the same (`--certs FILE`).
- A program that uses a library of the system (a `## @link` line) is refused: the image has none.
- `podman load` and `skopeo copy oci-archive:app.tar docker://...` read the same file: it is an OCI image layout and the form of
  `docker save` in one.
- Checked by `scripts/docker_selftest.src`: the `tar` of the system reads it, and on Linux the program runs with the layer as its whole
  file system, as process 1 of a process space and as that user. Loading it into Docker itself was not run: no test machine has one.

## What happens when something goes wrong

- A handler that stops with an error (overflow, index, contract, `ctfail`) is a 500 of that request only. The message goes to the
  standard error, never to the client.
- A process that dies is started again. When the first process ends, the others give the open requests their answers and end.
- A request with two meanings is refused and the connection ends: two lengths, a length and chunks, an odd line end, a space
  before `:`. That is what request smuggling through a proxy uses.
- A client that sends or reads too slowly loses its connection after `wait`.

`LUME_CRASH_FILE=/var/lib/shop/stops.txt` in the environment of the service keeps every stop of its processes in one file (its owner alone reads it): the
program, the process, the time, the message and the calls that led to it.

## What it does not do

- Calls of gRPC over HTTP/3 (they are HTTP/2 everywhere else too), and the reflection service of gRPC.
- A handler that waits (a slow query, a call to another service) holds the other requests of its own process. Use more `workers`.
- WebSocket inside HTTP/2 or HTTP/3 (RFC 8441, RFC 9220) and its compression (`permessage-deflate`): a WebSocket is an HTTP/1.1 connection, see above. An answer in pieces is there for HTTP/2 only (`httpd_talk`, on which `grpcd` is built).
- Against Go 1.27.5 `net/http`, the same clients for both (`lume run scripts/bench_http.src`), 64 connections, a Mac with 8 logical processors,
  2026-12-19, requests a second and the 99th percentile of the time of an answer:

  | route | Lume | Go | Lume / Go | p99 Lume | p99 Go |
  |---|---|---|---|---|---|
  | a text of 13 bytes | 127107 | 109269 | 1.16 | 2.5 ms | 2.4 ms |
  | JSON | 108903 | 100125 | 1.08 | 3.8 ms | 3.0 ms |
  | 1 KB in, 1 KB out | 94219 | 89044 | 1.05 | 4.2 ms | 3.2 ms |

  With `workers: 6`, because the clients run on the same 8 processors. With the 8 processes the server chooses by itself the requests are about the
  same (1.11, 1.07, 1.05) and the 99th percentile is 2.9, 6.4 and 7.3 ms: more processes than free processors, and the connections of a process
  that waits for its turn wait with it, while Go moves them to another thread. On a machine that does other work too, give `workers` the
  processors that are free. Not measured yet on Linux and Windows.
