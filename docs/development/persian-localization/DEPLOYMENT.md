# Persian image build, staging and production rollout

## Current release: quick-add type captions `.21` (2026-12-01)

Image: `ghcr.io/amirvaziry7/openproject:18.0.0-fa.21-quick-add-locales`

Image ID: `sha256:e194906830b099d76f6d8c38f9b6ccb3ae41a554fa92f6cbb10035f1b63efd15`

This Ruby-only layer on verified production `.20` localizes standard type
captions in the quick-add menu using existing English/Persian seed translations.
Custom names, stored type records, colors, permissions and creation URLs remain
unchanged. Label/ARIA IDs use the type ID for unique Persian labels.

Fresh backup and rollback artifacts are retained privately in
`/opt/apps/openproject/rollout-fa-20261201-1rkgojuj`. The final dump was restored
into a separate recovery database, and all 230 table hashes/counts plus five
asset checksums matched. No table changes were found before reopening. DB/cache
and ten unrelated containers retained their IDs, images, starts and mounts.
No migrations or seeders ran. Maintenance was 11:08:26?11:11:02 UTC,
14:38:26?14:41:02 Tehran. The previous `.20` image/configuration is preserved.

Validation: 48 focused Rails examples passed, the final eight quick-add examples
and Rubocop on three files passed, and four real local Chrome menu checks
verified captions, links, IDs, colors and desktop/mobile placement. A restored
production database probe tested six enabled types in both languages and
unchanged stored type names/colors. Live public login/assets checks passed in
both languages at desktop/mobile sizes. Production user passwords were not
used or reset. Full application/frontend suites were not rerun.

Cold database and asset backups were also downloaded locally and their SHA256
checksums verified. No registry or Git push was performed. Build and rollback
commands are in the linked Documentation runbooks; `.20` and `.19` below are
historical releases.


## Current patch: Persian login and welcome (2026-12-01)

Production is running `ghcr.io/amirvaziry7/openproject:18.0.0-fa.20-language-login`,
ID `sha256:40f179838100e7593804a54dff5e86120aa7b3344ab8768e221c6c2149c71b51`.
It layers three Ruby/ERB files on verified production `.19` without frontend
changes, schema migrations, seed reruns or updates to user language columns.

Persian remains the web default after login for legacy English accounts. A
manual header choice persists in the session and a signed HTTP-only cookie
across login/logout. Stock legacy welcome content is localized at render time;
custom administrator content and stored welcome settings are preserved.

Fresh backups, previous `.19` image/configuration and recovery evidence are in
`/opt/apps/openproject/rollout-fa-20261201-hntkjyxb`. Database and asset restores
were tested separately; 230 tables and five files matched. Before reopening,
all 230 production tables remained unchanged. DB/cache and ten unrelated
containers retained their IDs, images, start times and mounts. The application
was unavailable from 10:47:48 to 10:50:34 UTC (14:17:48–14:20:34 Tehran).

Validation: 40 focused Rails examples passed; real local Chrome credential login
and language switching passed at desktop/mobile sizes; credential HTTP login
also passed against a restored production database. Live production public
login checks passed for Persian/English at both sizes, including secure language
cookie attributes and static assets. Existing production user credentials were
not used or reset. Full application/frontend test suites were not rerun.

For exact build and rollback commands see
[image build](../../../Documentation/08-docker-image-build.md) and
[backup/rollback](../../../Documentation/12-backup-and-rollback.md). No registry
or Git push was performed. Earlier `.19` and `.18` releases below are historical.

## Production update executed on 2026-12-01

Production at `/opt/apps/openproject`, Compose project `openproject`, now uses
`ghcr.io/amirvaziry7/openproject:18.0.0-fa.19-ec4911ab732`, image ID
`sha256:b9798de9389aac564222469188c118b8b52a407132e6f7d7493fb04396b84a99`.
The release was built on the server from the existing verified `.18` runtime,
52 changed runtime files verified against commit `ec4911ab732`, and the tested
compiled frontend. Dependencies and migration files were unchanged. This was
an incremental runtime build; the earlier full Dockerfile build was blocked
by Docker Hub HTTP 403. No registry or Git push was performed.

Before changing services, a restored copy was booted with the candidate.
A final quiesced backup was then restored independently: all 230 table counts
and row-content hashes and all five attachment hashes matched. Backups,
original configuration, previous image archive and reports are private under
`/opt/apps/openproject/rollout-fa-20261201-f6vcszpc`. The previous `.18` image
and a restored recovery database remain available. Database and asset backups
were also copied locally and their checksums verified.

