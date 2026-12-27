import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../domain/geo.dart';
import '../../domain/models.dart';
import '../../domain/replay.dart';
import '../../domain/timeline.dart';
import '../../domain/trip_data.dart';
import '../../platform/files.dart';
import '../../widgets/asset_icons.dart';
import '../../widgets/components.dart';
import '../map/map_model.dart';
import '../map/survey_map.dart';
import '../trips/trip_actions.dart';
import 'detection_overlay.dart';
import 'speed_chart.dart';

enum MapScope { frame, trip }

enum HeatKind {
  none('Off'),
  vehicles('Vehicles'),
  people('People'),
  all('All objects');

  const HeatKind(this.label);
  final String label;
  bool includes(AssetClass c) => switch (this) {
    none => false,
    vehicles => c.isVehicle,
    people => c.isPerson,
    all => true,
  };
}

class ReplayScreen extends ConsumerWidget {
  const ReplayScreen({
    super.key,
    required this.tripId,
    this.startUs,
    this.selectKey,
  });
  final String tripId;
  final int? startUs;
  final String? selectKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trip = ref.watch(tripProvider(tripId));
    Widget page(Widget child) => Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            STopBar(title: 'Trip replay', onBack: () => leave(context)),
            Expanded(child: child),
          ],
        ),
      ),
    );
    return trip.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => page(
        const StateMessage(
          icon: Icons.route_rounded,
          title: 'Opening trip',
          loading: true,
        ),
      ),
      error: (_, _) => page(
        StateMessage(
          icon: Icons.error_outline_rounded,
          title: 'This trip could not be opened',
          body: 'The files are still on this iPhone.',
          action: SecondaryButton(
            label: 'Try again',
            onTap: () => ref.invalidate(tripProvider(tripId)),
          ),
        ),
      ),
      data: (d) => d == null || d.timeline.segments.isEmpty
          ? page(
              const StateMessage(
                icon: Icons.videocam_off_rounded,
                title: 'Nothing to replay',
                body: 'No readable video or GPS segment was found in this recording.',
              ),
            )
          : _Replay(
              key: ValueKey(d.summary.id),
              data: d,
              startUs: startUs,
              selectKey: selectKey,
            ),
    );
  }
}

/// Goes back, or home when the screen was opened directly.
void leave(BuildContext context) =>
    context.canPop() ? context.pop() : context.go('/home');

class _Replay extends ConsumerStatefulWidget {
  const _Replay({super.key, required this.data, this.startUs, this.selectKey});
  final TripData data;
  final int? startUs;
  final String? selectKey;
  @override
  ConsumerState<_Replay> createState() => _ReplayState();
}

class _ReplayState extends ConsumerState<_Replay> with WidgetsBindingObserver {
  late final ReplayCoordinator _r;
  late List<SpeedSample> _speed;
  bool _opened = false;
  MapScope _scope = MapScope.frame;
  HeatKind _heat = HeatKind.none;
  bool _bySpeed = false;
  bool _follow = true;
  int _fit = 0;
  double _rate = 1;
  GeoPoint? _focus;

