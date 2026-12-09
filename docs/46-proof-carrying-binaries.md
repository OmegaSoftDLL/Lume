# 46 — Proof-Carrying Binaries ("verify before execute")

Lume already has three pieces no mainstream language ships together: (1) a self-hosted compiler that **proves**
contracts and `law`s at compile time (`lcaas`, QF_LIA), (2) an **independent, dependency-free proof kernel**
(`lcert`) that re-derives the proofs from the source and rejects forgeries — now including general-ADT structural
induction (see `docs/45` / the induction work), and (3) native code generation. Until now that power was reachable
only through `lume certify <src>`. Proof-Carrying Binaries release it **onto the binary itself**.

## What it is

- `lume build --cert <file.src> [-o <out>]` builds the native binary **and** writes a self-contained certificate
  `<out>.lcert` next to it.
- `lume verify-binary [--rebuild] <out>` has the independent kernel re-check that certificate in milliseconds.

A consumer — a CI gate, a package manager, a careful operator, eventually an OS loader — can therefore **refuse to
run code whose certificate does not verify**, without trusting the compiler, the toolchain, or the author.

## The `<bin>.lcert` artifact (format `lume-pcb-v1`)

Line-delimited, sentinel-separated, self-contained (no JSON escaping of the payloads):

```
#lume-pcb-v1
binary_sha256:<64 hex of the built binary>
@@LUME-PCB-CERT@@
<the certificate JSON exactly as `lume certify` produces it>
@@LUME-PCB-SRC@@
<the bundled, self-contained Lume source>
```

It carries everything a third party needs: the binary's hash (binds the cert to those exact bytes), the proof
certificate (obligations + proof terms), and the source the kernel re-derives from.

## What `verify-binary` checks

1. **Binding to this binary**: `sha256(<bin>)` must equal the `binary_sha256` in the certificate. Flip one byte and
   verification fails (`"badge":"unverified","error":"binary does not match its certificate"`).
2. **Independent re-derivation**: the `lcert` kernel runs the existing `@check-source` path on the embedded source —
   it re-derives and binds **every** obligation (contracts, `law`s, including inductive proofs) to that source. A
   forged or mismatched certificate is rejected; nothing is taken on trust from `lcaas` or the author.

On success it prints `{"ok":true,"badge":"verified","binary_sha256":...,"kernel_verified":true,"source_bound":true}`.

### `--rebuild` (experimental)

`--rebuild` also recompiles the embedded source locally and reports `source_binary_match` — whether the bytes
reproduce. This closes the last link (that the shipped binary faithfully implements the proven source). It is
currently best-effort: a match requires identical build options and a deterministic build. Making it a guarantee
(record the build options in the cert; reproducible builds) is the next slice.

## Honest scope (what "verified" means, and does not)

- "verified" means: the certificate is cryptographically bound to this binary's exact bytes, **and** the independent
  minimal kernel re-derived and bound every stated obligation to the embedded source. No trust in the compiler.
- It does **not** by itself prove the shipped bytes implement the source — unless `--rebuild` reports
  `source_binary_match:true`. That deterministic closure is the next slice.

## Why it matters

The end of "trust the vendor's binary": zero-trust execution and a zero-trust supply chain, the direct answer to the
supply-chain attacks of today — with the performance of native code and a guarantee nobody else offers. Paired with
Lume's `secret`/`ct_` types, a future slice surfaces side-channel-freedom as a certified, independently-checkable
property of a shipped crypto binary.

## Self-test (100% Lume — Lume tests Lume)

`scripts/pcb_selftest.src` (run with `lume run`) writes a proven program, `build --cert`s it, `verify-binary`s it
(expects verified), tampers the bytes (expects rejected), and checks a binary without a certificate is refused.

## Roadmap (next slices)

1. Deterministic `--rebuild` closure (record build options in the cert; reproducible builds) → `source_binary_match`
   becomes a guarantee.
2. `secret`/`ct_` constant-time surfaced as a certified property in the badge.
3. `lume pkg`/package-install refuses an unverified bundle (zero-trust supply chain).
4. An OS-loader / CI verify shim.
