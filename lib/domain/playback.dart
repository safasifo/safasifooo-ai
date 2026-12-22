import 'package:flutter/widgets.dart';

import 'models.dart';

/// Confirmed time reported by the player for the frame it is showing.
class PlayerTick {
  const PlayerTick(this.segmentId, this.localUs, {this.ended = false});
  final String segmentId;
  final int localUs;
  final bool ended;
}

class SeekResult {
  const SeekResult(this.segmentId, this.localUs, this.generation);
  final String segmentId;
  final int localUs;
  final int generation;
}

/// The only clock while a trip plays. Implementations own the media players
/// and move between segments by themselves.
abstract class PlaybackEngine {
  Future<void> open(List<Segment> segments);

  /// Completes once the player confirms the presented time.
  Future<SeekResult> seek(String segmentId, int localUs, int generation);
  Future<void> play();
  Future<void> pause();
  Future<void> setRate(double rate);
  Stream<PlayerTick> get ticks;
  Widget buildSurface(BuildContext context);
  Future<void> dispose();
}
