# Proof from outside: vectors, signature, parts, measures

What a reader who does not trust the makers of Lume can check alone, and with what.

## 1. The cryptography against vectors that others wrote

`scripts/crypto_vectors.src` runs the cryptography of the library against two sets that are not ours:

- **Project Wycheproof** (C2SP, `testvectors_v1`): the edges where implementations have failed (signatures in a second form, points outside the curve,
  tags cut short, sizes that overflow).
- **ACVP of NIST** (`gen-val/json-files/*/internalProjection.json`): the vectors of the validation of FIPS 180, 197, 198, 202, 203, 204 and 205.

```
LUME_VECTORS=<folder with the .json files> lume run scripts/crypto_vectors.src
```

It tells for each file how many vectors ran, how many gave another answer, and how many were not run and why. The job `crypto-vectors` of the CI takes
both sets at a fixed revision and runs them at each change.

| what | from | vectors run |
|---|---|---|
| AES-128/256-GCM, ChaCha20-Poly1305 | Wycheproof, ACVP | 137 + 30, 325 |
| AES-CBC, AES-CTR | Wycheproof, ACVP | 48, 65 |
| X25519, Ed25519 | Wycheproof | 518, 210 |
| ECDSA P-256, P-384 | Wycheproof | 484, 504 |
| ECDH P-256 | Wycheproof | 347 |
| RSA PKCS#1 v1.5 (2048, 3072), PSS (2048) | Wycheproof | 518, 108 |
| SHA-256, 384, 512, SHA3-256, SHAKE256 | ACVP | 512, 132, 1024, 151, 210 |
| HMAC-SHA-256, 384, 512 | Wycheproof, ACVP | 174 + 1125, 174 + 975, 174 |
| HKDF-SHA-256, PBKDF2 | Wycheproof | 86, 60 |
| ML-KEM-512, 768, 1024 | Wycheproof, ACVP | 603, 240 |
| ML-DSA-44, 65, 87 | Wycheproof, ACVP | 719, 210 |
| SLH-DSA, the twelve sets | ACVP | 456 |

Not run, because the library does not offer it: AES-192, AES-CCM, HKDF-SHA-384 as one call, a nonce of GCM that is not of 96 bits, a tag shorter than 128 bits,
compressed points, a salt of PSS that is not as long as the digest, HashML-DSA and HashSLH-DSA, lengths that are not of whole bytes. The chains (MCT) and the messages of
gigabytes (LDT) of ACVP are not run either.

The first run found one defect: the verifier of ECDSA for certificates took a signature written in another form than DER (a zero too many, a length in the long
form, bytes after the end). It never took a signature of another key or of another message. Corrected in 2026.52.9.

These runs are not a certificate. A validation (CAVP, FIPS 140-3) is made by an accredited laboratory, with its own server and vectors; Lume has none.

## 2. Who made a delivery

`MANIFEST.sha256` names every file of an installation, and `MANIFEST.sig` signs that list with ML-DSA-65 (FIPS 204; std/pq).

- `lume self verify` checks every file and the signature, and answers `signed_by`: `lume`, `nobody`, or the name of another key.
- A signed installation is changed by `lume self update --from` only for a package of the same key, or of the key of Lume. `--unsigned` takes another.
- The key of Lume is `c191a91b116c2d9f05d32f30af763eb03abacacf13c3eb851476e188ff65efba` (the SHA-256 of its public key). The compiler carries the name; compare it with this page.
- `lume self new-key FILE` and `lume package user --sign FILE` do the same for a company that hands out its own packages.

The signature says who made the package. That the bytes come from the sources is another check: `lume verify-binary --rebuild` (docs/46) for a program, and the fixpoint
of the compiler for Lume itself.

## 3. What is in a program

`lume parts app.src --bin app -o app.parts.json` lists what goes into a program, each with its SHA-256: the modules of Lume and of the project, the packages, the
files they embed, the libraries of the system they name, and the tools that made it. The format is CycloneDX 1.5 (JSON). The same sources give the same bytes: there is no
date in it.

## 4. How fast it is

`scripts/measures.src` times seven programs of the kinds people write (JSON, regular expressions, a table on the disk, reading by key, the network, tasks, drawing) and sets each against
the number kept in `docs/measures`. A number that got worse by more than a quarter ends it with 1. `scripts/bench_vs.src` compares eleven kernels with C, Rust and Go, and
`scripts/bench_http.src` the HTTP server with Go.
