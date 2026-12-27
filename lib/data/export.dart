import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/geo.dart';
import '../domain/models.dart';
import '../domain/trip_data.dart';

const exportSchemaVersion = '1.0';

String isoUtc(int us) =>
    DateTime.fromMicrosecondsSinceEpoch(us, isUtc: true).toIso8601String();

/// Quotes a CSV field and neutralises spreadsheet formulas in free text.
String csvField(Object? v, {bool freeText = false}) {
  if (v == null) return '';
  var s = v.toString();
  if (freeText && s.isNotEmpty && '=+-@\t\r'.contains(s[0])) s = "'$s";
  return s.contains(RegExp('[",\r\n]')) ? '"${s.replaceAll('"', '""')}"' : s;
}

String _xml(String s) => s
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');

/// Builds every exchange file for one trip from the same filter the screen
/// uses, so the counts always match.
class TripExporter {
  TripExporter(this.trip, this.filter, {this.attribution = ''});
  final TripData trip;
  final ObservationFilter filter;
  final String attribution;

  late final List<Observation> _obs = trip.observations
      .where(filter.accepts)
      .toList();

  static String _json(Object o) => const JsonEncoder.withIndent(' ').convert(o);
  static List<double> _c(GeoPoint p) => [p.lon, p.lat];
  static Map<String, Object?> _feature(
    Object? geometry,
    Map<String, Object?> props, {
    String? id,
  }) => {
    'type': 'Feature',
    'id': ?id,
    'geometry': geometry,
    'properties': props,
  };
  static String _collection(List<Object> f) =>
      _json({'type': 'FeatureCollection', 'features': f});

  /// Lines split at every discontinuity. Isolated fixes remain points.
  String routeGeoJson() => _collection([
    for (final (i, p) in trip.timeline.routePieces.indexed)
      _feature(
        p.fixes.length == 1
            ? {'type': 'Point', 'coordinates': _c(p.fixes.first.point)}
            : {
                'type': 'LineString',
                'coordinates': [for (final f in p.fixes) _c(f.point)],
              },
        {
          'piece': i,
          'segment_id': p.segment.id,
          'start_playback_s':
              (p.segment.startUs + p.fixes.first.localUs) / usPerSecond,
          'end_playback_s':
              (p.segment.startUs + p.fixes.last.localUs) / usPerSecond,
          'location_type': 'camera_position',
        },
      ),
  ]);

  String observationsGeoJson() => _collection([
    for (final o in _obs)
      _feature(
        o.location == null
            ? null
            : {'type': 'Point', 'coordinates': _c(o.location!.point)},
        {
          'observation_id': o.key,
          'track_id': o.detection.trackId,
          'class': o.cls.label,
          'confidence': o.confidence,
          'playback_s': o.playbackUs / usPerSecond,
          'time_utc': _utcAt(o.detection.segmentId, o.detection.localUs),
          'location_type': 'camera_position',
          'location_method': o.location?.method.name,
          'horizontal_accuracy_m': o.location?.haccM,
          'segment_id': o.detection.segmentId,
        },
        id: o.key,
      ),
  ]);

  String reviewedGeoJson() => _collection([
    for (final o in _obs)
      if (o.reviewed?.point != null)
        _feature(
          {'type': 'Point', 'coordinates': _c(o.reviewed!.point!)},
          {
            'observation_id': o.key,
            'revision_id': o.reviewed!.id,
            'class': o.cls.label,
            'label': o.reviewed!.label,
            'source': o.reviewed!.source,
            'reviewed_utc': isoUtc(o.reviewed!.createdUtcUs),
            'location_type': 'manually_reviewed_asset',
          },
          id: o.reviewed!.id,
        ),
  ]);

