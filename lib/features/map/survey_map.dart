import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/geo.dart';
import '../../widgets/asset_icons.dart';
import '../../widgets/components.dart';
import 'map_model.dart';
import 'map_style.dart';

typedef MapTap = void Function(GeoPoint point, double toleranceM);

/// Creates the map surface. Tests replace it because platform views do not
/// exist there.
typedef SurveyMapBuilder =
    Widget Function(
      MapContent content, {
      MapTap? onTap,
      ValueChanged<List<MapPoint>>? onPoints,
      EdgeInsets padding,
      bool follow,
      VoidCallback? onUserPan,
      GeoBounds? initialBounds,
      GeoPoint? focus,
      int fitToken,
      ValueChanged<GeoBounds>? onBounds,
    });

final surveyMapProvider = Provider<SurveyMapBuilder>(
  (_) =>
      (
        content, {
        onTap,
        onPoints,
        padding = EdgeInsets.zero,
        follow = false,
        onUserPan,
        initialBounds,
        focus,
        fitToken = 0,
        onBounds,
      }) => SurveyMap(
        content: content,
        onTap: onTap,
        onPoints: onPoints,
        padding: padding,
        follow: follow,
        onUserPan: onUserPan,
        initialBounds: initialBounds,
        focus: focus,
        fitToken: fitToken,
        onBounds: onBounds,
      ),
);

class SurveyMap extends ConsumerStatefulWidget {
  const SurveyMap({
    super.key,
    required this.content,
    this.onTap,
    this.onPoints,
    this.padding = EdgeInsets.zero,
    this.follow = false,
    this.onUserPan,
    this.initialBounds,
    this.focus,
    this.fitToken = 0,
    this.onBounds,
  });
  final MapContent content;
  final MapTap? onTap;

  /// Points under a tap. Several when they overlap or are clustered.
  final ValueChanged<List<MapPoint>>? onPoints;
  final EdgeInsets padding;
  /// Pans just enough to keep the position marker visible.
  final bool follow;
  final VoidCallback? onUserPan;
  final GeoBounds? initialBounds;

  /// Moves the camera when it changes to a new non-null value.
  final GeoPoint? focus;

  /// Changing it frames the whole content again.
  final int fitToken;

  /// Reports the visible area whenever the camera comes to rest.
  final ValueChanged<GeoBounds>? onBounds;

  @override
  ConsumerState<SurveyMap> createState() => _SurveyMapState();
}

class _SurveyMapState extends ConsumerState<SurveyMap> {
  MapLibreMapController? _c;
  bool _ready = false, _busy = false, _again = false;
  MapContent? _drawn;
  double _zoom = 13;
  double _drawnZoom = -1;
  double _bearing = 0;
  double _latitude = 25;
  GeoPoint? _center;
  Size _size = Size.zero;
  final _images = <String>{};
  List<MapCluster> _clusters = const [];
  Timer? _throttle;
  bool _pointerDown = false;

  static const _empty = <String, dynamic>{
    'type': 'FeatureCollection',
    'features': <Object>[],
  };

  @override
  void didUpdateWidget(SurveyMap old) {
    super.didUpdateWidget(old);
    if (widget.focus != null && widget.focus != old.focus) {
      final to = CameraUpdate.newLatLngZoom(
        _ll(widget.focus!),
        math.max(_zoom, 15.5),
      );
      _whileOpen(() async => _c?.animateCamera(to));
    }
    if (widget.content != _drawn) _schedule();
    if (widget.fitToken != old.fitToken && _ready) {
      _whileOpen(() => _fit(animate: true));
    }
  }

  @override
  void dispose() {
    _throttle?.cancel();
    super.dispose();
  }

  /// At most 20 updates a second, however fast the timeline publishes.
  void _schedule() {
    if (!_ready || (_throttle?.isActive ?? false)) return;
    _throttle = Timer(
      const Duration(milliseconds: 50),
      () => _whileOpen(_draw),
    );
  }

  /// Talking to the native map takes a moment. When the person leaves the
  /// screen in between, the answer is an error that means nothing any more.
  Future<void> _whileOpen(Future<void> Function() work) async {
    try {
      await work();
    } on PlatformException {
      if (mounted) rethrow;
    }
  }

