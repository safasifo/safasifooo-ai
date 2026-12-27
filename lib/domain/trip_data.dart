import 'geo.dart';
import 'models.dart';
import 'timeline.dart';

/// A fully loaded trip ready for replay, analytics and export.
class TripData {
  TripData({
    required this.summary,
    required this.timeline,
    required this.tracks,
    required this.observations,
    this.events = const [],
    this.modelName,
  });
  final TripSummary summary;
  final TripTimeline timeline;
  final List<Track> tracks;
  final List<Observation> observations;
  final List<TripEvent> events;
  final String? modelName;

  Observation? observation(String key) {
    for (final o in observations) {
      if (o.key == key) return o;
    }
    return null;
  }

  TripData withObservations(List<Observation> next) => TripData(
    summary: summary,
    timeline: timeline,
    tracks: tracks,
    observations: next,
    events: events,
    modelName: modelName,
  );
}

/// Builds one observation per track, or per untracked detection. The location
/// is always where the phone was, never a guess at where the object stands.
List<Observation> buildObservations(
  TripTimeline timeline,
  List<Track> tracks, {
  Map<String, AssetRevision> reviewed = const {},
  Map<String, String> thumbnails = const {},
}) {
  final out = <Observation>[];
  final single = timeline.allFrames.length == 1;
  Observation make(Detection d, AssetClass cls, int hits) => Observation(
    key: d.key,
    cls: cls,
    detection: d,
    playbackUs: timeline.toPlayback(d.segmentId, d.localUs)!,
    hits: hits,
    location: timeline.locate(d.segmentId, d.localUs),
    reviewed: reviewed[d.key]?.point == null ? null : reviewed[d.key],
    thumbnailPath: thumbnails[d.key],
    singleFrame: single,
  );
  for (final t in tracks) {
    out.add(make(t.representative, t.cls, t.hits));
  }
  final tracked = {for (final t in tracks) t.id};
  for (final f in timeline.allFrames) {
    for (final d in f.detections) {
      if (d.trackId == null || !tracked.contains(d.trackId)) {
        out.add(make(d, d.cls, 1));
      }
    }
  }
  out.sort((a, b) => a.playbackUs.compareTo(b.playbackUs));
  return out;
}

/// Filters shared by map, heatmap, analytics and export so their counts agree.
class ObservationFilter {
  const ObservationFilter({
    this.classes = const {},
    this.minConfidence = 0.5,
    this.fromUs,
    this.toUs,
    this.area,
    this.minHits = 2,
  });

  /// Empty means every class.
  final Set<AssetClass> classes;
  final double minConfidence;
  final int? fromUs;
  final int? toUs;
  final GeoBounds? area;

  /// Tracks seen in fewer frames are treated as noise in inventories.
  final int minHits;

  bool accepts(Observation o) {
    if (classes.isNotEmpty && !classes.contains(o.cls)) return false;
    if (o.confidence < o.cls.threshold(minConfidence)) return false;
    if (!o.singleFrame && o.detection.trackId != null && o.hits < minHits) {
      return false;
    }
    if (fromUs != null && o.playbackUs < fromUs!) return false;
    if (toUs != null && o.playbackUs > toUs!) return false;
    if (area != null) {
      final p = o.reviewed?.point ?? o.location?.point;
      if (p == null || !area!.contains(p)) return false;
    }
    return true;
  }

  ObservationFilter copyWith({
    Set<AssetClass>? classes,
    double? minConfidence,
    int? Function()? fromUs,
    int? Function()? toUs,
    GeoBounds? Function()? area,
  }) => ObservationFilter(
    classes: classes ?? this.classes,
    minConfidence: minConfidence ?? this.minConfidence,
    fromUs: fromUs == null ? this.fromUs : fromUs(),
    toUs: toUs == null ? this.toUs : toUs(),
    area: area == null ? this.area : area(),
    minHits: minHits,
  );

