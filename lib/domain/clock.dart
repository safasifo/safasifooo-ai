import 'models.dart';

/// Paired reading of the monotonic host clock and wall-clock time.
class ClockAnchor {
  const ClockAnchor(this.hostUs, this.utcUs);
  final int hostUs;
  final int utcUs;
}

/// Maps absolute sample times onto a segment's media timeline.
///
/// GPS samples carry the time they were measured, often seconds before they
/// are delivered. That measurement time is converted through the anchor pair
/// of the calibration interval it falls in. A wall-clock jump ends the
/// interval, and samples that could belong to either side are rejected.
class ClockMap {
  ClockMap(
    List<ClockAnchor> anchors, {
    required this.firstFrameHostUs,
    required this.durationUs,
    this.jumpToleranceUs = 250000,
  }) {
    final sorted = [...anchors]..sort((a, b) => a.hostUs.compareTo(b.hostUs));
    for (final a in sorted) {
      if (_intervals.isNotEmpty) {
        final last = _intervals.last.last;
        final drift =
            (a.utcUs - last.utcUs) - (a.hostUs - last.hostUs);
        if (drift.abs() <= jumpToleranceUs) {
          _intervals.last.add(a);
          continue;
        }
      }
      _intervals.add([a]);
    }
  }

  final int firstFrameHostUs;
  final int durationUs;
  final int jumpToleranceUs;
  final List<List<ClockAnchor>> _intervals = [];

  int get calibrationCount => _intervals.length;

  /// Local media time for a UTC measurement, or null when it lies outside the
  /// recorded interval or its calibration is ambiguous.
  int? localFromUtc(int utcUs) {
    int? found;
    for (final (i, iv) in _intervals.indexed) {
      var a = iv.first;
      for (final x in iv) {
        if ((x.utcUs - utcUs).abs() < (a.utcUs - utcUs).abs()) a = x;
      }
      final host = a.hostUs + (utcUs - a.utcUs);
      // An interval is only trusted between the midpoints to its neighbours.
      final from = i == 0
          ? null
          : (_intervals[i - 1].last.hostUs + iv.first.hostUs) ~/ 2;
      final to = i == _intervals.length - 1
          ? null
          : (iv.last.hostUs + _intervals[i + 1].first.hostUs) ~/ 2;
      if (from != null && host < from) continue;
      if (to != null && host >= to) continue;
      if (found != null) return null;
      found = host;
    }
    if (found == null) return null;
    final local = found - firstFrameHostUs;
    return local < 0 || local >= durationUs ? null : local;
  }
}

/// Converts a rational media timestamp to microseconds exactly once.
int rationalToUs(int value, int timescale) =>
    (BigInt.from(value) * BigInt.from(usPerSecond) + BigInt.from(timescale ~/ 2))
        .toInt() ~/
    timescale;
