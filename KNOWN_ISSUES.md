# Known issues

## Not verified

The app compiles for iPhone, and its native logic tests pass on a simulated iPhone. No real iPhone has run it yet. These parts have **never run on a phone**:

- Camera, video recording, GPS, pause, clip roll-over and phone-call interruptions
- YOLO11n through Core ML on real pictures: correctness, speed and heat
- MapLibre and video playback on iOS
- Accuracy of video and GPS sync with real recordings
- Battery use, long recordings and low storage
- VoiceOver on a device
- Opening the exports in ArcGIS Pro or QGIS
- Android. The project folder exists, but there is no native recorder for it.

## Open question

On GitHub's simulated iPhone the map showed names, dots and the position, but no roads or route lines. It is not known yet whether a real iPhone draws them.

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
