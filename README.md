# Operion-services

Java Spring Boot + PostgreSQL backend for Operion, a specialized ERP for shooting range
businesses. Start with `CLAUDE.md` for context — architecture, active rules, and module
inventory. `OPERION_BE_PLAN.md` has the full detail; `OPERION_BE_CHANGE_QUEUE.md` tracks
open backend tasks; `OPERION_UI_SCREEN_INVENTORY_PLAN.md` and `screens/` track the UI
planning track.

## Run it locally

Needs Java 17 or newer (the machine has 21) and PostgreSQL on `localhost:5432` with a
database named `operion`. Maven comes with the repo (`mvnw.cmd`), so nothing else to install.

From the repo folder (on the product owner's laptop, `C:\richards stuff\demo`):

```powershell
.\mvnw.cmd spring-boot:run
```

The `.\` matters: PowerShell won't run a script from the current folder by its bare name,
and on that laptop cmd won't either. Ready when the log says `Started OperionApplication` (about
10 seconds once compiled); stop it with Ctrl+C. It listens on `http://localhost:8080`; a
request without a token answers 401 `{"error":"Sign in first"}`, which means it's up.

With no environment variables set, it uses the local defaults in `application.properties`:
database user `postgres` / `root`, a development-only JWT secret, and uploads kept on disk
in `local-uploads\` (BE-30), so photos work without R2. Flyway applies any new migration on
start; it warns that PostgreSQL 18 is newer than it was tested on, which is harmless here.

To sign in on the product owner's dev database: `admin@test.com` and its copies
`admin1@test.com` … `admin10@test.com` (added 15 Nov 2026 straight into the database), all
password `123456`, the ADMIN role with no scope, at `BLITZ_BDG`. With no scope they can't
grant one (BE-31): use the HQ super admin for that. For the store Owner's side, `owner@test.com`
("Test Owner") and `owner1@test.com` … `owner10@test.com` ("Test Owner 1" … "Test Owner 10"),
added 15 Nov 2026 the same way: same password, the OPERATOR role with OWNER scope at
`BLITZ_BDG`. They exist only in that database.

To override a default for one run, set it first in the same PowerShell window:

```powershell
$env:DB_PASSWORD = "your-password"
.\mvnw.cmd spring-boot:run
```

Other useful commands:

```powershell
.\mvnw.cmd test                      # all tests (they share the dev database, see CLAUDE.md)
.\mvnw.cmd -Dtest=SpendingTest test  # one test class
.\mvnw.cmd package -DskipTests       # build target\operion-0.0.1-SNAPSHOT.jar
java -jar target\operion-0.0.1-SNAPSHOT.jar
```

To try it from a phone, start the backend first, then run the mobile repo's `tunnel.cmd`
by its full path in a separate window (`"C:\richards stuff\operion-mobile\tunnel.cmd"` on
that laptop): it opens tunnels to the app and to this server and prints a QR code for Expo
Go.

A deployed server sets real values instead: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`,
`JWT_SECRET`, `UPLOAD_STORAGE=r2` with the four `R2_*` variables, `TZ=Asia/Jakarta`, and,
once, `BOOTSTRAP_ADMIN_EMAIL` / `BOOTSTRAP_ADMIN_PASSWORD` for the HQ super admin's first
password.

## SIT on Render and Supabase

A second environment for system integration testing, set up 25 Dec 2026, while Railway (the
main host) is down. Railway's setup is untouched: nothing below changes how Railway builds
or runs this repo.

| Piece | Where | Cost |
|---|---|---|
| Java server | Render, free plan, Singapore (`render.yaml`, `deploy/render/Dockerfile`) | free |
| Database | Supabase (Postgres) | free |
| Photos | Cloudflare R2 | free up to 10 GB |
| Phone app | an APK from EAS, the `sit` profile in the mobile repo's `eas.json` | free tier |

Supabase only hosts the database: it can't run a Java server, so the server runs on Render.
Render's free plan sleeps after 15 minutes without a request and takes a minute or more to
wake, and Supabase pauses a free project after a week without database activity (it had,
before 25 Dec: a paused project's address doesn't even resolve).
`.github/workflows/keep-sit-awake.yml` keeps both awake once the repository variable
`SIT_BACKEND_URL` is set: every 10 minutes it tries to sign in with an address no account
has, which makes the server look it up in the database.

Put the Supabase project in **Singapore**, like the Render server: every database query
crosses between the two, and a page makes several.

**1. Supabase.** In the project, open **Connect** and copy the **Session pooler** details
(host `aws-…-<region>.pooler.supabase.com`, port 5432, user `postgres.<project ref>`). Use
the session pooler, not the direct address (IPv6 only, which Render can't reach) or the
transaction pooler (port 6543, which breaks the server's prepared statements). In
**Project Settings → Data API**, switch the Data API off: the app never uses it. Migration
V19 also locks the tables away from it, in case it's switched back on.

**2. Load the SIT data before the server's first start.** An empty Supabase database can't
be built by Flyway: V1 comments on the `pgcrypto` extension, and on Supabase only its owner
may (`must be owner of extension pgcrypto`, seen in a local rehearsal). So the database
starts from a copy of the dev database with the test data taken out
(`deploy/supabase/sit-seed-filter.sql` says what stays):

```powershell
$bin = "C:\Program Files\PostgreSQL\18\bin"; $env:PGPASSWORD = "root"
& "$bin\pg_dump.exe" -U postgres -h localhost -d operion -Fc -f operion-copy.dump
& "$bin\psql.exe" -U postgres -h localhost -d postgres -c "DROP DATABASE IF EXISTS operion_sit;" -c "CREATE DATABASE operion_sit;"
& "$bin\pg_restore.exe" -U postgres -h localhost -d operion_sit operion-copy.dump
& "$bin\psql.exe" -U postgres -h localhost -d operion_sit -v ON_ERROR_STOP=1 -f deploy\supabase\sit-seed-filter.sql
& "$bin\pg_dump.exe" -U postgres -h localhost -d operion_sit --no-owner --no-privileges --exclude-extension=pgcrypto -f sit-seed.sql
```

Then remove the line `SET transaction_timeout = 0;` from `sit-seed.sql` (Postgres 17 and
up only) and load it, with the lockdown, in one transaction. Type the database password
into your own terminal, never into a file in this repo:

```powershell
$env:PGPASSWORD = Read-Host "Supabase database password"
& "$bin\psql.exe" "host=<pooler host> port=5432 dbname=postgres user=postgres.<project ref> sslmode=require" -1 -v ON_ERROR_STOP=1 -f sit-seed.sql -f src\main\resources\db\migration\V19__supabase_lockdown.sql
```

**3. Cloudflare R2.** Create a private bucket and an API token with Object Read & Write on
it. You need the account ID, the token's access key ID and secret, and the bucket name.

**4. Render.** New → Blueprint → this GitHub repo. Render reads `render.yaml` and asks for
each secret:

| Variable | Value |
|---|---|
| `DB_URL` | `jdbc:postgresql://<pooler host>:5432/postgres?sslmode=require` |
| `DB_USERNAME` | `postgres.<project ref>` |
| `DB_PASSWORD` | the Supabase database password |
| `R2_ACCOUNT_ID`, `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY`, `R2_BUCKET` | from step 3 |
| `BOOTSTRAP_ADMIN_EMAIL`, `BOOTSTRAP_ADMIN_PASSWORD` | the HQ super admin's email and a first password; remove both after the first sign-in |

`JWT_SECRET` is generated by Render; the rest are filled in. It deploys `main` on every push.
The server is up when its log says `Started OperionApplication`; then
`https://<service>.onrender.com/auth/me` answers 401 `{"error":"Sign in first"}`.

**5. First sign-in.** Sign in as the HQ super admin with the first password, change it in the
app, remove the two `BOOTSTRAP_*` variables in Render, then add SIT's people in **People**,
with real names. The SIT data has no other accounts.

## Maintenance API

- `GET /maintenance` — fetch all maintenance schedules
- `GET /maintenance/unit/{unitId}` — fetch schedules for one unit
- `GET /maintenance/recommendations/{unitId}` — generate maintenance recommendations
- `POST /maintenance/create` — create a maintenance schedule
