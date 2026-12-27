# 52. Login, sessions and tokens

Five modules, for the server of [docs/51](51-http-server.md): `cookie`, `session`, `jwt`, `oidc` and `saml`. All of it is Lume: no library of the
system takes part.

## Log in with a service

```
use std/httpd
use std/session
use std/oidc
use std/json

let s = session_new("shop", session_keys(os_getenv("SESSION_KEYS")))
let o = oidc_new(s, "https://accounts.google.com", os_getenv("CLIENT_ID"), os_getenv("CLIENT_KEY"), "https://shop.example.com/back")

fn back(o, s, q) =
    let r = oidc_back(o, q) in
    if r.ok then
        oidc_done(r, session_start(s, q, httpd_redirect(303, r.to), jv_obj([jv_field("sub", json_get(r.claims, "sub"))])))
    else
        oidc_done(r, httpd_text(400, "the login did not work; try again\n"))

let routes = [httpd_route("GET", "/login", fn(q) => oidc_login(o, q, httpd_query(q, "to"))),
              httpd_route("GET", "/back", fn(q) => back(o, s, q)),
              httpd_route("GET", "/me", fn(q) => session_keep(s, q, httpd_json(200, json_write(session_get(s, q))))),
              httpd_route("POST", "/logout", fn(q) => session_end(s, q, httpd_redirect(303, "/")))]
print httpd_run(httpd_options("0.0.0.0", 8080), httpd_app(routes, [session_same_site(Nil)]))
```

`session_key()` makes the key for `SESSION_KEYS`. The address of `back` must be written, letter by letter, in the page of the service where
the program was registered. The person is `sub` together with the service: an e-mail address can change hands, and it is the person's only
when `email_verified` is true.

A service with OAuth 2.0 and no OpenID (GitHub) is `oauth_new(s, login_url, token_url, id, key, back)`: `r.claims` is null, and who it is
comes from its API, asked with `r.access`.

## What is checked

- The answer must belong to a login this browser began (`state`, in a sealed cookie that lasts ten minutes) and come from the service that
  was asked (`iss`, RFC 9207). PKCE is always used.
- The ID token: signed by a key the service publishes, with an algorithm the key has; made by it, for this program, not expired, and for this
  login (`nonce`).
- The key of the program goes to one address, over https, and no redirect is followed there.
- After the login the person goes to an address of this site only.

## Log in with the company: SAML 2.0

For a provider that speaks SAML (Entra ID, AD FS, Okta, Keycloak): `use std/saml`. The whole program is
[examples/web/saml_server.lume](../examples/web/saml_server.lume).

```
let p = saml_provider(fs_read_file("idp.xml"), "", Nil)                                 # the metadata file of the provider; look at p.ok, p.err
let o = saml_new(s, "https://app.example.com/saml/metadata", "https://app.example.com/saml/acs", p)     # once, before httpd_run

fn back(o, s, q) =
    let r = saml_back(o, q) in
    if r.ok then
        saml_done(r, session_start(s, q, httpd_redirect(303, r.to), jv_obj([jv_field("user", jv_str(r.id))])))
    else
        saml_done(r, httpd_text(400, "the login did not work; try again\n"))

let routes = [httpd_route("GET", "/saml/metadata", fn(q) => saml_metadata_answer(o)),   # to give to the provider
              httpd_route("GET", "/login", fn(q) => saml_login(o, q, httpd_query(q, "to"))),
              httpd_route("POST", "/saml/acs", fn(q) => back(o, s, q))]
print httpd_run(httpd_options("0.0.0.0", 8080), httpd_app(routes, [saml_same_site(o)]))
```

- **`saml_same_site(o)`, not `session_same_site(Nil)`**: the provider's answer is a POST from another site, and it lets that one address pass. For the same
  reason the cookie of a login that began (ten minutes, nothing of the person in it) is `SameSite=None; Secure`, so the site must be on https. The session
  that comes after is `Lax`, as always.
- `r.id` is the NameID, with `r.format`. With the format `..:transient` it is another one at each login: ask for `..:persistent` with
  `{o with format: ".."}`, or use an attribute the provider keeps, `saml_attr(r, "..")`.
- A provider that wants signed requests: `{o with signer: xmldsig_signer(key_pem, certificate_pem)}`. The certificate goes into the metadata. `p.signed` is what its
  metadata says of this; Keycloak says yes always and asks for it only of the programs registered so. Without a signer the request goes unsigned, and the provider decides.
- When the provider changes its certificate, its new metadata file has both: read it again and start the program again. The metadata has an end (`validUntil`), and after it no login begins.

What is checked: the signature ([docs/65](65-xml-and-signatures.md)), of the answer, of the assertion or of both, and every one that is there must hold; exactly one assertion in the
document, and only what was signed is read; status; issuer; `Destination`, `Recipient`; `InResponseTo`, against the request this browser made; audience;
`NotBefore`, `NotOnOrAfter`, `SessionNotOnOrAfter`, with 60 s between the clocks (`skew`, 300 at most); a condition that is not known refuses; each assertion once.

