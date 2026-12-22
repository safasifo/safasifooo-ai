import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../domain/trip_data.dart';
import '../../widgets/asset_icons.dart';
import '../../widgets/components.dart';
import '../replay/speed_chart.dart';
import '../trips/trip_tile.dart' show pathFor;

/// Totals over several trips. Averages are weighted by covered time.
class CombinedStats {
  CombinedStats(List<TripStats> l) {
    var speedSum = 0.0, speedTime = 0.0, gps = 0.0, analysed = 0.0;
    for (final s in l) {
      durationUs += s.durationUs;
      distanceM += s.distanceM;
      if (s.avgKmh != null) {
        final t = s.durationUs * s.gpsCoverage;
        speedSum += s.avgKmh! * t;
        speedTime += t;
      }
      if (s.maxKmh != null) maxKmh = math.max(maxKmh ?? 0, s.maxKmh!);
      gps += s.gpsCoverage * s.durationUs;
      analysed += s.analysisCoverage * s.durationUs;
      rawBoxes += s.rawBoxes;
      unlocated += s.unlocated;
      s.trackCounts.forEach((k, v) => counts[k] = (counts[k] ?? 0) + v);
      for (var i = 0; i < 10; i++) {
        histogram[i] += s.histogram[i];
      }
    }
    avgKmh = speedTime == 0 ? null : speedSum / speedTime;
    gpsCoverage = durationUs == 0 ? 0 : gps / durationUs;
    analysisCoverage = durationUs == 0 ? 0 : analysed / durationUs;
  }
  int durationUs = 0, rawBoxes = 0, unlocated = 0;
  double distanceM = 0, gpsCoverage = 0, analysisCoverage = 0;
  double? avgKmh, maxKmh;
  final Map<AssetClass, int> counts = {};
  final List<int> histogram = List.filled(10, 0);
  int get objects => counts.values.fold(0, (a, b) => a + b);
}

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});
  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  String? _trip;

  @override
  Widget build(BuildContext context) {
    final demo = ref.watch(activeScopeProvider);
    ref.listen(activeScopeProvider, (_, _) => setState(() => _trip = null));
    final set = ref.watch(settingsProvider);
    return SafeArea(
      bottom: false,
      child: ref
          .watch(scopeProvider(demo))
          .when(
            skipLoadingOnReload: true,
            loading: () => const StateMessage(
              icon: Icons.insights_rounded,
              title: 'Adding up your trips',
              loading: true,
            ),
            error: (_, _) => StateMessage(
              icon: Icons.error_outline_rounded,
              title: 'Trips could not be read',
              action: SecondaryButton(
                label: 'Try again',
                onTap: () => ref.invalidate(scopeProvider),
              ),
            ),
            data: (l) => _body(
              [
                for (final d in l)
                  if (d.summary.mode != TripMode.photo) d,
              ],
              l,
              demo,
              set,
            ),
          ),
    );
  }

  Widget _body(
    List<TripData> trips,
    List<TripData> all,
    bool demo,
    AppSettings set,
  ) {
    final head = <Widget>[
      const Text('Analytics', style: SText.large),
      const SizedBox(height: 14),
      Align(
        alignment: Alignment.centerLeft,
        child: SegmentedPill(
          options: const {false: 'My trips', true: 'Samples'},
          value: demo,
          onChanged: (v) =>
              ref.read(scopeChoiceProvider.notifier).choose(demo: v),
        ),
      ),
      const SizedBox(height: 14),
    ];
    const pad = EdgeInsets.fromLTRB(16, 12, 16, 28);
    if (all.isEmpty) {
      return ListView(
        padding: pad,
        children: [
          ...head,
          const SCard(
            child: StateMessage(
              icon: Icons.insights_rounded,
              title: 'Nothing to add up yet',
              body: 'Record a trip, or look at the samples.',
            ),
          ),
        ],
      );
    }
    final used = _trip == null
        ? all
        : [
            for (final d in all)
              if (d.summary.id == _trip) d,
          ];
    final s = CombinedStats([for (final d in used) computeStats(d, set.filter)]);
    final one = used.length == 1 ? used.first : null;
    String speed(double? v) =>
        v == null ? '–' : '${set.speed(v).round()} ${set.speedLabel}';
    final counts = s.counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return ListView(
      padding: pad,
      children: [
        ...head,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final d in [null, ...all])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SChip(
                    label: d?.summary.title ?? (demo ? 'All samples' : 'All trips'),
                    selected: _trip == d?.summary.id,
                    onTap: () => setState(() => _trip = d?.summary.id),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _Grid([
          ('Distance', set.distance(s.distanceM)),
          ('Recorded', clock(s.durationUs, hours: s.durationUs >= 3600000000)),
          ('Average speed', speed(s.avgKmh)),
          ('Top speed', speed(s.maxKmh)),
        ]),
        const SizedBox(height: 14),
        if (one != null && one.summary.mode != TripMode.photo) ...[
          _SpeedPanel(one, set),
          const SizedBox(height: 14),
        ],
        SCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${s.objects} objects found', style: SText.heading),
              const SizedBox(height: 2),
              Text(
                'Each followed object counts once. The detector drew '
                '${_thousands(s.rawBoxes)} boxes to find them.',
                style: SText.caption,
              ),
              const SizedBox(height: 14),
              if (counts.isEmpty)
                const Text('No detections', style: SText.small),
              for (final e in counts)
                _Bar(
                  icon: e.key.icon,
                  label: e.key.plural,
                  value: e.value,
                  max: counts.first.value,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Confidence', style: SText.heading),
              const SizedBox(height: 2),
              Text(
                'Best score of each object, from '
                '${(set.minConfidence * 100).round()}% up',
                style: SText.caption,
              ),
              const SizedBox(height: 14),
              _Histogram(s.histogram, set.minConfidence),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Coverage', style: SText.heading),
              const SizedBox(height: 14),
              _Coverage('Time with GPS', s.gpsCoverage),
              const SizedBox(height: 12),
              _Coverage('Time analysed for objects', s.analysisCoverage),
              if (s.unlocated > 0) ...[
                const SizedBox(height: 12),
                Text(
                  '${s.unlocated} objects have no position because GPS was '
                  'missing.',
                  style: SText.caption,
                ),
              ],
            ],
          ),
        ),
        if (_trip == null && trips.length > 1) ...[
          const SizedBox(height: 14),
          _Compare(trips, set),
        ],
      ],
    );
  }
}

