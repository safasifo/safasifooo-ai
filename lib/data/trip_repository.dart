import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/clock.dart';
import '../domain/geo.dart';
import '../domain/models.dart';
import '../domain/timeline.dart';
import '../domain/tracker.dart';
import '../domain/trip_data.dart';
import 'db.dart';
import 'journal.dart';

/// Duration of a finished media file, or null if it cannot be decoded.
typedef MediaProbe = Future<int?> Function(String relativePath);

class ModelInfo {
  const ModelInfo({
    required this.id,
    required this.family,
    required this.version,
    required this.sha256,
    required this.licence,
    this.preprocessing = const {},
  });
  final String id, family, version, sha256, licence;
  final Map<String, Object?> preprocessing;
}

/// Raw detector output for one analysed frame.
class RawFrame {
  const RawFrame(this.segmentId, this.localUs, this.durationUs, this.detections);
  final String segmentId;
  final int localUs;
  final int durationUs;

  /// `[cocoId, confidence, x, y, w, h]`
  final List<List<num>> detections;
}

/// The only writer to the database.
class TripRepository {
  TripRepository(this.db, {this.quality = const QualityConfig()});
  final AppDatabase db;
  final QualityConfig quality;
  static const _uuid = Uuid();

  // ---- reading -----------------------------------------------------------

  Stream<List<TripSummary>> watchTrips({required bool demo}) =>
      (db.select(db.trips)
            ..where((t) => t.isDemo.equals(demo))
            ..orderBy([(t) => OrderingTerm.desc(t.startedUtcUs)]))
          .watch()
          .asyncMap((rows) => Future.wait(rows.map(_summary)));

  Future<TripSummary> _summary(TripRow r) async {
    final segs = await (db.select(
      db.segments,
    )..where((s) => s.tripId.equals(r.id))).get();
    var checkpoint = 0;
    if (r.activeRunId != null) {
      final run = await (db.select(
        db.analysisRuns,
      )..where((a) => a.id.equals(r.activeRunId!))).getSingleOrNull();
      checkpoint = run?.checkpointUs ?? 0;
    }
    return TripSummary(
      id: r.id,
      title: r.title,
      mode: TripMode.values.byName(r.mode),
      startedUtcUs: r.startedUtcUs,
      durationUs: r.durationUs,
      distanceM: r.distanceM,
      isDemo: r.isDemo,
      state: TripState.values.byName(r.state),
      analysis: AnalysisState.values.byName(r.analysisState),
      analysisCheckpointUs: checkpoint,
      gapCount: segs.isEmpty ? 0 : segs.length - 1,
      thumbnailPath: r.thumbnailPath,
      sourceNote: r.sourceNote,
    );
  }