The assertions that were used are kept in memory the processes of the server share, as long as they could still be used: 6000 at a time, past that a login is refused.
A server on several machines, or one that must remember through a restart, gives `{o with once: [fn(id, until) => ..]}`: true when the id was not in the database
and is from now on (a unique key).

An encrypted assertion (`EncryptedAssertion`, and in it `EncryptedID` and `EncryptedAttribute`) is opened with `{o with decrypt: [xmldsig_signer(key_pem, cert_pem)]}`: RSA
keys, the new one first while they change; `saml_metadata` then gives the certificate to the provider. AES-GCM of 128 or 256 bits with the key by RSA-OAEP. AES-CBC, which AD FS uses
unless told otherwise, is read only when the provider signs the whole answer: a changed CBC text cannot be told from a right one, and a server that answers differently for the two
is a machine to decrypt with. A key by RSA PKCS #1 v1.5 is refused. Without `decrypt` it is all refused with its name: the answer comes over https and is signed, so encryption is only
for who does not want the browser of the person to read it. Not here: the artifact
binding, a logout by SOAP, being the provider. A login begun at the provider, which nobody asked for, is refused unless `unsolicited: true`: a link can then log a person in as somebody else.

### Leaving everywhere (single logout)

A person who leaves this site leaves the provider and its other programs, and one who left there leaves here. By redirect and by POST, both ways. The messages must
be signed, so it needs a key of this program:

```
let o = {saml_new(s, entity, acs, p) with signer: xmldsig_signer(key_pem, cert_pem), slo: "https://app.example.com/saml/slo"}

fn there(s, q) = json_get(session_get(s, q), "saml")                     # put there at login: jv_field("saml", saml_who(r))
fn who(o, s, q) = if saml_ended(o, there(s, q)) then "" else json_str(json_get(session_get(s, q), "user"))      # at each request

fn leave(o, s, q) =                                                        # POST /logout: this site asks
    session_end(s, q, if saml_logout_why(o, there(s, q)) == "" then saml_logout(o, q, there(s, q), "/") else httpd_redirect(303, "/"))

fn slo(o, s, q) =                                                          # GET and POST /saml/slo: what the provider sends
    let r = saml_slo(o, q) in
    if not r.ok then saml_done(r, httpd_text(400, "the logout did not work\n"))            # r.err is for the log
    else if r.kind == "response" then saml_done(r, httpd_redirect(303, r.to))              # r.partial: some other program could not be told
    else let a = saml_slo_answer(o, r, saml_end(o, r)) in if saml_ended(o, there(s, q)) then session_end(s, q, a) else a
```

- **Ask `saml_ended` at each request.** The provider's request often comes without the session cookie of this site: a browser does not send it with a POST of another site, nor in
  a frame. So `saml_end` writes down who left, where every process of the server sees it, and `saml_ended` is what ends the session. An assertion that was made before the
  logout and arrives after it begins no session. The list is in memory: a server on several machines does not share it, and a restart forgets it, so a session the provider ended is good again after a restart
  when its cookie is still in the browser. It holds some 20000 logouts in the time a session may last (`max`); when it is full, every session begun by then ends. Give
  `{o with ends: [{put: fn(key, at, until) => bool, at: fn(key) => int}]}` to keep it in a database, or end the sessions there yourself, by `r.id` and `r.sessions`
  (Nil: all the sessions of that person).
- `saml_logout_why(o, who)` says what is missing for a logout at the provider ("" when nothing is): without a key, with a provider that has no address for it, or for a
  person who came in another way (a password), end the session of here alone.
- With a `signer` the requests of a login are signed too, and the metadata says so: give the provider the new metadata.
- `saml_same_site(o)` and `saml_metadata(o)` have the address when `slo` is set before them. The provider's addresses come from its metadata (`SingleLogoutService`, `ResponseLocation`).

What is checked in a message of the provider: the signature, always (of a query over the very bytes that came, before anything is read; of a form over the message
itself, and only what was signed is read); a parameter that is there twice, or whose name is written in another way, refuses it; `Destination`, issuer, `IssueInstant`, `NotOnOrAfter` (a request
without it is good for five minutes); each message once; of an answer, `InResponseTo` against the request this browser made, and the status. A name that comes encrypted is opened with `decrypt`.

## Sessions

The data are in the cookie, sealed (ChaCha20-Poly1305, a new key for each message): nobody else reads or makes it, and every process of the
server does. It holds about 2900 bytes. A login always begins a new session.

| | in the cookie | with `store` |
|---|---|---|
| kept by the server | nothing | the data, under a digest of their number |
| ended by `session_end` | this browser forgets it; a copy of the cookie still works, `max` at most | at once, everywhere |
| end all of them | `ver`, or a new key alone | the same |

