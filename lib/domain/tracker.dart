import 'dart:math' as math;

import 'models.dart';

/// Configuration for the lightweight IoU + constant velocity tracker.
class TrackerConfig {
  const TrackerConfig({
    this.minIou = 0.2,
    this.minCentreGate = 0.6,
    this.expiryUs = 800000,
    this.startConfidence = 0.4,
    this.sceneryStartConfidence = 0.2,
  });
  final double minIou;

  /// Centre distance, in box diagonals, that still counts as the same object
  /// when boxes are too small to overlap between frames.
  final double minCentreGate;
  final int expiryUs;

  /// A new track needs this score; an existing one may continue below it.
  final double startConfidence;

  /// The same for trees, billboards and buildings, which score lower.
  final double sceneryStartConfidence;

  double start(AssetClass c) =>
      c.isScenery ? sceneryStartConfidence : startConfidence;
}

class _Live {
  _Live(this.id, Detection d, int us) : box = d.box, lastUs = us, firstUs = us {
    add(d, us);
  }
  final String id;
  BBox box;
  int firstUs;
  int lastUs;
  double vx = 0, vy = 0; // normalised units per second
  int hits = 0;
  final Map<AssetClass, double> votes = {};
  late Detection best;
  double _bestScore = -1;

  AssetClass get cls =>
      votes.entries.reduce((a, b) => a.value >= b.value ? a : b).key;

  BBox predict(int us) {
    final dt = (us - lastUs) / usPerSecond;
    return box.shift(vx * dt, vy * dt);
  }

  void add(Detection d, int us) {
    if (hits > 0 && us > lastUs) {
      final dt = (us - lastUs) / usPerSecond;
      vx = vx * 0.5 + (d.box.cx - box.cx) / dt * 0.5;
      vy = vy * 0.5 + (d.box.cy - box.cy) / dt * 0.5;
    }
    box = d.box;
    lastUs = us;
    hits++;
    votes.update(d.cls, (v) => v + d.confidence, ifAbsent: () => d.confidence);
    // Prefer confident, large boxes that are not cut by the frame edge.
    final cut =
        d.box.x < 0.004 ||
        d.box.y < 0.004 ||
        d.box.right > 0.996 ||
        d.box.bottom > 0.996;
    final score =
        d.confidence * math.min(1, math.sqrt(d.box.area) * 8) * (cut ? 0.6 : 1);
    if (score > _bestScore) {
      _bestScore = score;
      best = d;
    }
  }

  Track toTrack() => Track(
    id: id,
    cls: cls,
    segmentId: best.segmentId,
    firstUs: firstUs,
    lastUs: lastUs,
    representative: best.copyWith(trackId: id),
    hits: hits,
  );
}

/// Assigns tracking IDs to detections, frame by frame, in presentation order.
/// IDs are scoped by [prefix], normally the analysis run.
class ObjectTracker {
  ObjectTracker({this.config = const TrackerConfig(), this.prefix = 't'});
  final TrackerConfig config;
  final String prefix;
  final List<_Live> _live = [];
  final List<Track> _finished = [];
  String? _segment;
  int _next = 1;

  /// Returns the frame's detections with track IDs. Low-score detections that
  /// match nothing are dropped rather than starting a track.
  List<Detection> update(String segmentId, int localUs, List<Detection> dets) {
    if (segmentId != _segment) {
      reset();
      _segment = segmentId;
    }
    _live.removeWhere((t) {
      if (localUs - t.lastUs <= config.expiryUs) return false;
      _finished.add(t.toTrack());
      return true;
    });

    final pairs = <({double score, int t, int d})>[];
    for (var ti = 0; ti < _live.length; ti++) {
      final t = _live[ti], p = t.predict(localUs);
      for (var di = 0; di < dets.length; di++) {
        if (!t.cls.compatibleWith(dets[di].cls)) continue;
        final iou = p.iou(dets[di].box);
        var score = iou;
        if (iou < config.minIou) {
          final b = dets[di].box;
          final diag = math.sqrt(p.w * p.w + p.h * p.h);
          final dist = math.sqrt(
            math.pow(p.cx - b.cx, 2) + math.pow(p.cy - b.cy, 2),
          );
          final ratio = math.min(p.area, b.area) / math.max(p.area, b.area);
          if (dist > diag * config.minCentreGate || ratio < 0.4) continue;
          score = config.minIou * (1 - dist / diag) * 0.9;
        }
        pairs.add((score: score, t: ti, d: di));
      }
    }
    pairs.sort((a, b) => b.score.compareTo(a.score));
    final usedT = <int>{}, usedD = <int, _Live>{};
    for (final p in pairs) {
      if (usedT.contains(p.t) || usedD.containsKey(p.d)) continue;
      usedT.add(p.t);
      usedD[p.d] = _live[p.t];
    }
    final out = <Detection>[];
    for (var i = 0; i < dets.length; i++) {
      var t = usedD[i];
      if (t != null) {
        t.add(dets[i], localUs);
      } else if (dets[i].confidence >= config.start(dets[i].cls)) {
        t = _Live('$prefix${_next++}', dets[i], localUs);
        _live.add(t);
      } else {
        continue;
      }
      out.add(dets[i].copyWith(trackId: t.id));
    }
    return out;
  }

  /// Ends every live track. Called after cuts and long gaps.
  void reset() {
    _finished.addAll(_live.map((t) => t.toTrack()));
    _live.clear();
  }

  /// Finishes tracking and returns every track in order of appearance.
  List<Track> finish() {
    reset();
    return List.of(_finished);
  }
}
