import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/trip_data.dart';

/// Area chart of recorded speed. Gaps stay open and are never drawn as zero.
class SpeedChart extends StatelessWidget {
  const SpeedChart({
    super.key,
    required this.samples,
    required this.durationUs,
    required this.toUnit,
    required this.unit,
    this.cursorUs,
    this.onSeek,
    this.height = 96,
    this.padding = EdgeInsets.zero,
  });
  final List<SpeedSample> samples;
  final int durationUs;
  final double Function(double kmh) toUnit;
  final String unit;
  final int? cursorUs;
  final ValueChanged<int>? onSeek;
  final double height;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      void at(Offset p) => onSeek?.call(
        ((p.dx - padding.left) /
                (c.maxWidth - padding.horizontal) *
                durationUs)
            .round()
            .clamp(0, durationUs),
      );
      return Semantics(
        label: 'Speed over time in $unit',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: onSeek == null ? null : (d) => at(d.localPosition),
          onHorizontalDragUpdate: onSeek == null
              ? null
              : (d) => at(d.localPosition),
          child: CustomPaint(
            size: Size(c.maxWidth, height),
            painter: _SpeedPainter(samples, durationUs, cursorUs, padding, toUnit),
          ),
        ),
      );
    },
  );
}

class _SpeedPainter extends CustomPainter {
  _SpeedPainter(this.samples, this.durationUs, this.cursorUs, this.pad, this.toUnit);
  final List<SpeedSample> samples;
  final int durationUs;
  final int? cursorUs;
  final EdgeInsets pad;
  final double Function(double) toUnit;

  @override
  void paint(Canvas canvas, Size size) {
    final r = pad.deflateRect(Offset.zero & size);
    var top = 10.0;
    for (final s in samples) {
      if (s.kmh != null) top = math.max(top, s.kmh!);
    }
    top *= 1.18;
    double x(int us) => r.left + r.width * us / math.max(1, durationUs);
    double y(double k) => r.bottom - r.height * k / top;

    final runs = <List<Offset>>[[]];
    for (final s in samples) {
      if (s.kmh == null) {
        if (runs.last.isNotEmpty) runs.add([]);
        continue;
      }
      runs.last.add(Offset(x(s.playbackUs), y(s.kmh!)));
    }
    final line = Paint()
      ..color = SColors.teal
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    for (final l in runs) {
      if (l.isEmpty) continue;
      if (l.length == 1) {
        canvas.drawCircle(l.first, 2, Paint()..color = SColors.teal);
        continue;
      }
      final p = Path()..addPolygon(l, false);
      final area = Path.from(p)
        ..lineTo(l.last.dx, r.bottom)
        ..lineTo(l.first.dx, r.bottom)
        ..close();
      canvas
        ..drawPath(
          area,
          Paint()
            ..shader = ui.Gradient.linear(r.topCenter, r.bottomCenter, [
              SColors.teal.withValues(alpha: .5),
              SColors.teal.withValues(alpha: .04),
            ]),
        )
        ..drawPath(p, line);
    }
    final c = cursorUs;
    if (c == null) return;
    final cx = x(c.clamp(0, durationUs));
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, size.height),
      Paint()
        ..color = SColors.white
        ..strokeWidth = 1.4,
    );
    // The dot sits on the line only where speed was measured.
    for (var i = 1; i < samples.length; i++) {
      final a = samples[i - 1], b = samples[i];
      if (a.kmh == null || b.kmh == null || c < a.playbackUs || c > b.playbackUs) {
        continue;
      }
      final f = (c - a.playbackUs) / math.max(1, b.playbackUs - a.playbackUs);
      canvas.drawCircle(
        Offset(cx, y(a.kmh! + (b.kmh! - a.kmh!) * f)),
        6,
        Paint()..color = SColors.white,
      );
      break;
    }
  }

  @override
  bool shouldRepaint(_SpeedPainter o) =>
      o.cursorUs != cursorUs || !identical(o.samples, samples);
}