Only web/worker/cron images changed. The base Compose file, `.env`, database,
cache and all ten unrelated containers retained their identities, images,
start times and mounts. The project-owned proxy and hocuspocus were stopped
for backup consistency and restarted with their existing images and IDs.
No migrations or seeders ran, and no existing database or volume was deleted.
Existing monetary numbers were preserved; only the global currency setting
changed to rial. Before reopening traffic, all table contents matched the
backup except this setting; other settings and all attachment files matched.

The application is healthy with Persian default and no pending migrations.
Public login checks passed in Persian/English at desktop/mobile widths,
including font, logo, static assets and default avatar PNG verification.
Existing production user credentials were not used for authenticated UI tests.
See [executed deployment details](../../../Documentation/11-production-deployment.md)
and [backup and image rollback commands](../../../Documentation/12-backup-and-rollback.md).
The older `.18` build and historical operator procedure below are retained
for reference; they do not describe the current deployed image.

## Earlier full build

The earlier versioned candidate was
`ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc` for Linux/amd64.
It contains transparent institutional logo assets on localization commit
`ef70aff4adc`. The source
manifest in `tmp/persian-build/source-manifest.json` records the exact normalized
source used to build it. This is a local image tag, not a published GHCR image.

The initial `.1` image was built and tested locally. Screenshot review then
found the desktop Persian navigation resize handle on the wrong side. The `.3`
candidate includes the corrected logical positioning, mirrored chevrons,
RTL drag direction and a guard against the click generated after releasing a drag.
The `.5` candidate adds a header language selector, including before login.
Selecting an enabled language reloads the whole page and remembers the choice
in the session. It preserves the login return URL and saved account preferences.
The `.6` candidate limits the header dropdown to Persian and English.
The `.7` candidate bundles Vazir v30.1.0 fonts for Persian pages.
The `.8` candidate replaces default application branding with the supplied
institutional logo and displays it prominently on the login page.
The `.9` candidate adds the requested Persian institutional footer to the
application and logo-only layouts, including when the interface is English.
The `.12` candidate uses the full Persian institutional application name in
English/Persian interface text, application titles, mail metadata and seed
display names. Protocol identifiers, URLs and upstream copyright notices remain
unchanged. `.10` and `.11` were intermediate local candidates.

The `.17` candidate adds Jalali date display and date selection for Persian
sessions, including Nowruz and leap-year Esfand. English remains Gregorian.
All persisted dates and scheduling calculations retain their Gregorian ISO
representation. The earlier `.12` candidate used a seed-only overlay; **do not
use that Dockerfile for the calendar changes**, which require the full build
below. Intermediate local builds were used for isolated browser validation.

The `.18` candidate replaces the white-backed logo with a transparent PNG in
all matching PNG/SVG variants and the standalone error page. Its full build
includes the previously validated Persian dates and institutional branding.

Authentication and project-management business logic are
unchanged. See [validation results](VALIDATION.md) for the tested scope, limits
and the unresolved anonymous time-entry bootstrap error.

## Build on Windows

From `D:\MyProject\openproject` in PowerShell:

```powershell
python script/i18n/prepare_docker_context.py --build --tag ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
docker image inspect ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
docker run --rm ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc ruby script/i18n/check_persian
```

The helper supplies a source tar archive to the repository's
`docker/prod/Dockerfile`, target `slim`. It preserves Git executable modes,
includes tracked files with their current edits and explicitly listed new
localization files, and converts UTF-8 text to LF inside the archive. It does
not copy ignored local credentials, dependency directories or generated assets.
Additional new source files must be tracked or added to its explicit list.
It does not change the checkout's line endings. The original direct Windows
build failed when Linux tried to execute a CRLF shell script.

For an existing snapshot, `--refresh --build` updates changed tracked files and
the explicit additions before building. `--reuse --build` deliberately builds
the previously recorded snapshot. Build output is saved to
`tmp/persian-build/build.log`. Use a new versioned tag for a different source
snapshot; do not overwrite a released tag.

The production Dockerfile now pins Bundler 4.0.21. It uses Ruby 4.0.7, Node
24.19.0 and npm 11.19.0. It installs backend/frontend dependencies, registers
plugins, exports i18n-js locales and compiles production assets using a
`nulldb` build database. Its normal `.dockerignore` excludes host-built assets.
The source archive also omits ignored host-built assets, so stale frontend
output does not suppress translation export.

On a Linux checkout with LF scripts and executable permissions, the equivalent
repository-supported command is:

```sh
docker build --platform linux/amd64 --progress=plain --target slim \
  -f docker/prod/Dockerfile \
  -t ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc .
```

Use `slim-bim` if the deployment requires the BIM edition. The validated target
here is standard `slim`, with the Dockerfile's normal BIM runtime tooling
support retained.

## Isolated staging

The staging Compose file is `docker/prod/persian.staging.compose.yml` and uses
project name `openproject-fa-staging`. It creates these new volumes:

