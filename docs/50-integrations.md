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

## What was tested

The signatures against the examples that GitHub, Standard Webhooks and Amazon publish. The conversations against servers written in
Node that check the signature, the login and the order of the commands by themselves, with refusals and servers that misbehave. The
mail read by the mail library of Python. Linux and Windows. Not tested with the account of a real provider.