  TripData get d => widget.data;
  bool get _hasVideo => d.summary.mode == TripMode.video;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _speed = speedProfile(d.timeline);
    _r = ReplayCoordinator(
      tripId: d.summary.id,
      timeline: d.timeline,
      engine: ref.read(playbackEngineProvider)(d),
    );
    _start();
  }

  Future<void> _start() async {
    _r.error.value = null;
    try {
      await _r.open();
      if (!mounted) return;
      if (widget.startUs != null || widget.selectKey != null) {
        await _r.seekTo(
          widget.startUs ?? d.observation(widget.selectKey!)?.playbackUs ?? 0,
          SeekOrigin.asset,
          select: widget.selectKey,
        );
      }
      if (mounted) setState(() => _opened = true);
    } catch (_) {
      // Shown from the coordinator's error value.
    }
  }

  @override
  void didUpdateWidget(_Replay old) {
    super.didUpdateWidget(old);
    if (old.data != d) {
      _points = null;
      _heatCache = null;
      _pieces = null;
      _speed = speedProfile(d.timeline);
      // Listeners rebuild, so this waits until the current build is done.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _r.updateTimeline(d.timeline);
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed && _r.snapshot.value.playing) _r.pause();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _r.dispose();
    super.dispose();
  }

  // ---- actions -----------------------------------------------------------

  Future<void> _tapRoute(GeoPoint p, double tol) async {
    final visits = d.timeline.visitsNear(p, tol);
    if (visits.isEmpty) return;
    if (visits.length == 1) {
      unawaited(_r.seekTo(visits.first.playbackUs, SeekOrigin.route));
      return;
    }
    final t = await showModalBottomSheet<int>(
      context: context,
      builder: (_) => _ChoiceSheet(
        title: 'You passed here ${visits.length} times',
        rows: [
          for (final v in visits)
            (
              icon: Icons.schedule_rounded,
              title: clock(v.playbackUs),
              detail: '${v.distanceM.round()} m from your tap',
              value: v.playbackUs,
            ),
        ],
      ),
    );
    if (t != null) unawaited(_r.seekTo(t, SeekOrigin.route));
  }

  Future<void> _tapPoints(List<MapPoint> l) async {
    var key = l.first.key;
    if (l.length > 1) {
      final obs = [for (final p in l) ?d.observation(p.key)]
        ..sort((a, b) => a.playbackUs.compareTo(b.playbackUs));
      final k = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _ChoiceSheet(
          title: '${obs.length} objects seen from here',
          rows: [
            for (final o in obs)
              (
                icon: o.cls.icon,
                title: o.cls.label,
                detail:
                    '${(o.confidence * 100).round()}% at ${clock(o.playbackUs)}',
                value: o.key,
              ),
          ],
        ),
      );
      if (k == null) return;
      key = k;
    }
    _openObservation(key);
  }

  void _openObservation(String key) {
    final o = d.observation(key);
    if (o == null) return;
    final visible = _r.snapshot.value.frame.detections.any((x) => x.key == key);
    if (visible) {
      _r.select(key);
    } else {
      _r.seekTo(o.playbackUs, SeekOrigin.asset, select: key);
    }
    setState(() => _focus = null);
  }

  void _inspect(String key) {
    _r.pause();
    context.push('/trip/${d.summary.id}/asset/${Uri.encodeComponent(key)}');
  }

  Future<void> _options() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (context, set) {
          void change(VoidCallback f) {
            setState(f);
            set(() {});
          }

          Widget group(String t, Widget child) => Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: SText.small),
                const SizedBox(height: 8),
                child,
              ],
            ),
          );
          final heat = _heatFor(_heat);
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Map and playback', style: SText.title),
                  const SizedBox(height: 18),
                  group(
                    'Objects on the map',
                    SegmentedPill(
                      options: const {
                        MapScope.frame: 'Current frame',
                        MapScope.trip: 'Entire trip',
                      },
                      value: _scope,
                      onChanged: (v) => change(() => _scope = v),
                    ),
                  ),
                  group(
                    'Route colour',
                    SegmentedPill(
                      options: const {false: 'Progress', true: 'Speed'},
                      value: _bySpeed,
                      onChanged: (v) => change(() => _bySpeed = v),
                    ),
                  ),
                  group(
                    'Heatmap: where detections were recorded',
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final h in HeatKind.values)
                              SChip(
                                label: h.label,
                                selected: h == _heat,
                                onTap: () => change(() => _heat = h),
                              ),
                          ],
                        ),
                        if (_heat != HeatKind.none) ...[
                          const SizedBox(height: 8),
                          Text(
                            '${heat.points.length} objects shown'
                            '${heat.excluded > 0 ? ', ${heat.excluded} left out without GPS' : ''}. '
                            'Heat marks where the phone was, not where the objects are.',
                            style: SText.caption,
                          ),
                        ],
                      ],
                    ),
                  ),
                  group(
                    'Playback speed',
                    SegmentedPill(
                      options: {.5: '0.5×', 1.0: '1×', 2.0: '2×', 4.0: '4×'},
                      value: _rate,
                      onChanged: (v) {
                        change(() => _rate = v);
                        _r.engine.setRate(v);
                      },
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

  // ---- derived map content ----------------------------------------------

  ({List<GeoPoint> points, int excluded})? _heatCache;
  HeatKind? _heatCacheKind;
  ({List<GeoPoint> points, int excluded}) _heatFor(HeatKind k) {
    if (_heatCache == null || _heatCacheKind != k) {
      final f = ref.read(settingsProvider).filter;
      _heatCache = heatPoints(d.observations.where(f.accepts), k.includes);
      _heatCacheKind = k;
    }
    return _heatCache!;
  }

  List<SpeedPiece>? _pieces;
  List<MapPoint>? _points;
  Object? _pointsKey;

  List<MapPoint> _pointsFor(ReplaySnapshot s, AppSettings set) {
    final active = {for (final x in _visible(s, set)) x.key};
    final key = Object.hash(
      _scope,
      s.selectedKey,
      _heat == HeatKind.none,
      set.minConfidence,
      Object.hashAllUnordered(set.classes),
      _scope == MapScope.frame || active.length < 40
          ? Object.hashAllUnordered(active)
          : null,
    );
    if (_points != null && key == _pointsKey) return _points!;
    _pointsKey = key;
    final f = set.filter;
    final out = <MapPoint>[];
    for (final o in d.observations) {
      final on = active.contains(o.key), sel = o.key == s.selectedKey;
      if (!on && !sel) {
        if (_scope == MapScope.frame || _heat != HeatKind.none) continue;
        if (!f.accepts(o)) continue;
      }
      if (o.location != null) {
        out.add(
          MapPoint(
            key: o.key,
            point: o.location!.point,
            cls: o.cls,
            active: on,
            selected: sel,
          ),
        );
      }
      if (o.reviewed?.point != null) {
        out.add(
          MapPoint(
            key: o.key,
            point: o.reviewed!.point!,
            cls: o.cls,
            selected: sel,
            reviewed: true,
          ),
        );
      }
    }
    return _points = out;
  }

  MapContent _content(ReplaySnapshot s, AppSettings set) {
    final split = d.timeline.splitRoute(s.playbackUs);
    final pieces = d.timeline.routePieces;
    return MapContent(
      travelled: _bySpeed ? const [] : split.travelled,
      ahead: _bySpeed ? const [] : split.ahead,
      speed: _bySpeed ? _pieces ??= speedPieces(d) : const [],
      position: s.location?.point,
      courseDeg: s.location?.courseDeg,
      points: _pointsFor(s, set),
      heat: _heat == HeatKind.none ? const [] : _heatFor(_heat).points,
      start: pieces.firstOrNull?.fixes.first.point,
      end: pieces.lastOrNull?.fixes.last.point,
    );
  }

  /// Detections of the frame after the display filter. Used by both the
  /// boxes and the list so that they always agree.
  List<Detection> _visible(ReplaySnapshot s, AppSettings set) => [
    for (final x in s.frame.detections)
      if (x.key == s.selectedKey ||
          (x.confidence >= x.cls.threshold(set.minConfidence) &&
              (set.classes.isEmpty || set.classes.contains(x.cls))))
        x,
  ];

  // ---- build -------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final set = ref.watch(settingsProvider);
    ref.listen(settingsProvider, (_, _) => _heatCache = null);
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    return Scaffold(
      body: SafeArea(
        bottom: landscape,
        child: ValueListenableBuilder(
          valueListenable: _r.error,
          builder: (_, err, _) => err != null
              ? _failure()
              : ValueListenableBuilder(
                  valueListenable: _r.snapshot,
                  builder: (_, s, _) =>
                      landscape ? _landscape(s, set) : _portrait(s, set),
                ),
        ),
      ),
    );
  }

  Widget _failure() => Column(
    children: [
      _bar(),
      Expanded(
        child: StateMessage(
          icon: Icons.videocam_off_rounded,
          title: 'The video could not be played',
          body:
              'The route and detections are still stored. Try again, or export '
              'the trip to keep a copy.',
          action: SecondaryButton(label: 'Try again', onTap: _start),
        ),
      ),
    ],
  );

  Widget _bar() => STopBar(
    title: _hasVideo ? 'Trip replay' : 'Survey replay',
    onBack: () => leave(context),
    trailing: BarButton(
      icon: Icons.ios_share_rounded,
      label: 'Export trip',
      onTap: () {
        _r.pause();
        showExportSheet(context, d);
      },
    ),
  );

  Widget _portrait(ReplaySnapshot s, AppSettings set) {
    final dets = _visible(s, set);
    return Column(
      children: [
        _bar(),
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) {
              final w = math.min(c.maxWidth, 620) - 24;
              final mapH = math.max(
                210.0,
                math.min(w * .635, c.maxHeight * .42),
              );
              return SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  (c.maxWidth - w) / 2,
                  8,
                  (c.maxWidth - w) / 2,
                  24 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_hasVideo) _video(s, dets),
                    _Transport(r: _r, s: s),
                    SizedBox(
                      height: _hasVideo ? mapH : c.maxHeight * .55,
                      child: _map(s, set),
                    ),
                    const SizedBox(height: 14),
                    if (_hasVideo) ...[
                      _FrameList(
                        s: s,
                        detections: dets,
                        data: d,
                        opened: _opened,
                        onSelect: (k) =>
                            s.selectedKey == k ? _inspect(k) : _r.select(k),
                        onInspect: _inspect,
                      ),
                      const SizedBox(height: 14),
                    ],
                    _SpeedCard(
                      s: s,
                      samples: _speed,
                      settings: set,
                      durationUs: d.timeline.durationUs,
                      onSeek: (t) => _r.seekTo(t, SeekOrigin.chart),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _landscape(ReplaySnapshot s, AppSettings set) {
    final dets = _visible(s, set);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_hasVideo) ...[
                  Expanded(flex: 58, child: _video(s, dets, fill: true)),
                  const SizedBox(width: 10),
                ],
                Expanded(flex: 42, child: _map(s, set)),
              ],
            ),
          ),
          Row(
            children: [
              BarButton(
                icon: Icons.arrow_back_ios_new_rounded,
                label: 'Back',
                onTap: () => leave(context),
              ),
              BarButton(
                icon: s.playing
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                label: s.playing ? 'Pause' : 'Play',
                onTap: _r.toggle,
              ),
              Expanded(
                child: _Transport(r: _r, s: s),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 84,
                child: _SpeedText(s: s, settings: set),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _video(ReplaySnapshot s, List<Detection> dets, {bool fill = false}) {
    final src = Size(
      (s.segment.width ?? 1280).toDouble(),
      (s.segment.height ?? 720).toDouble(),
    );
    final stage = LayoutBuilder(
      builder: (_, c) {
        final t = FrameTransform(src, c.biggest);
        return GestureDetector(
          onTapUp: (e) {
            final hit = t.hit(dets, e.localPosition);
            hit == null ? _r.toggle() : _r.select(hit.key);
          },
          child: Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: Colors.black),
              Positioned.fromRect(
                rect: t.frame,
                child: _r.engine.buildSurface(context),
              ),
              Semantics(
                label: dets.isEmpty
                    ? 'Video'
                    : 'Video. In view: ${dets.map((x) => x.cls.label).join(', ')}',
                child: CustomPaint(
                  painter: DetectionPainter(
                    detections: dets,
                    transform: t,
                    selectedKey: s.selectedKey,
                  ),
                ),
              ),
              if (d.summary.isDemo)
                Positioned(
                  left: 10,
                  bottom: 10,
                  child: SampleBadge(
                    label: d.summary.id == dubaiDemoId
                        ? 'Simulated sample'
                        : 'Sample drive',
                  ),
                ),
              if (!_opened)
                const Center(
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                )
              else
                IgnorePointer(
                  ignoring: s.playing,
                  child: AnimatedOpacity(
                    opacity: s.playing || _r.isScrubbing ? 0 : 1,
                    duration: SMotion.fast,
                    child: Center(child: _PlayRing(onTap: _r.toggle)),
                  ),
                ),
            ],
          ),
        );
      },
    );
    final card = ClipRRect(borderRadius: SRadius.card, child: stage);
    return fill
        ? card
        : AspectRatio(aspectRatio: src.width / src.height, child: card);
  }

  Widget _map(ReplaySnapshot s, AppSettings set) => ClipRRect(
    borderRadius: SRadius.card,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ref.watch(surveyMapProvider)(
          _content(s, set),
          onTap: _tapRoute,
          onPoints: _tapPoints,
          // Keeps the route clear of the buttons in the corner.
          padding: const EdgeInsets.only(right: 40),
          follow: _follow && !_r.isScrubbing,
          onUserPan: () {
            if (_follow) setState(() => _follow = false);
          },
          focus: _focus,
          fitToken: _fit,
        ),
        if (s.location == null)
          Positioned(
            left: 10,
            top: 10,
            child: IgnorePointer(
              child: GlassPill(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.gps_off_rounded,
                      size: 15,
                      color: SColors.amber,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'GPS unavailable',
                      style: SText.caption.copyWith(color: SColors.white),
                    ),
                  ],
                ),
              ),
            ),
          ),
        Positioned(
          right: 8,
          bottom: 8,
          child: Row(
            children: [
              if (!_follow) ...[
                CircleButton(
                  icon: Icons.my_location_rounded,
                  label: 'Recenter map',
                  size: SSpace.touch,
                  onTap: () => setState(() {
                    _follow = true;
                    _fit++;
                  }),
                ),
                const SizedBox(width: 8),
              ],
              CircleButton(
                icon: Icons.layers_rounded,
                label: 'Map and playback options',
                size: SSpace.touch,
                active:
                    _scope == MapScope.trip ||
                    _bySpeed ||
                    _heat != HeatKind.none,
                onTap: _options,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PlayRing extends StatelessWidget {
  const _PlayRing({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Play',
    onTap: onTap,
    child: Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0x73102030),
        border: Border.all(color: SColors.white, width: 2.6),
      ),
      child: const Icon(
        Icons.play_arrow_rounded,
        size: 36,
        color: SColors.white,
      ),
    ),
  );
}

class _Transport extends StatelessWidget {
  const _Transport({required this.r, required this.s});
  final ReplayCoordinator r;
  final ReplaySnapshot s;

  @override
  Widget build(BuildContext context) {
    final total = r.timeline.durationUs;
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.35);
    Widget time(int us) => Text(
      clock(us),
      textScaler: scaler,
      style: SText.number.copyWith(fontSize: 14.5),
    );
    return SizedBox(
      height: 50,
      child: Row(
        children: [
          const SizedBox(width: 6),
          time(s.playbackUs),
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                thumbShape: const RoundSliderThumbShape(
                  enabledThumbRadius: 7.5,
                  elevation: 0,
                ),
                trackShape: const RoundedRectSliderTrackShape(),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
              ),
              child: Slider(
                value: s.playbackUs / math.max(1, total),
                semanticFormatterCallback: (v) =>
                    '${clock((v * total).round())} of ${clock(total)}',
                onChangeStart: (_) => r.beginScrub(),
                onChanged: (v) => r.scrubTo((v * total).round()),
                onChangeEnd: (v) => r.endScrub((v * total).round()),
              ),
            ),
          ),
          time(total),
          const SizedBox(width: 6),
        ],
      ),
    );
  }
}

