import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/connection.dart';
import '../data/db.dart';
import '../data/trip_repository.dart';
import '../domain/models.dart';
import '../domain/playback.dart';
import '../domain/trip_data.dart';
import '../features/map/map_style.dart';
import '../platform/files.dart';
import '../platform/survey_service.dart';
import '../platform/video_engine.dart';
import 'settings.dart';

/// The detector shipped with the app. Swapping the engine means replacing the
/// model package and this record; nothing else depends on it.
const bundledModel = ModelInfo(
  id: 'yolo11n-coco-yolov8s-oiv7-640',
  family: 'YOLO11n and YOLOv8s',
  version: '8.4 COCO and Open Images V7 scenery, Core ML 640',
  // Road model, then scenery model.
  sha256:
      'c9e661ad3b7c5e17e48dd9019601904b36eb2268545dba2e5fa10ad24dcfa3b7+'
      'cc1b7472b19941aeaddd42c4522d45a70fe03a8935330f1f3dc731e623a4976b',
  licence: 'AGPL-3.0 (see LICENSES.md)',
);

const dubaiDemoId = 'demo-dubai';
const torontoDemoId = 'demo-toronto';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase(openConnection());
  ref.onDispose(db.close);
  return db;
});

final repositoryProvider = Provider(
  (ref) => TripRepository(ref.watch(databaseProvider)),
);

final surveyServiceProvider = Provider<SurveyService>(
  (_) => createSurveyService(),
);

/// Creates a player per replay. Tests replace it with a manual one.
final playbackEngineProvider = Provider<PlaybackEngine Function(TripData)>(
  (_) =>
      (d) => d.summary.mode == TripMode.video
      ? VideoPlaybackEngine()
      : VirtualPlaybackEngine(),
);

final baseMapProvider = FutureProvider<BaseMap>(
  (_) => BaseMap.load(rootBundle),
);

// ---- settings --------------------------------------------------------------

final settingsProvider = NotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => const AppSettings();

  Future<void> load() async {
    state = AppSettings.fromMap(
      await ref.read(repositoryProvider).preferences(),
    );
  }

  Future<void> set(AppSettings next) async {
    final before = state.toMap();
    state = next;
    for (final e in next.toMap().entries) {
      if (before[e.key] != e.value) {
        await ref.read(repositoryProvider).setPreference(e.key, e.value);
      }
    }
  }
}

// ---- trips -----------------------------------------------------------------

/// Personal or sample trips. The two are never merged into one list.
final tripsProvider = StreamProvider.family<List<TripSummary>, bool>(
  (ref, demo) => ref.watch(repositoryProvider).watchTrips(demo: demo),
);

final tripProvider = FutureProvider.autoDispose.family<TripData?, String>((
  ref,
  id,
) {
  // Keeps a trip warm for a moment when moving between its screens.
  final link = ref.keepAlive();
  Timer? t;
  ref
    ..onCancel(() => t = Timer(const Duration(seconds: 30), link.close))
    ..onResume(() => t?.cancel())
    ..onDispose(() => t?.cancel());
  return ref.watch(repositoryProvider).loadTrip(id);
});

/// Every playable trip in one scope, for the map and analytics tabs.
final scopeProvider = FutureProvider.autoDispose.family<List<TripData>, bool>((
  ref,
  demo,
) async {
  final trips = await ref.watch(tripsProvider(demo).future);
  final repo = ref.watch(repositoryProvider);
  return [
    for (final t in trips)
      if (await repo.loadTrip(t.id) case final d?)
        if (d.timeline.segments.isNotEmpty) d,
  ];
});

/// Which scope the map and analytics tabs show. Null follows the default:
/// personal trips when there are any, otherwise the sample.
final scopeChoiceProvider = NotifierProvider<ScopeChoice, bool?>(
  ScopeChoice.new,
);

class ScopeChoice extends Notifier<bool?> {
  @override
  bool? build() => null;
  void choose({required bool demo}) => state = demo;
}

final activeScopeProvider = Provider<bool>((ref) {
  final chosen = ref.watch(scopeChoiceProvider);
  if (chosen != null) return chosen;
  return ref.watch(tripsProvider(false)).value?.isEmpty ?? true;
});

