# Progress

| Milestone | Written | Verified |
|---|---|---|
| M0 Environment, architecture, licences | Yes | Yes. YOLO11n is kept for testing. |
| M1 Synchronised replay | Yes | Tests and browser. Not on iPhone. |
| M2 Camera, GPS, Core ML | Yes | Type-checked against stand-ins only |
| M3 Recording, storage, recovery | Yes | With a simulated phone and damaged journals. Not with real recordings. |
| M4 Map, heatmaps, analytics, export | Yes | Tests and browser. Files not opened in a GIS. |
| M5 Visual check, tests, documents | Yes | Browser only |

## Next

1. Build on a Mac or a hosted runner and fix what the compiler finds.
2. Do the field test in [IOS_DEPLOYMENT.md](IOS_DEPLOYMENT.md).
3. Settle the detector licence before sharing the app. YOLO11n is kept for testing only.
4. Measure detection quality on your own roads.