class _FrameList extends StatelessWidget {
  const _FrameList({
    required this.s,
    required this.detections,
    required this.data,
    required this.opened,
    required this.onSelect,
    required this.onInspect,
  });
  final ReplaySnapshot s;
  final List<Detection> detections;
  final TripData data;
  final bool opened;
  final ValueChanged<String> onSelect;
  final ValueChanged<String> onInspect;

  static const _shown = 4;

  @override
  Widget build(BuildContext context) {
    // Ordered by the object's best score so rows do not jump every frame.
    final rows = [...detections]
      ..sort((a, b) {
        if (a.key == s.selectedKey) return -1;
        if (b.key == s.selectedKey) return 1;
        final c = (data.observation(b.key)?.confidence ?? 0).compareTo(
          data.observation(a.key)?.confidence ?? 0,
        );
        return c != 0 ? c : a.key.compareTo(b.key);
      });
    final String? empty = rows.isNotEmpty
        ? null
        : s.seeking || !opened
        ? 'Finding the frame'
        : switch (s.frame.coverage) {
            FrameCoverage.notAnalysed => 'Not analysed',
            FrameCoverage.noDetections => 'No detections',
            FrameCoverage.detections => 'Nothing above your confidence setting',
          };
    return SCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 176),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 10),
              child: Text(
                'In this frame',
                style: SText.heading.copyWith(fontSize: 17),
              ),
            ),
            if (empty != null)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 44),
                child: Text(
                  empty,
                  textAlign: TextAlign.center,
                  style: SText.small,
                ),
              ),
            for (final x in rows.take(_shown))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DetectionRow(
                  detection: x,
                  thumbnail: data.observation(x.key)?.thumbnailPath,
                  selected: x.key == s.selectedKey,
                  onTap: () => onSelect(x.key),
                  onInspect: () => onInspect(x.key),
                ),
              ),
            if (rows.length > _shown)
              Text(
                '${rows.length - _shown} more in view. Tap a box to select it.',
                textAlign: TextAlign.center,
                style: SText.caption,
              ),
          ],
        ),
      ),
    );
  }
}

