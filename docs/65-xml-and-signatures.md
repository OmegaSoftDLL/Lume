# 65. XML and signatures inside XML

Two modules, all Lume: `xml` reads and writes, `xmldsig` checks and makes the signatures that SAML, electronic invoices and others put inside a
document. A login by SAML is in [docs/52](52-login-and-sessions.md).

## Reading

```
use std/xml

let d = xml_parse(text)
if d.ok then use(d.root) else log(d.err)          # "line 3, column 14: </b> is expected here"; the place is d.line, d.col too
```

An element is `{name, prefix, uri, attrs, kids, ..}`: `uri` is its namespace, which is what to compare, and never the prefix.

| | answers |
|---|---|
| `xml_is(e, uri, name)` | is it this element |
| `xml_kids(e)`, `xml_all(e, uri, name)` | the elements right inside; those of one name |
| `xml_child(e, uri, name)`, `xml_found(e)` | the first one of that name, and whether there was one |
| `xml_deep(e, uri, name)` | those of one name at any depth, e too, in the order of the document |
| `xml_text(e)` | the whole text right inside, without what a comment or an instruction cuts out |
| `xml_get(e, name)`, `xml_get_ns(e, uri, name)`, `xml_has(e, name)` | an attribute, "" for none |

A document that is not well formed is refused, with the line and the column (counted in characters). Refused by decision:

- **Any DTD** (`<!DOCTYPE`), and so every entity a document declares: no file or address is opened (XXE), nothing grows without end (billion
  laughs). `&amp; &lt; &gt; &quot; &apos;` and `&#..;` are read.
- An encoding that is not UTF-8, and XML 1.1.
- More than the limits: 4 MiB, 100 levels, 200000 nodes, 64 attributes in an element, 128 namespaces and 128 attributes `xml:..` in sight.
  `xml_parse_with(text, {xml_limits() with depth: 20})` changes them.

## Writing

`xml_write(xml_el("p", [xml_at("title", t)], [xml_t(text)]))`. Every value is escaped; a name that is not one, a prefix nobody declares, an
attribute there twice, a comment with `--` stop the program. `xml_write_doc` puts the declaration in front. A node that was read can be put in
another tree: it takes the namespaces it needs with it.

## Canonical forms

`xml_c14n(e, o)` and `xml_c14n_doc(d, o)`, with `o = {xml_c14n_options() with exclusive: false, comments: true, prefixes: ["xs"]}`: Exclusive XML
Canonicalization 1.0 (the one of the options as they come) and Canonical XML 1.0. Only of what was read: an element made by `xml_el` is written and read
first, or the program stops. A form of more than `max` bytes (64 MiB) is not made and the answer is "": a namespace is written again at each element that
needs it, so a short document made for it can have a form of gigabytes. `xmldsig_verify` takes 1 MiB and 8 times the document.

## Checking a signature

```
use std/xmldsig

let r = xmldsig_verify(d, e, xmldsig_keys(certificate_pem))
if r.ok then use(r.signed) else log(r.err)
```

`e` is the element that must be signed, chosen by the program, with the `Signature` right inside it. **Everything after that comes from
`r.signed`**: the element, read again from the bytes that were signed. The rest of the document was signed by nobody. This is what stops
signature wrapping, where the signed element is kept in a corner and another one is put where the program looks.

| | |
|---|---|
| Signatures | RSA (PKCS #1 v1.5, 2048 to 8192 bits), ECDSA P-256 and P-384, with SHA-256, SHA-384 and SHA-512 |
| Digests | SHA-256, SHA-384, SHA-512 |
| Canonicalisation | exclusive and Canonical XML 1.0, with or without comments, `InclusiveNamespaces` |
| Transforms | `enveloped-signature`, then at most one canonicalisation |

Refused, each with its own message: SHA-1 and MD5; HMAC (a public key used as a secret); XPath, XSLT, base64; more than 32 prefixes in `InclusiveNamespaces`; a reference to another element
or address; two references, two signatures, two `SignedInfo`; an `Object`; an ID there twice in the document (`ID`, `Id`, `id`, `xml:id`); a namespace that is a
relative address. A key or certificate inside the document is never used. A certificate given by the caller is read for its key: its
dates and who issued it are for the caller to know, as SAML asks.

A reference by ID never covers comments, whatever its transform says (XML-DSig 4.4.3.3). They are not in `r.signed`, and `xml_text`
does not stop at them: `ana@x.com<!---->.evil.com` is read whole.

## Signing

`xmldsig_sign(text, id, signer, after)`, with `xmldsig_signer(key_pem, certificate_pem)`: RSA-SHA256 or ECDSA-SHA256, exclusive. The signature is checked before the
text is given.

## Encrypted parts

`xmlenc_open(e, keys, signed)` -> `{ok, err, text}`: the bytes inside an `EncryptedData`, or inside an element that holds one, as SAML writes it (XML Encryption 1.1). `keys` are RSA signers
(`xmldsig_signer`), each tried; `signed` is true when a signature that was checked covers the encrypted text.

| | |
|---|---|
| Content | `aes128-gcm`, `aes256-gcm`; `aes128-cbc`, `aes256-cbc` only when `signed` |
| Key | RSA-OAEP: `rsa-oaep-mgf1p` and `rsa-oaep`, with SHA-1, 256, 384 or 512 |

Why AES-CBC needs the signature: it has no way to tell a changed text, and a server that answers one thing for a text that opens to something and another for one that does not is a machine to
decrypt with (Jager and Somorovsky, 2011). With the signature checked first, a changed text never comes to the key. RSA PKCS #1 v1.5 (`rsa-1_5`) is refused always (Bleichenbacher, 1998).

Every failure of the numbers (another key, a changed key, a changed text, a wrong size) has the same answer, `xmlenc_no()`. Only what is written in the open, an algorithm that is
not taken, has a message of its own.

`rsa_decrypt_oaep(key, c, label, hash, mgf)` and `rsa_encrypt_oaep(n, e, msg, label, hash, mgf)` of std/tlspki are RFC 8017 7.1. The decryption looks at the whole block without a branch on what is
in it, checks the private operation with the public key, and answers `{ok: false, plain: ""}` for every failure (Manger, 2001).

## What was run

- `xml_ok.src`, `xmldsig_ok.src` on Windows and Linux (2026-12-24): the examples of the W3C texts (Canonical XML 3.1 to 3.4 and 3.6, Exclusive
  2.2; those with a DTD are run without it, since a DTD is refused, and say what that leaves out), documents signed by OpenJDK 25 in six forms, and the attacks.
- 600 documents made by a program, 14250 canonical forms, against the canonicaliser of OpenJDK 25. Two differences were left, both of
  OpenJDK: it drops what follows a root element that has nothing inside, and in Canonical XML 1.0 it takes the `xml:lang` of a farther ancestor when there is
  a nearer one. A third program (Python, for the 5700 forms of Canonical XML 1.0) agrees with Lume in all of them.
- What Lume signs, RSA and ECDSA, was taken by OpenJDK, and refused after a change.
- Encryption (`saml_ok.src`, macOS, 2026-12-24): six messages encrypted by OpenSSL 3 with RSA-OAEP, SHA-1 to SHA-512, with and without a label; an assertion encrypted by OpenSSL as AES-256-GCM and as AES-128-CBC; the
  same single answer for thirteen kinds of wrong block. The time of the decryption was not measured.
- Not run: xmlsec1, libxml2, .NET.
