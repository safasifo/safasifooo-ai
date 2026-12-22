// Runs the app's own tracker over raw detector output and writes the demo
// manifest that the app imports.
//
//   dart run tool/build_demo.dart <raw.json> <out.json>
import 'dart:convert';
import 'dart:io';

import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/tracker.dart';

void main(List<String> args) {
  final raw = jsonDecode(File(args[0]).readAsStringSync()) as Map;
  final segs = <Object>[], tracksOut = <Object>[];
  for (final (i, s) in (raw['segments'] as List).indexed) {
    final tracker = ObjectTracker(prefix: 's${i}t');
    final frames = <Object>[];
    for (final f in s['frames'] as List) {
      final us = f[0] as int;
      final dets = <Detection>[
        for (final d in f[2] as List)
          Detection(
            id: '',
            segmentId: s['id'] as String,
            localUs: us,
            cls: AssetClass.fromCoco(d[0] as int)!,
            confidence: (d[1] as num).toDouble(),
            box: BBox(
              (d[2] as num).toDouble(),
              (d[3] as num).toDouble(),
              (d[4] as num).toDouble(),
              (d[5] as num).toDouble(),
            ),
          ),
      ];
      frames.add([
        us,
        f[1],
        [
          for (final d in tracker.update(s['id'] as String, us, dets))
            [
              d.cls.cocoId,
              d.confidence,
              d.box.x,
              d.box.y,
              d.box.w,
              d.box.h,
              d.trackId,
            ],
        ],
      ]);
    }
    for (final t in tracker.finish()) {
      tracksOut.add({
        'id': t.id,
        'segment': t.segmentId,
        'class': t.cls.cocoId,
        'first': t.firstUs,
        'last': t.lastUs,
        'hits': t.hits,
        'repUs': t.representative.localUs,
        'score': t.representative.confidence,
        'box': [
          t.representative.box.x,
          t.representative.box.y,
          t.representative.box.w,
          t.representative.box.h,
        ],
      });
    }
    segs.add({...(s as Map), 'frames': frames});
  }
  File(args[1]).writeAsStringSync(
    jsonEncode({'segments': segs, 'tracks': tracksOut}),
  );
  final by = <String, int>{};
  for (final t in tracksOut.cast<Map>()) {
    if ((t['hits'] as int) < 2 || (t['score'] as num) < .5) continue;
    by.update(
      AssetClass.fromCoco(t['class'] as int)!.label,
      (v) => v + 1,
      ifAbsent: () => 1,
    );
  }
  stdout.writeln('${tracksOut.length} tracks, shown by default: $by');
}
