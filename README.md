<p align="center">
  <img src="assets/images/maharashtra_uncovered_readme.png" alt="Maharashtra Uncovered — heritage stories and places from Maharashtra" width="480">
</p>

# Maharashtra Uncovered

Maharashtra Uncovered is a Flutter app for discovering the history, culture, and living heritage of Maharashtra. It brings place guides, maps, timelines, multimedia stories, and community contributions together so people can learn about well-known landmarks and lesser-known local places in one place.

## Why we are building it

Heritage information is often scattered across websites, guidebooks, and local knowledge. That makes it harder for residents and visitors to find the stories behind the places around them. Maharashtra Uncovered aims to make that information easier to discover and share:

- Put concise place information, historical context, and practical discovery tools in a single mobile experience.
- Help people connect a place’s past with what they can see there today through timelines, then-and-now views, images, video, and 3D models.
- Surface lesser-known places near the visitor, so heritage discovery is not limited to the most famous destinations.
- Let visitors contribute their own experiences and media, adding community voices to the growing collection.
- Make heritage approachable through an AI facts guide and generated narrated stories, with support for English, Hindi, and Marathi stories.

The goal is to help more people notice, understand, and pass along Maharashtra’s heritage—not only read about it after a visit.

## What is in the app

### Discover

- **Home** — featured heritage content, a search entry point, and shortcuts to nearby discoveries and place lists.
- **Place directory** — browse and search sites, with categories such as forts, temples, culture, and heritage.
- **Hidden Around You** — find nearby places using the device location, with distance and location-aware discovery.
- **Map** — explore sites geographically, switch between 2D and 3D map views, and open place details from map markers.

### Learn about a place

- **Place stories** — descriptions, historical facts, and timelines for supported sites.
- **Then and now** — compare historical context with the present-day site.
- **Media** — view available photos and videos, and open interactive 3D models where available.
- **Narrated stories** — request spoken stories and choose English, Hindi, or Marathi.
- **Heritage Facts** — ask the AI guide questions about places and heritage topics.

### Share and participate

- **Contribute** — submit a place experience with a photo or short video.
- **Visitor Voices** — browse community contributions from other visitors.
- **Profile** — set a display name used in the app and alongside contributions.

## How information is provided

The app combines a bundled heritage dataset with a backend service. The bundled data provides place details and content that can be shown immediately; the app also requests the latest site list from the service and merges it with richer local place content. Other online features include facts, stories, contributions, and 3D model resolution. Some content therefore needs an internet connection. Nearby discovery and map location features also need location permission.

The backend base URL can be overridden at build or run time with Flutter’s `API_BASE_URL` compile-time setting. The current default is defined in `lib/core/api/api_client.dart`.

## Technology

- Flutter and Dart
- MapLibre for map views
- `video_player` for bundled hero and 3D-loading videos
- Platform WebViews and browser views for supported embedded 3D models and story media
- A JSON/HTTP backend for site data, AI facts, narrated stories, contributions, and 3D model requests

## Project layout

```text
lib/
  core/       API client, data models, repository, theme, and shared widgets
  features/   home, map, stories, facts, nearby discovery, and contributions
assets/       images, icons, fonts, and optimized bundled videos
docs/         bundled heritage-site data and splash image
android/      Android host project
ios/          iOS host project
web/          Web host project
```

## Run locally

### Requirements

- Flutter SDK compatible with the Dart SDK constraint in `pubspec.yaml`
- An Android or iOS device/emulator, or a supported desktop/web target
- Internet access for backend-backed features

### Commands

```bash
flutter pub get
flutter run
```

To use a different backend URL:

```bash
flutter run --dart-define=API_BASE_URL=https://your-api.example
```

Build a release APK for Android:

```bash
flutter build apk --release
```

To build an APK for a specific Android CPU architecture, pass Flutter’s `--target-platform` option, for example `--target-platform android-arm64`.

## Contributors

- Justin
- Bhavesh
- Tuhin
- Shreyash
