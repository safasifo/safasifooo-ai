import 'package:pigeon/pigeon.dart';

// Regenerate with: dart run pigeon --input pigeons/survey_api.dart
@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/platform/survey_api.g.dart',
    swiftOut: 'ios/Runner/Survey/SurveyApi.g.swift',
    dartPackageName: 'safasifooo_ai',
  ),
)
enum NativeState { idle, preparing, ready, recording, paused, finalizing, failed }

enum PermissionState { notDetermined, granted, reduced, denied }

class Capabilities {
  Capabilities({
    required this.camera,
    required this.location,
    required this.freeBytes,
    required this.thermalLevel,
    required this.modelReady,
    this.modelError,
    this.modelSha256,
  });
  PermissionState camera;
  PermissionState location;
  int freeBytes;

  /// 0 nominal, 1 fair, 2 serious, 3 critical.
  int thermalLevel;
  bool modelReady;
  String? modelError;
  String? modelSha256;
}

class CaptureConfig {
  CaptureConfig({
    required this.height,
    required this.fps,
    required this.segmentSeconds,
    required this.maxInferenceFps,
    required this.inferenceCutoff,
    required this.iouThreshold,
    required this.liveDetection,
    required this.recordVideo,
  });

  /// 1080 or 720.
  int height;
  int fps;
  int segmentSeconds;
  int maxInferenceFps;
  double inferenceCutoff;
  double iouThreshold;
  bool liveDetection;

  /// False for a GPS Survey, which never opens the camera.
  bool recordVideo;
}

class NativeBox {
  NativeBox({
    required this.classId,
    required this.confidence,
    required this.x,
    required this.y,
    required this.w,
    required this.h,
  });
  int classId;
  double confidence;
  double x;
  double y;
  double w;
  double h;
}

class NativeFrame {
  NativeFrame({
    required this.segmentId,
    required this.localUs,
    required this.durationUs,
    required this.boxes,
  });
  String segmentId;
  int localUs;
  int durationUs;
  List<NativeBox> boxes;
}

class NativeFix {
  NativeFix({
    required this.utcUs,
    required this.lat,
    required this.lon,
    required this.haccM,
    this.altitudeM,
    this.speedMps,
    this.courseDeg,
  });
  int utcUs;
  double lat;
  double lon;
  double haccM;
  double? altitudeM;
  double? speedMps;
  double? courseDeg;
}

class NativeClip {
  NativeClip({required this.segmentId, required this.relativePath});
  String segmentId;
  String relativePath;
}

class ThumbRequest {
  ThumbRequest({
    required this.key,
    required this.clipPath,
    required this.localUs,
    required this.outPath,
    this.box,
  });
  String key;
  String clipPath;
  int localUs;
  String outPath;

  /// Whole frame when null.
  NativeBox? box;
}

class PhotoResult {
  PhotoResult({
    required this.relativePath,
    required this.width,
    required this.height,
    required this.boxes,
    this.captureUtcUs,
    this.fix,
    this.exifLat,
    this.exifLon,
  });
  String relativePath;
  int width;
  int height;
  List<NativeBox> boxes;
  int? captureUtcUs;
  NativeFix? fix;
  double? exifLat;
  double? exifLon;
}

/// Zoom as a person knows it: 1 is the main camera.
class ZoomRange {
  ZoomRange({required this.min, required this.max, required this.lenses});
  double min;
  double max;

  /// Factors at which a real lens starts, so no detail is lost there.
  List<double> lenses;
}

@HostApi()
abstract class CaptureApi {
  /// Root folder for all recordings. Protected and excluded from backup.
  void configure(String rootPath);

  @async
  Capabilities capabilities();

  @async
  Capabilities requestPermissions(bool camera, bool location);

  /// What the prepared camera can do. Without a camera the range is 1 to 1.
  @async
  ZoomRange zoomRange();

  /// Zooms the camera itself, so preview, video, photos and detection all
  /// get the closer picture. [glide] moves there smoothly.
  void setZoom(double factor, bool glide);

  /// Starts the preview. Recording has not begun when this returns.
  @async
  Capabilities prepare(CaptureConfig config);

  /// Completes once the first frame is written, or the first GPS sample is
  /// accepted for a survey without video.
  @async
  void start(String tripId, String title);

  @async
  void pause();

  @async
  void resume();

  /// Safe to call repeatedly.
  @async
  void stop();

  /// Saves the current frame without interrupting the writer.
  @async
  String snapshot();

  @async
  PhotoResult takePhoto(String tripId);

  @async
  PhotoResult importPhoto(String tripId, String sourcePath);

  void addNote(String kind, String text);

  /// Releases camera and location.
  @async
  void close();

  /// Duration in microseconds, or null when the file cannot be decoded.
  @async
  int? probeMedia(String relativePath);
}

@HostApi()
abstract class AnalysisApi {
  /// Decodes the clips in timestamp order and reports frames in batches
  /// through [SurveyEvents.onAnalysisFrames].
  @async
  void analyse(
    String tripId,
    List<NativeClip> clips,
    double cutoff,
    double iou,
    int maxFps,
    int resumeSegment,
    int resumeLocalUs,
  );

  void cancel(String tripId);

  @async
  List<String> makeThumbnails(List<ThumbRequest> requests);
}

@FlutterApi()
abstract class SurveyEvents {
  void onState(NativeState state, String? tripId, String? segmentId);
  void onFix(NativeFix fix);
  void onPreviewFrame(NativeFrame frame, double aspect);
  void onTimer(int recordedUs, double distanceM);
  void onThermal(int level, bool detectionSuspended);
  void onError(String code, String message, bool retryable);
  void onAnalysisFrames(String tripId, List<NativeFrame> frames, double progress);
  void onAnalysisDone(String tripId, bool complete);
}
