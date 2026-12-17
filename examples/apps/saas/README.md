# Notes for teams: the multi-tenant SaaS example

A service where each team (a tenant) has its members and its notes: sign-up, sign-in, a panel, a JSON API, health and readiness for a
balancer. All of it is Lume: the HTTP server, the sessions, the password hashes, the PostgreSQL client and the migrations.

Start a project of your own from it with `lume new saas my-service`.

| file | what it is |
|---|---|
| `main.src` | the program: settings, `--migrate`, `--check`, the server |
| `app.src` | the routes |
| `store.src` | the database: every row of a team is read and written inside `pgtenant_run` |
| `schema.src` | the migrations, with their way back |
| `rules.src` | names, plans and roles; `lume prove rules.src` proves its contracts and laws |
| `views.src` | the pages (std/html: what a person typed is always text) |
| `saas_ok.src` | the test: the migrations both ways, the check of the database, two teams over HTTP |

## How the teams are kept apart

PostgreSQL keeps them apart, not the `where` of each statement. Each table of a team has the column `tenant_id` and a policy (row level
security, forced also on the owner) that compares it with the team of the transaction; the program sets the team only through
`pgtenant_run`. At the start the server runs `pgtenant_check` for its own role and does not start when anything could show or change rows
of another team: a superuser role, BYPASSRLS, a table without its policy, a view that runs with the rights of its owner. The table `tenant`
is the only one shared, and the role may only read it and add to it.

Passwords are Argon2id hashes (std/password). A sign-in that fails takes the same time whether the team, the e-mail or the password was
wrong. Forms sent by pages of other sites are refused (`session_same_site`). The limits of a plan are counted with the team locked, so that
two requests at once cannot both take the last place.

## Deploy it (under 10 minutes)

1. PostgreSQL 14 or newer. As a superuser:

   ```
   create role saas_app login password 'choose one';
   create database saas owner postgres;
   ```

2. The tables, with a role that owns them:

   ```
   SAAS_ADMIN_URL=postgres://postgres:...@db-host/saas lume run main.src --migrate
   ```

3. A key for the sessions, and the check:

   ```
   lume run keys.src                 # put it in SAAS_SESSION_KEYS
   SAAS_DB_URL=postgres://saas_app:...@db-host/saas lume run main.src --check
   ```

4. The server, as a program or as a container image (made without Docker):

   ```
   lume build main.src -o saas
   SAAS_DB_URL=... SAAS_SESSION_KEYS=... SAAS_PORT=8080 ./saas

   lume package docker main.src -o saas.tar --name saas:0.1 --expose 8080
   docker load < saas.tar
   docker run -e SAAS_DB_URL=... -e SAAS_SESSION_KEYS=... -p 8080:8080 saas:0.1
   ```

   With `SAAS_TLS_CERT` and `SAAS_TLS_KEY` (PEM files, EC or RSA keys) it speaks https and HTTP/2 itself; without them, put a proxy that
   speaks https in front. `/health` and `/ready` are for the balancer; the server ends cleanly on SIGTERM.

## Test it

```
lume test rules.src
lume prove rules.src
LUME_TEST_PGSQL_ADMIN=postgres://postgres:...@localhost/postgres lume test saas_ok.src
```

Without `LUME_TEST_PGSQL_ADMIN` the test of the database passes without doing anything; the pages are still tested without a database.