To change the key: put the new one in front, `SESSION_KEYS=new,old`, and take the old one away after `max` (30 days).

`session_same_site(origins)` answers 403 to a request that changes something and was sent by a page of another site. It goes by what the
browser says (`Sec-Fetch-Site`, `Origin`), so a GET must never change anything.

## Passwords

```
use std/password

let stored = password_hash(pw)                    # $argon2id$v=19$m=19456,t=2,p=1$<salt>$<hash>, for the database
let ok = password_verify(stored, pw)              # constant time
let again = password_needs_rehash(stored)         # weaker settings than these: hash it again at this login
```

Argon2id with the settings OWASP gives (19 MiB, 2 passes, 1 lane), in the PHC form other programs read: a hash made by Node (OpenSSL) is
checked in the tests. A stored text that asks for more than 256 MiB or 16 passes is refused, not computed. When the name of the login is not
known, check `password_dummy()` anyway, so that a wrong name and a wrong password take the same time.

Users that come from another system with bcrypt hashes log in as they are: `password_verify` reads `$2a$`, `$2b$` and `$2y$` (the password and a zero byte after it, 72 bytes at most, as bcrypt always counted), and `password_needs_rehash` answers true for every
bcrypt hash, so the first right login writes an Argon2id hash in its place:

```
if password_verify(stored, pw) and password_needs_rehash(stored) then save(user, password_hash(pw))
```

No bcrypt hash is made by Lume. Its key schedule is a routine of the runtime written in Lume (`crypto_bcrypt_eks`, `rt/rt_bcrypt.src`); the
same schedule is library code in `password.src`, and the tests compare the two and hold the published values of crypt_blowfish and OpenBSD.
A stored bcrypt of cost 12 takes about 0.35 seconds to check (a C library takes a quarter of a second) and each cost more doubles it.

The cost is what the stored text says, so a table somebody else may write could hold a cost that takes hours. `password_verify` therefore
refuses a bcrypt cost above 16 (`password_bcrypt_cost()`; about 6 seconds) without computing anything: it answers false at once.
`password_verify_max(stored, pw, cost)` is the same check with the limit you name (4 to 31), for a system whose hashes are known to be
dearer or that wants a lower ceiling, and `password_bcrypt_cost_of(stored)` gives the cost written in a hash (-1 when it is not bcrypt), so
a login can tell "this hash is above the limit" from "wrong password" and say so in its log.

## Tokens

```
let v = jwt_verify(token, jwt_jwks(keys_text, "RS256"), jwt_rules("https://issuer", "my-api"))     # {ok, err, claims, head}
let key = jwt_new("ES256", "2026-12")                                                              # keep key.priv
let token = jwt_issue(key, "https://me", "my-api", "user-7", 900, [jv_field("role", jv_str("admin"))])
let page = jwt_public([key])                                                                       # for /.well-known/jwks.json
```

| | verified | signed |
|---|---|---|
| HS256, HS384, HS512 | yes | yes |
| ES256, EdDSA (Ed25519) | yes | yes |
| ES384, RS256/384/512, PS256/384/512 | yes | no |

`none` does not exist; a token without `exp` is refused; a name written twice, a key inside the token and an extension (`crit`) refuse it.
For an API, `oidc_bearer(o, q, "my-api")` does it all with the keys of the service.

## Not here

The implicit flow, encrypted tokens (JWE), ES512, signing with RSA, and the `common` address of Microsoft (its issuer is not the one it
says: use the address of your tenant). What Google says of itself was read and a login address made of it.

## What was run

`oidc_ok.src` on Linux and Windows: a service written for the test in Node, with the crypto of Node, that answers wrongly in eleven
ways. On 2026-12-17, with `LUME_TEST_KEYCLOAK`, against Keycloak 26.8.3 on Linux: a person logs in through the form of Keycloak, comes back,
and the site knows who it is; what the service says of the person, a new token from the refresh token, a token for the program
(`client_credentials`), the address to leave, and a wrong password that ends on the page of the service. Keycloak was reached over HTTP on
the same machine (`transport: "https+loopback"`); no login at a service of the Internet, which needs an account there.

`saml_ok.src` on Windows and Linux (2026-12-24): answers signed by OpenJDK, every check with one thing wrong at a time, the known attacks, and a whole login with a
server of two processes and a provider written for the test. With `LUME_TEST_SAML_IDP`, against Keycloak 26.8.3 on Linux: a person logs in through its form by an unsigned
redirect, a signed redirect and a signed form; the same answer a second time, and a changed one, are refused; an encrypted assertion is refused with its message. Not run: Entra ID, AD FS,
Okta.

The single logout, in the same file, on Windows (2026-12-24): requests and answers signed by .NET (`SignedXml`) and by Node (zlib and OpenSSL), each check with one thing wrong at a time by both
bindings, the attacks on the query and on the form, and the whole way with a server of two processes, with the provider written for the test. What this side
sends was verified once by hand with .NET and Node. Not run: any real provider.

