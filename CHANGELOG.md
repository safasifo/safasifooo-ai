# Changes

## 0.2.0, 27 December 2026

- Camera zoom while recording and in Smart photo: pinch, or tap a lens button. The phone switches to its real telephoto and ultra wide lenses. Video, photos and detection use the zoomed picture.
- Trees, billboards and buildings are detected by a second on-device model, and appear in filters, map, analytics and exports.
- These three types show from a lower score than the others, because their model scores lower.
- Smart photo's live boxes now follow your object and confidence settings.

Trips recorded earlier keep their old results until you choose "Analyse again".

## 0.1.0, unreleased

First version: onboarding, home, trip recording, smart photo, GPS survey, synchronised replay, map with filters, heatmaps and speed colours, trip history, gallery, analytics, corrections with undo, export, settings, two sample journeys.

Fixed while testing:

- Replay kept showing old results when an analysis finished while it was open.
- Position was lost for a moment where two clips of one recording meet.
- Trips and replay overflowed with very large text.
- The map covered the position marker with its layers button.
