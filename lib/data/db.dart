// Column checks refer to their own getter; Drift reads them at build time.
// ignore_for_file: recursive_getters
import 'package:drift/drift.dart';

part 'db.g.dart';

@DataClassName('TripRow')
class Trips extends Table {
  @override
  String get tableName => 'trip';
  TextColumn get id => text()();
  TextColumn get mode => text()();
  TextColumn get title => text()();
  IntColumn get startedUtcUs => integer()();
  TextColumn get state => text()();
  TextColumn get analysisState =>
      text().withDefault(const Constant('pending'))();
  IntColumn get durationUs =>
      integer().withDefault(const Constant(0)).check(durationUs.isBiggerOrEqualValue(0))();
  RealColumn get distanceM =>
      real().withDefault(const Constant(0)).check(distanceM.isBiggerOrEqualValue(0))();
  BoolColumn get isDemo => boolean().withDefault(const Constant(false))();
  TextColumn get activeRunId => text().nullable()();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();
  TextColumn get sourceNote => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('SegmentRow')
@TableIndex(name: 'segment_trip', columns: {#tripId})
class Segments extends Table {
  @override
  String get tableName => 'segment';
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  IntColumn get ordinal => integer()();
  IntColumn get continuityId => integer().withDefault(const Constant(0))();
  TextColumn get mediaId => text().nullable()();
  IntColumn get startUs => integer().check(startUs.isBiggerOrEqualValue(0))();
  IntColumn get durationUs =>
      integer().check(durationUs.isBiggerOrEqualValue(0))();
  IntColumn get firstPtsValue => integer().nullable()();
  IntColumn get timescale => integer().nullable()();
  IntColumn get firstHostUs => integer().withDefault(const Constant(0))();
  IntColumn get startedUtcUs => integer().nullable()();
  TextColumn get state => text().withDefault(const Constant('sealed'))();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {tripId, ordinal},
  ];
}

@DataClassName('ClockAnchorRow')
class ClockAnchors extends Table {
  @override
  String get tableName => 'clock_anchor';
  IntColumn get id => integer().autoIncrement()();
  TextColumn get segmentId =>
      text().references(Segments, #id, onDelete: KeyAction.cascade)();
  IntColumn get hostUs => integer()();
  IntColumn get utcUs => integer()();
  IntColumn get calibrationId => integer().withDefault(const Constant(0))();
  IntColumn get uncertaintyUs => integer().withDefault(const Constant(0))();
}

@DataClassName('MediaRow')
class Media extends Table {
  @override
  String get tableName => 'media';
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get kind => text()();
  TextColumn get relativePath => text()();
  IntColumn get captureUtcUs => integer().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();
  IntColumn get rotation => integer().withDefault(const Constant(0))();
  BoolColumn get mirrored => boolean().withDefault(const Constant(false))();
  TextColumn get checksum => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('ready'))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FixRow')
@TableIndex(name: 'fix_segment_time', columns: {#segmentId, #localUs})
class Fixes extends Table {
  @override
  String get tableName => 'fix';
  TextColumn get id => text()();
  TextColumn get segmentId =>
      text().references(Segments, #id, onDelete: KeyAction.cascade)();
  IntColumn get localUs => integer()();
  IntColumn get measuredUtcUs => integer().nullable()();
  RealColumn get lat => real().check(lat.isBetweenValues(-90, 90))();
  RealColumn get lon => real().check(lon.isBetweenValues(-180, 180))();
  RealColumn get haccM => real()();
  RealColumn get altitudeM => real().nullable()();
  RealColumn get speedMps => real().nullable()();
  RealColumn get courseDeg => real().nullable()();
  BoolColumn get valid => boolean().withDefault(const Constant(true))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('ModelRow')
class Models extends Table {
  @override
  String get tableName => 'model';
  TextColumn get id => text()();
  TextColumn get family => text()();
  TextColumn get version => text()();
  TextColumn get sha256 => text()();
  TextColumn get labelsJson => text()();
  TextColumn get preprocessingJson => text()();
  TextColumn get licenceRef => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AnalysisRunRow')
class AnalysisRuns extends Table {
  @override
  String get tableName => 'analysis_run';
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get modelId => text().references(Models, #id)();
  TextColumn get settingsJson => text().withDefault(const Constant('{}'))();
  TextColumn get state => text()();
  IntColumn get checkpointUs => integer().withDefault(const Constant(0))();
  IntColumn get createdUtcUs => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FrameRow')
@TableIndex(name: 'frame_run', columns: {#runId})
class Frames extends Table {
  @override
  String get tableName => 'frame';
  TextColumn get id => text()();
  TextColumn get runId =>
      text().references(AnalysisRuns, #id, onDelete: KeyAction.cascade)();
  TextColumn get segmentId =>
      text().references(Segments, #id, onDelete: KeyAction.cascade)();
  IntColumn get localUs => integer().check(localUs.isBiggerOrEqualValue(0))();
  IntColumn get durationUs => integer()();
  TextColumn get status => text().withDefault(const Constant('analysed'))();
  IntColumn get sourcePts => integer().nullable()();
  @override
  Set<Column> get primaryKey => {id};
  @override
  List<Set<Column>> get uniqueKeys => [
    {runId, segmentId, localUs},
  ];
}

@DataClassName('TrackRow')
@TableIndex(name: 'track_run', columns: {#runId})
class Tracks extends Table {
  @override
  String get tableName => 'track';
  TextColumn get id => text()();
  TextColumn get runId =>
      text().references(AnalysisRuns, #id, onDelete: KeyAction.cascade)();
  TextColumn get segmentId =>
      text().references(Segments, #id, onDelete: KeyAction.cascade)();
  IntColumn get classId => integer()();
  IntColumn get firstUs => integer()();
  IntColumn get lastUs => integer()();
  IntColumn get hits => integer()();
  TextColumn get representativeDetectionId => text().nullable()();
  TextColumn get thumbnailPath => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('DetectionRow')
@TableIndex(name: 'detection_frame', columns: {#frameId})
@TableIndex(name: 'detection_track', columns: {#trackId, #frameId})
class Detections extends Table {
  @override
  String get tableName => 'detection';
  TextColumn get id => text()();
  TextColumn get frameId =>
      text().references(Frames, #id, onDelete: KeyAction.cascade)();
  TextColumn get trackId => text().nullable()();
  IntColumn get classId => integer()();
  RealColumn get confidence =>
      real().check(confidence.isBetweenValues(0, 1))();
  RealColumn get x => real().check(x.isBetweenValues(0, 1))();
  RealColumn get y => real().check(y.isBetweenValues(0, 1))();
  RealColumn get w => real().check(w.isBetweenValues(0, 1))();
  RealColumn get h => real().check(h.isBetweenValues(0, 1))();
  @override
  Set<Column> get primaryKey => {id};
}

/// Observer position derived once per representative detection. The raw fixes
/// it came from stay untouched and are referenced.
@DataClassName('ObservationRow')
@TableIndex(name: 'observation_trip', columns: {#tripId, #detectionId})
class Observations extends Table {
  @override
  String get tableName => 'observation';
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get runId =>
      text().references(AnalysisRuns, #id, onDelete: KeyAction.cascade)();
  TextColumn get detectionId => text()();
  TextColumn get fixAId => text().nullable()();
  TextColumn get fixBId => text().nullable()();
  TextColumn get method => text().nullable()();
  RealColumn get observerLon => real().nullable()();
  RealColumn get observerLat => real().nullable()();
  IntColumn get ageUs => integer().nullable()();
  RealColumn get quality => real().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AssetRevisionRow')
@TableIndex(name: 'revision_trip', columns: {#tripId, #observationKey})
class AssetRevisions extends Table {
  @override
  String get tableName => 'asset_revision';
  TextColumn get id => text()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get observationKey => text()();
  TextColumn get previousRevisionId => text().nullable()();
  TextColumn get label => text().nullable()();
  RealColumn get lon => real().nullable()();
  RealColumn get lat => real().nullable()();
  TextColumn get source => text()();
  TextColumn get note => text().nullable()();
  IntColumn get createdUtcUs => integer()();

  /// Insertion order, so that same-millisecond edits keep their sequence.
  IntColumn get seq => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('EventRow')
class Events extends Table {
  @override
  String get tableName => 'event';
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tripId =>
      text().references(Trips, #id, onDelete: KeyAction.cascade)();
  TextColumn get segmentId => text().nullable()();
  IntColumn get sequence => integer()();
  TextColumn get kind => text()();
  IntColumn get localUs => integer().withDefault(const Constant(0))();
  TextColumn get detailsJson => text().withDefault(const Constant('{}'))();
  @override
  List<Set<Column>> get uniqueKeys => [
    {tripId, sequence},
  ];
}

@DataClassName('ImportCursorRow')
class ImportCursors extends Table {
  @override
  String get tableName => 'import_cursor';
  TextColumn get journalId => text()();
  IntColumn get lastCommittedSequence => integer()();
  IntColumn get byteOffset => integer()();
  @override
  Set<Column> get primaryKey => {journalId};
}

/// Files whose rows are gone but which may still be on disk.
@DataClassName('PendingDeleteRow')
class PendingDeletes extends Table {
  @override
  String get tableName => 'pending_delete';
  TextColumn get relativePath => text()();
  @override
  Set<Column> get primaryKey => {relativePath};
}

@DataClassName('PreferenceRow')
class Preferences extends Table {
  @override
  String get tableName => 'preference';
  TextColumn get key => text()();
  TextColumn get value => text()();
  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(
  tables: [
    Trips,
    Segments,
    ClockAnchors,
    Media,
    Fixes,
    Models,
    AnalysisRuns,
    Frames,
    Tracks,
    Detections,
    Observations,
    AssetRevisions,
    Events,
    ImportCursors,
    PendingDeletes,
    Preferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  /// 1: first schema. 2: pending_delete queue and track thumbnails.
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      await transaction(() async {
        if (from < 2) {
          await m.createTable(pendingDeletes);
          await m.addColumn(tracks, tracks.thumbnailPath);
        }
      });
    },
    beforeOpen: (_) async => customStatement('PRAGMA foreign_keys = ON'),
  );
}
