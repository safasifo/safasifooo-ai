import '../domain/models.dart';
import '../domain/trip_data.dart';

enum SpeedUnit { kmh, mph }

/// Persisted preferences. Filters only change what is shown. Stored scores
/// are never altered.
class AppSettings {
  const AppSettings({
    this.onboarded = false,
    this.unit = SpeedUnit.kmh,
    this.minConfidence = 0.5,
    this.classes = const {},
    this.fullHd = true,
    this.liveDetection = true,
    this.maxInferenceFps = 12,
    this.segmentSeconds = 60,
  });
  final bool onboarded;
  final SpeedUnit unit;
  final double minConfidence;
  final Set<AssetClass> classes;
  final bool fullHd;
  final bool liveDetection;
  final int maxInferenceFps;
  final int segmentSeconds;

  /// Scores below this are not produced at all, so the display threshold
  /// never goes lower.
  static const inferenceCutoff = 0.25;

  ObservationFilter get filter =>
      ObservationFilter(classes: classes, minConfidence: minConfidence);

  double speed(double kmh) => unit == SpeedUnit.kmh ? kmh : kmh * .621371;
  String get speedLabel => unit == SpeedUnit.kmh ? 'km/h' : 'mph';
  String distance(double m) => unit == SpeedUnit.kmh
      ? (m < 1000
            ? '${m.round()} m'
            : '${(m / 1000).toStringAsFixed(m < 1e4 ? 2 : 1)} km')
      : '${(m / 1609.344).toStringAsFixed(2)} mi';

  AppSettings copyWith({
    bool? onboarded,
    SpeedUnit? unit,
    double? minConfidence,
    Set<AssetClass>? classes,
    bool? fullHd,
    bool? liveDetection,
    int? maxInferenceFps,
  }) => AppSettings(
    onboarded: onboarded ?? this.onboarded,
    unit: unit ?? this.unit,
    minConfidence: minConfidence ?? this.minConfidence,
    classes: classes ?? this.classes,
    fullHd: fullHd ?? this.fullHd,
    liveDetection: liveDetection ?? this.liveDetection,
    maxInferenceFps: maxInferenceFps ?? this.maxInferenceFps,
    segmentSeconds: segmentSeconds,
  );

  Map<String, String> toMap() => {
    'onboarded': '$onboarded',
    'unit': unit.name,
    'minConfidence': '$minConfidence',
    'classes': classes.map((c) => c.name).join(','),
    'fullHd': '$fullHd',
    'liveDetection': '$liveDetection',
    'maxInferenceFps': '$maxInferenceFps',
  };

  static AppSettings fromMap(Map<String, String> m) => AppSettings(
    onboarded: m['onboarded'] == 'true',
    unit: m['unit'] == 'mph' ? SpeedUnit.mph : SpeedUnit.kmh,
    minConfidence: double.tryParse(m['minConfidence'] ?? '') ?? .5,
    classes: {
      for (final n in (m['classes'] ?? '').split(','))
        for (final c in AssetClass.values)
          if (c.name == n) c,
    },
    fullHd: m['fullHd'] != 'false',
    liveDetection: m['liveDetection'] != 'false',
    maxInferenceFps: int.tryParse(m['maxInferenceFps'] ?? '') ?? 12,
  );
}
