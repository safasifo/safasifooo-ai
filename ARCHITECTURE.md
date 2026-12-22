# Architecture

```
Camera, GPS, Core ML (Swift)
   │ clips on disk, append-only journal, live events (Pigeon)
   ▼
Journal import ──► SQLite (Drift) ──► TripTimeline ──► ReplayCoordinator
                                                        │ one ReplaySnapshot
                                       video overlay ◄──┼──► map, list, chart
```

## Rules

1. **Swift owns capture, Dart owns meaning.** Swift writes video clips and a journal. Only Dart writes to the database.
2. **The journal is the source of truth while recording.** Each line has a sequence number and a CRC-32. After a crash, the import reads up to the last good line and is safe to repeat.
3. **One timeline.** Video, map, list and chart all read the same immutable `ReplaySnapshot`. None keeps its own time. See [GPS_VIDEO_SYNC.md](GPS_VIDEO_SYNC.md).
4. **Three kinds of position stay separate.** *Camera position* is where the phone was. *Estimated object position* has a type but is never filled in V1, because one camera cannot measure it. *Reviewed position* is placed by a person. Export files keep the names apart.
5. **Video stays in files.** The database holds relative paths.
6. **Samples are separate.** They carry `is_demo`, are labelled where they are shown and never enter "My trips" figures.

## Main parts

| Part | File |
|---|---|
| Timeline and gap rules | `lib/domain/timeline.dart` |
| Two-way replay | `lib/domain/replay.dart` |
| Tracker | `lib/domain/tracker.dart` |
| Import, runs, corrections | `lib/data/trip_repository.dart` |
| GeoJSON, GPX, CSV, PDF, ZIP | `lib/data/export.dart` |
| State (Riverpod) | `lib/app/providers.dart` |
| Routes (GoRouter) | `lib/app/app.dart` |
| Offline map (MapLibre) | `lib/features/map` |
| Recorder state machine | `ios/Runner/Survey/CaptureService.swift` |

## Differences from the design document

| Design | Built | Why |
|---|---|---|
| Tracker in Swift | Tracker in Dart | One implementation serves samples, live results and tests. |
| Custom Swift player | `video_player`, which uses AVPlayer on iPhone | Less native code that cannot be tested here. `PlaybackEngine` keeps it replaceable. |
| Analysis resumes at a checkpoint | An interrupted analysis starts again | Simpler and never mixes two partial runs. |
