# 54. Settings and secrets

One function says what the program needs. It answers a record, so the rest of the program uses the settings with their types, and a name
written wrong does not compile.

```
use std/config

fn settings(c) = {port: config_port(c, "port", [8080]),
                  db: config_secret(c, "db.url", Nil),
                  slow: config_seconds(c, "db.slow", [5]),
                  mode: config_one(c, "mode", ["test", "live"], ["test"]),
                  mail: config_maybe(c, "smtp", fn(c) => {host: config_text(c, "smtp.host", Nil), pass: config_secret(c, "smtp.pass", Nil)})}

let s = config_load([config_env("SHOP_"), config_dir("/run/secrets"), config_file_if("shop.yaml")], settings)
print "port {s.port}"
```

The first source that has a name gives its value: here `SHOP_DB_URL`, then the file `/run/secrets/db.url` (or `db_url`, or `DB_URL`), then
`db: {url: ..}` in `shop.yaml`, then the last argument. `Nil` there: the setting must exist. When something is wrong the program ends
with status 78 before it does anything, and says all of it at once; a secret is never written:

```
the settings are not right:
  db.url: not set (looked for SHOP_DB_URL, /run/secrets/db.url, db.url in shop.yaml)
  SHOP_MODE: one of test, live is expected, and it is "prod"
  prot in shop.yaml: the program has no such setting; is it port?
```

`config_try` gives the same without ending, with `told`: each value and where it came from, for the first lines of the log or for a
`--check` option. A name that is only in the environment and that the program does not ask for is not told: the environment is full of
names of other programs.

## A vault

```
let a = vault_kubernetes("https://vault.example.com:8200", "shop")
let s = config_load([config_env("SHOP_"), vault_config(a.v, "secret", "shop/live")], settings)
```

`std/vault` speaks to HashiCorp Vault and OpenBao: login by AppRole, by the service account of Kubernetes or by any other path, secrets with
versions (kv 2), users of a database made for this program, and encryption with a key that stays there (transit). What was read at the start
is not read again: `a.seconds` says how long the token lives, `vault_token_renew` makes it longer.

`std/kms` speaks to AWS KMS and Secrets Manager. `aws_credentials` finds the credentials where Amazon puts them (environment, Kubernetes
service account, container, machine), so none is written in a file.

```
let c = kms_open("sa-east-1", aws_credentials("sa-east-1"), "")
let sealed = kms_seal(c, "alias/shop", document, [{k: "tenant", v: "7"}])     # any size; opened only about the same tenant
let opened = kms_unseal(c, "alias/shop", sealed.data, [{k: "tenant", v: "7"}])
```

## What was tested

The signatures of the examples Amazon publishes for services other than S3, and `secrets_ok.src`: a server in Node that answers as the API documents
say and checks every request with its own code, on Linux and Windows.

On 2026-12-17, with `LUME_TEST_VAULT`, against OpenBao 2.7.3 on Linux (`test_vault_with_openbao`): a login with AppRole and the renewal of its
token; a secret that does not exist, its first version, a second writer refused by check-and-set, the next version; the secret as a source of
`std/config`; the 256 byte values through the transit engine and a text it refuses; a user of MySQL made by the database engine, which logs
in, whose lease is renewed and revoked, and which no longer logs in after that. No HashiCorp Vault itself and no account of Amazon were used.
