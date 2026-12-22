import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../domain/geo.dart';
import '../../domain/models.dart';
import '../../domain/trip_data.dart';
import '../../widgets/asset_icons.dart';
import '../../widgets/components.dart';
import '../replay/replay_screen.dart' show AssetThumb, HeatKind;
import '../trips/trip_tile.dart' show formatDate, pathFor;
import 'map_model.dart';
import 'map_style.dart';
import 'survey_map.dart';

enum MapLayer { objects, heat, speed }

enum MapPeriod {
  any('Any time', null),
  day('Last 24 hours', Duration(days: 1)),
  week('Last 7 days', Duration(days: 7)),
  month('Last 30 days', Duration(days: 30));

  const MapPeriod(this.label, this.span);
  final String label;
  final Duration? span;
}

/// Trips combined on one map, with class, score, time and area filters.
class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});
  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  MapLayer _layer = MapLayer.objects;
  HeatKind _heat = HeatKind.vehicles;
  String? _trip;
  bool _all = false;
  MapPeriod _period = MapPeriod.any;
  RangeValues? _range;
  GeoBounds? _area, _view;
  Set<AssetClass> _classes = const {};
  double? _score;
  int _fit = 0;
  (String, Observation)? _open;

  // Rebuilt only when the inputs change, so the map gets stable objects.
  Object? _cacheKey;
  _Derived? _cache;

  _Derived _derive(List<TripData> trips, AppSettings set) {
    final key = Object.hash(
      Object.hashAll([for (final t in trips) identityHashCode(t)]),
      _layer,
      _heat,
      _period,
      _range,
      _area,
      Object.hashAllUnordered(_classes),
      _score ?? set.minConfidence,
      _open?.$2.key,
    );
    if (key == _cacheKey) return _cache!;
    _cacheKey = key;
    final points = <MapPoint>[];
    final counts = <AssetClass, int>{};
    final routes = <List<GeoPoint>>[];
    final speed = <SpeedPiece>[];
    final heat = <GeoPoint>[];
    final byKey = <String, (String, Observation)>{};
    var unlocated = 0;
    for (final d in trips) {
      final dur = d.timeline.durationUs;
      final f = ObservationFilter(
        classes: _classes,
        minConfidence: _score ?? set.minConfidence,
        fromUs: _range == null ? null : (_range!.start * dur).round(),
        toUs: _range == null ? null : (_range!.end * dur).round(),
        area: _area,
      );
      for (final p in d.timeline.routePieces) {
        if (p.fixes.length > 1) routes.add([for (final x in p.fixes) x.point]);
      }
      if (_layer == MapLayer.speed) speed.addAll(speedPieces(d));
      final obs = d.observations.where(f.accepts).toList();
      final heatObs = _layer == MapLayer.heat;
      final h = heatPoints(obs, _heat.includes);
      if (heatObs) {
        heat.addAll(h.points);
        unlocated += h.excluded;
      }
      for (final o in obs) {
        if (heatObs && !_heat.includes(o.cls)) continue;
        counts.update(o.cls, (v) => v + 1, ifAbsent: () => 1);
        final k = '${d.summary.id}|${o.key}';
        byKey[k] = (d.summary.id, o);
        if (o.location == null) {
          if (!heatObs) unlocated++;
          continue;
        }
        if (_layer != MapLayer.objects) continue;
        final sel = _open?.$2.key == o.key;
        points.add(
          MapPoint(key: k, point: o.location!.point, cls: o.cls, selected: sel),
        );
        if (o.reviewed?.point != null) {
          points.add(
            MapPoint(
              key: k,
              point: o.reviewed!.point!,
              cls: o.cls,
              reviewed: true,
              selected: sel,
            ),
          );
        }
      }
    }
    return _cache = _Derived(
      MapContent(
        travelled: _layer == MapLayer.speed ? const [] : routes,
        speed: speed,
        points: points,
        heat: heat,
      ),
      Map.fromEntries(
        counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
      ),
      unlocated,
      byKey,
    );
  }

  @override
  Widget build(BuildContext context) {
    final demo = ref.watch(activeScopeProvider);
    ref.listen(activeScopeProvider, (_, _) {
      setState(() {
        _trip = null;
        _all = false;
        _area = null;
        _range = null;
        _open = null;
        _fit++;
      });
    });
    final set = ref.watch(settingsProvider);
    final data = ref.watch(scopeProvider(demo));
    return data.when(
      skipLoadingOnReload: true,
      loading: () => const StateMessage(
        icon: Icons.map_rounded,
        title: 'Loading map',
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
      data: (l) => _body(l, demo, set),
    );
  }

  Widget _body(List<TripData> all, bool demo, AppSettings set) {
    // The two samples are on different continents, so one is shown at a time.
    final id = _trip ?? (demo && !_all ? dubaiDemoId : null);
    final since = _period.span == null
        ? null
        : DateTime.now().toUtc().subtract(_period.span!).microsecondsSinceEpoch;
    final trips = [
      for (final t in all)
        if (id == null || t.summary.id == id)
          if (since == null || t.summary.startedUtcUs >= since) t,
    ];
    final v = _derive(trips, set);
    final uncovered =
        GeoBounds.of(v.content.extent) != null &&
        !BaseMap.covers(GeoBounds.of(v.content.extent)!.center);
    final pad = MediaQuery.paddingOf(context);
    final filters =
        (_classes.isNotEmpty ? 1 : 0) +
        (_score != null ? 1 : 0) +
        (_period != MapPeriod.any ? 1 : 0) +
        (_range != null ? 1 : 0) +
        (_area != null ? 1 : 0);
    return Stack(
      fit: StackFit.expand,
      children: [
        ref.watch(surveyMapProvider)(
          v.content,
          padding: EdgeInsets.only(top: pad.top + 108, bottom: 112),
          fitToken: _fit,
          onBounds: (b) => _view = b,
          onPoints: (l) => _tap(l, v),
          onTap: (_, _) {
            if (_open != null) setState(() => _open = null);
          },
        ),
        Positioned(
          left: 12,
          right: 12,
          top: pad.top + 8,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Pressable(
                      label: 'Choose trip',
                      onTap: () => _chooseTrip(all, demo, id),
                      child: GlassPill(
                        padding: const EdgeInsets.fromLTRB(16, 11, 10, 11),
                        child: Row(
                          children: [
                            if (demo) ...[
                              const SampleBadge(),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Text(
                                id == null
                                    ? 'All ${all.length} trips'
                                    : all
                                              .where((t) => t.summary.id == id)
                                              .firstOrNull
                                              ?.summary
                                              .title ??
                                          'Choose a trip',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SText.body,
                              ),
                            ),
                            const Icon(
                              Icons.expand_more_rounded,
                              color: SColors.muted,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleButton(
                    icon: Icons.tune_rounded,
                    label: filters == 0 ? 'Filters' : 'Filters, $filters active',
                    size: 46,
                    active: filters > 0,
                    onTap: () => _filters(set, id != null),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SegmentedPill(
                options: const {
                  MapLayer.objects: 'Objects',
                  MapLayer.heat: 'Heatmap',
                  MapLayer.speed: 'Speed',
                },
                value: _layer,
                onChanged: (x) => setState(() {
                  _layer = x;
                  _open = null;
                }),
              ),
              if (uncovered) ...[
                const SizedBox(height: 8),
                const GlassPill(
                  child: Text(
                    'No offline map here. Coordinate grid shown.',
                    style: SText.caption,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: 12,
          child: _open != null
              ? _Info(
                  trip: _open!.$1,
                  o: _open!.$2,
                  onClose: () => setState(() => _open = null),
                )
              : _Summary(
                  v: v,
                  layer: _layer,
                  heat: _heat,
                  empty: trips.isEmpty,
                  settings: set,
                  onHeat: (h) => setState(() => _heat = h),
                ),
        ),
      ],
    );
  }

  Future<void> _tap(List<MapPoint> l, _Derived v) async {
    var key = l.first.key;
    if (l.length > 1) {
      final k = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (c) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(c).height * .6,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Text('${l.length} objects here', style: SText.title),
                ),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: l.length,
                    itemBuilder: (_, i) {
                      final o = v.byKey[l[i].key]!.$2;
                      return Pressable(
                        label: '${o.cls.label} at ${clock(o.playbackUs)}',
                        onTap: () => Navigator.pop(c, l[i].key),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 7,
                          ),
                          child: Row(
                            children: [
                              AssetThumb(
                                path: o.thumbnailPath,
                                cls: o.cls,
                                width: 72,
                                height: 46,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(o.cls.label, style: SText.body),
                              ),
                              Text(clock(o.playbackUs), style: SText.small),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      if (k == null) return;
      key = k;
    }
    if (mounted) setState(() => _open = v.byKey[key]);
  }

  Future<void> _chooseTrip(List<TripData> all, bool demo, String? id) async {
    final r = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) {
        Widget row(String v, String t, String b, bool on) => Pressable(
          label: '$t, $b',
          selected: on,
          onTap: () => Navigator.pop(c, v),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t, style: SText.body),
                      if (b.isNotEmpty) Text(b, style: SText.caption),
                    ],
                  ),
                ),
                if (on) const Icon(Icons.check_rounded, color: SColors.teal),
              ],
            ),
          ),
        );
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(c).height * .7,
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                  child: SegmentedPill(
                    options: const {false: 'My trips', true: 'Samples'},
                    value: demo,
                    onChanged: (v) => Navigator.pop(c, v ? '#demo' : '#mine'),
                  ),
                ),
                if (!demo && all.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('No recordings yet', style: SText.small),
                  )
                else if (!demo)
                  row('#all', 'All trips', '', id == null),
                for (final t in all)
                  row(
                    t.summary.id,
                    t.summary.title,
                    t.summary.id == dubaiDemoId
                        ? 'Simulated drive'
                        : formatDate(t.summary.startedUtcUs),
                    id == t.summary.id,
                  ),
              ],
            ),
          ),
        );
      },
    );
    if (r == null || !mounted) return;
    if (r == '#demo' || r == '#mine') {
      ref.read(scopeChoiceProvider.notifier).choose(demo: r == '#demo');
      return;
    }
    setState(() {
      _trip = r == '#all' ? null : r;
      _all = r == '#all';
      _range = null;
      _area = null;
      _open = null;
      _fit++;
    });
  }

  Future<void> _filters(AppSettings set, bool single) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        builder: (_) => StatefulBuilder(
          builder: (c, update) {
            void change(VoidCallback f) {
              setState(f);
              update(() {});
            }

            final score = _score ?? set.minConfidence;
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(c).height * .8,
                ),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  children: [
                    Row(
                      children: [
                        const Expanded(child: Text('Filters', style: SText.title)),
                        TextButton(
                          onPressed: () => change(() {
                            _classes = const {};
                            _score = null;
                            _period = MapPeriod.any;
                            _range = null;
                            _area = null;
                          }),
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const Text('Objects', style: SText.small),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in AssetClass.values)
                          SChip(
                            icon: k.icon,
                            label: k.plural,
                            selected: _classes.contains(k),
                            onTap: () => change(
                              () => _classes = _classes.contains(k)
                                  ? ({..._classes}..remove(k))
                                  : {..._classes, k},
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Confidence at least ${(score * 100).round()}%',
                      style: SText.small,
                    ),
                    Slider(
                      value: score,
                      min: AppSettings.inferenceCutoff,
                      max: .95,
                      divisions: 14,
                      onChanged: (v) => change(() => _score = v),
                    ),
                    const SizedBox(height: 8),
                    const Text('Recorded', style: SText.small),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final p in MapPeriod.values)
                          SChip(
                            label: p.label,
                            selected: p == _period,
                            onTap: () => change(() => _period = p),
                          ),
                      ],
                    ),
                    if (single) ...[
                      const SizedBox(height: 18),
                      const Text('Part of the trip', style: SText.small),
                      RangeSlider(
                        values: _range ?? const RangeValues(0, 1),
                        onChanged: (v) => change(
                          () => _range = v.start == 0 && v.end == 1 ? null : v,
                        ),
                      ),
                    ],
                    const SizedBox(height: 10),
                    SChip(
                      icon: Icons.crop_free_rounded,
                      label: _area == null
                          ? 'Only what the map shows now'
                          : 'Limited to one area. Tap to clear',
                      selected: _area != null,
                      onTap: () => change(
                        () => _area = _area == null ? _view : null,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
}

class _Derived {
  const _Derived(this.content, this.counts, this.unlocated, this.byKey);
  final MapContent content;
  final Map<AssetClass, int> counts;
  final int unlocated;
  final Map<String, (String, Observation)> byKey;
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.v,
    required this.layer,
    required this.heat,
    required this.empty,
    required this.settings,
    required this.onHeat,
  });
  final _Derived v;
  final MapLayer layer;
  final HeatKind heat;
  final bool empty;
  final AppSettings settings;
  final ValueChanged<HeatKind> onHeat;

  @override
  Widget build(BuildContext context) {
    final n = v.counts.values.fold(0, (a, b) => a + b);
    final left = v.unlocated == 0
        ? ''
        : ' ${v.unlocated} without GPS ${v.unlocated == 1 ? 'is' : 'are'} not on the map.';
    return SCard(
      color: SColors.card.withValues(alpha: .94),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: empty
          ? const Text('No trips match', style: SText.small)
          : switch (layer) {
              MapLayer.speed => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Speed, ${settings.speedLabel}', style: SText.small),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (final b in speedBands)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 7,
                                color: Color(
                                  int.parse(b.$2.substring(1), radix: 16) |
                                      0xFF000000,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${settings.speed(b.$1).round()}'
                                '${b == speedBands.last ? '+' : ''}',
                                style: SText.caption,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              MapLayer.heat => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final h in HeatKind.values.skip(1))
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: SChip(
                              label: h.label,
                              selected: h == heat,
                              onTap: () => onHeat(h),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Where detections were recorded. $n objects.$left',
                    style: SText.caption,
                  ),
                ],
              ),
              MapLayer.objects => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    n == 0 ? 'No objects match' : '$n objects',
                    style: SText.heading,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    n == 0
                        ? 'Change the filters to see more.$left'
                        : '${v.counts.entries.take(4).map((e) => '${e.value} ${(e.value == 1 ? e.key.label : e.key.plural).toLowerCase()}').join(', ')}.$left',
                    style: SText.small,
                  ),
                ],
              ),
            },
    );
  }
}

