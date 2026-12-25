<p align="center">
  <img src="assets/images/maharashtra_uncovered_readme.png" alt="Maharashtra Uncovered — heritage stories and places from Maharashtra" width="400">
</p>

<h1 align="center">Maharashtra Uncovered</h1>

<p align="center"><em>Discover the stories, places, and living heritage of Maharashtra.</em></p>

Maharashtra Uncovered is a Flutter app for discovering Maharashtra’s history, culture, and living heritage. Place guides, maps, timelines, multimedia stories, and community contributions help people learn about well-known landmarks and lesser-known local places.

<p align="center">🧭 Explore nearby &nbsp; · &nbsp; 📜 Learn the stories &nbsp; · &nbsp; 🤝 Share what you find</p>
|[Demo Video](https://drive.google.com/file/d/19LxrfeOKsUIEeb162I713PnPgJqvRzRH/view?usp=drivesdk) |

---

## 🏛️ Why we are building it

Heritage information is often scattered across websites, guidebooks, and local knowledge. That makes it harder for residents and visitors to find the stories behind the places around them. Maharashtra Uncovered aims to make that information easier to discover and share:

- Put concise place information, historical context, and practical discovery tools in a single mobile experience.
- Help people connect a place’s past with what they can see there today through timelines, then-and-now views, images, video, and 3D models.
- Surface lesser-known places near the visitor, so heritage discovery is not limited to the most famous destinations.
- Let visitors contribute their own experiences and media, adding community voices to the growing collection.
- Make heritage approachable through an AI facts guide and generated narrated stories, with support for English, Hindi, and Marathi stories.

The goal is to help more people notice, understand, and pass along Maharashtra’s heritage—not only read about it after a visit.

## ✨ What is in the app

### 🧭 Discover

- **Home** — featured heritage content, a search entry point, and shortcuts to nearby discoveries and place lists.
- **Place directory** — browse and search sites, with categories such as forts, temples, culture, and heritage.
- **Hidden Around You** — find nearby places using the device location, with distance and location-aware discovery.
- **Map** — explore sites geographically, switch between 2D and 3D map views, and open place details from map markers.

### 📜 Learn about a place

- **Place stories** — descriptions, historical facts, and timelines for supported sites.
- **Then and now** — compare historical context with the present-day site.
- **Media** — view available photos and videos, and open interactive 3D models where available.
- **Real-time 3D model** — our AI model first searches the internet for an existing 3D model of the place. If it cannot find one, it switches to generation mode and builds a real 3D model on demand using Sculta, taking about 2–3 minutes.
- **Narrated stories** — request spoken stories and choose English, Hindi, or Marathi.
- **Heritage Facts** — ask the AI guide questions about places and heritage topics.

### 🤝 Share and participate

- **Contribute** — submit a place experience with a photo or short video.
- **Visitor Voices** — browse community contributions from other visitors.
- **Profile** — set a display name used in the app and alongside contributions.

## 🗂️ How information is provided

The app combines a bundled heritage dataset with a backend service. The bundled data provides place details and content that can be shown immediately; the app also requests the latest site list from the service and merges it with richer local place content. Other online features include facts, stories, contributions, and 3D model resolution. Some content therefore needs an internet connection. Nearby discovery and map location features also need location permission.

`API_BASE_URL` selects the Serverpod backend for places, facts, stories, and contributions. `VIEW_3D_BASE_URL` selects the Python FastAPI service in `maharashtra_heritage_site/` for the 3D viewer. Both values are Flutter build settings.

FastAPI is used alongside Serverpod because Serverpod did not have an OpenSDK package for the OpenCode + Sculta 3D generation workflow. Serverpod handles the app's main data backend, while FastAPI handles 3D viewing and on-demand 3D model generation (with the OpenCode sidecar).

The viewer sends the site's original MongoDB ID to `/view-3d/ws?id=…`. FastAPI can return a Sketchfab embed, a saved GLB, or progress while the laptop generates a model. If the socket disconnects, the app checks `GET /view-3d` on the same host. If a Cloudinary file fails to load, the viewer tries the saved file from FastAPI when available.

## 🛠️ Technology

- Flutter and Dart
- MapLibre for map views
- `video_player` for bundled hero and 3D-loading videos
- Platform WebViews and browser views for supported embedded 3D models and story media
- Serverpod's generated Dart client for app data, and a Python FastAPI service for 3D viewing and generation

## 📁 Project layout

```text
lib/
  core/       API client, data models, repository, theme, and shared widgets
  features/   home, map, stories, facts, nearby discovery, and contributions
assets/       images, icons, fonts, and optimized bundled videos
docs/         bundled heritage-site data and splash image
maharashtra_heritage/
              Serverpod backend and generated Dart client
maharashtra_heritage_site/
              FastAPI backend for the 3D viewer, live 3D generation, and fallback API
android/      Android host project
ios/          iOS host project
web/          Web host project
```

## 🚀 Run locally

### Requirements

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`
- Serverpod backend and generated client in `maharashtra_heritage/`
- Python FastAPI backend in `maharashtra_heritage_site/` (for 3D viewing and generation)
- An Android or iOS device/emulator, or a supported desktop/web target
- Internet access for backend-backed features

### Commands

```bash
flutter pub get
flutter run
```

To run the FastAPI service in `maharashtra_heritage_site/` for 3D viewing and generation:

```bash
cd maharashtra_heritage_site
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
cp main/.env.example main/.env   # fill in real values; never commit this file
.venv/bin/uvicorn main.app.main:app --reload --port 8000
```

For live 3D generation, configure OpenCode and Sculta, then start the sidecar in another terminal:

```bash
cd maharashtra_heritage_site/sidecar
npm install
node opencode-sidecar.mjs
```

For an Android phone connected by USB, start FastAPI on port 8000 on the laptop. Fresh generation also requires the local OpenCode sidecar and Sculta. Forward only FastAPI to the phone, repeating the `adb reverse` command after reconnecting USB:

```bash
adb reverse tcp:8000 tcp:8000
flutter run --dart-define=API_BASE_URL=https://maharashtra-undiscover.api.serverpod.space/ \
  --dart-define=VIEW_3D_BASE_URL=http://127.0.0.1:8000/
```

For a standalone installation, use a reachable HTTPS FastAPI base URL with WebSocket upgrades enabled. The client derives `wss://` automatically. Keep the generation sidecar private.

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://your-api.example/ \
  --dart-define=VIEW_3D_BASE_URL=https://your-3d-service.example/
```

To build an APK for a specific Android CPU architecture, pass Flutter’s `--target-platform` option, for example `--target-platform android-arm64`.

## 🔗 Beyond the app — extra projects

Companion builds and experiments from this project. Add a row below whenever you ship another one.

| Project | What it is | Link |
| --- | --- | --- |
| **Beyond Maps** | A living heritage atlas of Fort, Kala Ghoda, and Colaba in Mumbai with archival photos, audio stories, and community memories in English, Hindi, and Marathi. | [ps3.agnidev.me](https://ps3.agnidev.me/) |
| **Vasai Fort — 3D Reconstruction** | A browser-based 3D exploration game of Vasai Fort with walk, fly, and tour modes. | [vasai-fort.agnidev.me](https://vasai-fort.agnidev.me/) |

### 🎮 Vasai Fort game clip



https://github.com/user-attachments/assets/4df8a935-02f7-4748-82e0-af891186eec6


## 👥 Contributors

- Justin
- Bhavesh
- Tuhin
- Shreyash