  String fixesCsv() {
    final b = StringBuffer(
      'segment_id,playback_s,measured_utc,longitude,latitude,'
      'horizontal_accuracy_m,altitude_m,speed_mps,course_deg\r\n',
    );
    for (final s in trip.timeline.segments) {
      for (final f in trip.timeline.fixesOf(s.id)) {
        b.write(
          '${[csvField(s.id, freeText: true), (s.startUs + f.localUs) / usPerSecond, f.utcUs == null ? '' : isoUtc(f.utcUs!), f.point.lon, f.point.lat, f.haccM, csvField(f.altitudeM), csvField(f.speedMps), csvField(f.courseDeg)].join(',')}\r\n',
        );
      }
    }
    return b.toString();
  }

  String observationsCsv() {
    final b = StringBuffer(
      'observation_id,class,confidence,playback_s,time_utc,camera_longitude,'
      'camera_latitude,location_method,reviewed_longitude,reviewed_latitude,'
      'reviewed_label\r\n',
    );
    for (final o in _obs) {
      b.write(
        '${[csvField(o.key, freeText: true), csvField(o.cls.label), o.confidence, o.playbackUs / usPerSecond, _utcAt(o.detection.segmentId, o.detection.localUs) ?? '', csvField(o.location?.point.lon), csvField(o.location?.point.lat), csvField(o.location?.method.name), csvField(o.reviewed?.point?.lon), csvField(o.reviewed?.point?.lat), csvField(o.reviewed?.label, freeText: true)].join(',')}\r\n',
      );
    }
    return b.toString();
  }

  String gpx() {
    final b = StringBuffer(
      '<?xml version="1.0" encoding="UTF-8"?>\n'
      '<gpx version="1.1" creator="Safasifooo AI" '
      'xmlns="http://www.topografix.com/GPX/1/1">\n'
      '<trk><name>${_xml(trip.summary.title)}</name>\n',
    );
    for (final p in trip.timeline.routePieces) {
      b.write('<trkseg>\n');
      for (final f in p.fixes) {
        b.write('<trkpt lat="${f.point.lat}" lon="${f.point.lon}">');
        if (f.altitudeM != null) b.write('<ele>${f.altitudeM}</ele>');
        if (f.utcUs != null) b.write('<time>${isoUtc(f.utcUs!)}</time>');
        b.write('</trkpt>\n');
      }
      b.write('</trkseg>\n');
    }
    b.write('</trk>\n</gpx>\n');
    return b.toString();
  }

  String detectionsJson() => jsonEncode({
    'schema': exportSchemaVersion,
    'model': trip.modelName,
    'box_format': 'normalised top-left x, y, width, height; upright frame',
    'frames': [
      for (final s in trip.timeline.segments)
        for (final f in trip.timeline.framesOf(s.id))
          {
            'segment_id': s.id,
            'local_s': f.localUs / usPerSecond,
            'playback_s': (s.startUs + f.localUs) / usPerSecond,
            'duration_s': f.durationUs / usPerSecond,
            'detections': [
              for (final d in f.detections)
                {
                  'track_id': d.trackId,
                  'class': d.cls.label,
                  'confidence': d.confidence,
                  'box': [d.box.x, d.box.y, d.box.w, d.box.h],
                },
            ],
          },
    ],
  });

  String? _utcAt(String segId, int localUs) {
    final u = trip.timeline.segmentById(segId)?.startedUtcUs;
    return u == null ? null : isoUtc(u + localUs);
  }

  static const fieldDictionary = '''
# Field dictionary

Coordinates are WGS 84, longitude then latitude. Times are UTC, ISO 8601.
Distances are metres and speeds metres per second unless a name says otherwise.

| Field | Meaning |
|---|---|
| playback_s | Seconds on the joined playback clock, excluding pauses |
| local_s | Seconds from the first frame of the segment |
| location_type = camera_position | Where the phone was. Not the position of the object |
| location_type = manually_reviewed_asset | Position placed by a person |
| location_method | measured, interpolated (3 s or less between fixes) or nearby (1 s or less) |
| null geometry | GPS was unavailable at that time |
| confidence | Detector score from 0 to 1. Not a measured probability of correctness. Trees, billboards and buildings come from a second model with a lower scale |
| track_id | One object followed through consecutive frames. Not a unique real-world object |
''';