  static LatLng _ll(GeoPoint p) => LatLng(p.lat, p.lon);

  Future<void> _onStyle() async {
    final c = _c!;
    final labels = ref.read(baseMapProvider).requireValue.labels;
    await c.addGeoJsonSource('grid', _gridData());
    await c.addLineLayer(
      'grid',
      'grid-line',
      const LineLayerProperties(lineColor: '#2C4A5E', lineWidth: .8),
      enableInteraction: false,
    );
    for (final s in ['ahead', 'done', 'speed', 'heat', 'ends', 'glow', 'pts', 'here', 'labels']) {
      await c.addGeoJsonSource(s, _empty);
    }
    const round = LineLayerProperties(lineCap: 'round', lineJoin: 'round');
    // A dark edge keeps the route apart from the grey roads below it.
    await c.addLineLayer(
      'ahead',
      'ahead-edge',
      round.copyWith(
        const LineLayerProperties(lineColor: '#081A29', lineWidth: 9),
      ),
      enableInteraction: false,
    );
    await c.addLineLayer(
      'done',
      'done-edge',
      round.copyWith(
        const LineLayerProperties(lineColor: '#081A29', lineWidth: 9),
      ),
      enableInteraction: false,
    );
    await c.addLineLayer(
      'ahead',
      'ahead-line',
      round.copyWith(const LineLayerProperties(lineColor: '#C3CDD5', lineWidth: 5)),
      enableInteraction: false,
    );
    await c.addLineLayer(
      'done',
      'done-glow',
      round.copyWith(
        const LineLayerProperties(
          lineColor: '#40E2CA',
          lineWidth: 12,
          lineOpacity: .22,
          lineBlur: 8,
        ),
      ),
      enableInteraction: false,
    );
    await c.addLineLayer(
      'done',
      'done-line',
      round.copyWith(const LineLayerProperties(lineColor: '#40E2CA', lineWidth: 5)),
      enableInteraction: false,
    );
    await c.addLineLayer(
      'speed',
      'speed-line',
      round.copyWith(
        const LineLayerProperties(lineColor: ['get', 'c'], lineWidth: 5.5),
      ),
      enableInteraction: false,
    );
    await c.addHeatmapLayer(
      'heat',
      'heat-layer',
      const HeatmapLayerProperties(
        heatmapWeight: 1,
        heatmapRadius: ['interpolate', ['linear'], ['zoom'], 10, 12, 14, 26, 17, 44],
        heatmapIntensity: ['interpolate', ['linear'], ['zoom'], 11, .25, 15, .55, 17, 1],
        heatmapColor: [
          'interpolate', ['linear'], ['heatmap-density'], //
          0, 'rgba(8,20,32,0)', .15, 'rgba(64,226,202,.55)', .45,
          'rgba(244,184,96,.8)', .75, 'rgba(255,112,52,.92)', 1,
          'rgba(255,238,190,1)',
        ],
        heatmapOpacity: .9,
      ),
    );
    await c.addCircleLayer(
      'ends',
      'ends-dot',
      const CircleLayerProperties(circleRadius: 6, circleColor: ['get', 'c']),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      'glow',
      'glow-soft',
      const CircleLayerProperties(
        circleRadius: 18,
        circleColor: '#FF9A2E',
        circleBlur: 1,
        circleOpacity: .85,
      ),
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      'labels',
      'labels-icon',
      const SymbolLayerProperties(
        iconImage: ['get', 'i'],
        iconSize: 1,
        iconAllowOverlap: false,
        iconPadding: 6,
      ),
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      'pts',
      'pts-icon',
      const SymbolLayerProperties(
        iconImage: ['get', 'i'],
        iconSize: 1,
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
        symbolSortKey: ['get', 's'],
      ),
      enableInteraction: false,
    );
    await c.addCircleLayer(
      'here',
      'here-halo',
      const CircleLayerProperties(
        circleRadius: 25,
        circleColor: '#40E2CA',
        circleOpacity: .34,
      ),
      enableInteraction: false,
    );
    await c.addSymbolLayer(
      'here',
      'here-arrow',
      const SymbolLayerProperties(
        iconImage: ['get', 'i'],
        iconSize: 1,
        iconRotate: ['get', 'r'],
        iconRotationAlignment: 'map',
        iconAllowOverlap: true,
        iconIgnorePlacement: true,
      ),
      enableInteraction: false,
    );
    await _image('arrow', _paintArrow, const Size(38, 38));
    await _image('dot-here', _paintDot, const Size(26, 26));
    for (final l in labels) {
      await _label(l);
    }
    await c.setGeoJsonSource('labels', _points([
      for (final l in labels) (l.point, {'i': 'label-${l.text}', 'z': l.minZoom}),
    ]));
    await c.setLayerFilter('labels-icon', ['>=', ['zoom'], ['get', 'z']]);
    if (!mounted) return;
    setState(() => _ready = true);
    await _fit();
    await _draw();
  }