String _thousands(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+$)'),
  (m) => '${m[1]},',
);

class _Grid extends StatelessWidget {
  const _Grid(this.items);
  final List<(String, String)> items;
  @override
  Widget build(BuildContext context) {
    Widget tile((String, String) e) => Expanded(
      child: SCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(e.$1, style: SText.small),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(e.$2, style: SText.metric),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        for (var i = 0; i < items.length; i += 2)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
            child: Row(
              children: [
                tile(items[i]),
                const SizedBox(width: 12),
                tile(items[i + 1]),
              ],
            ),
          ),
      ],
    );
  }
}

/// Speed over time, or over distance. Selecting a point offers the replay.
class _SpeedPanel extends StatefulWidget {
  const _SpeedPanel(this.d, this.set);
  final TripData d;
  final AppSettings set;
  @override
  State<_SpeedPanel> createState() => _SpeedPanelState();
}

class _SpeedPanelState extends State<_SpeedPanel> {
  int? _at;
  bool _byDistance = false;

  /// Reuses the chart with metres (x 1000) on the horizontal axis.
  ({List<SpeedSample> samples, List<int> times, int total}) _distanceAxis() {
    final src = speedProfile(widget.d.timeline);
    final out = <SpeedSample>[];
    final times = <int>[];
    var mm = 0.0;
    SpeedSample? prev;
    for (final s in src) {
      if (prev?.kmh != null && s.kmh != null) {
        mm +=
            (prev!.kmh! + s.kmh!) /
            2 /
            3.6 *
            (s.playbackUs - prev.playbackUs) /
            1000;
      }
      out.add(SpeedSample(mm.round(), s.kmh));
      times.add(s.playbackUs);
      prev = s;
    }
    return (samples: out, times: times, total: math.max(1, mm.round()));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d, set = widget.set;
    final dist = _byDistance ? _distanceAxis() : null;
    final samples = dist?.samples ?? speedProfile(d.timeline);
    int? cursor = _at;
    if (dist != null && _at != null) {
      final i = dist.times.indexWhere((t) => t >= _at!);
      cursor = dist.samples[i < 0 ? dist.samples.length - 1 : i].playbackUs;
    }
    final here = _at == null ? null : d.timeline.locateAt(_at!)?.speedKmh;
    return SCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: SRadius.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _at == null
                          ? 'Speed'
                          : '${here == null ? 'No GPS' : '${set.speed(here).round()} ${set.speedLabel}'} at ${clock(_at!)}',
                      style: SText.heading,
                    ),
                  ),
                  SegmentedPill(
                    options: const {false: 'Time', true: 'Distance'},
                    value: _byDistance,
                    onChanged: (v) => setState(() => _byDistance = v),
                  ),
                ],
              ),
            ),
            SpeedChart(
              samples: samples,
              durationUs: dist?.total ?? d.timeline.durationUs,
              cursorUs: cursor,
              toUnit: set.speed,
              unit: set.speedLabel,
              height: 120,
              onSeek: (x) => setState(() {
                if (dist == null) {
                  _at = x;
                } else {
                  final i = dist.samples.indexWhere((s) => s.playbackUs >= x);
                  _at = dist.times[i < 0 ? dist.times.length - 1 : i];
                }
              }),
            ),
            if (_at != null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: SecondaryButton(
                  icon: Icons.play_arrow_rounded,
                  label: 'Replay from ${clock(_at!)}',
                  onTap: () => context.push('${pathFor(d.summary)}?t=$_at'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.icon,
    required this.label,
    required this.value,
    required this.max,
  });
  final IconData icon;
  final String label;
  final int value;
  final int max;
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: SColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(label, style: SText.small.copyWith(color: SColors.white))),
                    Text('$value', style: SText.number),
                  ],
                ),
                const SizedBox(height: 5),
                _Track(value / math.max(1, max)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _Track extends StatelessWidget {
  const _Track(this.f);
  final double f;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(4),
    child: SizedBox(
      height: 6,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: SColors.surfaceHigh),
          FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: f.clamp(0.0, 1.0),
            child: const ColoredBox(color: SColors.teal),
          ),
        ],
      ),
    ),
  );
}

