# 46 — Proof-Carrying Binaries ("verify before execute")

Lume already has three pieces no mainstream language ships together: (1) a self-hosted compiler that **proves**
contracts and `law`s at compile time (`lcaas`, QF_LIA), (2) an **independent, dependency-free proof kernel**
(`lcert`) that re-derives the proofs from the source and rejects forgeries — now including general-ADT structural
induction (see `docs/45-depth-hardening.md` / the induction work), and (3) native code generation. Until now that power was reachable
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

### `--rebuild` (source↔binary closure)

`--rebuild` recompiles the embedded source locally and reports `source_binary_match`. The build is byte-deterministic,
so this reproduces the shipped binary exactly and reports `true` — closing the last link: the shipped bytes provably
**implement** the proven source. The certificate embeds not only the source but its bundle source-map (`@@LUME-PCB-MAP@@`),
which the rebuild restores (via `LUME_SRC_MAP`) so the compiler embeds the identical source paths/lines and the bytes
match. Caveat: reproduction requires the **same toolchain version** (`lumec`/`lasm`) that produced the binary; a
different toolchain can legitimately produce different bytes and report `source_binary_match:false` — a toolchain
mismatch, not a tampered binary. Pinning the toolchain identity in the certificate is a future refinement.

## Honest scope (what "verified" means)

- `lume verify-binary` ("verified"): the certificate is cryptographically bound to this binary's exact bytes, **and**
  the independent minimal kernel re-derived and bound every stated obligation to the embedded source. No trust in the
  compiler or the author.
- `lume verify-binary --rebuild` (adds `source_binary_match:true`): the embedded source recompiles, with the same
  toolchain, to the exact shipped bytes — so the binary provably implements the proven source. The complete chain.

## Why it matters

The end of "trust the vendor's binary": zero-trust execution and a zero-trust supply chain, the direct answer to the
supply-chain attacks of today — with the performance of native code and a guarantee nobody else offers. Paired with
Lume's `secret`/`ct_` types, a future slice surfaces side-channel-freedom as a certified, independently-checkable
property of a shipped crypto binary.

## Self-test (100% Lume — Lume tests Lume)

`scripts/pcb_selftest.src` (run with `lume run`) writes a proven program, `build --cert`s it, `verify-binary`s it
(expects verified), tampers the bytes (expects rejected), and checks a binary without a certificate is refused.

## What is not proven

A program that `lume build` accepts always gets its certificate. An obligation the prover left open is in it as `runtime_checked` (the program checks it when it
runs) and in `assumed.not_proven`; the certificate says `"ok":false` and `verify-binary`, `run-verified` and `verify-tree` refuse it. `lume build --cert` ends
with 3 then, and with 0 when all is proven.

A law marked `@tested(test_name)` is the exception, and it is said: the law is stated, the test runs it, nobody proved it. Its row has the status `tested`. The kernel
does not check a proof of it and does not count it in `proven_count`; it checks that the source has the mark, the law and the test ([K0029]). The certificate stands,
the badge says how many such laws there are, and `lume certify` and `verify-binary` name them in `tested_laws`. A law the prover refutes is refused with the mark
too. std/deflate has two: `inflate_gives_the_bytes_of_the_stream` and `deflate_stands_for_its_input` are about whole streams, which the prover does not follow; their
tests run them on 560 streams, and tests/runtime/deflate_model_ok.src on thousands.

Who checks can accept obligations by name: `lume verify-binary --except=NAME,NAME BIN` and `lume run-verified --except=NAME,NAME BIN [args]`. The
rest is checked as always, and the program still checks the accepted ones when it runs. The answer does not call the binary verified: `"badge":"verified-except"`,
`"excepted":[..]`, `"kernel_verified":false`. An obligation that is not named and not proven, or one that has a counterexample, is refused. `verify-tree` has no
such option.

## The four phases (all implemented)

1. **Constant-time certified** — `verify-binary` reports `constant_time_fns` (the program's `ct_` functions, which by
   the language rule make all parameters secret and are held to the `[C0009]` constant-time discipline) and, by
   re-running the full source analysis independently, `constant_time_verified`. Refinement: have the minimal kernel
   itself re-derive constant-time (today it is re-checked by re-running the analyzer, not the minimal kernel).
2. **Zero-trust supply chain** — `lume verify-tree <dir>` verifies every `*.lcert` binary in a directory and exits
   non-zero, naming the failures, if any fails. A package manager or CI gate refuses an unverified release.
3. **Verify before execute** — `lume run-verified <bin> [args]` verifies the binary and executes it only if it
   verifies, refusing otherwise. The loader/CI primitive.
4. **Toolchain identity** — the certificate records the `lumec`/`lasm` identity; `verify-binary` reports
   `toolchain_match`, so a `--rebuild` byte difference is attributable to a toolchain mismatch rather than tampering.

Deterministic `--rebuild` closure (source↔binary) is DONE (above). Further slices: let the minimal kernel re-derive
constant-time directly; an OS-loader hook; signing the certificate for provenance.

## Certified resource bounds (surfaced)

A Lume function with `@bound(cycles: N)` gets a proven worst-case cycle budget (`cycles(fn) <= N`), and the minimal
kernel already re-derives it independently (`wcet_budget(est <= bound)`); termination is likewise proven and
re-derived. `verify-binary` now surfaces these as `wcet_bounds_proven` and `termination_proven` in the badge — so a
proof-carrying binary carries kernel-verified worst-case cycle bounds: "provably bounded" execution (performance you
prove, and immunity to resource-exhaustion / algorithmic-DoS). Next: a proven memory bound (`max_bytes`) and
surfacing the per-function `cycles(fn) <= N` detail.
