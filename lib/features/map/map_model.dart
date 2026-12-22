import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../domain/geo.dart';
import '../../domain/models.dart';
import '../../domain/trip_data.dart';

/// One tappable thing on the map.
@immutable
class MapPoint {
  const MapPoint({
    required this.key,
    required this.point,
    required this.cls,
    this.active = false,
    this.selected = false,
    this.reviewed = false,
  });
  final String key;
  final GeoPoint point;
  final AssetClass cls;

  /// Seen in the current frame.
  final bool active;
  final bool selected;

  /// A manually placed asset position rather than a camera position.
  final bool reviewed;
}

@immutable
class SpeedPiece {
  const SpeedPiece(this.a, this.b, this.kmh);
  final GeoPoint a, b;
  final double? kmh;
}

@immutable
class MapCluster {
  const MapCluster(this.center, this.points);
  final GeoPoint center;
  final List<MapPoint> points;
}

/// Everything a [SurveyMap] draws above the base map.
@immutable
class MapContent {
  const MapContent({
    this.travelled = const [],
    this.ahead = const [],
    this.position,
    this.courseDeg,
    this.points = const [],
    this.heat = const [],
    this.speed = const [],
    this.start,
    this.end,
  });
  final List<List<GeoPoint>> travelled;
  final List<List<GeoPoint>> ahead;

  /// Null hides the marker, as required inside a GPS gap.
  final GeoPoint? position;
  final double? courseDeg;
  final List<MapPoint> points;
  final List<GeoPoint> heat;
  final List<SpeedPiece> speed;
  final GeoPoint? start;
  final GeoPoint? end;

  Iterable<GeoPoint> get extent sync* {
    for (final l in travelled) {
      yield* l;
    }
    for (final l in ahead) {
      yield* l;
    }
    for (final p in points) {
      yield p.point;
    }
    for (final s in speed) {
      yield s.a;
      yield s.b;
    }
    yield* heat;
    if (position != null) yield position!;
  }
}

/// Screen-space clustering: a point joins the nearest cluster within
/// [radiusPx]. Points that share one coordinate, such as several objects seen
/// from the same spot, always end up together.
List<MapCluster> clusterPoints(
  List<MapPoint> points,
  double zoom, {
  double radiusPx = 38,
}) {
  final scale = 512 * math.pow(2, zoom) / 360;
  final out = <MapCluster>[];
  final groups = <({double x, double y, List<MapPoint> points})>[];
  // Buckets keep the search local when a survey has thousands of points.
  final buckets = <(int, int), List<int>>{};
  for (final p in points) {
    // Selected, active and reviewed points stay visible on their own.
    if (p.selected || p.active || p.reviewed) {
      out.add(MapCluster(p.point, [p]));
      continue;
    }
    final x = p.point.lon * scale;
    final y =
        math.log(math.tan(math.pi / 4 + p.point.lat * math.pi / 360)) *
        180 /
        math.pi *
        scale;
    final bx = (x / radiusPx).floor(), by = (y / radiusPx).floor();
    int? best;
    var bestD = radiusPx * radiusPx;
    for (var i = bx - 1; i <= bx + 1; i++) {
      for (var j = by - 1; j <= by + 1; j++) {
        for (final g in buckets[(i, j)] ?? const <int>[]) {
          final dx = groups[g].x - x, dy = groups[g].y - y;
          final d = dx * dx + dy * dy;
          if (d < bestD) {
            bestD = d;
            best = g;
          }
        }
      }
    }
    if (best != null) {
      groups[best].points.add(p);
    } else {
      (buckets[(bx, by)] ??= []).add(groups.length);
      groups.add((x: x, y: y, points: [p]));
    }
  }
  for (final g in groups) {
    // The first member anchors the cluster, so it always sits on the route.
    out.add(MapCluster(g.points.first.point, g.points));
  }
  return out;
}

/// Points for a heatmap: where the phone was when each tracked object was
/// best seen. Observations without a position are counted, not drawn.
({List<GeoPoint> points, int excluded}) heatPoints(
  Iterable<Observation> obs,
  bool Function(AssetClass) include,
) {
  final out = <GeoPoint>[];
  var excluded = 0;
  for (final o in obs) {
    if (!include(o.cls)) continue;
    final p = o.location?.point;
    p == null ? excluded++ : out.add(p);
  }
  return (points: out, excluded: excluded);
}

List<SpeedPiece> speedPieces(TripData d) => [
  for (final p in d.timeline.routePieces)
    for (var i = 1; i < p.fixes.length; i++)
      SpeedPiece(
        p.fixes[i - 1].point,
        p.fixes[i].point,
        p.fixes[i - 1].speedMps == null || p.fixes[i].speedMps == null
            ? null
            : (p.fixes[i - 1].speedMps! + p.fixes[i].speedMps!) / 2 * 3.6,
      ),
];

/// Speed bands in km/h and their colours, slow to fast.
const speedBands = <(double, String)>[
  (0, '#5B7CFA'),
  (20, '#40E2CA'),
  (40, '#B7E36A'),
  (60, '#F4B860'),
  (80, '#FF6B4A'),
];
const unknownSpeedColor = '#8A98A6';

String speedColor(double? kmh) {
  if (kmh == null) return unknownSpeedColor;
  var c = speedBands.first.$2;
  for (final b in speedBands) {
    if (kmh >= b.$1) c = b.$2;
  }
  return c;
}

/// Coordinate grid drawn where no base map is bundled.
Map<String, Object> gridFor(GeoBounds b) {
  final span = math.max(b.east - b.west, b.north - b.south) + .01;
  final step = math.pow(10, (math.log(span) / math.ln10).floor()) / 2;
  final w = ((b.west - span) / step).floor() * step;
  final s = ((b.south - span) / step).floor() * step;
  final e = b.east + span, n = b.north + span;
  final lines = <List<List<double>>>[
    for (var x = w; x <= e; x += step) [[x, s], [x, n]],
    for (var y = s; y <= n; y += step) [[w, y], [e, y]],
  ];
  return {
    'type': 'FeatureCollection',
    'features': [
      {
        'type': 'Feature',
        'properties': <String, Object>{},
        'geometry': {'type': 'MultiLineString', 'coordinates': lines},
      },
    ],
  };
}
