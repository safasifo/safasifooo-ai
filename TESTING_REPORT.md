# Testing report

27 December 2026, version 0.2.0, Flutter 3.50.4. The simulator tour and the visual check of all screens are from version 0.1.0; only the recording screen was looked at again.

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 82 of 82 pass |
| `tool/swift_check.sh` | Parses, type-checks against stand-ins, 12 of 12 logic checks pass |
| Release build for the web preview | Builds |
| iPhone build without signing (Xcode 26.6 on GitHub's Mac) | Builds, 103 MB |
| `RunnerTests` on a simulated iPhone 17 Pro | 6 of 6 pass. Both bundled models load in Core ML, and on a real street picture from the Vaughan sample they find trees and cars. Billboards and buildings were only checked outside Core ML. |
| Tour of the app on a simulated iPhone 17 Pro (Intel Mac) | Passes: both sample replays play, and the map, analytics, trips, recording and smart photo screens open without errors. Roads and route lines were missing from the map in the pictures of an earlier tour. |
| On a real iPhone 16 Pro | Safa reports that 0.1.0 works. No measured test. 0.2.0, with zoom and the scenery model, has **not run** on a phone yet. |

## What the automatic tests cover

| Area | File |
|---|---|
| Clip borders, gaps, interpolation, bends, clip seams | `timeline_test.dart` |
| Seek order, late answers, buffering, map and list taps | `replay_test.dart` |
| One object counts once, lost and found objects | `tracker_test.dart` |
| Damaged journals, repeated import, corrections and undo, deletion, migration, export formats, a journal written by the Swift code | `data_test.dart` |
| Map layers, grouping, heat and speed colours | `map_test.dart` |
| Record, pause, stop, analyse and replay with a **simulated** phone; refused camera, low storage, weak GPS; two-way replay; filters; settings | `flows_test.dart` |
| Every screen at four iPhone sizes, at normal and double text size | `screens_test.dart` |

These use a stand-in for the map view and the video player.

## Visual check

Every screen was opened in Chrome with the real map and video, and compared with the reference images at 393 × 852. Home, replay and recording were also checked at 375 × 667, home, replay and analytics at 440 × 956, and replay and recording in landscape. The pictures are in `docs/screenshots`. During the tour the app made no request to an outside address.

Smart photo, gallery and GPS survey could only be seen in their empty or unavailable state, because the browser has no recorder.

## Performance

Not measured. Frame rate, detection speed, heat, battery and memory need an iPhone. The browser here draws in software, so its speed says nothing about the phone.

Known sizes: samples, maps and models add 70 MB to the app.

The field test list is in [IOS_DEPLOYMENT.md](IOS_DEPLOYMENT.md).
