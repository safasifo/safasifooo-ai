import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../platform/survey_service.dart';
import '../../widgets/components.dart';
import 'recording_controller.dart';

/// The quick choices: every real lens, plus 2x and 5x where the camera can
/// reach them and no lens is close.
List<double> zoomStops(ZoomRange r) {
  final out = <double>[];
  // A 3x or 4x lens makes a separate 5x button pointless.
  final far = r.lenses.any((l) => l > 2.5);
  for (final f in [...r.lenses, 1.0, 2.0, if (!far) 5.0]) {
    if (f < r.min - .01 || f > r.max + .01) continue;
    if (out.any((o) => (o / f - 1).abs() < .15)) continue;
    out.add(f);
  }
  return out..sort();
}

String zoomText(double f) {
  final s = f.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

/// Pinch anywhere on the picture to zoom.
class PinchZoom extends StatefulWidget {
  const PinchZoom({super.key, required this.controller});
  final RecordingController controller;
  @override
  State<PinchZoom> createState() => _PinchZoomState();
}

class _PinchZoomState extends State<PinchZoom> {
  double _from = 1;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onScaleStart: (_) => _from = widget.controller.value.zoom,
    onScaleUpdate: (d) {
      if (d.pointerCount > 1) widget.controller.setZoom(_from * d.scale);
    },
    child: const SizedBox.expand(),
  );
}

/// Round lens buttons as in the iPhone camera. The active one shows the exact
/// zoom. Empty when the camera cannot zoom.
class ZoomBar extends StatelessWidget {
  const ZoomBar({super.key, required this.controller, required this.state});
  final RecordingController controller;
  final RecordingState state;

  @override
  Widget build(BuildContext context) {
    final r = state.zoomRange;
    if (r == null || r.max <= r.min * 1.05) return const SizedBox.shrink();
    final stops = zoomStops(r);
    // The last choice at or below the current zoom is the active one.
    final active = math.max(
      0,
      stops.lastIndexWhere((f) => f <= state.zoom * 1.001),
    );
    return GlassPill(
      padding: const EdgeInsets.all(4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, f) in stops.indexed)
            Pressable(
              label: i == active
                  ? 'Zoom ${zoomText(state.zoom)} times'
                  : 'Zoom to ${zoomText(f)} times',
              selected: i == active,
              onTap: () => controller.setZoom(f, glide: true),
              child: SizedBox(
                width: 46,
                height: 44,
                child: Center(
                  child: AnimatedContainer(
                    duration: SMotion.fast,
                    width: i == active ? 40 : 32,
                    height: i == active ? 40 : 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == active
                          ? SColors.teal.withValues(alpha: .22)
                          : SColors.navy.withValues(alpha: .7),
                      border: Border.all(
                        color: i == active ? SColors.teal : SColors.hairline,
                      ),
                    ),
                    child: ExcludeSemantics(
                      child: Text(
                        i == active ? '${zoomText(state.zoom)}×' : zoomText(f),
                        textScaler: TextScaler.noScaling,
                        maxLines: 1,
                        style: SText.small.copyWith(
                          fontSize: i == active ? 12.5 : 12,
                          fontWeight: FontWeight.w700,
                          color: i == active ? SColors.teal : SColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
