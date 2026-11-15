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

## Maintenance API

- `GET /maintenance` — fetch all maintenance schedules
- `GET /maintenance/unit/{unitId}` — fetch schedules for one unit
- `GET /maintenance/recommendations/{unitId}` — generate maintenance recommendations
- `POST /maintenance/create` — create a maintenance schedule
