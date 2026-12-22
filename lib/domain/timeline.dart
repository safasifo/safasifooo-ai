import 'geo.dart';
import 'models.dart';

/// Rules deciding when a GPS fix may be used. Stored with each trip.
class QualityConfig {
  const QualityConfig({
    this.maxHaccM = 30,
    this.maxInterpolationUs = 3 * usPerSecond,
    this.nearestFallbackUs = usPerSecond,
    this.boxInterpolationUs = 200000,
    this.maxImpliedSpeedMps = 100,
  });
  final double maxHaccM;
  final int maxInterpolationUs;
  final int nearestFallbackUs;
  final int boxInterpolationUs;
  final double maxImpliedSpeedMps;

  Map<String, Object> toJson() => {
    'maxHaccM': maxHaccM,
    'maxInterpolationUs': maxInterpolationUs,
    'nearestFallbackUs': nearestFallbackUs,
    'boxInterpolationUs': boxInterpolationUs,
    'maxImpliedSpeedMps': maxImpliedSpeedMps,
  };
}

class TimelinePosition {
  const TimelinePosition(this.segment, this.localUs);
  final Segment segment;
  final int localUs;
  int get playbackUs => segment.startUs + localUs;
  int get hostUs => segment.firstHostUs + localUs;
}

/// One pass of the phone past a tapped place.
class RouteVisit {
  const RouteVisit(this.playbackUs, this.distanceM);
  final int playbackUs;
  final double distanceM;
}

/// Consecutive fixes that may be joined with a line.
class RoutePiece {
  const RoutePiece(this.segment, this.fixes);
  final Segment segment;
  final List<Fix> fixes;
}

enum FrameCoverage { notAnalysed, noDetections, detections }

class FrameDetections {
  const FrameDetections(this.coverage, this.detections);
  final FrameCoverage coverage;
  final List<Detection> detections;
}

/// Pure lookup structure over one trip. All queries are functions of time, so
/// scrubbing in either direction always gives the same answer.
class TripTimeline {
  TripTimeline({
    required List<Segment> segments,
    required List<Fix> fixes,
    required List<AnalysedFrame> frames,
    this.quality = const QualityConfig(),
  }) : segments = List.unmodifiable(
         [...segments]..sort((a, b) => a.startUs.compareTo(b.startUs)),
       ) {
    for (final s in this.segments) {
      _fixes[s.id] = [];
      _frames[s.id] = [];
    }
    for (final f in fixes) {
      if (_accept(f)) _fixes[f.segmentId]?.add(f);
    }
    for (final l in _fixes.values) {
      l.sort((a, b) => a.localUs.compareTo(b.localUs));
      _dropDuplicateTimes(l);
    }
    _bridgeClips();
    for (final f in frames) {
      _frames[f.segmentId]?.add(f);
    }
    for (final l in _frames.values) {
      l.sort((a, b) => a.localUs.compareTo(b.localUs));
    }
    routePieces = List.unmodifiable(_buildPieces());
  }

  final List<Segment> segments;
  final QualityConfig quality;
  final Map<String, List<Fix>> _fixes = {};
  final Map<String, List<AnalysedFrame>> _frames = {};
  late final List<RoutePiece> routePieces;

  int get durationUs => segments.isEmpty ? 0 : segments.last.endUs;
  List<Fix> fixesOf(String segmentId) {
    final end = segmentById(segmentId)?.durationUs ?? 0;
    return [
      for (final f in _fixes[segmentId] ?? const <Fix>[])
        if (f.localUs >= 0 && f.localUs <= end) f,
    ];
  }
  List<AnalysedFrame> framesOf(String segmentId) =>
      _frames[segmentId] ?? const [];
  Iterable<AnalysedFrame> get allFrames => _frames.values.expand((l) => l);

  bool _accept(Fix f) =>
      f.valid &&
      f.point.isValid &&
      f.haccM >= 0 &&
      f.haccM <= quality.maxHaccM &&
      f.localUs >= 0;

  /// Long recordings are split into clips without losing time. Each side of
  /// such a seam borrows the neighbour's nearest fix, so position stays
  /// continuous there. Borrowed fixes lie outside the clip: before zero or
  /// at and after its end. A pause changes the continuity and is never bridged.
  void _bridgeClips() {
    final own = {for (final e in _fixes.entries) e.key: [...e.value]};
    for (var i = 1; i < segments.length; i++) {
      final a = segments[i - 1], b = segments[i];
      if (a.continuityId == null || a.continuityId != b.continuityId) continue;
      final la = own[a.id]!, lb = own[b.id]!;
      if (lb.isNotEmpty) {
        _fixes[a.id]!.add(_moved(lb.first, a.id, a.durationUs));
      }
      if (la.isNotEmpty) {
        _fixes[b.id]!.insert(0, _moved(la.last, b.id, -a.durationUs));
      }
    }
  }

