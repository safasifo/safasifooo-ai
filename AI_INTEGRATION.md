# AI

Two models run one after the other on the same 640 × 640 picture.

## Road model

| | |
|---|---|
| Model | YOLO11n, pretrained on COCO, not trained further |
| File | `assets/models/yolo11n.mlpackage` |
| SHA-256 | `c9e661ad3b7c5e17e48dd9019601904b36eb2268545dba2e5fa10ad24dcfa3b7` (weights) |
| Input | 640 × 640, letterboxed |
| Classes shown | person, bicycle, car, motorcycle, bus, truck, traffic light, fire hydrant, stop sign, bench |
| Lowest score kept | 0.25. The display starts at 0.50 and can be changed. |
| Licence | AGPL-3.0, see [LICENSES.md](LICENSES.md) |

## Scenery model

| | |
|---|---|
| Model | YOLOv8s, pretrained on Open Images V7, not trained further |
| File | `assets/models/scenery.mlpackage` (22 MB) |
| SHA-256 | `cc1b7472b19941aeaddd42c4522d45a70fe03a8935330f1f3dc731e623a4976b` (weights) |
| Classes shown | tree, billboard, building (joins building, house and skyscraper) |
| Lowest score kept | 0.15. Shown from 40% of the confidence setting, so from 0.20 at the usual 0.50. |
| Licence | AGPL-3.0, see [LICENSES.md](LICENSES.md) |
| Made by | `tool/model/export_scenery.py`, which keeps 5 of the original's 601 classes |

Measured on 200 labelled Open Images test and validation photos, ONNX form, boxes overlapping by half or more, at a score of 0.20:

| Class | Boxes that were right | Labelled objects found | AP50 |
|---|---|---|---|
| Tree | 80% | 21% | 0.36 |
| Billboard | 51% | 43% | 0.43 |
| Building | 82% | 32% | 0.43 |

These are single web photos, many of them hard. A video gives several chances per object. Results on your own streets have not been measured.

Compared on the same photos: YOLOv8n (weaker), YOLOv8m (three times the work, no clear gain) and the open-vocabulary YOLOE 11m and 26m (better on billboards, AP50 0.61 and 0.50, but nearly blind to trees, 0.09 and 0.05).

## How it runs

1. **Live, while recording:** up to 12 frames per second, only to draw boxes. It slows down when the phone is hot and stops when it is critical. Recording always comes first.
2. **After recording:** the saved clips are analysed frame by frame. These results are stored and replayed.

`DetectionEngine.swift` compiles the model on first use, checks its fingerprint and removes duplicate boxes. `lib/domain/tracker.dart` then links boxes to objects, so one car seen in 200 frames counts once.

## Limits

- COCO has no classes for lamp posts, potholes, manholes or most road signs. Those need a trained model.
- Rows of trees and joined buildings often come out as one box, so counts are observations and not an inventory.
- Accuracy on your roads has not been measured. A score is the model's own confidence, not a measured accuracy.
- The Core ML file was converted on Linux and has never run. The samples used the same weights in ONNX form.

## Use another model

Export it to Core ML with the same raw output layout, replace the package, and update the name, fingerprint, licence and class list in `lib/app/providers.dart` (`bundledModel`) and `DetectionEngine.swift`. A model with another output layout, such as YOLOX, also needs a new decoder in `DetectionEngine.swift`. Screens, database and exports stay the same.