class DetectionRow extends StatelessWidget {
  const DetectionRow({
    super.key,
    required this.detection,
    required this.selected,
    required this.onTap,
    required this.onInspect,
    this.thumbnail,
  });
  final Detection detection;
  final String? thumbnail;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final pct = '${(detection.confidence * 100).round()}%';
    return Pressable(
      label: '${detection.cls.label}, $pct${selected ? ', open details' : ''}',
      selected: selected,
      onTap: onTap,
      child: AnimatedContainer(
        duration: SMotion.fast,
        constraints: const BoxConstraints(minHeight: 66),
        decoration: BoxDecoration(
          color: selected ? SColors.surface : const Color(0xFF0C1D2E),
          borderRadius: SRadius.tile,
          border: Border.all(
            color: selected ? SColors.amber : SColors.hairline,
          ),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.all(3),
              child: AssetThumb(
                path: thumbnail,
                cls: detection.cls,
                width: 100,
                height: 60,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                detection.cls.label,
                style: SText.body.copyWith(fontSize: 16.5),
              ),
            ),
            Text(
              pct,
              style: SText.number.copyWith(fontSize: 18, color: SColors.teal),
            ),
            if (selected)
              const Padding(
                padding: EdgeInsets.only(left: 4, right: 6),
                child: Icon(Icons.chevron_right_rounded, color: SColors.amber),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

/// Crop of an object, or its class icon when no crop exists.
class AssetThumb extends StatelessWidget {
  const AssetThumb({
    super.key,
    required this.path,
    required this.cls,
    this.width,
    this.height,
  });
  final String? path;
  final AssetClass? cls;
  final double? width, height;
  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: SColors.surfaceHigh,
      child: Icon(
        cls?.icon ?? Icons.route_rounded,
        color: SColors.teal,
        size: 26,
      ),
    );
    final img = FileStore.image(path);
    return ClipRRect(
      borderRadius: SRadius.thumb,
      child: img == null
          ? fallback
          : Image(
              image: img,
              width: width,
              height: height,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}

class _SpeedText extends StatelessWidget {
  const _SpeedText({required this.s, required this.settings, this.big = false});
  final ReplaySnapshot s;
  final AppSettings settings;
  final bool big;
  @override
  Widget build(BuildContext context) {
    final v = s.speedKmh;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: v == null ? '–' : '${settings.speed(v).round()}',
              style: big
                  ? SText.metric.copyWith(fontSize: 34)
                  : SText.number.copyWith(fontSize: 20),
            ),
            TextSpan(
              text: ' ${settings.speedLabel}',
              style: SText.body.copyWith(fontSize: big ? 17 : 13),
            ),
          ],
        ),
        semanticsLabel: v == null
            ? 'Speed not available'
            : '${settings.speed(v).round()} ${settings.speedLabel}',
      ),
    );
  }
}

