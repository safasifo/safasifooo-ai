import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safasifooo_ai/data/db.dart';
import 'package:safasifooo_ai/data/export.dart';
import 'package:safasifooo_ai/data/journal.dart';
import 'package:safasifooo_ai/data/trip_repository.dart';
import 'package:safasifooo_ai/domain/clock.dart';
import 'package:safasifooo_ai/domain/geo.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/trip_data.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import 'fixture.dart';

const model = ModelInfo(
  id: 'test',
  family: 'Test detector',
  version: '1',
  sha256: '0',
  licence: 'none',
);

const utc0 = 1700000000000000;

/// A two-segment recording with a pause, late GPS and boxes.
class JournalBuilder {
  int n = 0;
  final b = StringBuffer();
  void add(String k, Map<String, Object?> d) =>
      b.write(JournalCodec.encode(++n, k, d));

  void build({bool end = true, bool closeB = true}) {
    add('tripStart', {'trip': 'T', 'mode': 'video', 'utcUs': utc0});
    add('segStart', {
      'seg': 'A', 'path': 'trips/T/a.mov', 'hostUs': 5000000, 'utcUs': utc0,
      'width': 1920, 'height': 1080, 'ptsValue': 9000, 'timescale': 600, //
    });
    for (var i = -1; i < 5; i++) {
      add('fix', {
        'seg': 'A', 'utcUs': utc0 + i * 1000000, //
        'lat': 25.2, 'lon': 55.27 + i * 1e-4, 'hacc': 5,
        'speed': i == 2 ? -1 : 10, 'course': 90,
      });
    }
    for (var i = 0; i < 12; i++) {
      add('frame', {
        'seg': 'A', 'us': i * 100000, 'dur': 100000, //
        'd': [
          [11, .9, .5, .3, .1, .1],
          [2, .8, .1 + i * .005, .5, .2, .2],
        ],
      });
    }
    add('segEnd', {'seg': 'A', 'durUs': 5000000});
    add('pause', {'seg': 'A', 'us': 5000000});
    add('segStart', {
      'seg': 'B', 'path': 'trips/T/b.mov', 'hostUs': 14000000, 'cont': 1, //
      'utcUs': utc0 + 9000000,
    });
    add('fix', {
      'seg': 'B', 'utcUs': utc0 + 9500000, //
      'lat': 25.2, 'lon': 55.28, 'hacc': 5,
    });
    if (closeB) add('segEnd', {'seg': 'B', 'durUs': 3000000});
    if (end) add('tripEnd', {'utcUs': utc0 + 12000000});
  }