  Map<String, String> textFiles() => {
    'route.geojson': routeGeoJson(),
    'observations.geojson': observationsGeoJson(),
    'reviewed_assets.geojson': reviewedGeoJson(),
    'observations.csv': observationsCsv(),
    'fixes.csv': fixesCsv(),
    'route.gpx': gpx(),
    'detections.json': detectionsJson(),
    'fields.md': fieldDictionary,
  };

  String manifest(Map<String, List<int>> files) {
    final stats = computeStats(trip, filter);
    return _json({
      'schema': exportSchemaVersion,
      'generator': 'Safasifooo AI',
      'trip': {
        'id': trip.summary.id,
        'title': trip.summary.title,
        'mode': trip.summary.mode.name,
        'sample_data': trip.summary.isDemo,
        'source_note': trip.summary.sourceNote,
        'started_utc': isoUtc(trip.summary.startedUtcUs),
      },
      'segments': [
        for (final s in trip.timeline.segments)
          {
            'id': s.id,
            'start_s': s.startUs / usPerSecond,
            'duration_s': s.durationUs / usPerSecond,
            'started_utc': s.startedUtcUs == null
                ? null
                : isoUtc(s.startedUtcUs!),
          },
      ],
      'model': trip.modelName,
      'filter': filter.toJson(),
      'location_rules': trip.timeline.quality.toJson(),
      'units': 'SI, WGS 84',
      'counts': {
        'observations': stats.observations,
        'without_location': stats.unlocated,
      },
      'coverage': {
        'gps': stats.gpsCoverage,
        'analysis': stats.analysisCoverage,
      },
      'warnings': [
        'Observation points are camera positions, not object positions.',
        if (stats.unlocated > 0)
          '${stats.unlocated} observations have no location.',
        if (trip.summary.isDemo) 'This is sample data.',
        'Original media is not included and nothing here has been anonymised.',
      ],
      'attribution': attribution,
      'files': {
        for (final e in files.entries)
          e.key: {
            'sha256': sha256.convert(e.value).toString(),
            'bytes': e.value.length,
          },
      },
    });
  }

  Future<Uint8List> zip({Uint8List? fontBytes}) async {
    final files = <String, List<int>>{
      for (final e in textFiles().entries) e.key: utf8.encode(e.value),
      'summary.pdf': await pdf(fontBytes: fontBytes),
    };
    files['manifest.json'] = utf8.encode(manifest(files));
    final a = Archive();
    for (final e in files.entries) {
      a.addFile(ArchiveFile.bytes(e.key, Uint8List.fromList(e.value)));
    }
    final bytes = Uint8List.fromList(ZipEncoder().encodeBytes(a));
    // Read the archive back before offering it.
    final check = ZipDecoder().decodeBytes(bytes, verify: true);
    if (check.length != files.length) {
      throw StateError('Export verification failed');
    }
    return bytes;
  }

