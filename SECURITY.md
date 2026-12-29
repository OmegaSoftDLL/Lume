# Security Policy

## Supported versions

The newest public version `1.x` gets every correction. The one before it gets the corrections of security for 90 days after the newest went out. How long a
version is kept is written in [docs/70-compatibility-and-support.md](docs/70-compatibility-and-support.md).

| Version | Status |
| --- | --- |
| `1.3.x` | Supported |
| `main` | Supported |
| `1.2.0` | Security only, until 2027-03-26 |
| `< 1.2.0` | Not supported: move to `1.3.x` |

## Reporting a vulnerability

Report suspected vulnerabilities privately through
[GitHub Security Advisories](https://github.com/OmegaSoftDLL/lume/security/advisories/new).
Do not open a public issue, pull request, or discussion containing an exploitable reproduction.

Include:

- the affected release or commit, operating system, and architecture;
- the security impact and any affected trust boundary;
- a minimal, self-contained reproduction with exact commands;
- relevant diagnostics or logs, with credentials and personal data removed; and
- a suggested mitigation, if available.

What happens then:

| Step | At most |
| --- | --- |
| An answer that says we have the report | 3 days |
| Whether it is a fault, how bad, and which versions have it | 10 days |
| The correction of a fault that reaches a program from outside | 30 days |
| The correction of any other fault | 90 days |
| The notice, with the versions that have it and the one that corrects it | the day of the correction |

The notices are in [docs/security-notices.md](docs/security-notices.md) and as an advisory on GitHub. When a time cannot be kept, the reporter is told why and gets a new date. Please do
not make the fault public before the notice. The reporter is named in it when they want to be.

A fault someone already uses against others is told at once, with what to do until the correction is there.

## Scope notes

- Compilers and assemblers (`lumec`, `lasm`, and the frozen `lume0` bootstrap seed) emit and execute native machine code when invoked with `run` or `build`. When evaluating untrusted third-party code, use isolated execution modes (`@wasm-sandbox`, capability-restricted modules, or OS containerization).
- P33 software-protection profiles (`--protect standard|hardened|max`) provide symbol stripping, string literal encryption, and control-flow/arithmetic obfuscation for intellectual-property defense, but are not a substitute for cryptographic key management.