- `openproject-fa-staging_pgdata`
- `openproject-fa-staging_opdata`

PostgreSQL has no published port and is attached only to the private internal
staging network. The web service additionally has a dedicated browser bridge
and publishes **127.0.0.1:18080**, not a public interface. No production database
URL, volume or network is referenced. The application database is
`openproject_fa_stage`; Rails specs use a separate `openproject_fa_test` database.

For a new staging environment, run the following from the repository root:

```powershell
python script/i18n/create_staging_env.py --image ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml config --quiet
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml up -d db cache
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml run --rm seeder
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml up -d web worker
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml ps
```

Open `http://localhost:18080`. The new staging admin is `admin`; its generated
password is stored locally in `tmp/persian-staging.env`. That file is ignored,
is never included in the build archive, and must not be shared or committed.
The generator refuses to overwrite an existing environment, so rerunning it
cannot invalidate a running staging database's credentials.

For an existing staging environment, retain that file and update only its
`OPENPROJECT_FA_IMAGE` value when testing a new image. Recreate `web` and
`worker` with `up -d --no-deps --force-recreate web worker`. Do not rerun the
seeder for an image-only same-baseline update. Stop staging without deleting
data using:

```powershell
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml stop
```

## Repeat the focused tests

Build a disposable test image from the repository's `build-base` stage:

```powershell
python script/i18n/prepare_docker_context.py --reuse --build --target build-base --tag openproject-fa-build-base:18.0.0-d0d7ca836aa5
docker build --progress=plain -f docker/prod/persian.tests.Dockerfile -t openproject-fa-rails-tests:18.0.0-d0d7ca836aa5 tmp/persian-build
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml run --rm rails-tests bundle exec rake db:create db:migrate
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml run --rm rails-tests bundle exec rspec spec/features/localization_spec.rb spec/services/set_localization_service_spec.rb
docker compose --env-file tmp/persian-staging.env -f docker/prod/persian.staging.compose.yml run --rm rails-tests bundle exec i18n-tasks check-consistent-interpolations --config config/i18n-tasks-all-files.yml --locales fa
```

This test image installs development/test gem groups; the production image
excludes them. The test service binds the edited audit/spec/layout files so
their latest versions can be checked without modifying the staging application.
`db:structure:load` is not available in this Rails version; `db:create db:migrate`
successfully prepared the separate test database.

For frontend tests, install dependencies and generate plugin links. On Windows
without symbolic-link permission, use directory junctions for the generator's
seven plugin directories, preserving its generated registry. The current host
already has those links. Docker's frontend registration uses Linux symlinks.

```powershell
cd frontend
npm ci
$frontendRoot = (Get-Location).Path
$pluginOutput = [IO.Path]::GetFullPath((Join-Path $frontendRoot 'src/app/features/plugins/linked'))
if (-not $pluginOutput.StartsWith($frontendRoot + '\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Unsafe plugin output path' }
node -e "const fs = require('node:fs'); const symlink = fs.symlinkSync; fs.symlinkSync = (target, link, type) => symlink(target, link, fs.statSync(target).isDirectory() ? 'junction' : type); require('./ci-plugins-generator.js');"
npm run typecheck
$env:CHROME_BIN = 'C:\Program Files\Google\Chrome\Application\chrome.exe'
npm test -- --headless --include='**/{init-locale,main-menu-resizer.component}.spec.ts'
npx eslint src/app/core/setup/init-locale.spec.ts src/app/shared/components/resizer/resizer/main-menu-resizer.component.ts src/app/shared/components/resizer/resizer/main-menu-resizer.component.spec.ts
```

Playwright's bundled Chromium download returned a regional 403 on this host.
The installed Chrome channel worked; the Angular test builder supports the
`CHROME_BIN` override. The production frontend build runs inside the Docker
build after actual Rails locale export; the host's focused unit tests inject
locale fixtures and do not require generated locale JSON.

## Publish only after approval

No registry login, image push or Git push was performed. After explicit approval
and GHCR authentication, the publication command is:

```sh
docker push ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
```

Record the published registry digest and deploy by digest where possible.
The local image ID and source manifest are not substitutes for the registry
digest returned by a successful push.

## Production at /opt/apps/openproject

These commands are an operator runbook; they have **not** been executed against
`185.231.59.205`. Current production Compose filenames, project name, edition
and source/image baseline still need confirmation. The examples assume
`docker-compose.yml` with services `web`, `worker`, `cron` and `seeder`; include
every existing override file in the commands if your installation uses them.

**Compatibility gate:** this checkout is 18.0.0 at `d0d7ca836aa5`. A matching
major version or version string alone is insufficient. Apply the localization
patch to the exact production source baseline if production differs. An older
release must not be replaced with this candidate as a translation-only update.
Any version/schema upgrade needs a separate supported upgrade procedure and
verified database/attachment backups.

