# Known issues

## Not verified

No Mac, iPhone or signing account was available. These parts are written but have **never run**:

- The iPhone build itself. The Swift code was parsed and type-checked only against hand-written stand-ins for Apple's frameworks. Expect some compiler errors on the first real build.
- Camera, video recording, GPS, pause, clip roll-over and phone-call interruptions
- YOLO11n through Core ML: correctness, speed and heat
- MapLibre and video playback on iOS
- Accuracy of video and GPS sync with real recordings
- Battery use, long recordings and low storage
- VoiceOver on a device
- Opening the exports in ArcGIS Pro or QGIS
- Android. The project folder exists, but there is no native recorder for it.

## Limits of this version

| Limit | Effect |
|---|---|
| Object positions | The app knows where the phone was, not where the object is, until you correct it. |
| Clip boundary | An object in view when a 60-second clip ends is counted twice. |
| Interrupted analysis | It starts again from the beginning. |
| Background | Recording needs the app open and on screen. |
| Offline maps | Only Dubai and Vaughan have streets. Elsewhere the route appears on an empty grid. |
| Export | The package has data and a report, not the original video. |
| Object types | Ten COCO classes. No lamp posts, potholes or most road signs. |
| Sound | Never recorded, on purpose. |

## Preview in a browser

It has no camera, GPS or detection. The map can lag slightly behind the video there.