  Uint8List get bytes => Uint8List.fromList(utf8.encode(b.toString()));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase db;
  late TripRepository repo;
  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TripRepository(db);
  });
  tearDown(() => db.close());

  Future<int?> probe(String p) async => p.endsWith('a.mov') ? 5000000 : 3000000;

  group('journal', () {
    test('imports a trip and converts measurement times', () async {
      final j = JournalBuilder()..build();
      expect(await repo.importJournal(j.bytes, probe: probe, model: model), 'T');
      final t = (await repo.loadTrip('T'))!;
      expect(t.summary.state, TripState.ready);
      expect(t.summary.analysis, AnalysisState.partial);
      expect(t.timeline.durationUs, 8000000);
      expect(t.timeline.segments[1].startUs, 5000000);
      // The cached fix from before the first frame is kept but never used.
      expect(t.timeline.fixesOf('A'), hasLength(5));
      expect(await db.select(db.fixes).get(), hasLength(7));
      expect(t.timeline.locateAt(1500000)!.point.lon, closeTo(55.27015, 1e-9));
      expect(t.timeline.locateAt(2000000)!.speedKmh, isNull);
      expect(t.timeline.locateAt(5500000)!.point.lon, 55.28);
      expect(t.tracks, hasLength(2));
      expect(t.events.single.kind, 'pause');
      expect(
        t.observations.where((o) => o.cls == AssetClass.stopSign),
        hasLength(1),
      );
    });

    test('importing twice changes nothing', () async {
      final j = JournalBuilder()..build();
      await repo.importJournal(j.bytes, probe: probe, model: model);
      final before = await db.select(db.detections).get();
      await repo.importJournal(j.bytes, probe: probe, model: model);
      expect(await db.select(db.detections).get(), before);
      expect(await db.select(db.trips).get(), hasLength(1));
    });

    test('torn tail and unreadable last clip keep the earlier segment', () async {
      final j = JournalBuilder()..build(end: false, closeB: false);
      final torn = Uint8List.fromList([
        ...j.bytes,
        ...utf8.encode('deadbeef {"v":1,"n":99,"k":"fi'),
      ]);
      await repo.importJournal(
        torn,
        probe: (p) async => p.endsWith('a.mov') ? 5000000 : null,
        model: model,
      );
      final t = (await repo.loadTrip('T'))!;
      expect(t.summary.state, TripState.recoverable);
      expect(t.timeline.segments.single.id, 'A');
      expect(t.timeline.durationUs, 5000000);
      final cur = await db.select(db.importCursors).getSingle();
      expect(cur.byteOffset, j.bytes.length);
    });

    test('corruption in the middle stops reading there', () {
      final j = JournalBuilder()..build();
      final b = Uint8List.fromList(j.bytes);
      b[b.length ~/ 2] ^= 0xff;
      final r = JournalCodec.decode(b);
      expect(r.problems, hasLength(1));
      expect(r.records.length, lessThan(j.n));
      expect(r.validBytes, lessThan(b.length ~/ 2 + 1));
    });

    test('empty and foreign files are ignored', () async {
      expect(
        await repo.importJournal(Uint8List(0), probe: probe, model: model),
        isNull,
      );
      expect(JournalCodec.decode(utf8.encode('hello\n')).records, isEmpty);
    });
  });

  test('imports a journal written by the Swift recorder', () async {
    // Produced by ios/Runner/Survey/JournalCodec.swift, see tool/swift_check.sh.
    final bytes = File('test/data/swift_journal.jsonl').readAsBytesSync();
    final read = JournalCodec.decode(bytes);
    expect(read.problems, isEmpty);
    expect(read.records.map((r) => r.sequence), [
      for (var i = 1; i <= 27; i++) i,
    ]);
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = TripRepository(db);
    final id = await repo.importJournal(
      bytes,
      probe: (_) async => 10500000,
      model: model,
    );
    final d = (await repo.loadTrip(id!))!;
    expect(d.summary.title, 'Straße "قف" / test\n');
    expect(d.summary.state, TripState.ready);
    expect(d.timeline.durationUs, 10500000);
    expect(d.timeline.locateAt(2500000)!.point.lat, closeTo(25.20025, 1e-9));
    expect(d.observations.single.cls, AssetClass.car);
    expect(d.observations.single.confidence, .91234);
    expect(d.events.single.kind, 'snapshot');
  });

  group('clock', () {
    test('late fixes use measurement time; out of range is rejected', () {
      final m = ClockMap(
        const [ClockAnchor(100, 1000100)],
        firstFrameHostUs: 100,
        durationUs: 5000000,
      );
      expect(m.localFromUtc(1000100), 0);
      expect(m.localFromUtc(1000099), isNull);
      expect(m.localFromUtc(6000100), isNull);
      expect(m.localFromUtc(3500100), 2500000);
    });
    test('a wall-clock jump starts a new calibration', () {
      const s = 1000000;
      final m = ClockMap(
        const [
          ClockAnchor(0, 0),
          ClockAnchor(10 * s, 10 * s),
          ClockAnchor(20 * s, 80 * s),
        ],
        firstFrameHostUs: 0,
        durationUs: 40 * s,
      );
      expect(m.calibrationCount, 2);
      expect(m.localFromUtc(5 * s), 5 * s);
      expect(m.localFromUtc(85 * s), 25 * s);
      expect(m.localFromUtc(40 * s), isNull);
    });
    test('rational times convert once with rounding', () {
      expect(rationalToUs(1001, 30000), 33367);
      expect(rationalToUs(600, 600), 1000000);
    });
  });

  test('correct L1 manually then undo leaves raw fixes unchanged', () async {
    final j = JournalBuilder()..build();
    await repo.importJournal(j.bytes, probe: probe, model: model);
    final fixes = await db.select(db.fixes).get();
    var t = (await repo.loadTrip('T'))!;
    final key = t.observations.firstWhere((o) => o.cls.isStationary).key;
    await repo.addRevision('T', key, point: const GeoPoint(55.2711, 25.2001), source: 'manual');
    await repo.addRevision('T', key, point: const GeoPoint(55.2712, 25.2002), source: 'manual');
    await repo.undoRevision('T', key);
    t = (await repo.loadTrip('T'))!;
    expect(t.observation(key)!.reviewed!.point, const GeoPoint(55.2711, 25.2001));
    final h = await repo.revisionHistory('T', key);
    expect(h.map((r) => r.source), ['manual', 'manual', 'undo']);
    expect(await db.select(db.fixes).get(), fixes);
    expect(t.observation(key)!.location!.point, isNot(t.observation(key)!.reviewed!.point));
  });

  test('re-analysis replaces the run and keeps manual positions', () async {
    final j = JournalBuilder()..build();
    await repo.importJournal(j.bytes, probe: probe, model: model);
    final t = (await repo.loadTrip('T'))!;
    final key = t.observations.firstWhere((o) => o.cls.isStationary).key;
    await repo.addRevision('T', key, point: const GeoPoint(55.2711, 25.2001), source: 'manual');
    await repo.saveAnalysis(
      'T',
      model,
      [
        for (var i = 0; i < 50; i++)
          RawFrame('A', i * 100000, 100000, const [
            [11, .95, .5, .3, .1, .1],
          ]),
      ],
      complete: true,
      checkpointUs: 8000000,
    );
    final n = (await repo.loadTrip('T'))!;
    expect(n.summary.analysis, AnalysisState.complete);
    expect(await db.select(db.analysisRuns).get(), hasLength(1));
    expect(await db.select(db.frames).get(), hasLength(50));
    final o = n.observations.single;
    expect(o.reviewed!.point, const GeoPoint(55.2711, 25.2001));
    expect(o.reviewed!.source, 'rematched');
  });

  test('deletion cascades and queues files', () async {
    final j = JournalBuilder()..build();
    await repo.importJournal(j.bytes, probe: probe, model: model);
    expect(await repo.deleteTrip('T'), ['trips/T/a.mov', 'trips/T/b.mov']);
    expect(await db.select(db.detections).get(), isEmpty);
    expect(await db.select(db.fixes).get(), isEmpty);
    expect(await repo.pendingDeletes(), hasLength(2));
    await repo.confirmDeleted('trips/T/a.mov');
    expect(await repo.pendingDeletes(), ['trips/T/b.mov']);
  });

  test('migration from version 1 keeps data', () async {
    final mem = raw.sqlite3.openInMemory();
    // Version 1 was version 2 without the queue and thumbnail column.
    final v2 = AppDatabase(NativeDatabase.opened(mem, closeUnderlyingOnClose: false));
    final j = JournalBuilder()..build();
    await TripRepository(v2).importJournal(j.bytes, probe: probe, model: model);
    await v2.close();
    mem.execute('DROP TABLE pending_delete');
    mem.execute('ALTER TABLE track DROP COLUMN thumbnail_path');
    mem.userVersion = 1;
    final up = AppDatabase(NativeDatabase.opened(mem));
    final t = (await TripRepository(up).loadTrip('T'))!;
    expect(t.tracks, hasLength(2));
    expect(await up.select(up.pendingDeletes).get(), isEmpty);
    await up.close();
  });

  group('export', () {
    final x = TripExporter(canonicalTrip(), const ObservationFilter(minHits: 1));
    test('route pieces are never joined and isolated fixes stay points', () {
      final f = (jsonDecode(x.routeGeoJson())['features'] as List);
      expect(f.map((e) => e['geometry']['type']), [
        'LineString',
        'LineString',
        'Point',
      ]);
      expect(f.first['geometry']['coordinates'][0], [55.27, 25.2]);
    });
    test('unlocated observation has null geometry', () {
      final f = (jsonDecode(x.observationsGeoJson())['features'] as List);
      expect(f, hasLength(4));
      expect(f.where((e) => e['geometry'] == null).single['id'], 'P1');
      expect(f.first['properties']['location_type'], 'camera_position');
    });
    test('csv neutralises formulas and quotes', () {
      expect(csvField('=1+1', freeText: true), "'=1+1");
      expect(csvField('a,"b"'), '"a,""b"""');
      expect(csvField(-5.2), '-5.2');
    });
    test('gpx has one segment per piece', () {
      expect('<trkseg>'.allMatches(x.gpx()), hasLength(3));
    });
    test('zip round trip verifies and hashes match', () async {
      final z = ZipDecoder().decodeBytes(await x.zip(), verify: true);
      final m = jsonDecode(utf8.decode(z.findFile('manifest.json')!.content));
      expect((m['files'] as Map).keys, contains('summary.pdf'));
      expect(m['counts'], {'observations': 4, 'without_location': 1});
      expect(z.files, hasLength((m['files'] as Map).length + 1));
    });
  });
}