class _SpeedCard extends StatelessWidget {
  const _SpeedCard({
    required this.s,
    required this.samples,
    required this.settings,
    required this.durationUs,
    required this.onSeek,
  });
  final ReplaySnapshot s;
  final List<SpeedSample> samples;
  final AppSettings settings;
  final int durationUs;
  final ValueChanged<int> onSeek;

  @override
  Widget build(BuildContext context) {
    final l = s.location;
    return SCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: SRadius.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Speed', style: SText.heading),
                        const SizedBox(height: 2),
                        _SpeedText(s: s, settings: settings, big: true),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      l == null
                          ? 'No GPS at this moment'
                          : '${l.method.label}, ±${l.haccM < 1 ? l.haccM.toStringAsFixed(1) : l.haccM.round()} m'
                                '${l.courseDeg == null ? '' : '\nHeading ${compass(l.courseDeg!)} ${l.courseDeg!.round()}°'}',
                      textAlign: TextAlign.right,
                      style: SText.caption,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            if (samples.any((x) => x.kmh != null))
              SpeedChart(
                samples: samples,
                durationUs: durationUs,
                cursorUs: s.playbackUs,
                toUnit: settings.speed,
                unit: settings.speedLabel,
                onSeek: onSeek,
                height: 88,
              )
            else
              const Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Speed was not recorded',
                  style: SText.small,
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String compass(double deg) =>
    const ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'][(deg / 45).round() % 8];

class _ChoiceSheet<T> extends StatelessWidget {
  const _ChoiceSheet({required this.title, required this.rows});
  final String title;
  final List<({IconData icon, String title, String detail, T value})> rows;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
            child: Text(title, style: SText.title),
          ),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: rows.length,
              itemBuilder: (_, i) {
                final r = rows[i];
                return Pressable(
                  label: '${r.title}, ${r.detail}',
                  onTap: () => Navigator.pop(context, r.value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Icon(r.icon, color: SColors.teal),
                        const SizedBox(width: 14),
                        Expanded(child: Text(r.title, style: SText.body)),
                        Text(r.detail, style: SText.small),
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
  );
}