void refreshTrip(Ref ref, String id) => ref
  ..invalidate(tripProvider(id))
  ..invalidate(scopeProvider);

// ---- analysis --------------------------------------------------------------

/// Imports finished recordings and runs missing analysis one trip at a time.
/// The state maps a trip to its progress from 0 to 1.
final processorProvider = NotifierProvider<TripProcessor, Map<String, double>>(
  TripProcessor.new,
);

class TripProcessor extends Notifier<Map<String, double>> {
  final _frames = <String, List<RawFrame>>{};
  final _queue = <String>[];
  String? _active;

  SurveyService get _survey => ref.read(surveyServiceProvider);
  TripRepository get _repo => ref.read(repositoryProvider);

  @override
  Map<String, double> build() {
    final sub = ref.watch(surveyServiceProvider).events.listen((e) {
      switch (e) {
        case AnalysisBatchEvent(:final tripId, :final frames, :final progress):
          (_frames[tripId] ??= []).addAll([
            for (final f in frames)
              RawFrame(f.segmentId, f.localUs, f.durationUs, [
                for (final b in f.boxes)
                  [b.classId, b.confidence, b.x, b.y, b.w, b.h],
              ]),
          ]);
          state = {...state, tripId: progress};
        case AnalysisDoneEvent(:final tripId, :final complete):
          unawaited(_finish(tripId, complete));
        default:
      }
    });
    ref.onDispose(sub.cancel);
    return const {};
  }

  /// Reads every journal again. Already imported ones return immediately.
  Future<void> importAll() async {
    for (final j in await FileStore.journals()) {
      await importJournal(j);
    }
  }

  /// A damaged journal must never stop the others from loading.
  Future<String?> importJournal(String relativePath) async {
    try {
      final id = await _repo.importJournal(
        await FileStore.read(relativePath),
        probe: _survey.probeMedia,
        model: bundledModel,
      );
      if (id == null) return null;
      refreshTrip(ref, id);
      final d = await _repo.loadTrip(id);
      final s = d?.summary;
      if (s == null) return null;
      if (s.mode == TripMode.video &&
          (s.analysis == AnalysisState.pending ||
              s.analysis == AnalysisState.partial)) {
        analyse(id);
      } else if (s.thumbnailPath == null && s.mode != TripMode.gps) {
        await _thumbnails(id);
      }
      return id;
    } catch (e, st) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: st, library: 'journal import'),
      );
      return null;
    }
  }

  void analyse(String tripId) {
    if (_active == tripId || _queue.contains(tripId)) return;
    _queue.add(tripId);
    state = {...state, tripId: 0};
    unawaited(_next());
  }

  Future<void> cancel(String tripId) async {
    _queue.remove(tripId);
    if (_active == tripId) {
      await _survey.cancelAnalysis(tripId);
    } else {
      _drop(tripId);
    }
  }

  void _drop(String id) => state = {...state}..remove(id);

  Future<void> _next() async {
    if (_active != null || _queue.isEmpty) return;
    final id = _active = _queue.removeAt(0);
    try {
      final d = await _repo.loadTrip(id);
      final clips = [
        for (final s in d?.timeline.segments ?? const <Segment>[])
          if (s.mediaPath != null)
            NativeClip(segmentId: s.id, relativePath: s.mediaPath!),
      ];
      if (clips.isEmpty) throw StateError('No playable video');
      _frames[id] = [];
      await _repo.setAnalysisState(id, AnalysisState.running);
      await _survey.analyse(
        id,
        clips,
        cutoff: AppSettings.inferenceCutoff,
        iou: .45,
        maxFps: 10,
      );
    } catch (_) {
      await _repo.setAnalysisState(id, AnalysisState.failed);
      _frames.remove(id);
      _active = null;
      _drop(id);
      unawaited(_next());
    }
  }

  Future<void> _finish(String id, bool complete) async {
    final frames = _frames.remove(id) ?? const <RawFrame>[];
    try {
      final d = await _repo.loadTrip(id);
      if (d != null && frames.isNotEmpty) {
        final last = frames.last;
        await _repo.saveAnalysis(
          id,
          bundledModel,
          frames,
          complete: complete,
          checkpointUs:
              (d.timeline.toPlayback(last.segmentId, last.localUs) ?? 0) +
              last.durationUs,
        );
        await _thumbnails(id);
      } else if (d != null) {
        await _repo.setAnalysisState(id, AnalysisState.failed);
      }
    } catch (e, st) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: e, stack: st, library: 'analysis'),
      );
      await _repo.setAnalysisState(id, AnalysisState.failed);
    } finally {
      _active = null;
      _drop(id);
      refreshTrip(ref, id);
      unawaited(_next());
    }
  }

  static const _maxThumbnails = 400;

  Future<void> _thumbnails(String id) async {
    final d = await _repo.loadTrip(id);
    final first = d?.timeline.segments.firstOrNull;
    if (d == null || first?.mediaPath == null) return;
    final dir = 'trips/$id/thumbs';
    final shown = d.observations
        .where(const ObservationFilter().accepts)
        .take(_maxThumbnails);
    final cover = '$dir/cover.jpg';
    final done = (await _survey.makeThumbnails([
      ThumbRequest(
        key: 'cover',
        clipPath: first!.mediaPath!,
        localUs: first.durationUs ~/ 3,
        outPath: cover,
      ),
      for (final o in shown)
        ThumbRequest(
          key: o.key,
          clipPath: d.timeline.segmentById(o.detection.segmentId)!.mediaPath!,
          localUs: o.detection.localUs,
          outPath:
              '$dir/${o.key.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_')}.jpg',
          box: NativeBox(
            classId: o.cls.cocoId,
            confidence: o.confidence,
            x: o.detection.box.x,
            y: o.detection.box.y,
            w: o.detection.box.w,
            h: o.detection.box.h,
          ),
        ),
    ])).toSet();
    if (done.contains('cover')) await _repo.setTripThumbnail(id, cover);
    for (final o in shown) {
      if (done.contains(o.key)) {
        await _repo.setTrackThumbnail(
          o.key,
          '$dir/${o.key.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_')}.jpg',
        );
      }
    }
    refreshTrip(ref, id);
  }

  /// Rows go first in one transaction; files follow and are retried at the
  /// next launch if interrupted.
  Future<void> delete(String tripId) async {
    await cancel(tripId);
    final paths = await _repo.deleteTrip(tripId);
    refreshTrip(ref, tripId);
    for (final p in paths) {
      await FileStore.delete(p);
      await _repo.confirmDeleted(p);
    }
    await FileStore.deleteTripFolder(tripId);
  }
}

