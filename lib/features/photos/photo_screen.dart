import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/geo.dart';
import '../../domain/trip_data.dart';
import '../../platform/files.dart';
import '../../widgets/components.dart';
import '../map/map_model.dart';
import '../map/survey_map.dart';
import '../replay/detection_overlay.dart';
import '../replay/replay_screen.dart' show DetectionRow, leave;
import '../trips/trip_actions.dart';
import '../trips/trip_tile.dart' show formatDate;

/// Position of a photo with its provenance. A manual or EXIF position is
/// never presented as a GPS fix.
({GeoPoint point, String source})? photoPosition(TripData d) {
  for (final e in d.events.reversed) {
    final lon = e.details['lon'], lat = e.details['lat'];
    if (e.kind != 'placed' || lon is! num || lat is! num) continue;
    return (
      point: GeoPoint(lon.toDouble(), lat.toDouble()),
      source: e.details['source'] == 'exif'
          ? 'From the photo file'
          : 'Placed by hand',
    );
  }
  final l = d.timeline.locateAt(0);
  return l == null
      ? null
      : (point: l.point, source: 'GPS when taken, ±${l.haccM.round()} m');
}

class PhotoScreen extends ConsumerStatefulWidget {
  const PhotoScreen({super.key, required this.tripId});
  final String tripId;
  @override
  ConsumerState<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends ConsumerState<PhotoScreen> {
  String? _selected;
  bool _placing = false;

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripProvider(widget.tripId));
    final d = trip.value;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            STopBar(
              title: 'Smart photo',
              onBack: () => leave(context),
              trailing: d == null
                  ? null
                  : BarButton(
                      icon: Icons.more_horiz_rounded,
                      label: 'More',
                      onTap: () async {
                        await showTripMenu(context, ref, d.summary);
                        if (!context.mounted) return;
                        final still = await ref
                            .read(repositoryProvider)
                            .loadTrip(widget.tripId);
                        if (still == null && context.mounted) leave(context);
                      },
                    ),
            ),
            Expanded(
              child: d != null
                  ? _body(d)
                  : trip.isLoading
                  ? const StateMessage(
                      icon: Icons.photo_rounded,
                      title: 'Opening photo',
                      loading: true,
                    )
                  : const StateMessage(
                      icon: Icons.broken_image_rounded,
                      title: 'This photo could not be opened',
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(TripData d) {
    final seg = d.timeline.segments.firstOrNull;
    final img = FileStore.image(seg?.mediaPath);
    if (seg == null || img == null) {
      return const StateMessage(
        icon: Icons.broken_image_rounded,
        title: 'The picture file is missing',
      );
    }
    final src = Size(
      (seg.width ?? 4032).toDouble(),
      (seg.height ?? 3024).toDouble(),
    );
    final f = ref.watch(settingsProvider);
    final dets = [
      for (final x in d.timeline.detectionsAt(seg.id, 0).detections)
        if (f.filter.accepts(d.observation(x.key)!)) x,
    ];
    final pos = photoPosition(d);
    return LayoutBuilder(
      builder: (_, c) {
        final h = ((c.maxWidth - 24) * src.height / src.width).clamp(
          120.0,
          c.maxHeight * .62,
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 36),
          children: [
            ClipRRect(
              borderRadius: SRadius.card,
              child: SizedBox(
                height: h,
                child: LayoutBuilder(
                  builder: (_, b) {
                    final t = FrameTransform(src, b.biggest);
                    return GestureDetector(
                      onTapUp: (e) => setState(
                        () => _selected = t.hit(dets, e.localPosition)?.key,
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const ColoredBox(color: Colors.black),
                          Positioned.fromRect(
                            rect: t.frame,
                            child: Image(
                              image: ResizeImage(img, width: 1600),
                              fit: BoxFit.fill,
                            ),
                          ),
                          CustomPaint(
                            painter: DetectionPainter(
                              detections: dets,
                              transform: t,
                              selectedKey: _selected,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),
            SCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, bottom: 10),
                    child: Text(
                      'In this photo',
                      style: SText.heading.copyWith(fontSize: 17),
                    ),
                  ),
                  if (dets.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        d.timeline.allFrames.isEmpty
                            ? 'Not analysed'
                            : 'No detections',
                        textAlign: TextAlign.center,
                        style: SText.small,
                      ),
                    ),
                  for (final x in dets)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: DetectionRow(
                        detection: x,
                        thumbnail: d.observation(x.key)?.thumbnailPath,
                        selected: x.key == _selected,
                        onTap: () => x.key == _selected
                            ? context.push(
                                '/trip/${d.summary.id}/asset/${Uri.encodeComponent(x.key)}',
                              )
                            : setState(() => _selected = x.key),
                        onInspect: () {},
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    d.events.any((e) => e.kind == 'timeUnknown')
                        ? 'Time unknown'
                        : formatDate(d.summary.startedUtcUs),
                    style: SText.body,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    pos == null
                        ? 'Location unknown'
                        : '${pos.point.lat.toStringAsFixed(6)}, '
                              '${pos.point.lon.toStringAsFixed(6)}\n${pos.source}',
                    style: SText.small,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 210,
                    child: ClipRRect(
                      borderRadius: SRadius.tile,
                      child: ref.watch(surveyMapProvider)(
                        MapContent(position: pos?.point),
                        onTap: _placing ? (p, _) => _place(d, p) : null,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SecondaryButton(
                    icon: Icons.edit_location_alt_rounded,
                    label: _placing
                        ? 'Tap the map, or tap here to cancel'
                        : pos == null
                        ? 'Place on the map'
                        : 'Correct the position',
                    onTap: () => setState(() => _placing = !_placing),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _place(TripData d, GeoPoint p) async {
    await ref.read(repositoryProvider).placePhoto(d.summary.id, p);
    ref.invalidate(tripProvider(d.summary.id));
    if (!mounted) return;
    setState(() => _placing = false);
    showMessage(context, 'Position saved as placed by hand');
  }
}