  static Fix _moved(Fix f, String segmentId, int byUs) => Fix(
    id: f.id,
    segmentId: segmentId,
    localUs: f.localUs + byUs,
    utcUs: f.utcUs,
    point: f.point,
    haccM: f.haccM,
    altitudeM: f.altitudeM,
    speedMps: f.speedMps,
    courseDeg: f.courseDeg,
  );

  static void _dropDuplicateTimes(List<Fix> l) {
    for (var i = l.length - 1; i > 0; i--) {
      if (l[i].localUs == l[i - 1].localUs) {
        l.removeAt(l[i].haccM <= l[i - 1].haccM ? i - 1 : i);
      }
    }
  }

  // ---- time -------------------------------------------------------------

  /// Resolves a playback time. Segments are half-open; the end of the trip
  /// holds the last presented instant.
  TimelinePosition? resolve(int playbackUs) {
    if (segments.isEmpty) return null;
    if (playbackUs <= 0) return TimelinePosition(segments.first, 0);
    if (playbackUs >= durationUs) {
      return TimelinePosition(segments.last, segments.last.durationUs);
    }
    var lo = 0, hi = segments.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (segments[mid].startUs <= playbackUs) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return TimelinePosition(segments[lo], playbackUs - segments[lo].startUs);
  }

  Segment? segmentById(String id) {
    for (final s in segments) {
      if (s.id == id) return s;
    }
    return null;
  }

  int? toPlayback(String segmentId, int localUs) {
    final s = segmentById(segmentId);
    return s == null ? null : s.startUs + localUs;
  }

  // ---- position ---------------------------------------------------------

  bool _joinable(Fix a, Fix b) {
    final dt = b.localUs - a.localUs;
    if (dt <= 0 || dt > quality.maxInterpolationUs) return false;
    return distanceM(a.point, b.point) / (dt / usPerSecond) <=
        quality.maxImpliedSpeedMps;
  }

  ObserverLocation? locate(String segmentId, int localUs) {
    final l = _fixes[segmentId];
    if (l == null || l.isEmpty) return null;
    final i = _lowerBound(l.length, (k) => l[k].localUs, localUs);
    if (i < l.length && l[i].localUs == localUs) {
      return _single(l[i], FixMethod.measured, 0);
    }
    final a = i > 0 ? l[i - 1] : null;
    final b = i < l.length ? l[i] : null;
    if (a != null && b != null && _joinable(a, b)) {
      final f = (localUs - a.localUs) / (b.localUs - a.localUs);
      return ObserverLocation(
        point: lerpPoint(a.point, b.point, f),
        method: FixMethod.interpolated,
        haccM: a.haccM > b.haccM ? a.haccM : b.haccM,
        ageUs: _min(localUs - a.localUs, b.localUs - localUs),
        speedMps: a.speedMps != null && b.speedMps != null
            ? a.speedMps! + (b.speedMps! - a.speedMps!) * f
            : null,
        courseDeg: a.courseDeg != null && b.courseDeg != null
            ? lerpCourse(a.courseDeg!, b.courseDeg!, f)
            : null,
        fixA: a,
        fixB: b,
      );
    }
    final da = a == null ? null : localUs - a.localUs;
    final db = b == null ? null : b.localUs - localUs;
    final useA = db == null || (da != null && da <= db);
    final near = useA ? a : b;
    final age = useA ? da : db;
    if (near == null || age == null || age > quality.nearestFallbackUs) {
      return null;
    }
    return _single(near, FixMethod.nearby, age);
  }

  ObserverLocation? locateAt(int playbackUs) {
    final p = resolve(playbackUs);
    return p == null ? null : locate(p.segment.id, p.localUs);
  }

  ObserverLocation _single(Fix f, FixMethod m, int age) => ObserverLocation(
    point: f.point,
    method: m,
    haccM: f.haccM,
    ageUs: age,
    speedMps: f.speedMps,
    courseDeg: f.courseDeg,
    fixA: f,
  );

  // ---- detections -------------------------------------------------------