  Future<TripData?> loadTrip(String id) async {
    final trip = await (db.select(
      db.trips,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (trip == null) return null;
    final segRows =
        await (db.select(db.segments)
              ..where((s) => s.tripId.equals(id) & s.durationUs.isBiggerThanValue(0))
              ..orderBy([(s) => OrderingTerm.asc(s.ordinal)]))
            .get();
    final media = {
      for (final m in await (db.select(
        db.media,
      )..where((m) => m.tripId.equals(id))).get())
        m.id: m,
    };
    final segments = [
      for (final s in segRows)
        Segment(
          id: s.id,
          ordinal: s.ordinal,
          startUs: s.startUs,
          durationUs: s.durationUs,
          firstHostUs: s.firstHostUs,
          startedUtcUs: s.startedUtcUs,
          continuityId: s.continuityId,
          mediaPath: media[s.mediaId]?.relativePath,
          width: media[s.mediaId]?.width,
          height: media[s.mediaId]?.height,
        ),
    ];
    final ids = [for (final s in segments) s.id];
    final fixes = [
      for (final f in await (db.select(
        db.fixes,
      )..where((f) => f.segmentId.isIn(ids))).get())
        _fix(f),
    ];
    final runId = trip.activeRunId;
    var frames = <AnalysedFrame>[];
    var tracks = <Track>[];
    final thumbs = <String, String>{};
    String? model;
    if (runId != null) {
      final run = await (db.select(
        db.analysisRuns,
      )..where((a) => a.id.equals(runId))).getSingle();
      final m = await (db.select(
        db.models,
      )..where((x) => x.id.equals(run.modelId))).getSingle();
      model = '${m.family} ${m.version}';
      (frames, tracks) = await _loadRun(runId, thumbs);
    }
    final timeline = TripTimeline(
      segments: segments,
      fixes: fixes,
      frames: frames,
      quality: quality,
    );
    final events =
        await (db.select(db.events)
              ..where((e) => e.tripId.equals(id))
              ..orderBy([(e) => OrderingTerm.asc(e.sequence)]))
            .get();
    return TripData(
      summary: await _summary(trip),
      timeline: timeline,
      tracks: tracks,
      modelName: model,
      observations: buildObservations(
        timeline,
        tracks,
        reviewed: await latestRevisions(id),
        thumbnails: thumbs,
      ),
      events: [
        for (final e in events)
          TripEvent(
            segmentId: e.segmentId,
            kind: e.kind,
            localUs: e.localUs,
            details: (jsonDecode(e.detailsJson) as Map).cast(),
          ),
      ],
    );
  }

  static Fix _fix(FixRow f) => Fix(
    id: f.id,
    segmentId: f.segmentId,
    localUs: f.localUs,
    utcUs: f.measuredUtcUs,
    point: GeoPoint(f.lon, f.lat),
    haccM: f.haccM,
    altitudeM: f.altitudeM,
    speedMps: f.speedMps,
    courseDeg: f.courseDeg,
    valid: f.valid,
  );

  Future<(List<AnalysedFrame>, List<Track>)> _loadRun(
    String runId,
    Map<String, String> thumbs,
  ) async {
    final frameRows = await (db.select(
      db.frames,
    )..where((f) => f.runId.equals(runId))).get();
    final q = db.select(db.detections).join([
      innerJoin(
        db.frames,
        db.frames.id.equalsExp(db.detections.frameId),
        useColumns: false,
      ),
    ])..where(db.frames.runId.equals(runId));
    final byFrame = <String, List<DetectionRow>>{};
    for (final r in await q.get()) {
      final d = r.readTable(db.detections);
      (byFrame[d.frameId] ??= []).add(d);
    }
    Detection det(DetectionRow d, FrameRow f) => Detection(
      id: d.id,
      segmentId: f.segmentId,
      localUs: f.localUs,
      cls: AssetClass.fromCoco(d.classId)!,
      confidence: d.confidence,
      box: BBox(d.x, d.y, d.w, d.h),
      trackId: d.trackId,
    );
    final byId = <String, Detection>{};
    final frames = <AnalysedFrame>[];
    for (final f in frameRows) {
      final l = [
        for (final d in byFrame[f.id] ?? const <DetectionRow>[])
          if (AssetClass.fromCoco(d.classId) != null) det(d, f),
      ];
      for (final d in l) {
        byId[d.id] = d;
      }
      frames.add(
        AnalysedFrame(
          id: f.id,
          segmentId: f.segmentId,
          localUs: f.localUs,
          durationUs: f.durationUs,
          detections: l,
        ),
      );
    }
    final tracks = <Track>[];
    for (final t in await (db.select(
      db.tracks,
    )..where((t) => t.runId.equals(runId))).get()) {
      final rep = byId[t.representativeDetectionId];
      final cls = AssetClass.fromCoco(t.classId);
      if (rep == null || cls == null) continue;
      if (t.thumbnailPath != null) thumbs[t.id] = t.thumbnailPath!;
      tracks.add(
        Track(
          id: t.id,
          cls: cls,
          segmentId: t.segmentId,
          firstUs: t.firstUs,
          lastUs: t.lastUs,
          representative: rep,
          hits: t.hits,
        ),
      );
    }
    return (frames, tracks);
  }

  // ---- manual positions --------------------------------------------------

  Future<Map<String, AssetRevision>> latestRevisions(String tripId) async {
    final rows =
        await (db.select(db.assetRevisions)
              ..where((r) => r.tripId.equals(tripId))
              ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
            .get();
    return {for (final r in rows) r.observationKey: _revision(r)};
  }

  Future<List<AssetRevision>> revisionHistory(String tripId, String key) async {
    final rows =
        await (db.select(db.assetRevisions)
              ..where(
                (r) => r.tripId.equals(tripId) & r.observationKey.equals(key),
              )
              ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
            .get();
    return rows.map(_revision).toList();
  }

  static AssetRevision _revision(AssetRevisionRow r) => AssetRevision(
    id: r.id,
    observationKey: r.observationKey,
    previousId: r.previousRevisionId,
    point: r.lon == null ? null : GeoPoint(r.lon!, r.lat!),
    label: r.label,
    note: r.note,
    source: r.source,
    createdUtcUs: r.createdUtcUs,
  );

  Future<AssetRevision> addRevision(
    String tripId,
    String key, {
    required GeoPoint? point,
    required String source,
    String? label,
    String? note,
  }) => db.transaction(() async {
    final prev = (await latestRevisions(tripId))[key];
    final maxSeq = db.assetRevisions.seq.max();
    final seq =
        await (db.selectOnly(db.assetRevisions)..addColumns([maxSeq]))
            .map((r) => r.read(maxSeq))
            .getSingle();
    final row = AssetRevisionRow(
      id: _uuid.v4(),
      tripId: tripId,
      observationKey: key,
      previousRevisionId: prev?.id,
      label: label,
      lon: point?.lon,
      lat: point?.lat,
      source: source,
      note: note,
      createdUtcUs: DateTime.now().toUtc().microsecondsSinceEpoch,
      seq: (seq ?? 0) + 1,
    );
    await db.into(db.assetRevisions).insert(row);
    return _revision(row);
  });

  /// Restores the value before the latest edit. The undo is itself recorded.
  Future<AssetRevision?> undoRevision(String tripId, String key) async {
    final h = await revisionHistory(tripId, key);
    if (h.isEmpty) return null;
    final byId = {for (final r in h) r.id: r};
    final before = byId[h.last.previousId];
    return addRevision(
      tripId,
      key,
      point: before?.point,
      label: before?.label,
      source: 'undo',
    );
  }

  // ---- trip management ---------------------------------------------------

  Future<void> rename(String id, String title) =>
      (db.update(db.trips)..where((t) => t.id.equals(id))).write(
        TripsCompanion(title: Value(title)),
      );

  /// Removes rows first and queues files, so an interrupted deletion can be
  /// finished later. Returns the paths that should now be removed.
  Future<List<String>> deleteTrip(String id) => db.transaction(() async {
    final paths = <String>{};
    for (final m in await (db.select(
      db.media,
    )..where((m) => m.tripId.equals(id))).get()) {
      paths.add(m.relativePath);
    }
    final runs = await (db.select(
      db.analysisRuns,
    )..where((r) => r.tripId.equals(id))).get();
    for (final r in runs) {
      for (final t in await (db.select(
        db.tracks,
      )..where((t) => t.runId.equals(r.id))).get()) {
        if (t.thumbnailPath != null) paths.add(t.thumbnailPath!);
      }
    }
    paths.removeWhere((p) => p.startsWith('assets/'));
    for (final p in paths) {
      await db
          .into(db.pendingDeletes)
          .insertOnConflictUpdate(PendingDeleteRow(relativePath: p));
    }
    await (db.delete(db.trips)..where((t) => t.id.equals(id))).go();
    return paths.toList();
  });

  Future<List<String>> pendingDeletes() async => [
    for (final r in await db.select(db.pendingDeletes).get()) r.relativePath,
  ];
  Future<void> confirmDeleted(String path) => (db.delete(
    db.pendingDeletes,
  )..where((p) => p.relativePath.equals(path))).go();

  Future<void> deleteAllPersonal() async {
    final rows = await (db.select(
      db.trips,
    )..where((t) => t.isDemo.equals(false))).get();
    for (final r in rows) {
      await deleteTrip(r.id);
    }
  }

  // ---- preferences -------------------------------------------------------

  Future<Map<String, String>> preferences() async => {
    for (final p in await db.select(db.preferences).get()) p.key: p.value,
  };
  Future<void> setPreference(String k, String v) => db
      .into(db.preferences)
      .insertOnConflictUpdate(PreferenceRow(key: k, value: v));

  // ---- demo --------------------------------------------------------------

  /// Imports a bundled sample once. [thumbs] maps track ID to an asset path.
  Future<void> seedDemo({
    required String id,
    required String title,
    required String sourceNote,
    required Map<String, dynamic> manifest,
    required ModelInfo model,
    required Set<String> thumbs,
    required String thumbDir,
    String? cover,
  }) async {
    final existing = await (db.select(
      db.trips,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (existing != null) return;
    final runId = '$id-run';
    final segs = (manifest['segments'] as List).cast<Map<String, dynamic>>();
    await db.transaction(() async {
      await _upsertModel(model);
      await db
          .into(db.trips)
          .insert(
            TripsCompanion.insert(
              id: id,
              mode: TripMode.video.name,
              title: title,
              startedUtcUs: segs.first['utc'] as int,
              state: TripState.ready.name,
              analysisState: Value(AnalysisState.complete.name),
              isDemo: const Value(true),
              settingsJson: Value(jsonEncode(quality.toJson())),
              sourceNote: Value(sourceNote),
              thumbnailPath: Value(cover),
            ),
          );
      var start = 0;
      final firstUtc = segs.first['utc'] as int;
      final segments = <SegmentsCompanion>[];
      final fixes = <FixesCompanion>[];
      final media = <MediaCompanion>[];
      final frames = <FramesCompanion>[];
      final dets = <DetectionsCompanion>[];
      final detAt = <String, String>{};
      for (final (i, s) in segs.indexed) {
        final sid = s['id'] as String;
        final dur = s['durationUs'] as int;
        media.add(
          MediaCompanion.insert(
            id: '$sid-media',
            tripId: id,
            kind: 'video',
            relativePath: s['media'] as String,
            captureUtcUs: Value(s['utc'] as int),
            width: Value(s['width'] as int),
            height: Value(s['height'] as int),
          ),
        );
        segments.add(
          SegmentsCompanion.insert(
            id: sid,
            tripId: id,
            ordinal: i,
            continuityId: Value(i),
            mediaId: Value('$sid-media'),
            startUs: start,
            durationUs: dur,
            firstHostUs: Value((s['utc'] as int) - firstUtc),
            startedUtcUs: Value(s['utc'] as int),
          ),
        );
        start += dur;
        for (final (k, f) in (s['fixes'] as List).indexed) {
          fixes.add(
            FixesCompanion.insert(
              id: '$sid-f$k',
              segmentId: sid,
              localUs: f[0] as int,
              measuredUtcUs: Value((s['utc'] as int) + (f[0] as int)),
              lon: (f[1] as num).toDouble(),
              lat: (f[2] as num).toDouble(),
              haccM: (s['haccM'] as num? ?? 5).toDouble(),
              altitudeM: Value((f[3] as num?)?.toDouble()),
              speedMps: Value((f[4] as num?)?.toDouble()),
              courseDeg: Value((f[5] as num?)?.toDouble()),
            ),
          );
        }
        for (final (k, f) in (s['frames'] as List).indexed) {
          final fid = '$sid-$k';
          frames.add(
            FramesCompanion.insert(
              id: fid,
              runId: runId,
              segmentId: sid,
              localUs: f[0] as int,
              durationUs: f[1] as int,
            ),
          );
          for (final (n, d) in (f[2] as List).indexed) {
            final tid = '$id-${d[6]}';
            detAt['$tid@${f[0]}'] = '$fid-$n';
            dets.add(_det('$fid-$n', fid, tid, d as List));
          }
        }
      }
      await db.batch((b) {
        b.insertAll(db.media, media);
        b.insertAll(db.segments, segments);
        b.insertAll(db.fixes, fixes);
        b.insert(
          db.analysisRuns,
          AnalysisRunsCompanion.insert(
            id: runId,
            tripId: id,
            modelId: model.id,
            state: AnalysisState.complete.name,
            checkpointUs: Value(start),
            createdUtcUs: firstUtc,
          ),
        );
        b.insertAll(db.frames, frames);
        b.insertAll(db.detections, dets);
        for (final t in (manifest['tracks'] as List).cast<Map>()) {
          final tid = '$id-${t['id']}';
          b.insert(
            db.tracks,
            TracksCompanion.insert(
              id: tid,
              runId: runId,
              segmentId: t['segment'] as String,
              classId: t['class'] as int,
              firstUs: t['first'] as int,
              lastUs: t['last'] as int,
              hits: t['hits'] as int,
              representativeDetectionId: Value(detAt['$tid@${t['repUs']}']),
              thumbnailPath: Value(
                thumbs.contains(t['id']) ? '$thumbDir/${t['id']}.jpg' : null,
              ),
            ),
          );
        }
      });
      await _finishTrip(id, runId);
    });
  }

  static DetectionsCompanion _det(
    String id,
    String frameId,
    String? trackId,
    List<Object?> d,
  ) {
    double c(int i) => (d[i]! as num).toDouble().clamp(0.0, 1.0);
    return DetectionsCompanion.insert(
      id: id,
      frameId: frameId,
      trackId: Value(trackId),
      classId: d[0]! as int,
      confidence: c(1),
      x: c(2),
      y: c(3),
      w: c(4),
      h: c(5),
    );
  }

  Future<void> _upsertModel(ModelInfo m) => db
      .into(db.models)
      .insertOnConflictUpdate(
        ModelsCompanion.insert(
          id: m.id,
          family: m.family,
          version: m.version,
          sha256: m.sha256,
          labelsJson: jsonEncode({
            for (final c in AssetClass.values) '${c.cocoId}': c.label,
          }),
          preprocessingJson: jsonEncode(m.preprocessing),
          licenceRef: m.licence,
        ),
      );

  /// Derives distance and observations, then makes [runId] the active run.
  Future<void> _finishTrip(String tripId, String? runId) async {
    if (runId != null) {
      await (db.update(db.trips)..where((t) => t.id.equals(tripId))).write(
        TripsCompanion(activeRunId: Value(runId)),
      );
    }
    final d = (await loadTrip(tripId))!;
    await (db.delete(
      db.observations,
    )..where((o) => o.tripId.equals(tripId))).go();
    if (runId != null) {
      await db.batch((b) {
        for (final o in d.observations) {
          b.insert(
            db.observations,
            ObservationsCompanion.insert(
              id: '$runId:${o.key}',
              tripId: tripId,
              runId: runId,
              detectionId: o.detection.id,
              fixAId: Value(o.location?.fixA?.id),
              fixBId: Value(o.location?.fixB?.id),
              method: Value(o.location?.method.name),
              observerLon: Value(o.location?.point.lon),
              observerLat: Value(o.location?.point.lat),
              ageUs: Value(o.location?.ageUs),
              quality: Value(o.location?.haccM),
            ),
          );
        }
      });
    }
    await (db.update(db.trips)..where((t) => t.id.equals(tripId))).write(
      TripsCompanion(
        durationUs: Value(d.timeline.durationUs),
        distanceM: Value(d.timeline.connectedDistanceM),
      ),
    );
  }

  // ---- journal import ----------------------------------------------------

  /// Rebuilds a trip from its capture journal in one transaction. Running it
  /// twice, or after a crash part-way through, gives the same rows.
  Future<String?> importJournal(
    Uint8List bytes, {
    required MediaProbe probe,
    required ModelInfo model,
  }) async {
    final read = JournalCodec.decode(bytes);
    final recs = read.records;
    if (recs.isEmpty || recs.first.kind != 'tripStart') return null;
    final head = recs.first.data;
    final tripId = head['trip']! as String;
    final mode = TripMode.values.byName(head['mode']! as String);

    final cursor = await (db.select(
      db.importCursors,
    )..where((c) => c.journalId.equals(tripId))).getSingleOrNull();
    if (cursor != null && cursor.lastCommittedSequence >= recs.last.sequence) {
      return tripId;
    }

    // Media is checked before the transaction: decoding files is slow.
    final starts = <String, Map<String, Object?>>{};
    final durations = <String, int>{};
    for (final r in recs) {
      if (r.kind == 'segStart') starts[r.data['seg']! as String] = r.data;
      if (r.kind == 'segEnd') {
        durations[r.data['seg']! as String] = r.data['durUs']! as int;
      }
    }
    final clean = recs.any((r) => r.kind == 'tripEnd');
    var lost = 0;
    for (final e in starts.entries) {
      final path = e.value['path'] as String?;
      if (path != null) {
        final actual = await probe(path);
        if (actual == null) {
          durations[e.key] = 0;
          lost++;
        } else {
          durations[e.key] = actual;
        }
      } else if (!durations.containsKey(e.key)) {
        // GPS-only segment without an end: covered up to its last fix.
        durations[e.key] = _lastFixUs(recs, e.key, e.value);
      }
    }

    await db.transaction(() async {
      final old = await (db.select(
        db.trips,
      )..where((t) => t.id.equals(tripId))).getSingleOrNull();
      if (old != null) {
        await (db.delete(db.trips)..where((t) => t.id.equals(tripId))).go();
      }
      await _upsertModel(model);
      final started = head['utcUs']! as int;
      await db
          .into(db.trips)
          .insert(
            TripsCompanion.insert(
              id: tripId,
              mode: mode.name,
              title: old?.title ?? (head['title'] as String?) ?? mode.label,
              startedUtcUs: started,
              state: (clean && lost == 0 ? TripState.ready : TripState.recoverable)
                  .name,
              analysisState: Value(
                (mode == TripMode.gps
                        ? AnalysisState.notApplicable
                        : AnalysisState.pending)
                    .name,
              ),
              settingsJson: Value(jsonEncode(quality.toJson())),
            ),
          );

      final maps = <String, ClockMap>{};
      var start = 0, ordinal = 0;
      for (final e in starts.entries) {
        final s = e.value;
        final dur = durations[e.key] ?? 0;
        final host = s['hostUs']! as int;
        final anchors = [
          for (final r in recs)
            if (r.kind == 'anchor' && r.data['seg'] == e.key)
              ClockAnchor(r.data['hostUs']! as int, r.data['utcUs']! as int),
          ClockAnchor(host, s['utcUs']! as int),
        ];
        maps[e.key] = ClockMap(
          anchors,
          firstFrameHostUs: host,
          durationUs: dur,
        );
        final path = s['path'] as String?;
        final mid = path == null ? null : '${e.key}-media';
        if (mid != null) {
          await db
              .into(db.media)
              .insert(
                MediaCompanion.insert(
                  id: mid,
                  tripId: tripId,
                  kind: mode == TripMode.photo ? 'photo' : 'video',
                  relativePath: path!,
                  captureUtcUs: Value(s['utcUs'] as int?),
                  width: Value(s['width'] as int?),
                  height: Value(s['height'] as int?),
                  rotation: Value(s['rotation'] as int? ?? 0),
                  status: Value(dur > 0 ? 'ready' : 'unreadable'),
                ),
              );
        }
        await db
            .into(db.segments)
            .insert(
              SegmentsCompanion.insert(
                id: e.key,
                tripId: tripId,
                ordinal: ordinal++,
                continuityId: Value(s['cont'] as int? ?? 0),
                mediaId: Value(mid),
                startUs: start,
                durationUs: dur,
                firstPtsValue: Value(s['ptsValue'] as int?),
                timescale: Value(s['timescale'] as int?),
                firstHostUs: Value(host),
                startedUtcUs: Value(s['utcUs'] as int?),
                state: Value(dur > 0 ? 'sealed' : 'unreadable'),
              ),
            );
        await db.batch((b) {
          for (final a in anchors) {
            b.insert(
              db.clockAnchors,
              ClockAnchorsCompanion.insert(
                segmentId: e.key,
                hostUs: a.hostUs,
                utcUs: a.utcUs,
              ),
            );
          }
        });
        start += dur;
      }

      await db.batch((b) {
        for (final r in recs) {
          final d = r.data;
          final seg = d['seg'] as String?;
          if (r.kind == 'fix' && seg != null && maps.containsKey(seg)) {
            final utc = d['utcUs']! as int;
            // A photo has a single instant; accept a fix from its own moment.
            final local = mode == TripMode.photo
                ? ((utc - (starts[seg]!['utcUs']! as int)).abs() <=
                          10 * usPerSecond
                      ? 0
                      : null)
                : maps[seg]!.localFromUtc(utc);
            final speed = (d['speed'] as num?)?.toDouble();
            final course = (d['course'] as num?)?.toDouble();
            b.insert(
              db.fixes,
              FixesCompanion.insert(
                id: '$tripId-${r.sequence}',
                segmentId: seg,
                // Out-of-range samples stay as invalid diagnostics.
                localUs: local ?? -1,
                measuredUtcUs: Value(d['utcUs'] as int?),
                lat: (d['lat']! as num).toDouble(),
                lon: (d['lon']! as num).toDouble(),
                haccM: (d['hacc']! as num).toDouble(),
                altitudeM: Value((d['alt'] as num?)?.toDouble()),
                // Core Location reports "unknown" as a negative number.
                speedMps: Value(speed != null && speed >= 0 ? speed : null),
                courseDeg: Value(course != null && course >= 0 ? course : null),
                valid: Value(local != null),
              ),
              mode: InsertMode.insertOrIgnore,
            );
          } else if (const {
            'pause',
            'resume',
            'interrupt',
            'snapshot',
            'waypoint',
            'note',
            'dropped',
            'thermal',
            'placed',
            'timeUnknown',
          }.contains(r.kind)) {
            b.insert(
              db.events,
              EventsCompanion.insert(
                tripId: tripId,
                segmentId: Value(seg),
                sequence: r.sequence,
                kind: r.kind,
                localUs: Value(d['us'] as int? ?? 0),
                detailsJson: Value(jsonEncode(d)),
              ),
              mode: InsertMode.insertOrIgnore,
            );
            if (r.kind == 'snapshot' && d['path'] != null) {
              b.insert(
                db.media,
                MediaCompanion.insert(
                  id: '$tripId-snap-${r.sequence}',
                  tripId: tripId,
                  kind: 'snapshot',
                  relativePath: d['path']! as String,
                ),
                mode: InsertMode.insertOrIgnore,
              );
            }
          }
        }
      });

      final live = [
        for (final r in recs)
          if (r.kind == 'frame' &&
              durations[r.data['seg']] != null &&
              (r.data['us']! as int) < durations[r.data['seg']]!)
            RawFrame(
              r.data['seg']! as String,
              r.data['us']! as int,
              r.data['dur']! as int,
              [for (final d in r.data['d']! as List) (d as List).cast<num>()],
            ),
      ];
      if (live.isNotEmpty) {
        await _writeRun(
          tripId,
          model,
          live,
          complete: mode == TripMode.photo,
          checkpointUs: mode == TripMode.photo ? start : 0,
        );
      } else {
        await _finishTrip(tripId, null);
      }
      await db
          .into(db.importCursors)
          .insertOnConflictUpdate(
            ImportCursorRow(
              journalId: tripId,
              lastCommittedSequence: recs.last.sequence,
              byteOffset: read.validBytes,
            ),
          );
    });
    return tripId;
  }

  static int _lastFixUs(
    List<JournalRecord> recs,
    String seg,
    Map<String, Object?> s,
  ) {
    var last = 0;
    for (final r in recs) {
      if (r.kind != 'fix' || r.data['seg'] != seg) continue;
      final us = (r.data['utcUs']! as int) - (s['utcUs']! as int);
      if (us > last) last = us;
    }
    return last + 1;
  }

  // ---- analysis runs -----------------------------------------------------

  /// Stores a finished or partial post-trip analysis as a new run and then
  /// switches to it atomically. Manual positions follow their object when it
  /// can be matched, and are flagged as rematched.
  Future<void> saveAnalysis(
    String tripId,
    ModelInfo model,
    List<RawFrame> frames, {
    required bool complete,
    required int checkpointUs,
  }) => db.transaction(() async {
    await _upsertModel(model);
    final before = await loadTrip(tripId);
    if (before == null) return;
    final oldRuns = await (db.select(
      db.analysisRuns,
    )..where((r) => r.tripId.equals(tripId))).get();
    await _writeRun(
      tripId,
      model,
      frames,
      complete: complete,
      checkpointUs: checkpointUs,
    );
    final after = (await loadTrip(tripId))!;
    for (final o in before.observations.where((o) => o.reviewed != null)) {
      final m = _rematch(o, after);
      if (m == null) continue;
      await addRevision(
        tripId,
        m.key,
        point: o.reviewed!.point,
        label: o.reviewed!.label,
        source: 'rematched',
        note: 'Carried over from an earlier analysis. Check the match.',
      );
    }
    for (final r in oldRuns) {
      await (db.delete(db.analysisRuns)..where((x) => x.id.equals(r.id))).go();
    }
  });

  static Observation? _rematch(Observation o, TripData next) {
    Observation? best;
    var bestIou = 0.3;
    for (final t in next.tracks) {
      if (t.segmentId != o.detection.segmentId ||
          !t.cls.compatibleWith(o.cls) ||
          o.detection.localUs < t.firstUs - 200000 ||
          o.detection.localUs > t.lastUs + 200000) {
        continue;
      }
      for (final f in next.timeline.framesOf(t.segmentId)) {
        if ((f.localUs - o.detection.localUs).abs() > 200000) continue;
        for (final d in f.detections.where((d) => d.trackId == t.id)) {
          final iou = d.box.iou(o.detection.box);
          if (iou > bestIou) {
            bestIou = iou;
            best = next.observation(t.id);
          }
        }
      }
    }
    return best;
  }

  Future<void> _writeRun(
    String tripId,
    ModelInfo model,
    List<RawFrame> raw, {
    required bool complete,
    required int checkpointUs,
  }) async {
    final runId = _uuid.v4();
    final short = runId.substring(0, 8);
    final tracker = ObjectTracker(prefix: '$short-');
    final order = {
      for (final s in await (db.select(
        db.segments,
      )..where((s) => s.tripId.equals(tripId))).get())
        s.id: s.ordinal,
    };
    final sorted = raw.where((f) => order.containsKey(f.segmentId)).toList()
      ..sort((a, b) {
        final c = order[a.segmentId]!.compareTo(order[b.segmentId]!);
        return c != 0 ? c : a.localUs.compareTo(b.localUs);
      });
    final frames = <FramesCompanion>[], dets = <DetectionsCompanion>[];
    final seen = <(String, int)>{};
    for (final (i, f) in sorted.indexed) {
      if (!seen.add((f.segmentId, f.localUs))) continue;
      final fid = '$short-f$i';
      final input = <Detection>[];
      for (final (n, d) in f.detections.indexed) {
        final cls = AssetClass.fromCoco(d[0].toInt());
        final box = _clipBox(d);
        if (cls == null || box == null) continue;
        input.add(
          Detection(
            id: '$fid-$n',
            segmentId: f.segmentId,
            localUs: f.localUs,
            cls: cls,
            confidence: d[1].toDouble().clamp(0, 1),
            box: box,
          ),
        );
      }
      frames.add(
        FramesCompanion.insert(
          id: fid,
          runId: runId,
          segmentId: f.segmentId,
          localUs: f.localUs,
          durationUs: f.durationUs,
        ),
      );
      for (final d in tracker.update(f.segmentId, f.localUs, input)) {
        dets.add(
          DetectionsCompanion.insert(
            id: d.id,
            frameId: fid,
            trackId: Value(d.trackId),
            classId: d.cls.cocoId,
            confidence: d.confidence,
            x: d.box.x,
            y: d.box.y,
            w: d.box.w,
            h: d.box.h,
          ),
        );
      }
    }
    await db.batch((b) {
      b.insert(
        db.analysisRuns,
        AnalysisRunsCompanion.insert(
          id: runId,
          tripId: tripId,
          modelId: model.id,
          state: (complete ? AnalysisState.complete : AnalysisState.partial).name,
          checkpointUs: Value(checkpointUs),
          createdUtcUs: DateTime.now().toUtc().microsecondsSinceEpoch,
        ),
      );
      b.insertAll(db.frames, frames);
      b.insertAll(db.detections, dets);
      for (final t in tracker.finish()) {
        b.insert(
          db.tracks,
          TracksCompanion.insert(
            id: t.id,
            runId: runId,
            segmentId: t.segmentId,
            classId: t.cls.cocoId,
            firstUs: t.firstUs,
            lastUs: t.lastUs,
            hits: t.hits,
            representativeDetectionId: Value(t.representative.id),
          ),
        );
      }
    });
    await (db.update(db.trips)..where((t) => t.id.equals(tripId))).write(
      TripsCompanion(
        analysisState: Value(
          (complete ? AnalysisState.complete : AnalysisState.partial).name,
        ),
      ),
    );
    await _finishTrip(tripId, runId);
  }

  static BBox? _clipBox(List<num> d) {
    final x = d[2].toDouble().clamp(0.0, 1.0);
    final y = d[3].toDouble().clamp(0.0, 1.0);
    final r = (d[2] + d[4]).toDouble().clamp(0.0, 1.0);
    final b = (d[3] + d[5]).toDouble().clamp(0.0, 1.0);
    return r > x && b > y ? BBox(x, y, r - x, b - y) : null;
  }

  Future<void> setAnalysisState(String tripId, AnalysisState s) =>
      (db.update(db.trips)..where((t) => t.id.equals(tripId))).write(
        TripsCompanion(analysisState: Value(s.name)),
      );

  Future<void> setTrackThumbnail(String trackId, String path) =>
      (db.update(db.tracks)..where((t) => t.id.equals(trackId))).write(
        TracksCompanion(thumbnailPath: Value(path)),
      );

  Future<void> setTripThumbnail(String tripId, String path) =>
      (db.update(db.trips)..where((t) => t.id.equals(tripId))).write(
        TripsCompanion(thumbnailPath: Value(path)),
      );

  /// Places a photo without GPS by hand. The original stays unknown: the
  /// position is stored as a reviewed event with its source.
  Future<void> placePhoto(String tripId, GeoPoint p) async {
    final maxSeq = db.events.sequence.max();
    final q = db.selectOnly(db.events)
      ..addColumns([maxSeq])
      ..where(db.events.tripId.equals(tripId));
    final n = await q.map((r) => r.read(maxSeq)).getSingle();
    await db
        .into(db.events)
        .insert(
          EventsCompanion.insert(
            tripId: tripId,
            sequence: (n ?? 1000000) + 1,
            kind: 'placed',
            detailsJson: Value(
              jsonEncode({'lon': p.lon, 'lat': p.lat, 'source': 'manual'}),
            ),
          ),
        );
  }
}
