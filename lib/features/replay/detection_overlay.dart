import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/models.dart';

/// Maps a normalised source frame onto a widget. Video, boxes and hit tests
/// all use the same instance, so they cannot drift apart.
class FrameTransform {
  FrameTransform(this.source, this.view, {this.fit = BoxFit.contain}) {
    final sx = view.width / source.width, sy = view.height / source.height;
    scale = fit == BoxFit.cover ? math.max(sx, sy) : math.min(sx, sy);
    offset = Offset(
      (view.width - source.width * scale) / 2,
      (view.height - source.height * scale) / 2,
    );
  }
  final Size source;
  final Size view;
  final BoxFit fit;
  late final double scale;
  late final Offset offset;

  Rect get frame => offset & (source * scale);

  Rect rect(BBox b) => Rect.fromLTWH(
    offset.dx + b.x * source.width * scale,
    offset.dy + b.y * source.height * scale,
    b.w * source.width * scale,
    b.h * source.height * scale,
  );

  /// Smallest box under the finger, with a margin so small signs stay tappable.
  Detection? hit(List<Detection> l, Offset p, {double margin = 14}) {
    Detection? best;
    for (final d in l) {
      if (!rect(d.box).inflate(margin).contains(p)) continue;
      if (best == null || d.box.area < best.box.area) best = d;
    }
    return best;
  }
}

class DetectionPainter extends CustomPainter {
  DetectionPainter({
    required this.detections,
    required this.transform,
    this.selectedKey,
    this.labels = true,
    this.textScale = 1,
  });
  final List<Detection> detections;
  final FrameTransform transform;
  final String? selectedKey;
  final bool labels;
  final double textScale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final taken = <Rect>[];
    // Larger boxes first so that small ones stay on top.
    final order = [...detections]
      ..sort((a, b) => b.box.area.compareTo(a.box.area));
    for (final d in order) {
      final sel = d.key == selectedKey;
      final color = sel ? SColors.amber : SColors.teal;
      final r = transform.rect(d.box);
      final rr = RRect.fromRectAndRadius(
        r,
        Radius.circular(math.min(6, r.shortestSide / 4)),
      );
      final p = Paint()
        ..color = color.withValues(alpha: d.estimated ? .6 : 1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sel ? 3 : 2;
      canvas
        ..drawRRect(
          rr,
          Paint()
            ..color = const Color(0x66000000)
            ..style = PaintingStyle.stroke
            ..strokeWidth = p.strokeWidth + 1.5,
        )
        ..drawRRect(rr, p);
      if (!labels || (!sel && r.width < 26 && r.height < 26)) continue;
      final t = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: '${d.cls.label} ${(d.confidence * 100).round()}%',
          style: SText.caption.copyWith(
            fontSize: 11 * textScale,
            height: 1.1,
            fontWeight: FontWeight.w700,
            color: SColors.navyDeep,
          ),
        ),
      )..layout();
      final w = t.width + 10, h = t.height + 5;
      var tag = Rect.fromLTWH(r.left - 1, r.top - h - 1, w, h);
      if (tag.top < 0) tag = tag.shift(Offset(0, h + 2));
      if (tag.right > size.width) {
        tag = tag.shift(Offset(size.width - tag.right, 0));
      }
      if (tag.left < 0) tag = tag.shift(Offset(-tag.left, 0));
      // A label that would cover another one is left out; the list has it.
      if (!sel && taken.any(tag.overlaps)) {
        t.dispose();
        continue;
      }
      taken.add(tag);
      canvas.drawRRect(
        RRect.fromRectAndRadius(tag, const Radius.circular(5)),
        Paint()..color = color,
      );
      t
        ..paint(canvas, tag.topLeft + const Offset(5, 2.5))
        ..dispose();
    }
  }

  @override
  bool shouldRepaint(DetectionPainter o) =>
      !identical(o.detections, detections) ||
      o.selectedKey != selectedKey ||
      o.transform.view != transform.view ||
      o.labels != labels;
}
