import 'dart:convert';

import 'package:safasifooo_ai/domain/geo.dart';
import 'package:safasifooo_ai/domain/models.dart';
import 'package:safasifooo_ai/domain/timeline.dart';
import 'package:safasifooo_ai/domain/trip_data.dart';

/// Canonical input from section 10 of the system design, verbatim.
const canonicalJson = '''
{
  "segments": [
    {"id":"A","hostStart":100,"start":0,"duration":6,
     "fixes":[[0,55.2700,25.2000,10],[1,55.2701,25.2000,10],[2,55.2702,25.2000,12],[3,55.2703,25.2000,12],[4,55.2704,25.2000,10],[5,55.2705,25.2000,10]]},
    {"id":"B","hostStart":110,"start":6,"duration":6,
     "fixes":[[0,55.2705,25.2000,10],[1,55.2704,25.2000,10],[5,55.2700,25.2000,10]]}
  ],
  "events": [
    {"segment":"A","local":1.5,"track":"L1","label":"traffic light","score":0.96},
    {"segment":"A","local":4,"track":"C1","label":"car","score":0.92},
    {"segment":"B","local":1,"track":"S1","label":"stop sign","score":0.98},
    {"segment":"B","local":3,"track":"P1","label":"person","score":0.89}
  ]
}''';

const _labels = {
  'traffic light': AssetClass.trafficLight,
  'car': AssetClass.car,
  'stop sign': AssetClass.stopSign,
  'person': AssetClass.person,
};

TripData canonicalTrip() {
  final j = jsonDecode(canonicalJson) as Map<String, dynamic>;
  final segs = <Segment>[], fixes = <Fix>[], frames = <AnalysedFrame>[];
  for (final (i, s) in (j['segments'] as List).indexed) {
    segs.add(
      Segment(
        id: s['id'] as String,
        ordinal: i,
        startUs: secondsToUs(s['start'] as num),
        durationUs: secondsToUs(s['duration'] as num),
        firstHostUs: secondsToUs(s['hostStart'] as num),
      ),
    );
    for (final (k, f) in (s['fixes'] as List).indexed) {
      fixes.add(
        Fix(
          id: '${s['id']}$k',
          segmentId: s['id'] as String,
          localUs: secondsToUs(f[0] as num),
          point: GeoPoint((f[1] as num).toDouble(), (f[2] as num).toDouble()),
          speedMps: (f[3] as num).toDouble(),
          haccM: 5,
        ),
      );
    }
  }
  final tracks = <Track>[];
  for (final e in j['events'] as List) {
    final us = secondsToUs(e['local'] as num);
    final d = Detection(
      id: 'd-${e['track']}',
      segmentId: e['segment'] as String,
      localUs: us,
      cls: _labels[e['label']]!,
      confidence: (e['score'] as num).toDouble(),
      box: const BBox(.4, .4, .2, .2),
      trackId: e['track'] as String,
    );
    frames.add(
      AnalysedFrame(
        id: 'f-${e['track']}',
        segmentId: d.segmentId,
        localUs: us,
        durationUs: 33333,
        detections: [d],
      ),
    );
    tracks.add(
      Track(
        id: d.trackId!,
        cls: d.cls,
        segmentId: d.segmentId,
        firstUs: us,
        lastUs: us,
        representative: d,
        hits: 1,
      ),
    );
  }
  final t = TripTimeline(segments: segs, fixes: fixes, frames: frames);
  return TripData(
    summary: TripSummary(
      id: 'fixture',
      title: 'Synthetic fixture',
      mode: TripMode.video,
      startedUtcUs: 0,
      durationUs: t.durationUs,
      distanceM: t.connectedDistanceM,
      isDemo: true,
      state: TripState.ready,
      analysis: AnalysisState.complete,
    ),
    timeline: t,
    tracks: tracks,
    observations: buildObservations(t, tracks),
  );
}
