# AI

| | |
|---|---|
| Model | YOLO11n, pretrained on COCO, not trained further |
| File | `assets/models/yolo11n.mlpackage` |
| SHA-256 | `c9e661ad3b7c5e17e48dd9019601904b36eb2268545dba2e5fa10ad24dcfa3b7` (weights) |
| Input | 640 × 640, letterboxed |
| Classes shown | person, bicycle, car, motorcycle, bus, truck, traffic light, fire hydrant, stop sign, bench |
| Lowest score kept | 0.25. The display starts at 0.50 and can be changed. |
| Licence | AGPL-3.0, see [LICENSES.md](LICENSES.md) |

## How it runs

1. **Live, while recording:** up to 12 frames per second, only to draw boxes. It slows down when the phone is hot and stops when it is critical. Recording always comes first.
2. **After recording:** the saved clips are analysed frame by frame. These results are stored and replayed.

`DetectionEngine.swift` compiles the model on first use, checks its fingerprint and removes duplicate boxes. `lib/domain/tracker.dart` then links boxes to objects, so one car seen in 200 frames counts once.

## Limits

- COCO has no classes for lamp posts, potholes, manholes or most road signs. Those need a trained model.
- Accuracy on your roads has not been measured. A score is the model's own confidence, not a measured accuracy.
- The Core ML file was converted on Linux and has never run. The samples used the same weights in ONNX form.

## Use another model

Export it to Core ML with the same raw output layout, replace the package, and update the name, fingerprint, licence and class list in `lib/app/providers.dart` (`bundledModel`) and `DetectionEngine.swift`. A model with another output layout, such as YOLOX, also needs a new decoder in `DetectionEngine.swift`. Screens, database and exports stay the same.