  /// Boxes for the presented frame. Never carries a box through time that was
  /// not analysed; a short interpolation inside one track is marked estimated.
  FrameDetections detectionsAt(String segmentId, int localUs) {
    final l = _frames[segmentId];
    if (l == null || l.isEmpty) {
      return const FrameDetections(FrameCoverage.notAnalysed, []);
    }
    final i = _lowerBound(l.length, (k) => l[k].localUs, localUs + 1) - 1;
    final a = i >= 0 ? l[i] : null;
    if (a != null && localUs < a.endUs) {
      return FrameDetections(
        a.detections.isEmpty
            ? FrameCoverage.noDetections
            : FrameCoverage.detections,
        a.detections,
      );
    }
    final b = i + 1 < l.length ? l[i + 1] : null;
    if (a == null ||
        b == null ||
        b.localUs - a.localUs > quality.boxInterpolationUs) {
      return const FrameDetections(FrameCoverage.notAnalysed, []);
    }
    final f = (localUs - a.localUs) / (b.localUs - a.localUs);
    final next = {
      for (final d in b.detections)
        if (d.trackId != null) d.trackId!: d,
    };
    final out = <Detection>[
      for (final d in a.detections)
        if (d.trackId != null && next[d.trackId] != null)
          d.copyWith(
            box: BBox.lerp(d.box, next[d.trackId]!.box, f),
            estimated: true,
          ),
    ];
    return FrameDetections(
      out.isEmpty ? FrameCoverage.noDetections : FrameCoverage.detections,
      out,
    );
  }

  // ---- route ------------------------------------------------------------

  List<RoutePiece> _buildPieces() {
    final out = <RoutePiece>[];
    for (final s in segments) {
      var run = <Fix>[];
      for (final f in _fixes[s.id]!) {
        // The leg across a seam is drawn once, with the earlier clip.
        if (f.localUs < 0) continue;
        if (run.isNotEmpty && !_joinable(run.last, f)) {
          out.add(RoutePiece(s, List.unmodifiable(run)));
          run = [];
        }
        run.add(f);
      }
      if (run.isNotEmpty) out.add(RoutePiece(s, List.unmodifiable(run)));
    }
    return out;
  }

  /// Distance over accepted, connected fixes only.
  double get connectedDistanceM {
    var d = 0.0;
    for (final p in routePieces) {
      for (var i = 1; i < p.fixes.length; i++) {
        d += distanceM(p.fixes[i - 1].point, p.fixes[i].point);
      }
    }
    return d;
  }

  /// Playback time covered by connected fixes.
  int get gpsCoveredUs {
    var t = 0;
    for (final p in routePieces) {
      if (p.fixes.length > 1) {
        t += p.fixes.last.localUs - p.fixes.first.localUs;
      }
    }
    return t;
  }

  /// Splits the route at [playbackUs]. The travelled part ends at the located
  /// position, or at the last fix before a gap.
  ({List<List<GeoPoint>> travelled, List<List<GeoPoint>> ahead}) splitRoute(
    int playbackUs,
  ) {
    final done = <List<GeoPoint>>[], rest = <List<GeoPoint>>[];
    final here = locateAt(playbackUs);
    for (final p in routePieces) {
      final a = <GeoPoint>[], b = <GeoPoint>[];
      for (final f in p.fixes) {
        (p.segment.startUs + f.localUs <= playbackUs ? a : b).add(f.point);
      }
      if (a.isNotEmpty && b.isNotEmpty) {
        final cut = here?.point ?? a.last;
        if (a.last != cut) a.add(cut);
        b.insert(0, cut);
      }
      if (a.length > 1) done.add(a);
      if (b.length > 1) rest.add(b);
    }
    return (travelled: done, ahead: rest);
  }

  /// All separate passes within [toleranceM] of [tap]. Loops and repeated
  /// roads yield several visits and the caller must let the person choose.
  List<RouteVisit> visitsNear(GeoPoint tap, double toleranceM) {
    final out = <RouteVisit>[];
    RouteVisit? best;
    void close() {
      if (best != null) out.add(best!);
      best = null;
    }

    for (final piece in routePieces) {
      close();
      final start = piece.segment.startUs;
      if (piece.fixes.length == 1) {
        final d = distanceM(tap, piece.fixes.first.point);
        if (d <= toleranceM) {
          best = RouteVisit(start + piece.fixes.first.localUs, d);
        }
        continue;
      }
      for (var i = 1; i < piece.fixes.length; i++) {
        final a = piece.fixes[i - 1], b = piece.fixes[i];
        final p = projectOnSegment(tap, a.point, b.point);
        if (p.distanceM > toleranceM) {
          close();
          continue;
        }
        final t =
            start +
            a.localUs +
            ((b.localUs - a.localUs) * p.fraction).round();
        if (best == null || p.distanceM < best!.distanceM - 1e-6) {
          best = RouteVisit(t, p.distanceM);
        }
      }
    }
    close();
    return out;
  }

  static int _min(int a, int b) => a < b ? a : b;

  /// First index whose key is >= [target].
  static int _lowerBound(int n, int Function(int) key, int target) {
    var lo = 0, hi = n;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (key(mid) < target) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    return lo;
  }
}
