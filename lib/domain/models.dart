import 'dart:math' as math;

import 'geo.dart';

const int usPerSecond = 1000000;
int secondsToUs(num s) => (s * usPerSecond).round();

/// Object classes shown by the app. Indices follow the COCO order used by the
/// road model so that a new engine only has to map onto this enum.
enum AssetClass {
  person(0, 'Person', 'People'),
  bicycle(1, 'Bicycle', 'Bicycles'),
  car(2, 'Car', 'Cars'),
  motorcycle(3, 'Motorcycle', 'Motorcycles'),
  bus(5, 'Bus', 'Buses'),
  truck(7, 'Truck', 'Trucks'),
  trafficLight(9, 'Traffic light', 'Traffic lights'),
  fireHydrant(10, 'Fire hydrant', 'Fire hydrants'),
  stopSign(11, 'Stop sign', 'Stop signs'),
  bench(13, 'Bench', 'Benches'),

  // From the scenery model. Its Open Images numbers are moved up by 1000.
  tree(1553, 'Tree', 'Trees'),
  billboard(1046, 'Billboard', 'Billboards'),
  building(1070, 'Building', 'Buildings');

  const AssetClass(this.cocoId, this.label, this.plural);
  final int cocoId;
  final String label;
  final String plural;

  static final Map<int, AssetClass> _byId = {
    for (final c in values) c.cocoId: c,
  };
  static AssetClass? fromCoco(int id) => _byId[id];

  bool get isVehicle =>
      this == car ||
      this == bus ||
      this == truck ||
      this == motorcycle ||
      this == bicycle;
  bool get isPerson => this == person;
  bool get isScenery => this == tree || this == billboard || this == building;

  /// The lowest score to show when [chosen] is the confidence setting. The
  /// scenery model gives correct objects much lower scores than the road
  /// model does, so one limit for both would hide nearly all of them.
  double threshold(double chosen) =>
      isScenery ? math.max(sceneryCutoff, chosen * .4) : chosen;
  static const sceneryCutoff = .15;

  /// Only things that stay in place can be given a reviewed position.
  bool get isStationary =>
      this == trafficLight ||
      this == stopSign ||
      this == fireHydrant ||
      this == bench ||
      isScenery;

  /// The detector often flips between these on the same vehicle.
  bool compatibleWith(AssetClass o) =>
      this == o || (_fourWheel.contains(this) && _fourWheel.contains(o));
  static const _fourWheel = {car, bus, truck};
}

/// Normalised, upright, top-left based box in the original frame.
class BBox {
  const BBox(this.x, this.y, this.w, this.h);
  final double x, y, w, h;

  double get right => x + w;
  double get bottom => y + h;
  double get area => w * h;
  double get cx => x + w / 2;
  double get cy => y + h / 2;

  bool get isValid =>
      x >= 0 &&
      y >= 0 &&
      w > 0 &&
      h > 0 &&
      right <= 1.000001 &&
      bottom <= 1.000001;

  double iou(BBox o) {
    final iw = math.min(right, o.right) - math.max(x, o.x);
    final ih = math.min(bottom, o.bottom) - math.max(y, o.y);
    if (iw <= 0 || ih <= 0) return 0;
    final i = iw * ih;
    return i / (area + o.area - i);
  }

  BBox shift(double dx, double dy) => BBox(x + dx, y + dy, w, h);

  static BBox lerp(BBox a, BBox b, double f) => BBox(
    a.x + (b.x - a.x) * f,
    a.y + (b.y - a.y) * f,
    a.w + (b.w - a.w) * f,
    a.h + (b.h - a.h) * f,
  );
}

class Fix {
  const Fix({
    required this.id,
    required this.segmentId,
    required this.localUs,
    required this.point,
    required this.haccM,
    this.utcUs,
    this.altitudeM,
    this.speedMps,
    this.courseDeg,
    this.valid = true,
  });
  final String id;
  final String segmentId;
  final int localUs;
  final int? utcUs;
  final GeoPoint point;
  final double haccM;
  final double? altitudeM;
  final double? speedMps;
  final double? courseDeg;
  final bool valid;
}

class Segment {
  const Segment({
    required this.id,
    required this.ordinal,
    required this.startUs,
    required this.durationUs,
    this.firstHostUs = 0,
    this.startedUtcUs,
    this.mediaPath,
    this.width,
    this.height,
    this.continuityId,
  });
  final String id;
  final int ordinal;

  /// Clips with the same value follow each other without a pause. Null means
  /// the clip stands alone.
  final int? continuityId;

  /// Start on the gap-free playback clock.
  final int startUs;
  final int durationUs;

  /// Monotonic host clock at the first accepted frame.
  final int firstHostUs;
  final int? startedUtcUs;

  /// App-relative path, or an `assets/` key for bundled demo media.
  final String? mediaPath;
  final int? width;
  final int? height;

  int get endUs => startUs + durationUs;
}

class Detection {
  const Detection({
    required this.id,
    required this.segmentId,
    required this.localUs,
    required this.cls,
    required this.confidence,
    required this.box,
    this.trackId,
    this.estimated = false,
  });
  final String id;
  final String segmentId;
  final int localUs;
  final AssetClass cls;
  final double confidence;
  final BBox box;
  final String? trackId;