class _Coverage extends StatelessWidget {
  const _Coverage(this.label, this.f);
  final String label;
  final double f;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(child: Text(label, style: SText.small)),
          Text('${(f * 100).round()}%', style: SText.number),
        ],
      ),
      const SizedBox(height: 6),
      _Track(f),
    ],
  );
}

class _Histogram extends StatelessWidget {
  const _Histogram(this.counts, this.min);
  final List<int> counts;
  final double min;
  @override
  Widget build(BuildContext context) {
    final from = (min * 10).floor();
    final m = counts.fold(1, math.max);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var i = from; i < 10; i++)
          Expanded(
            child: Semantics(
              label: '${i * 10} to ${i * 10 + 10} percent: ${counts[i]}',
              excludeSemantics: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: Column(
                  children: [
                    Text('${counts[i]}', style: SText.caption),
                    const SizedBox(height: 4),
                    Container(
                      height: 3 + 84 * counts[i] / m,
                      decoration: const BoxDecoration(
                        color: SColors.teal,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${i * 10}%',
                      style: SText.caption,
                      textScaler: MediaQuery.textScalerOf(
                        context,
                      ).clamp(maxScaleFactor: 1.2),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Compare extends StatelessWidget {
  const _Compare(this.trips, this.set);
  final List<TripData> trips;
  final AppSettings set;
  @override
  Widget build(BuildContext context) => SCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Compare trips', style: SText.heading),
        const SizedBox(height: 4),
        const Text(
          'Compare counts only between trips with similar coverage.',
          style: SText.caption,
        ),
        for (final d in trips)
          Builder(
            builder: (context) {
              final s = computeStats(d, set.filter);
              final km = s.distanceM / 1000;
              return Pressable(
                label: d.summary.title,
                onTap: () => context.push(pathFor(d.summary)),
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(d.summary.title, style: SText.body),
                            Text(
                              '${set.distance(s.distanceM)}, GPS '
                              '${(s.gpsCoverage * 100).round()}%, analysed '
                              '${(s.analysisCoverage * 100).round()}%',
                              style: SText.caption,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${s.observations} objects', style: SText.number),
                          if (km > .1)
                            Text(
                              '${(s.observations / km).round()} per km',
                              style: SText.caption,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    ),
  );
}
