# Licences

Checked on 22 December 2026. This is a developer's review, not legal advice.

## Needs a decision before you share the app

**YOLO11n (Ultralytics): AGPL-3.0, or a paid Enterprise licence.** The weights are inside the app. Giving the app to others, also through TestFlight, means offering the app's complete source code under AGPL-3.0. That rules out closed-source distribution without the paid licence. Private use on your own phone is not affected.

**Decision, 24 December 2026:** Safa keeps YOLO11n for testing. This must be settled again before anyone else receives the app.

Free way out: a permissively licensed detector such as YOLOX (Apache-2.0). It needs a new decoder and its own tests. See [AI_INTEGRATION.md](AI_INTEGRATION.md).

## Bundled content

| Item | Licence | What you must do |
|---|---|---|
| YOLO11n weights | AGPL-3.0 | See above |
| YOLOv8s Open Images V7 weights (scenery model) | AGPL-3.0 | Same maker and same duties as YOLO11n. Training labels: Google, CC BY 4.0 |
| Map data for Dubai and Vaughan: OpenStreetMap through Overture Maps, release 2026-12-16.0 | ODbL 1.0 | Keep "© OpenStreetMap contributors, Overture Maps Foundation" visible. Share changes to the map *data* under ODbL. App code is not affected. |
| Vaughan sample drive: Boreas dataset, University of Toronto | CC BY 4.0 | Credit the dataset and say it was changed (cropped, resized, detected). Faces and number plates are not blurred. |
| Sheikh Zayed Road sample and welcome picture | Made for this project with three.js | None. It is a simulation and is labelled so. |
| Figtree, Whisper | SIL OFL 1.1 | Keep the licence files. Do not sell the fonts on their own. |
| Icons in the interface | Material Icons, Apache-2.0 | Keep the notice |

## Software

Every resolved Dart package was checked from its own licence file, including development tools and packages for other platforms:

| Licence | Packages | Main ones |
|---|---|---|
| BSD | 117 | Flutter, go_router, maplibre_gl, video_player, share_plus, path_provider, crypto |
| MIT | 18 | Riverpod, Drift, sqlite3, archive, uuid |
| Apache-2.0 | 9 | pdf, image_picker |

`flutter_localizations`, `flutter_test` and `flutter_web_plugins` are part of Flutter and use its BSD licence. No GPL, LGPL or MPL package was found. MapLibre Native (iOS) and MapLibre GL JS (preview) are BSD. SQLite is public domain.

three.js (MIT), ONNX Runtime (MIT), OpenCV (Apache-2.0) and the Python scripts in `tool/demo` were used to make the samples and are not in the app.

The app shows all notices under **Settings → About → Licences**.

## Costs

No component needs a subscription, key or server. The paid Apple Developer Program is needed only for TestFlight and the App Store.
