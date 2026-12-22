import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// S-shaped road ending in a location pin, framed by camera corners.
class SLogo extends StatelessWidget {
  const SLogo({super.key, this.size = 120, this.brackets = true});
  final double size;
  final bool brackets;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Safasifooo AI logo',
    image: true,
    child: CustomPaint(
      size: Size(size, size * (brackets ? 162 / 184 : 146 / 126)),
      painter: _LogoPainter(brackets),
    ),
  );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter(this.brackets);
  final bool brackets;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 184 x 162 field; without brackets only the mark is framed.
    if (brackets) {
      canvas.scale(size.width / 184);
    } else {
      canvas.scale(size.width / 126);
      canvas.translate(-28, -16);
    }
    final teal = Paint()
      ..color = SColors.teal
      ..isAntiAlias = true;
    if (brackets) {
      final p = Paint()
        ..color = SColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7;
      canvas.drawPath(
        Path()
          ..moveTo(3.5, 36)
          ..lineTo(3.5, 14)
          ..quadraticBezierTo(3.5, 3.5, 14, 3.5)
          ..lineTo(38, 3.5)
          ..moveTo(146, 3.5)
          ..lineTo(170, 3.5)
          ..quadraticBezierTo(180.5, 3.5, 180.5, 14)
          ..lineTo(180.5, 36)
          ..moveTo(180.5, 126)
          ..lineTo(180.5, 148)
          ..quadraticBezierTo(180.5, 158.5, 170, 158.5)
          ..lineTo(146, 158.5)
          ..moveTo(38, 158.5)
          ..lineTo(14, 158.5)
          ..quadraticBezierTo(3.5, 158.5, 3.5, 148)
          ..lineTo(3.5, 126),
        p,
      );
    }
    // The road widens towards the viewer.
    final road = Path()
      ..moveTo(134, 40)
      ..cubicTo(100, 40, 60, 48, 40, 64)
      ..cubicTo(26, 76, 30, 91, 48, 99)
      ..cubicTo(62, 105, 80, 107, 88, 113)
      ..cubicTo(96, 120, 86, 129, 68, 137)
      ..cubicTo(48, 145, 26, 152, 8, 161)
      ..lineTo(112, 161)
      ..cubicTo(134, 152, 150, 141, 153, 125)
      ..cubicTo(156, 107, 136, 95, 112, 88)
      ..cubicTo(94, 83, 78, 81, 75, 75)
      ..cubicTo(72, 66, 88, 57, 108, 51)
      ..cubicTo(118, 48, 127, 45, 136, 44)
      ..close();
    canvas.drawPath(road, teal);
    // Lane markings, cut out of the road.
    final mark = Paint()
      ..color = SColors.navyDeep
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.butt;
    final centre = Path()
      ..moveTo(128, 42.5)
      ..cubicTo(96, 45, 66, 54, 54, 67)
      ..cubicTo(46, 78, 60, 87, 82, 92)
      ..cubicTo(106, 98, 124, 106, 122, 121)
      ..cubicTo(119, 136, 88, 149, 62, 161);
    final m = centre.computeMetrics().first;
    for (var d = 0.0; d < m.length; d += 19) {
      final t = d / m.length;
      mark.strokeWidth = 1.3 + 3.6 * t;
      canvas.drawPath(m.extractPath(d, d + 7 + 5 * t), mark);
    }
    // Pin.
    final pin = Path()
      ..moveTo(138, 45)
      ..cubicTo(134, 37, 128, 33, 128, 26.5)
      ..arcToPoint(const Offset(148, 26.5), radius: const Radius.circular(10))
      ..cubicTo(148, 33, 142, 37, 138, 45)
      ..close();
    canvas.drawPath(
      pin,
      Paint()
        ..color = SColors.navyDeep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
    canvas.drawPath(pin, Paint()..color = SColors.white);
    canvas.drawCircle(
      const Offset(138, 26.5),
      3.8,
      Paint()..color = SColors.navyDeep,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter o) => o.brackets != brackets;
}

/// "Safasifooo AI", with AI in teal.
class SWordmark extends StatelessWidget {
  const SWordmark({super.key, this.size = 20});
  final double size;
  @override
  Widget build(BuildContext context) => Text.rich(
    const TextSpan(
      children: [
        TextSpan(text: 'Safasifooo '),
        TextSpan(
          text: 'AI',
          style: TextStyle(color: SColors.teal),
        ),
      ],
    ),
    maxLines: 1,
    textScaler: TextScaler.noScaling,
    style: TextStyle(
      fontSize: size,
      fontWeight: size > 28 ? FontWeight.w700 : FontWeight.w600,
      letterSpacing: -size * .018,
      height: 1.1,
      color: SColors.white,
    ),
  );
}

/// Handwritten "Bt Frariho" with its pen flourish.
class SSignature extends StatelessWidget {
  const SSignature({super.key, this.size = 40});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Signed Bt Frariho',
    excludeSemantics: true,
    child: Transform.rotate(
      angle: -.075,
      child: CustomPaint(
        foregroundPainter: _Flourish(),
        child: Padding(
          padding: EdgeInsets.only(bottom: size * .14, right: size * .12),
          child: Text(
            'Bt Frariho',
            textScaler: TextScaler.noScaling,
            style: TextStyle(
              fontFamily: 'Whisper',
              fontSize: size,
              height: 1.1,
              color: SColors.white,
              // A slightly heavier pen, as in the original signature.
              shadows: const [Shadow(color: SColors.white, blurRadius: .6)],
            ),
          ),
        ),
      ),
    ),
  );
}

class _Flourish extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawPath(
      Path()
        ..moveTo(s.width * .46, s.height * .95)
        ..cubicTo(
          s.width * .62,
          s.height * .84,
          s.width * .8,
          s.height * .83,
          s.width * .98,
          s.height * .86,
        ),
      Paint()
        ..color = SColors.white
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = s.height * .022,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