class _Info extends ConsumerWidget {
  const _Info({required this.trip, required this.o, required this.onClose});
  final String trip;
  final Observation o;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = o.location;
    final set = ref.watch(settingsProvider);
    return SCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetThumb(
                path: o.thumbnailPath,
                cls: o.cls,
                width: 112,
                height: 74,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${o.cls.label}  ${(o.confidence * 100).round()}%',
                      style: SText.heading,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      [
                        'At ${clock(o.playbackUs)}',
                        if (l?.speedKmh != null)
                          '${set.speed(l!.speedKmh!).round()} ${set.speedLabel}',
                        if (l != null)
                          '±${l.haccM < 1 ? l.haccM.toStringAsFixed(1) : l.haccM.round()} m',
                      ].join('  ·  '),
                      style: SText.small,
                    ),
                    Text(
                      o.reviewed?.point != null
                          ? 'Position reviewed by hand'
                          : 'Seen from this position',
                      style: SText.caption,
                    ),
                  ],
                ),
              ),
              BarButton(
                icon: Icons.close_rounded,
                label: 'Close',
                onTap: onClose,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SecondaryButton(
                  label: 'Details',
                  onTap: () => context.push(
                    '/trip/$trip/asset/${Uri.encodeComponent(o.key)}',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: PrimaryButton(
                  label: 'Replay',
                  height: 50,
                  onTap: () async {
                    final d = await ref.read(tripProvider(trip).future);
                    if (d == null || !context.mounted) return;
                    await context.push(
                      d.summary.mode == TripMode.photo
                          ? pathFor(d.summary)
                          : '/trip/$trip?t=${o.playbackUs}&select=${Uri.encodeQueryComponent(o.key)}',
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