// ---- start-up --------------------------------------------------------------

final bootstrapProvider = FutureProvider<void>((ref) async {
  final repo = ref.read(repositoryProvider);
  final root = await FileStore.root();
  await ref.read(settingsProvider.notifier).load();
  await _seed(
    repo,
    'dubai',
    dubaiDemoId,
    'Sheikh Zayed Road sample',
    _dubaiNote,
  );
  await _seed(
    repo,
    'toronto',
    torontoDemoId,
    'Vaughan drive sample',
    _torontoNote,
  );
  for (final p in await repo.pendingDeletes()) {
    await FileStore.delete(p);
    await repo.confirmDeleted(p);
  }
  final survey = ref.read(surveyServiceProvider);
  if (survey.isSupported) {
    await survey.configure(root);
    // Recovery must not hold the first screen back.
    unawaited(ref.read(processorProvider.notifier).importAll());
  }
});

const _dubaiNote =
    'Simulated. The scene was rendered for this app and the speed was scripted '
    'along the mapped centreline of Sheikh Zayed Road. The boxes are real '
    'YOLO11n results on those rendered frames.';
const _torontoNote =
    'Real drive in Vaughan, Ontario, from the Boreas Autonomous Driving Dataset '
    '(University of Toronto, CC BY 4.0). Position comes from the survey vehicle, '
    'which is far more accurate than a phone.';

Future<void> _seed(
  TripRepository repo,
  String name,
  String id,
  String title,
  String note,
) async {
  final m = jsonDecode(
    await rootBundle.loadString('assets/demo/$name.json'),
  ) as Map<String, dynamic>;
  await repo.seedDemo(
    id: id,
    title: title,
    sourceNote: note,
    manifest: m,
    model: bundledModel,
    thumbs: {for (final t in m['thumbs'] as List) '$t'},
    thumbDir: 'assets/demo/$name',
    cover: 'assets/demo/$name/cover.jpg',
  );
}