  // Images are drawn at 3x and registered with that pixel ratio.
  static const _px = 3.0;

  Map<String, dynamic> _gridData() {
    final b = GeoBounds.of(widget.content.extent) ?? widget.initialBounds;
    return b == null || BaseMap.covers(b.center) ? _empty : gridFor(b);
  }

  Future<void> _fit({bool animate = false}) async {
    final b = widget.initialBounds ?? GeoBounds.of(widget.content.extent);
    if (b == null) return;
    final CameraUpdate u;
    if (b.east - b.west < 1e-5 && b.north - b.south < 1e-5) {
      u = CameraUpdate.newLatLngZoom(_ll(b.center), 15.5);
    } else {
      final p = widget.padding;
      u = CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(b.south, b.west),
          northeast: LatLng(b.north, b.east),
        ),
        left: 36 + p.left,
        top: 40 + p.top,
        right: 36 + p.right,
        bottom: 40 + p.bottom,
      );
    }
    await (animate ? _c!.animateCamera(u) : _c!.moveCamera(u));
  }

  Future<void> _followNow() async {
    final p = widget.content.position;
    if (p == null || _center == null) return;
    final w = math.max(20, _size.width / 2 - 18) * _mpp;
    final h = math.max(20, _size.height / 2 - 18) * _mpp;
    final dx = distanceM(p, GeoPoint(_center!.lon, p.lat));
    final dy = distanceM(p, GeoPoint(p.lon, _center!.lat));
    if (dx > w || dy > h) {
      await _c!.animateCamera(CameraUpdate.newLatLng(_ll(p)));
    }
  }

  static Map<String, dynamic> _lines(List<List<GeoPoint>> l) => {
    'type': 'FeatureCollection',
    'features': [
      for (final p in l)
        {
          'type': 'Feature',
          'properties': <String, Object>{},
          'geometry': {
            'type': 'LineString',
            'coordinates': [for (final x in p) [x.lon, x.lat]],
          },
        },
    ],
  };

  static Map<String, dynamic> _points(
    List<(GeoPoint, Map<String, Object>)> l,
  ) => {
    'type': 'FeatureCollection',
    'features': [
      for (final (i, e) in l.indexed)
        {
          'type': 'Feature',
          'id': i,
          'properties': e.$2,
          'geometry': {
            'type': 'Point',
            'coordinates': [e.$1.lon, e.$1.lat],
          },
        },
    ],
  };

  /// Sends only the sources that changed. Calls never overlap.
  Future<void> _draw() async {
    if (!_ready || !mounted) return;
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        final n = widget.content, o = _drawn, c = _c!;
        final z = _zoom;
        _drawn = n;
        if (o == null || !listEquals(n.travelled, o.travelled)) {
          await c.setGeoJsonSource('done', _lines(n.travelled));
        }
        if (o == null || !listEquals(n.ahead, o.ahead)) {
          await c.setGeoJsonSource('ahead', _lines(n.ahead));
        }
        if (o == null || !identical(n.speed, o.speed)) {
          await c.setGeoJsonSource('speed', {
            'type': 'FeatureCollection',
            'features': [
              for (final s in n.speed)
                {
                  'type': 'Feature',
                  'properties': {'c': speedColor(s.kmh)},
                  'geometry': {
                    'type': 'LineString',
                    'coordinates': [
                      [s.a.lon, s.a.lat],
                      [s.b.lon, s.b.lat],
                    ],
                  },
                },
            ],
          });
        }
        if (o == null || !identical(n.heat, o.heat)) {
          await c.setGeoJsonSource('heat', _points([for (final p in n.heat) (p, const {})]));
        }
        if (o == null || n.start != o.start || n.end != o.end) {
          await c.setGeoJsonSource('ends', _points([
            if (n.start != null) (n.start!, const {'c': '#40E2CA'}),
            if (n.end != null) (n.end!, const {'c': '#FFFFFF'}),
          ]));
        }
        if (o == null || !identical(n.points, o.points) || z != _drawnZoom) {
          _drawnZoom = z;
          await _drawPoints(n.points, z);
        }
        if (o == null || n.position != o.position || n.courseDeg != o.courseDeg) {
          await c.setGeoJsonSource('here', _points([
            if (n.position != null)
              (
                n.position!,
                {
                  'r': n.courseDeg ?? 0,
                  'i': n.courseDeg == null ? 'dot-here' : 'arrow',
                },
              ),
          ]));
          if (widget.follow) await _followNow();
        }
      } while (_again && mounted);
    } finally {
      _busy = false;
    }
  }

  Future<void> _drawPoints(List<MapPoint> pts, double z) async {
    _clusters = clusterPoints(pts, z);
    final f = <(GeoPoint, Map<String, Object>)>[];
    for (final k in _clusters) {
      final one = k.points.length == 1 ? k.points.first : null;
      final String id;
      if (one == null) {
        final n = k.points.length;
        id = 'cluster-${n > 99 ? '99+' : n}';
        await _image(id, (c, s) => _paintCluster(c, s, n), const Size(34, 34));
      } else {
        id = 'pt-${one.cls.name}-${one.selected ? 1 : 0}${one.active ? 1 : 0}${one.reviewed ? 1 : 0}';
        await _image(id, (c, s) => _paintPoint(c, s, one), const Size(34, 34));
      }
      f.add((
        k.center,
        {'i': id, 's': one == null ? 1 : (one.selected ? 4 : one.active ? 3 : 2)},
      ));
    }
    await _c!.setGeoJsonSource('pts', _points(f));
    await _c!.setGeoJsonSource('glow', _points([
      for (final p in pts)
        if (p.active || p.selected) (p.point, const {}),
    ]));
  }

  // ---- marker images -----------------------------------------------------

  Future<void> _image(
    String id,
    void Function(Canvas, Size) paint,
    Size size,
  ) async {
    if (!_images.add(id)) return;
    final rec = ui.PictureRecorder();
    final canvas = Canvas(rec)..scale(_px);
    paint(canvas, size);
    final img = await rec.endRecording().toImage(
      (size.width * _px).ceil(),
      (size.height * _px).ceil(),
    );
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    img.dispose();
    await _c?.addImage(id, d!.buffer.asUint8List(), false, _px);
  }

  static void _paintArrow(Canvas c, Size s) {
    final p = Path()
      ..moveTo(19, 4)
      ..lineTo(31.5, 33)
      ..lineTo(19, 26.5)
      ..lineTo(6.5, 33)
      ..close();
    c
      ..drawPath(
        p.shift(const Offset(0, 1.5)),
        Paint()
          ..color = const Color(0x77000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
      )
      ..drawPath(p, Paint()..color = SColors.white);
  }

  static void _paintDot(Canvas c, Size s) {
    c
      ..drawCircle(s.center(Offset.zero), 9, Paint()..color = SColors.white)
      ..drawCircle(s.center(Offset.zero), 6, Paint()..color = SColors.teal);
  }

  static void _paintCluster(Canvas c, Size s, int n) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o, 15.5, Paint()..color = SColors.navyDeep)
      ..drawCircle(
        o,
        14.5,
        Paint()
          ..color = SColors.teal
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    _text(c, o, n > 99 ? '99+' : '$n', 13, SColors.white, FontWeight.w700);
  }

  static void _paintPoint(Canvas c, Size s, MapPoint p) {
    final o = s.center(Offset.zero);
    if (p.active && !p.selected && !p.reviewed) {
      c
        ..drawCircle(o, 7, Paint()..color = const Color(0xFFFFA63D))
        ..drawCircle(o, 4, Paint()..color = const Color(0xFFFFF3DC));
      return;
    }
    final ring = p.selected ? SColors.amber : SColors.teal;
    if (p.reviewed) {
      // A square marks a reviewed asset position; circles are camera positions.
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: o, width: 26, height: 26),
        const Radius.circular(6),
      );
      c
        ..drawRRect(r, Paint()..color = SColors.amber)
        ..drawRRect(
          r,
          Paint()
            ..color = SColors.white
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
    } else {
      c
        ..drawCircle(o, 13, Paint()..color = SColors.navyDeep)
        ..drawCircle(
          o,
          12.5,
          Paint()
            ..color = ring
            ..style = PaintingStyle.stroke
            ..strokeWidth = p.selected ? 3 : 2,
        );
    }
    final i = p.cls.icon;
    _text(
      c,
      o,
      String.fromCharCode(i.codePoint),
      15,
      p.reviewed ? SColors.navyDeep : SColors.white,
      FontWeight.normal,
      family: i.fontFamily,
      package: i.fontPackage,
    );
  }

  static void _text(
    Canvas c,
    Offset o,
    String t,
    double size,
    Color color,
    FontWeight w, {
    String? family,
    String? package,
  }) {
    final p = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: t,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: w,
          fontFamily: family ?? 'Figtree',
          package: package,
        ),
      ),
    )..layout();
    p.paint(c, o - Offset(p.width / 2, p.height / 2));
    p.dispose();
  }

  Future<void> _label(MapLabel l) async {
    final sea = l.kind == 'sea', road = l.kind == 'road';
    TextPainter make(Paint? stroke) => TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: l.text,
        style: TextStyle(
          fontFamily: 'Figtree',
          fontSize: sea ? 14 : (road ? 10.5 : 12.5),
          fontStyle: sea ? FontStyle.italic : FontStyle.normal,
          fontWeight: FontWeight.w600,
          color: stroke == null
              ? (sea ? const Color(0xFF6FA3B8) : road ? const Color(0xFF9FB2BE) : const Color(0xFFC9D6DF))
              : null,
          foreground: stroke,
        ),
      ),
    )..layout();
    final fill = make(null);
    final halo = make(
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xE6081C2B),
    );
    await _image(
      'label-${l.text}',
      (c, _) {
        halo.paint(c, const Offset(3, 2));
        fill.paint(c, const Offset(3, 2));
      },
      Size(fill.width + 6, fill.height + 4),
    );
    fill.dispose();
    halo.dispose();
  }

  // ---- input -------------------------------------------------------------

  double get _mpp =>
      40075016.686 * math.cos(_latitude * math.pi / 180) / (512 * math.pow(2, _zoom));

  void _tap(math.Point<double> _, LatLng ll) {
    final p = GeoPoint(ll.longitude, ll.latitude);
    final tol = 24 * _mpp;
    if (widget.onPoints != null) {
      final hits = <MapPoint>[];
      for (final k in _clusters) {
        if (distanceM(k.center, p) <= tol) hits.addAll(k.points);
      }
      if (hits.isNotEmpty) {
        hits.sort((a, b) => distanceM(a.point, p).compareTo(distanceM(b.point, p)));
        widget.onPoints!(hits);
        return;
      }
    }
    widget.onTap?.call(p, tol);
  }

  void _camera(CameraPosition p) {
    _center = GeoPoint(p.target.longitude, p.target.latitude);
    final z = p.zoom;
    if ((z - _zoom).abs() < .02 && (p.bearing - _bearing).abs() < .5) {
      _latitude = p.target.latitude;
      return;
    }
    setState(() {
      _zoom = z;
      _bearing = p.bearing;
      _latitude = p.target.latitude;
    });
    if ((z - _drawnZoom).abs() > .4) _schedule();
  }

  @override
  Widget build(BuildContext context) {
    final base = ref.watch(baseMapProvider);
    return base.when(
      loading: () => const ColoredBox(
        color: Color(0xFF0A2436),
        child: StateMessage(icon: Icons.map, title: 'Loading map', loading: true),
      ),
      error: (e, _) => const ColoredBox(
        color: Color(0xFF0A2436),
        child: StateMessage(
          icon: Icons.layers_clear_rounded,
          title: 'The offline map could not be loaded',
          body: 'Your recordings are not affected.',
        ),
      ),
      data: (b) => Listener(
        onPointerDown: (_) => _pointerDown = true,
        onPointerUp: (_) => _pointerDown = false,
        onPointerCancel: (_) => _pointerDown = false,
        child: LayoutBuilder(
          builder: (_, box) {
            _size = box.biggest;
            return Stack(
          fit: StackFit.expand,
          children: [
            MapLibreMap(
              styleString: b.styleJson,
              initialCameraPosition: CameraPosition(
                target: _ll(
                  (widget.initialBounds ??
                          GeoBounds.of(widget.content.extent) ??
                          const GeoBounds(55.13, 25.06, 55.33, 25.26))
                      .center,
                ),
                zoom: 12,
              ),
              onMapCreated: (c) => _c = c,
              onStyleLoadedCallback: () => _whileOpen(_onStyle),
              onMapClick: _tap,
              trackCameraPosition: true,
              onCameraMove: (p) {
                if (_pointerDown) widget.onUserPan?.call();
                _camera(p);
              },
              onCameraIdle: () => _whileOpen(() async {
                if (widget.onBounds == null || !_ready) return;
                final v = await _c!.getVisibleRegion();
                if (!mounted) return;
                widget.onBounds?.call(
                  GeoBounds(
                    v.southwest.longitude,
                    v.southwest.latitude,
                    v.northeast.longitude,
                    v.northeast.latitude,
                  ),
                );
              }),
              compassEnabled: false,
              logoEnabled: false,
              tiltGesturesEnabled: false,
              attributionEnabled: false,
              foregroundLoadColor: const Color(0xFF0A2436),
              minMaxZoomPreference: const MinMaxZoomPreference(8, 19),
              gestureRecognizers: {
                Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
              },
            ),
            Positioned(
              left: 10 + widget.padding.left,
              bottom: 8 + widget.padding.bottom,
              child: IgnorePointer(
                child: _ScaleBar(metresPerPixel: _mpp, bearing: _bearing),
              ),
            ),
            Positioned(
              right: 8,
              top: 6 + widget.padding.top,
              child: const IgnorePointer(child: _Attribution()),
            ),
          ],
            );
          },
        ),
      ),
    );
  }
}