  Map<String, Object?> toJson() => {
    'classes': [for (final c in classes) c.label],
    'minConfidence': minConfidence,
    'minConfidenceScenery': AssetClass.tree.threshold(minConfidence),
    'fromUs': fromUs,
    'toUs': toUs,
    'minHits': minHits,
  };
}

class SpeedSample {
  const SpeedSample(this.playbackUs, this.kmh);
  final int playbackUs;

  /// Null breaks the line: speed was not measured here.
  final double? kmh;
}

class TripStats {
  const TripStats({
    required this.durationUs,
    required this.distanceM,
    required this.avgKmh,
    required this.maxKmh,
    required this.gpsCoverage,
    required this.analysisCoverage,
    required this.trackCounts,
    required this.rawBoxes,
    required this.histogram,
    required this.unlocated,
  });
  final int durationUs;
  final double distanceM;
  final double? avgKmh;
  final double? maxKmh;
  final double gpsCoverage;
  final double analysisCoverage;
  final Map<AssetClass, int> trackCounts;
  final int rawBoxes;

  /// Ten buckets of confidence from 0 to 1, by observation.
  final List<int> histogram;
  final int unlocated;
  int get observations => trackCounts.values.fold(0, (a, b) => a + b);
}

/// Speed at every fix, with explicit breaks at gaps and unmeasured values.
List<SpeedSample> speedProfile(TripTimeline t) {
  final out = <SpeedSample>[];
  for (final p in t.routePieces) {
    if (out.isNotEmpty) {
      out.add(SpeedSample(p.segment.startUs + p.fixes.first.localUs, null));
    }
    for (final f in p.fixes) {
      out.add(
        SpeedSample(
          p.segment.startUs + f.localUs,
          f.speedMps == null ? null : f.speedMps! * 3.6,
        ),
      );
    }
  }
  return out;
}

TripStats computeStats(TripData d, ObservationFilter filter) {
  final t = d.timeline;
  var weighted = 0.0, covered = 0.0;
  double? max;
  for (final p in t.routePieces) {
    for (final f in p.fixes) {
      if (f.speedMps != null && (max == null || f.speedMps! > max)) {
        max = f.speedMps;
      }
    }
    for (var i = 1; i < p.fixes.length; i++) {
      final a = p.fixes[i - 1], b = p.fixes[i];
      if (a.speedMps == null || b.speedMps == null) continue;
      final dt = (b.localUs - a.localUs) / usPerSecond;
      weighted += (a.speedMps! + b.speedMps!) / 2 * dt;
      covered += dt;
    }
  }
  var analysed = 0, boxes = 0;
  for (final f in t.allFrames) {
    analysed += f.durationUs;
    for (final x in f.detections) {
      if (x.confidence >= x.cls.threshold(filter.minConfidence) &&
          (filter.classes.isEmpty || filter.classes.contains(x.cls))) {
        boxes++;
      }
    }
  }
  final counts = <AssetClass, int>{};
  final hist = List.filled(10, 0);
  var unlocated = 0;
  for (final o in d.observations.where(filter.accepts)) {
    counts.update(o.cls, (v) => v + 1, ifAbsent: () => 1);
    hist[(o.confidence * 10).floor().clamp(0, 9)]++;
    if (o.location == null) unlocated++;
  }
  final dur = t.durationUs;
  return TripStats(
    durationUs: dur,
    distanceM: t.connectedDistanceM,
    avgKmh: covered == 0 ? null : weighted / covered * 3.6,
    maxKmh: max == null ? null : max * 3.6,
    gpsCoverage: dur == 0 ? 0 : (t.gpsCoveredUs / dur).clamp(0.0, 1.0),
    analysisCoverage: dur == 0 ? 0 : (analysed / dur).clamp(0.0, 1.0),
    trackCounts: Map.fromEntries(
      counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    ),
    rawBoxes: boxes,
    histogram: hist,
    unlocated: unlocated,
  );
}