  Future<Uint8List> pdf({Uint8List? fontBytes}) async {
    final stats = computeStats(trip, filter);
    final font = fontBytes == null
        ? pw.Font.helvetica()
        : pw.Font.ttf(ByteData.sublistView(fontBytes));
    final navy = PdfColor.fromHex('#081420');
    final teal = PdfColor.fromHex('#128F7E');
    final doc = pw.Document(title: trip.summary.title, author: 'Safasifooo AI');
    final b = GeoBounds.of([
      for (final p in trip.timeline.routePieces)
        for (final f in p.fixes) f.point,
    ]);
    pw.Widget metric(String k, String v) => pw.Expanded(
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            v,
            style: pw.TextStyle(font: font, fontSize: 20, color: navy),
          ),
          pw.Text(
            k,
            style: pw.TextStyle(
              font: font,
              fontSize: 9,
              color: PdfColors.grey700,
            ),
          ),
        ],
      ),
    );
    String kmh(double? v) => v == null ? 'Not measured' : '${v.round()} km/h';
    String pct(double v) => '${(v * 100).round()}%';
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(40),
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Safasifooo AI trip summary',
              style: pw.TextStyle(font: font, fontSize: 11, color: teal),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              trip.summary.title,
              style: pw.TextStyle(font: font, fontSize: 24, color: navy),
            ),
            pw.Text(
              '${isoUtc(trip.summary.startedUtcUs).substring(0, 16).replaceAll('T', ' ')} UTC'
              '${trip.summary.isDemo ? ' (sample data)' : ''}',
              style: pw.TextStyle(font: font, fontSize: 10),
            ),
            pw.SizedBox(height: 20),
            pw.Row(
              children: [
                metric(
                  'Distance',
                  '${(stats.distanceM / 1000).toStringAsFixed(2)} km',
                ),
                metric(
                  'Recorded',
                  '${(stats.durationUs / 60000000).toStringAsFixed(1)} min',
                ),
                metric('Average speed', kmh(stats.avgKmh)),
                metric('Highest speed', kmh(stats.maxKmh)),
              ],
            ),
            pw.SizedBox(height: 20),
            if (b != null)
              pw.Container(
                height: 230,
                width: double.infinity,
                color: PdfColor.fromHex('#EEF3F6'),
                child: pw.CustomPaint(
                  painter: (g, size) => _route(g, size, b, teal),
                ),
              ),
            pw.SizedBox(height: 4),
            pw.Text(
              'Recorded route, north up. Gaps in GPS are left open.',
              style: pw.TextStyle(
                font: font,
                fontSize: 9,
                color: PdfColors.grey700,
              ),
            ),
            pw.SizedBox(height: 18),
            for (final e in stats.trackCounts.entries)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 120,
                      child: pw.Text(
                        e.key.plural,
                        style: pw.TextStyle(font: font, fontSize: 11),
                      ),
                    ),
                    pw.Text(
                      '${e.value}',
                      style: pw.TextStyle(font: font, fontSize: 11),
                    ),
                  ],
                ),
              ),
            pw.Spacer(),
            pw.Text(
              'GPS covered ${pct(stats.gpsCoverage)} and object detection '
              '${pct(stats.analysisCoverage)} of the recording. '
              'Counts are tracks seen by the camera at a score of '
              '${filter.minConfidence.toStringAsFixed(2)} or more (trees, billboards '
              'and buildings: ${AssetClass.tree.threshold(filter.minConfidence).toStringAsFixed(2)}), not unique '
              'objects. Points show where the camera was, not where an object '
              'stands. ${stats.unlocated} observations have no location. '
              'Model: ${trip.modelName ?? 'none'}. $attribution',
              style: pw.TextStyle(
                font: font,
                fontSize: 8.5,
                color: PdfColors.grey800,
              ),
            ),
          ],
        ),
      ),
    );
    return doc.save();
  }

  void _route(PdfGraphics g, PdfPoint size, GeoBounds b, PdfColor c) {
    const pad = 16.0;
    final k =
        distanceM(b.center, GeoPoint(b.center.lon + 1e-3, b.center.lat)) /
        distanceM(b.center, GeoPoint(b.center.lon, b.center.lat + 1e-3));
    final w = (b.east - b.west) * k + 1e-9, h = b.north - b.south + 1e-9;
    final sx = (size.x - 2 * pad) / w, sy = (size.y - 2 * pad) / h;
    final s = sx < sy ? sx : sy;
    final ox = (size.x - w * s) / 2, oy = (size.y - h * s) / 2;
    g
      ..setStrokeColor(c)
      ..setLineWidth(2.4);
    for (final p in trip.timeline.routePieces) {
      for (final (i, f) in p.fixes.indexed) {
        final x = ox + (f.point.lon - b.west) * k * s;
        final y = oy + (f.point.lat - b.south) * s;
        i == 0 ? g.moveTo(x, y) : g.lineTo(x, y);
      }
      g.strokePath();
    }
  }
}
