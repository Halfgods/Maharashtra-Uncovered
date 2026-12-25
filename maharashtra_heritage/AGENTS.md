# Serverpod project

This project is a Serverpod server (backend).
Build for multiple users, use Serverpod's built-in authentication, which is already set up in `lib/server.dart`.

The server runs under the Serverpod runner, a background process per server package. The user attaches to it with `serverpod start`. There is no need to check if the server is running: make the changes and call the `serverpod` MCP tools as needed. If the server is not running, an informative error message will be received from the MCP server. Then call `tail_runner_logs` to learn whether it is still starting or why it stopped. If nothing is running, start it with `serverpod runner start` in `maharashtra_heritage_server`, which returns once the server is up and leaves it running for the user to attach to. If it fails, fix the cause it reports (a build error, a port held by another process, Docker) instead of retrying; only a `serverpod runner start` your shell killed on a timeout is run again, since the runner keeps starting. Leave the runner running, and run `serverpod runner stop` only when asked.

While running, the runner watches for file changes to run incremental code generation and hot reload the running server. `serverpod runner status` prints its state and the server addresses, which are not always the configured ports when another Serverpod runner on the machine holds them.

Calling `serverpod generate` directly is not needed, but might be useful to troubleshoot when an incremental generation fails.

ALWAYS use the MCP server instead of the command line for the tasks below. The `serverpod runner` commands are the exception: they manage the stack itself. Use the MCP server to:

- `create_migration` and `apply_migrations` for database (after you change data models).
- `create_repair_migration` if the database has drifted out of sync with the migrations.
- `tail_server_logs` to read logs from the server.
- `tail_runner_logs` to read the output of the runner itself (code generation, compilation, Docker, raw server output). The only tool that also works while the server is starting or after it stopped.
- `hot_reload` / `hot_restart` to reload or restart the server. Use `hot_restart` for changes that hot reload cannot apply, such as changes to `main()`.

NEVER edit generated code. The server's `lib/src/generated/` directory and the whole `maharashtra_heritage_client` package are rewritten by the code generator. Change the `.spy.yaml` models, the endpoints, or `lib/server.dart` instead.

Migrations are a narrow exception: the `migration.sql` of a generated migration MAY be edited by hand when the generated SQL would lose data — to add a data transformation, or to reach a destructive change through non-destructive steps. Never touch the other files in the migration directory, and keep the schema the SQL ends up with identical to `definition.sql` — new databases are created from that file and never run `migration.sql`.

Only when the MCP is not available or `serverpod runner start` cannot bring the server up, fall back to the CLI in the server package:

- `serverpod generate` to regenerate the client and the generated server code.
- `serverpod create-migration` after changing a model with a `table` (add `--force` for destructive changes). It only writes the migration; the runner applies pending migrations when it boots the server.

Tests need no Docker. `config/test.yaml` sets `database.dataPath`, so Serverpod starts and manages the test database (an embedded PostgreSQL) itself, and the project's `docker-compose.yaml` is not used for it. Just run `dart test` in the server package.

Checklist after doing changes, in this order:

- `dart analyze` (CLI)
- `dart format` (CLI)
- `create_migration` and `apply_migrations` (MCP - only if necessary)
- Do `serverpod` MCP `hot_restart` if required (hot reload is done automatically)
- Run tests, if applicable (`dart test` in the server package)
- Check `serverpod` MCP `tail_server_logs` for any issues.

# Maharashtra Heritage Sites — Serverpod backend (v1 port)

This project is the Serverpod (Dart/PostgreSQL) port of the Python FastAPI backend in
`/home/bhavesh/Desktop/maharashtra_heritage_site` (MongoDB). It lives inside a mounted disk
image (`~/Desktop/Serverpod/serverpod.img` → `/run/media/bhavesh/SERVERPOD`) so Flutter/Dart/
Serverpod/PostgreSQL/caches stay off the host system. Open the environment with
`~/Desktop/Serverpod/spdev`; stop the runner (`serverpod runner stop`) before exiting it.

## Endpoints (client package: `maharashtra_heritage_client`)

- `places` — `getAll`, `getById`, `getByMongoId`, `getByName`, `count`, `seedIfEmpty`, `syncSites`.
  Seed data is embedded in `lib/src/heritage/seed_data.dart` (73 sites exported from Mongo,
  incl. `_id` + `generated_3d_model`); `syncSites` upserts fresh Mongo exports by name.
- `fact.answer(query, lang)` — Gnani Evon chatbot with server-side tools (DB search +
  Wikipedia web search), returns `{response, sourceLinks, source}`. Port of `GET /fact`.
- `stories.getStory(siteId, lang, refresh)` — Gnani story + Timbre TTS → MP3 on Cloudinary,
  cached in `story_cache`. Port of `GET /stories`.
- `contributions` — `submit(siteId, contributorName, contributorEmail, text, fileName, fileData)`
  with automatic AI verification (blur/resolution, EXIF GPS, Gemini vision place+vulgarity,
  Gnani text relevance + local abusive-word list), `listAll`, `listBySite`. Port of `/contributions`.
- `view3d` — `get(siteId)` flag payload (sketchfab > generated glb > generating/failed/unavailable)
  and streaming `watch(siteId)` (the WebSocket twin). `completeGeneration`/`failGeneration` record
  worker results. Live generation needs the local OpenCode+Sculta sidecar and
  `HERITAGE_ENABLE_GENERATION=1`; on Serverpod Cloud it returns `unavailable` (ready models serve).

## Flutter app integration (existing app, separate folder)

Add the client package as a path dependency (`maharashtra_heritage_client`), create
`Client(apiUrl, connectionTimeout: Duration(minutes: 5))` — fact/stories calls legitimately
take 10–30s and the default 20s timeout kills them. Note the generated client makes
server-defaulted params required: pass `lang` and `refresh` explicitly on stories.

## Secrets

Server-side only, via environment variables (Serverpod Cloud secrets/vars in production;
locally `AppConfig` falls back to the FastAPI project's `main/.env`): `GNANI_API_KEY`,
`GEMINI_API_KEY`, `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET`
(+ optional `GNANI_LLM_MODEL`, `GNANI_TTS_MODEL/VOICE`, `GEMINI_VISION_MODEL`,
`OPENCODE_SIDECAR_URL`). Never put these in the Flutter app.

## Deploy (Serverpod Cloud)

1. Claim the hackathon 30-day Cloud credits, then `serverpod cloud launch` from the project
   root (browser login by the user) and keep **Database enabled** on the create-project screen.
2. Set the secrets above with `serverpod cloud variable set` / password commands.
3. After first deploy, call `places.seedIfEmpty` once (or `syncSites`) via the client to seed
   the Cloud PostgreSQL from the embedded data.
Live URL looks like `https://<project-id>.api.serverpod.space/`.
Tests: `GNANI_API_KEY= GEMINI_API_KEY= HERITAGE_ENABLE_GENERATION= HERITAGE_WORKER_SECRET=test-worker-secret dart test` in `maharashtra_heritage_server` (offline; empty values block the `main/.env` fallback). Worker endpoints fail closed when `HERITAGE_WORKER_SECRET` is unset — set it (same value) on Serverpod Cloud and in the local worker tooling.