After confirming an identical source/schema baseline, completing staging
validation, obtaining publication approval and publishing the image:

1. In `/opt/apps/openproject`, retain the existing `.env`, secrets, PostgreSQL
   image, Compose project name and all volume/bind-mount paths. Take and verify
   your normal PostgreSQL and attachment backups. Do not run `down -v`, rename
   the Compose project or recreate the database service.
2. Save a private rollback configuration and the current local image ID before
   changing the application image. The rendered configuration contains secrets;
   keep it on the server with restricted permissions and do not paste it into
   chat. Commands below use Bash:

   ```sh
   cd /opt/apps/openproject
   umask 077
   ROLLBACK_DIR=$(mktemp -d /opt/apps/openproject/rollback-fa-XXXXXXXX)
   docker compose -f docker-compose.yml config > "$ROLLBACK_DIR/compose.resolved.yml"
   WEB_CONTAINER=$(docker compose -f docker-compose.yml ps -q web)
   ORIGINAL_PROJECT=$(docker inspect --format '{{ index .Config.Labels "com.docker.compose.project" }}' "$WEB_CONTAINER")
   PREVIOUS_IMAGE=$(docker inspect --format '{{.Image}}' "$WEB_CONTAINER")
   printf '%s\n' "$ORIGINAL_PROJECT" > "$ROLLBACK_DIR/project-name"
   printf '%s\n' "$PREVIOUS_IMAGE" > "$ROLLBACK_DIR/previous-image"
   ```

   Record image IDs separately for worker/cron if they currently differ from
   web, and preserve those IDs in the rollback image overlay. Keep the previous
   local image and backups until the rollout has been accepted.
3. Copy `docker/prod/persian.compose.yml` from the reviewed source to this
   directory as `persian.compose.yml`. Export the approved published image or
   digest in the operator's shell; no existing `.env` value needs replacement:

   ```sh
   export OPENPROJECT_FA_IMAGE=ghcr.io/amirvaziry7/openproject:18.0.0-fa.18-ef70aff4adc
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml config --quiet
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml config --images
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml pull web worker cron
   ```

   Privately compare the merged configuration with the saved configuration.
   Only the app images and Persian default setting should change. Verify that
   app startup commands do not independently run a seeder, and `MIGRATE` is
   false. Inspect and adapt any custom startup wrapper before proceeding.
4. Schedule a short maintenance window and recreate only Rails services:

   ```sh
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml stop web worker cron
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml up -d --no-deps web worker cron
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml ps
   docker compose -p "$ORIGINAL_PROJECT" -f docker-compose.yml -f persian.compose.yml logs --tail=100 web worker cron
   ```

   `--no-deps` prevents automatic recreation of PostgreSQL and the seeder.
   Same-baseline localization needs no migrations or reseeding. Existing
   database content and user language preferences remain intact.
5. Check the health endpoint, login, Persian selection/default, an English user
   preference, job processing, navigation collapse/resize, forms and tables.
   Users with a supported English browser or explicit English preference can
   still see English. Keep the reviewed override in the deployment's normal
   command configuration so later restarts use the same image/settings.

## Roll back a same-baseline image update

Choose the rollback directory recorded above. Restore the previous local image
ID without pulling a mutable tag, and use the saved configuration to restore
the former environment settings and original project name:

```sh
cd /opt/apps/openproject
ROLLBACK_DIR=/opt/apps/openproject/rollback-fa-REPLACE_WITH_RECORDED_DIRECTORY
ORIGINAL_PROJECT=$(cat "$ROLLBACK_DIR/project-name")
PREVIOUS_IMAGE=$(cat "$ROLLBACK_DIR/previous-image")
cat > "$ROLLBACK_DIR/images.yml" <<EOF
services:
  web:
    image: $PREVIOUS_IMAGE
  worker:
    image: $PREVIOUS_IMAGE
  cron:
    image: $PREVIOUS_IMAGE
EOF
docker compose -p "$ORIGINAL_PROJECT" -f "$ROLLBACK_DIR/compose.resolved.yml" -f "$ROLLBACK_DIR/images.yml" up -d --no-deps --force-recreate web worker cron
docker compose -p "$ORIGINAL_PROJECT" -f "$ROLLBACK_DIR/compose.resolved.yml" -f "$ROLLBACK_DIR/images.yml" ps
```

Use each service's separately recorded ID if its previous image differed.
Restore the original deployment command configuration for future restarts.
This leaves PostgreSQL and attachment volumes in place and runs no seeder.
It is not a database rollback. If a separate upgrade ran migrations, use that
upgrade's verified backup restoration procedure instead of an image-only rollback.
