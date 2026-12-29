# Talking to other services: webhooks, S3, mail

Three modules written in Lume, over `std/http` and `std/tls`. No library of a provider is needed.

## A webhook that arrives: `use std/webhook`

```lume
let r = webhook_stripe(header, body, [os_getenv("STRIPE_WEBHOOK_KEY")], os_unix_time(), 300)
if r.ok == 1 then handle(body) else refuse(400, r.err)
```

`body` is what came in the request, byte by byte: check it before any JSON is read. Keep the id of each event done, since a signed
message can be sent twice. `webhook_github` is for GitHub, `webhook_standard` for the services that follow Standard Webhooks.

## Files: `use std/s3`

```lume
let c = s3_open("https://shop-files.s3.sa-east-1.amazonaws.com", "sa-east-1", os_getenv("AWS_ACCESS_KEY_ID"), os_getenv("AWS_SECRET_ACCESS_KEY"), "")
let p = s3_put(c, "orders/10.pdf", bytes, "application/pdf")
let url = s3_link(c, "GET", "orders/10.pdf", 600)        # works in a browser for ten minutes
```

An object goes whole, in one request and in memory; there is no multipart upload. `r.code` is the name of the error in S3
(`NoSuchKey`, `AccessDenied`). Redirects are not followed, because a signature is for one host: use the address of the region.

## Mail: `use std/smtp`

```lume
let s = smtp_server("smtp.example.com", 465, "tls", os_getenv("SMTP_USER"), os_getenv("SMTP_PASS"))
let m = mail_new("Shop <shop@example.com>", ["Ana <ana@example.com>"], "Your order", "It is on its way.")
let r = smtp_send(s, mail_file(m, "order.pdf", "application/pdf", bytes))
print if r.ok == 1 then "sent " + r.id else r.err
```

- The server must speak TLS 1.3. On port 587 (`"starttls"`) nothing is said before the conversation is TLS.
- `r.refused` lists the addresses the server did not take; the message went to the others.
- `the connection broke before the server confirmed: it may have the message` is the one answer where sending again could make two.
- Whether a message reaches the inbox depends on SPF, DKIM and DMARC of the domain, which the provider sets up. The module does not
  sign with DKIM.

## An account of a person at a service: `use std/oauth`

OAuth 2.0 for a program without a server of its own (RFC 8252): the authorization code with PKCE comes back to an address of this computer, or the person
types a short code at another device (RFC 8628). `oauth_login` keeps the token in the keychain of the system; `oauth_token` gives it back and renews it when it
ends within a minute; `oauth_forget` takes it back at the service and erases it. A web site uses std/oidc.

## A typed client from a description: `lume new client`

`lume new client api.yaml client.src` reads OpenAPI 3 or Swagger 2, in JSON or YAML, and writes records and functions that answer `T ! ApiError`, over
std/apiclient. What a type of Lume cannot say (`oneOf`, `anyOf`, an object without properties) is `ApiJson`. A file that the command did not write is not
replaced. With `--target web` the client is for a page of std/web, over std/webclient: each function takes `fn(T ! ApiError) => message` and gives a
command for `web_do`.

## The text of a picture: `use std/ocr`

The recognizer of Windows 10 and 11, on this computer, for the languages it has installed. On Linux and macOS the answer is the error "absent".

`lume manual services` has a worked integration of each kind: a JSON service, an account, a webhook, a program run beside this one, an official SDK, a C
library, and Windows itself.

## What was tested

The signatures against the examples that GitHub, Standard Webhooks and Amazon publish. The conversations against servers written in
Node that check the signature, the login and the order of the commands by themselves, with refusals and servers that misbehave. The
mail read by the mail library of Python. Linux and Windows. Not tested with the account of a real provider.

- std/oauth: `oauth_ok.src`, against a service in Node that checks PKCE, the address to go back to, the device code, and that a refresh token is used once.
- `lume new client`: `scripts/client_selftest.src`, a client written from a description talks with a service in Node that looks at each request, and a page with the client of `--target web`
  makes the same calls from a browser (Chrome on Windows).
- std/ocr: `ocr_ok.src` draws a text with Windows and reads it back, straight and turned. No real provider was asked.
