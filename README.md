# Safasifooo AI

*Bt Frariho.* An offline-first GeoAI app for iPhone. It records video and GPS together, finds people, vehicles and street assets on the phone, and replays video, map and results on one timeline. Developed by Safa Frhna.

There is no server, account, paid API or cloud processing. Nothing leaves the phone unless you export it.

## State

All V1 screens and the native iPhone code are written. The Dart app has been tested automatically and in a browser. **The app has never been compiled for iPhone or run on one**, because no Mac was available. Read [KNOWN_ISSUES.md](KNOWN_ISSUES.md) before a field test.

The bundled YOLO11n model is AGPL-3.0. Read [LICENSES.md](LICENSES.md) before you give the app to anyone. The licence text is in `assets/models/YOLO11n-LICENSE.txt`. No licence has been chosen yet for the app's own code.

## Run it

You need Flutter 3.50.4.

```
flutter pub get
flutter test
flutter run -d chrome          # preview with the sample journeys, no camera or GPS
flutter build ios --release    # on a Mac, see IOS_DEPLOYMENT.md
```

## Where things are

| Folder | Content |
|---|---|
| `lib/domain` | Timeline, replay, tracker, filters and statistics. No Flutter widgets or database. |
| `lib/data` | Database, journal import, repository and export |
| `lib/platform` | Interface to the native code |
| `lib/features` | Screens |
| `ios/Runner/Survey` | Camera, GPS, recording and Core ML in Swift |
| `assets/demo`, `assets/maps`, `assets/models` | Samples, offline maps, detector |
| `tool` | Scripts for samples, icons and the Swift checks |

## Documents

[Architecture](ARCHITECTURE.md) · [Design system](DESIGN_SYSTEM.md) · [Progress](DEVELOPMENT_PROGRESS.md) · [Database](DATABASE_SCHEMA.md) · [AI](AI_INTEGRATION.md) · [GPS and video sync](GPS_VIDEO_SYNC.md) · [Testing](TESTING_REPORT.md) · [iPhone deployment](IOS_DEPLOYMENT.md) · [Known issues](KNOWN_ISSUES.md) · [Changes](CHANGELOG.md) · [Licences](LICENSES.md)
