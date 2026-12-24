# Maharashtra Heritage

Serverpod backend and generated Dart client for **Maharashtra Uncovered**, a Flutter app for discovering the history, culture, and living heritage of Maharashtra.

The backend provides places, AI-assisted heritage facts, narrated stories, community contributions with verification, and 3D model availability and streaming endpoints.

## Repository layout

- `maharashtra_heritage_server/` — Serverpod server (Dart + PostgreSQL)
- `maharashtra_heritage_client/` — generated Dart client used by the Flutter app
- `../.github/workflows/` — analyze, format, test, and Serverpod Cloud deploy workflows

## Requirements

- Dart SDK `^3.12.2` (Flutter SDK for workspace tooling)
- Serverpod CLI `4.2.0`

## Local setup

```bash
cd maharashtra_heritage
flutter pub get
cd maharashtra_heritage_server
serverpod generate
serverpod start
```

Local secrets live in `maharashtra_heritage_server/config/passwords.yaml`, which is git-ignored. Provide your own values for the database and service secrets before starting the server.

To use the optional Docker Compose PostgreSQL containers instead of the embedded database:

```bash
cd maharashtra_heritage/maharashtra_heritage_server
cp .env.example .env   # fill in database passwords
docker compose up -d
```

## Tests

```bash
cd maharashtra_heritage/maharashtra_heritage_server
dart test
```

Tests use an embedded PostgreSQL instance managed by Serverpod, so Docker is not required.

## Configuration

Server-side environment variables (never commit real values):

- `GNANI_API_KEY` — chatbot and story generation
- `GEMINI_API_KEY` — contribution verification
- `CLOUDINARY_CLOUD_NAME`, `CLOUDINARY_API_KEY`, `CLOUDINARY_API_SECRET` — media storage
- `HERITAGE_ENABLE_GENERATION` — set to `1` to enable live 3D generation
- `HERITAGE_WORKER_SECRET` — shared secret for 3D worker endpoints
- Optional: `OPENCODE_SIDECAR_URL`, `GNANI_LLM_MODEL`, `GNANI_TTS_MODEL`, `GNANI_TTS_VOICE`, `GEMINI_VISION_MODEL`

## Client integration

Add the client package as a path dependency and create the client with a longer timeout:

```dart
import 'package:maharashtra_heritage_client/maharashtra_heritage_client.dart';

final client = Client(apiUrl, connectionTimeout: const Duration(minutes: 5));
```

## Deploy

Pushes to the `deploy` branch run `.github/workflows/deploy.yml`, which deploys the server to Serverpod Cloud using the `SERVERPOD_CLOUD_TOKEN` repository secret. Configure the runtime secrets above in Serverpod Cloud as well.

## Related

- Flutter app: [Halfgods/Maharashtra-Uncovered](https://github.com/Halfgods/Maharashtra-Uncovered)