class _Attribution extends StatelessWidget {
  const _Attribution();
  @override
  Widget build(BuildContext context) => Text(
    '© OpenStreetMap, Overture',
    textScaler: TextScaler.noScaling,
    style: SText.caption.copyWith(
      fontSize: 9,
      color: SColors.white.withValues(alpha: .55),
    ),
  );
}

class _ScaleBar extends StatelessWidget {
  const _ScaleBar({required this.metresPerPixel, required this.bearing});
  final double metresPerPixel;
  final double bearing;
  @override
  Widget build(BuildContext context) {
    final max = metresPerPixel * 74;
    final mag = math.pow(10, (math.log(max) / math.ln10).floor()).toDouble();
    final m = max / mag >= 5 ? 5 * mag : (max / mag >= 2 ? 2 * mag : mag);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Transform.rotate(
          angle: -bearing * math.pi / 180,
          child: const Icon(Icons.navigation_rounded, size: 13, color: SColors.muted),
        ),
        Text(
          'N ',
          textScaler: TextScaler.noScaling,
          style: SText.caption.copyWith(fontSize: 9.5),
        ),
        const SizedBox(width: 4),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              m >= 1000 ? '${(m / 1000).round()} km' : '${m.round()} m',
              textScaler: TextScaler.noScaling,
              style: SText.caption.copyWith(fontSize: 9.5, color: SColors.white),
            ),
            Container(
              width: m / metresPerPixel,
              height: 4,
              decoration: const BoxDecoration(
                border: Border(
                  left: BorderSide(color: SColors.white),
                  right: BorderSide(color: SColors.white),
                  bottom: BorderSide(color: SColors.white),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
