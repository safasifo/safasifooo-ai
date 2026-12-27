"""Makes assets/models/scenery.mlpackage from YOLOv8s Open Images V7.

Needs: ultralytics 8.4.262, torch 2.7.0, coremltools 9.0. Weights:
https://github.com/ultralytics/assets/releases/download/v8.4.0/yolov8s-oiv7.pt
Run: python export_scenery.py   (writes scenery.mlpackage to this folder)

The original scores 601 classes. Only five are kept, and the three kinds of
building share the highest of their scores. No weight is trained or changed.
"""

import torch
from ultralytics import YOLO

KEEP = [553, 46, 70, 257, 466]  # Tree, Billboard, Building, House, Skyscraper


class Pick(torch.nn.Module):
    def __init__(self, old):
        super().__init__()
        self.conv = torch.nn.Conv2d(old.in_channels, len(KEEP), 1)
        self.conv.weight.data = old.weight.data[KEEP].clone()
        self.conv.bias.data = old.bias.data[KEEP].clone()

    def forward(self, x):
        y = self.conv(x)
        return torch.cat([y[:, :2], y[:, 2:].amax(1, keepdim=True)], 1)


m = YOLO("yolov8s-oiv7.pt")
head = m.model.model[-1]
for branch in head.cv3:
    branch[-1] = Pick(branch[-1])
head.nc = m.model.nc = m.model.yaml["nc"] = 3
head.no = 3 + 4 * head.reg_max
m.model.names = {0: "tree", 1: "billboard", 2: "building"}
m.ckpt_path = m.model.pt_path = "scenery.pt"
m.export(format="coreml", imgsz=640, nms=True, half=True)