  /// True when the box was interpolated between two analysed frames.
  final bool estimated;

  /// Key used for selection. Never the class name.
  String get key => trackId ?? id;

  Detection copyWith({String? trackId, BBox? box, bool? estimated}) =>
      Detection(
        id: id,
        segmentId: segmentId,
        localUs: localUs,
        cls: cls,
        confidence: confidence,
        box: box ?? this.box,
        trackId: trackId ?? this.trackId,
        estimated: estimated ?? this.estimated,
      );
}

/// A frame the detector looked at, including frames with zero detections.
class AnalysedFrame {
  const AnalysedFrame({
    required this.id,
    required this.segmentId,
    required this.localUs,
    required this.durationUs,
    required this.detections,
  });
  final String id;
  final String segmentId;
  final int localUs;
  final int durationUs;
  final List<Detection> detections;
  int get endUs => localUs + durationUs;
}

/// One physical-looking object followed across consecutive frames.
class Track {
  const Track({
    required this.id,
    required this.cls,
    required this.segmentId,
    required this.firstUs,
    required this.lastUs,
    required this.representative,
    required this.hits,
  });
  final String id;
  final AssetClass cls;
  final String segmentId;
  final int firstUs;
  final int lastUs;
  final Detection representative;
  final int hits;
}

/// How a coordinate was obtained. The three location kinds in the product
/// (observer, estimated object, reviewed asset) never share a type.
enum FixMethod {
  measured('GPS fix'),
  interpolated('Interpolated'),
  nearby('Nearby fix');

  const FixMethod(this.label);
  final String label;
}

/// Where the phone was, and how that is known.
class ObserverLocation {
  const ObserverLocation({
    required this.point,
    required this.method,
    required this.haccM,
    required this.ageUs,
    this.speedMps,
    this.courseDeg,
    this.fixA,
    this.fixB,
  });
  final GeoPoint point;
  final FixMethod method;
  final double haccM;
  final int ageUs;
  final double? speedMps;
  final double? courseDeg;
  final Fix? fixA;
  final Fix? fixB;
  double? get speedKmh => speedMps == null ? null : speedMps! * 3.6;
}

/// A track (or single detection) with the place it was seen from.
class Observation {
  const Observation({
    required this.key,
    required this.cls,
    required this.detection,
    required this.playbackUs,
    required this.hits,
    this.location,
    this.reviewed,
    this.thumbnailPath,
    this.singleFrame = false,
  });
  final String key;
  final AssetClass cls;
  final Detection detection;
  final int playbackUs;
  final int hits;

  /// Observer position. Null when GPS was unavailable.
  final ObserverLocation? location;

  /// Manually placed position of a stationary asset, if any.
  final AssetRevision? reviewed;
  final String? thumbnailPath;

  /// From a photo, where an object cannot be confirmed by a second frame.
  final bool singleFrame;

  double get confidence => detection.confidence;

  Observation copyWith({AssetRevision? reviewed, bool clearReviewed = false}) =>
      Observation(
        key: key,
        cls: cls,
        detection: detection,
        playbackUs: playbackUs,
        hits: hits,
        location: location,
        reviewed: clearReviewed ? null : (reviewed ?? this.reviewed),
        thumbnailPath: thumbnailPath,
        singleFrame: singleFrame,
      );
}

class AssetRevision {
  const AssetRevision({
    required this.id,
    required this.observationKey,
    required this.createdUtcUs,
    required this.source,
    this.previousId,
    this.point,
    this.label,
    this.note,
  });
  final String id;
  final String observationKey;
  final String? previousId;

  /// Null records an undo back to "no reviewed position".
  final GeoPoint? point;
  final String? label;
  final String? note;
  final String source;
  final int createdUtcUs;
}

enum TripMode {
  video('Smart Trip'),
  photo('Smart Photo'),
  gps('GPS Survey');

  const TripMode(this.label);
  final String label;
}

enum TripState {
  draft,
  recording,
  paused,
  finalizing,
  ready,
  recoverable,
  failed,
}

enum AnalysisState {
  pending,
  running,
  partial,
  complete,
  failed,
  notApplicable,
}

class TripSummary {
  const TripSummary({
    required this.id,
    required this.title,
    required this.mode,
    required this.startedUtcUs,
    required this.durationUs,
    required this.distanceM,
    required this.isDemo,
    required this.state,
    required this.analysis,
    this.analysisCheckpointUs = 0,
    this.gapCount = 0,
    this.thumbnailPath,
    this.sourceNote,
  });
  final String id;
  final String title;
  final TripMode mode;
  final int startedUtcUs;
  final int durationUs;
  final double distanceM;
  final bool isDemo;
  final TripState state;
  final AnalysisState analysis;
  final int analysisCheckpointUs;
  final int gapCount;
  final String? thumbnailPath;

  /// Provenance shown for demo journeys.
  final String? sourceNote;
}

/// A coordinate on the trip where something else happened (pause, waypoint).
class TripEvent {
  const TripEvent({
    required this.segmentId,
    required this.kind,
    required this.localUs,
    this.details = const {},
  });
  final String? segmentId;
  final String kind;
  final int localUs;
  final Map<String, Object?> details;
}
