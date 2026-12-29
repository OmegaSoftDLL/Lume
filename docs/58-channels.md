# Channels: a version that does not change while it is used

Two channels, each naming one version of Lume:

- `daily`: the last installation. It may be ahead of the batteries.
- `stable`: at most one version a week, named by its year and week (`2026.51`). It is taken only with the reports of two whole batteries of that
  same version, one on Linux and one on Windows, without a failure, and with the list of what may break in it.

```
lume +stable build app.src -o app      one command by the stable version
LUME_CHANNEL=stable                    every command (the name of a version serves too: LUME_CHANNEL=2026.51)
lume channel                           the channels and the versions that are here
lume channel breaks stable             what may break in it: read it before moving a project
lume channel check stable              every file of it against its SHA-256
```

## What does not change

A project names the version that builds it with a file `.lume-version` in its folder (or in one above): one line, the name of a version or of a
channel. Every command run there goes to that version, as `lume +NAME` does; `lume +NAME`, `LUME_CHANNEL` and `lume channel` come before the file.
So the next delivery does not change what builds a project until the project says so.

A version is a folder of its own, `versions/<version>` beside the tools (or under `LUME_VERSIONS`), copied once and never written to again by an
update. `lume channel add` refuses a version that exists: a correction of `2026.51` is `2026.51.1`. A channel is a file of one line, replaced in one
step. A command that is running when the channel moves ends with the tools it began with; the next one takes the new version. The version of
before stays, and `lume channel set stable 2026.50 --back` returns to it at once.

The caches of a version are its own (`versions/<version>/build`), so two versions never read each other's work.

## Making a version

```
lume channel add 2026.51                                       copies this installation, reads each file back, writes VERSION.sha256
lume channel set daily 2026.51
lume channel set stable 2026.51 --linux=l.txt --windows=w.txt
```

`lume channel add 1.2.0 --from=FOLDER --no-notes` takes a package that was made before that text was asked for.

`add` asks for a text under `## 2026.51` in [what-may-break.md](what-may-break.md); when nothing is known, that is what it says. It also compares
the library with the version before: a builtin, or a function that the manual names, that is gone or takes another number of arguments has to be named in that text,
or the version is refused. `set stable`
refuses a missing report, a report of another version or system, one with a failure or where nothing passed, and a second move within six days;
`--urgent=REASON` is for a correction that cannot wait, and the reason stays in `channels/stable.log`. A report is four lines, and is
kept in `channels/reports`:

```
version: fb8407d4
system: windows
passed: 461
failed: 0
```

`version` is the first line of `DELIVERY.txt`, the commit that the installation was made from. `tests/` holds the battery.

Code: `compiler/stage1/channel.src`; tests: `compiler/stage1/channel_ok.src`, `scripts/channel_selftest.src`.
