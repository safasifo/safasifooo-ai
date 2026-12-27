import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../platform/sample_survey_service.dart';
import '../../platform/survey_service.dart';
import '../../widgets/brand.dart';
import '../../widgets/components.dart';
import '../home/home_screen.dart' show RecordRing;
import '../replay/detection_overlay.dart';
import '../replay/replay_screen.dart' show leave, compass;
import '../trips/trip_actions.dart';
import 'recording_controller.dart';
import 'zoom.dart';

class RecordingScreen extends ConsumerStatefulWidget {
  const RecordingScreen({super.key, this.gpsOnly = false, this.sample = false});
  final bool gpsOnly;
  final bool sample;
  @override
  ConsumerState<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends ConsumerState<RecordingScreen> {
  RecordingController? _c;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _open();
    // Ages the GPS status even when no new fix arrives.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  Future<void> _open() async {
    SurveyService s = ref.read(surveyServiceProvider);
    if (widget.sample) {
      final d = await ref.read(tripProvider(dubaiDemoId).future);
      if (d == null || !mounted) return;
      s = SampleSurveyService(d);
    }
    final c = RecordingController(
      s,
      ref.read(settingsProvider),
      gpsOnly: widget.gpsOnly,
    )..addListener(_messages);
    setState(() => _c = c);
    await c.prepare();
    if (widget.sample && mounted) await c.start('Sample');
  }

  void _messages() {
    final m = _c?.value.message;
    if (m == null || !mounted) return;
    showMessage(context, m);
    WidgetsBinding.instance.addPostFrameCallback((_) => _c?.clearMessage());
  }

  @override
  void dispose() {
    _clock?.cancel();
    _c?.removeListener(_messages);
    _c?.dispose();
    super.dispose();
  }

  Future<void> _stop() async {
    final id = await _c!.stop();
    if (!mounted) return;
    if (id == null) {
      if (widget.sample) {
        showMessage(context, 'Sample preview ended. Nothing was saved.');
      }
      leave(context);
      return;
    }
    final done = await ref
        .read(processorProvider.notifier)
        .importJournal('trips/$id/journal.jsonl');
    if (!mounted) return;
    if (done == null) {
      showMessage(
        context,
        'The recording is saved but could not be opened yet. It is checked '
        'again the next time the app starts.',
      );
      context.go('/trips');
    } else {
      context.pushReplacement('/trip/$done');
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) {
      return const Scaffold(
        body: StateMessage(
          icon: Icons.videocam_rounded,
          title: 'Preparing',
          loading: true,
        ),
      );
    }
    return ValueListenableBuilder(
      valueListenable: c,
      builder: (context, s, _) => PopScope(
        canPop: !s.active && s.phase != NativeState.finalizing,
        onPopInvokedWithResult: (did, _) {
          if (!did && s.active) {
            showMessage(context, 'Stop the recording first');
          }
        },
        child: Scaffold(
          backgroundColor: SColors.navyDeep,
          body: s.block != CaptureBlock.none
              ? _Blocked(
                  s: s,
                  gpsOnly: widget.gpsOnly,
                  onRetry: c.prepare,
                  onVideoOnly: () => c.prepare(withoutLocation: true),
                )
              : widget.gpsOnly
              ? _GpsBody(c: c, s: s, onStop: _stop)
              : _VideoBody(c: c, s: s, onStop: _stop),
        ),
      ),
    );
  }
}

class _Blocked extends StatelessWidget {
  const _Blocked({
    required this.s,
    required this.gpsOnly,
    required this.onRetry,
    required this.onVideoOnly,
  });
  final RecordingState s;
  final bool gpsOnly;
  final VoidCallback onRetry;
  final VoidCallback onVideoOnly;

  @override
  Widget build(BuildContext context) {
    const settings = 'Open the Settings app, choose Safasifooo AI and turn on';
    final (icon, title, body) = switch (s.block) {
      CaptureBlock.unsupported => (
        Icons.phone_iphone_rounded,
        'Recording needs an iPhone',
        'This preview has no camera or GPS access. You can still see how '
            'recording looks with the sample journey.',
      ),
      CaptureBlock.camera => (
        Icons.no_photography_rounded,
        'The camera is turned off',
        '$settings Camera. You can still record a GPS survey.',
      ),
      CaptureBlock.location => (
        Icons.location_off_rounded,
        'Location is turned off',
        gpsOnly
            ? 'A GPS survey needs your position. $settings Location.'
            : '$settings Location to place what you record on the map.',
      ),
      CaptureBlock.storage => (
        Icons.sd_card_alert_rounded,
        'Not enough free space',
        'Free up at least 300 MB before recording.',
      ),
      _ => (
        Icons.error_outline_rounded,
        'Recording could not start',
        s.message ?? 'Try again. Your other trips are not affected.',
      ),
    };
    return SafeArea(
      child: Column(
        children: [
          STopBar(
            title: gpsOnly ? 'GPS survey' : 'Trip',
            onBack: () => leave(context),
          ),
          Expanded(
            child: StateMessage(
              icon: icon,
              title: title,
              body: body,
              action: Column(
                children: [
                  if (s.block == CaptureBlock.unsupported)
                    PrimaryButton(
                      label: 'Preview with the sample',
                      onTap: () => context.pushReplacement('/record?sample=1'),
                    )
                  else
                    PrimaryButton(label: 'Try again', onTap: onRetry),
                  if (s.block == CaptureBlock.location && !gpsOnly) ...[
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Record video without GPS',
                      onTap: onVideoOnly,
                    ),
                  ],
                  if (s.block == CaptureBlock.camera) ...[
                    const SizedBox(height: 12),
                    SecondaryButton(
                      label: 'Record a GPS survey',
                      onTap: () => context.pushReplacement('/record?mode=gps'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

({String text, Color color, IconData icon}) gpsStatus(
  RecordingState s, {
  DateTime? now,
}) {
  if (!s.locationAllowed) {
    return (text: 'GPS off', color: SColors.faint, icon: Icons.gps_off_rounded);
  }
  final f = s.fix, at = s.fixAt;
  final stale =
      at == null ||
      (now ?? DateTime.now()).difference(at) > const Duration(seconds: 4);
  if (f == null || stale) {
    return (
      text: f == null ? 'Finding GPS' : 'GPS lost',
      color: SColors.amber,
      icon: Icons.gps_not_fixed_rounded,
    );
  }
  if (s.reducedPrecision || f.haccM > 30) {
    return (
      text: s.reducedPrecision
          ? 'Precise GPS off'
          : 'Weak GPS ±${f.haccM.round()} m',
      color: SColors.amber,
      icon: Icons.near_me_rounded,
    );
  }
  return (
    text: switch (s.phase) {
      NativeState.recording => 'GPS recording',
      NativeState.paused => 'GPS paused',
      _ => 'GPS ready',
    },
    color: SColors.teal,
    icon: Icons.near_me_rounded,
  );
}

class _VideoBody extends ConsumerWidget {
  const _VideoBody({required this.c, required this.s, required this.onStop});
  final RecordingController c;
  final RecordingState s;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final set = ref.watch(settingsProvider);
    return LayoutBuilder(
      builder: (_, box) {
        final wide = box.maxWidth > box.maxHeight;
        final view = wide
            ? box.biggest
            : Size(box.maxWidth, box.maxHeight * .705);
        final src = s.aspect >= 1
            ? const Size(1280, 720)
            : const Size(720, 1280);
        final t = FrameTransform(src, view, fit: BoxFit.cover);
        final shown = [
          for (final b in s.boxes)
            if (b.confidence >= b.cls.threshold(set.minConfidence) &&
                (set.classes.isEmpty || set.classes.contains(b.cls)))
              b,
        ];
        final pad = MediaQuery.paddingOf(context);
        return Stack(
          children: [
            Positioned.fromRect(
              rect: Offset.zero & view,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    c.service.buildPreview(context),
                    if (s.phase != NativeState.paused)
                      CustomPaint(
                        painter: DetectionPainter(
                          detections: shown,
                          transform: t,
                        ),
                      ),
                    IgnorePointer(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              SColors.navyDeep.withValues(alpha: .78),
                              SColors.navyDeep.withValues(alpha: 0),
                              SColors.navyDeep.withValues(alpha: 0),
                              wide
                                  ? SColors.navyDeep.withValues(alpha: .85)
                                  : SColors.navyDeep,
                            ],
                            stops: const [0, .24, .68, 1],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned.fromRect(
              rect: Offset.zero & view,
              child: PinchZoom(controller: c),
            ),
            Positioned(
              left: pad.left + 18,
              right: pad.right + 18,
              top: pad.top + 10,
              child: _Header(s: s),
            ),
            if (c.service.isSample)
              Positioned(
                left: 0,
                right: 0,
                top: pad.top + 66,
                child: const Center(
                  child: SampleBadge(
                    label: 'Simulated camera, nothing is saved',
                  ),
                ),
              ),
            Positioned(
              left: pad.left,
              right: pad.right,
              bottom: pad.bottom + (wide ? 10 : 26),
              child: wide
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ZoomBar(controller: c, state: s),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            children: [
                              Expanded(
                                child: _Telemetry(s: s, settings: set),
                              ),
                              _Controls(
                                c: c,
                                s: s,
                                onStop: onStop,
                                compact: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        ZoomBar(controller: c, state: s),
                        const SizedBox(height: 14),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          child: _Telemetry(s: s, settings: set),
                        ),
                        SizedBox(height: box.maxHeight * .035),
                        _Controls(c: c, s: s, onStop: onStop),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.s});
  final RecordingState s;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (!s.active && s.phase != NativeState.finalizing)
        BarButton(
          icon: Icons.arrow_back_ios_new_rounded,
          label: 'Back',
          onTap: () => leave(context),
        ),
      const SLogo(size: 38, brackets: false),
      const SizedBox(width: 9),
      const Expanded(
        child: FittedBox(
          alignment: Alignment.centerLeft,
          fit: BoxFit.scaleDown,
          child: SWordmark(size: 21),
        ),
      ),
      const SizedBox(width: 8),
      GlassPill(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Dot(s.phase),
            const SizedBox(width: 8),
            Text(
              clock(s.recordedUs, hours: true),
              textScaler: TextScaler.noScaling,
              semanticsLabel: 'Recorded ${clock(s.recordedUs, hours: true)}',
              style: SText.number.copyWith(fontSize: 17),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Dot extends StatelessWidget {
  const _Dot(this.phase);
  final NativeState phase;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: SMotion.fast,
    width: 12,
    height: 12,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: switch (phase) {
        NativeState.recording => SColors.red,
        NativeState.paused => SColors.amber,
        _ => SColors.faint,
      },
    ),
  );
}

class _Telemetry extends StatelessWidget {
  const _Telemetry({required this.s, required this.settings});
  final RecordingState s;
  final AppSettings settings;
  @override
  Widget build(BuildContext context) {
    final g = gpsStatus(s);
    final sp = g.color == SColors.teal || (s.fix?.haccM ?? 99) <= 30
        ? s.fix?.speedMps
        : null;
    final stale = g.text == 'GPS lost' || g.text == 'Finding GPS';
    final v = sp == null || sp < 0 || stale ? null : settings.speed(sp * 3.6);
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2);
    return Row(
      children: [
        Expanded(
          flex: 9,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: v == null ? '–' : '${v.round()}',
                    style: SText.speed,
                  ),
                  TextSpan(
                    text: ' ${settings.speedLabel}',
                    style: SText.body.copyWith(fontSize: 20),
                  ),
                ],
              ),
              textScaler: scaler,
              semanticsLabel: v == null
                  ? 'Speed not available'
                  : '${v.round()} ${settings.speedLabel}',
            ),
          ),
        ),
        Container(
          width: 1,
          height: 42,
          margin: const EdgeInsets.symmetric(horizontal: 14),
          color: const Color(0xFF2B3D4F),
        ),
        Expanded(
          flex: 11,
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: g.color.withValues(alpha: .24),
                ),
                child: Icon(g.icon, color: g.color, size: 20),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    g.text,
                    textScaler: scaler,
                    maxLines: 1,
                    style: SText.body.copyWith(fontSize: 17),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.c,
    required this.s,
    required this.onStop,
    this.compact = false,
  });
  final RecordingController c;
  final RecordingState s;
  final VoidCallback onStop;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ready = s.phase == NativeState.ready;
    final busy =
        s.phase == NativeState.finalizing || s.phase == NativeState.preparing;
    final gap = SizedBox(width: compact ? 22 : 48);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleButton(
          icon: Icons.photo_camera_outlined,
          label: 'Take photo',
          onTap: s.active ? c.snapshot : null,
        ),
        gap,
        if (busy)
          const SizedBox(
            width: 76,
            height: 76,
            child: Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(strokeWidth: 4),
            ),
          )
        else
          Pressable(
            label: ready ? 'Start recording' : 'Stop recording',
            onTap: ready
                ? () {
                    HapticFeedback.heavyImpact();
                    c.start(defaultTitle());
                  }
                : onStop,
            child: RecordRing(size: 76, stop: !ready),
          ),
        gap,
        CircleButton(
          icon: s.phase == NativeState.paused
              ? Icons.play_arrow_rounded
              : Icons.pause_rounded,
          label: s.phase == NativeState.paused ? 'Resume' : 'Pause',
          onTap: s.active ? c.togglePause : null,
        ),
      ],
    );
  }
}

String defaultTitle() {
  final h = DateTime.now().hour;
  return h < 5
      ? 'Night trip'
      : h < 12
      ? 'Morning trip'
      : h < 18
      ? 'Afternoon trip'
      : 'Evening trip';
}

/// GPS survey: no camera, with waypoints, notes and optional photos.
class _GpsBody extends ConsumerWidget {
  const _GpsBody({required this.c, required this.s, required this.onStop});
  final RecordingController c;
  final RecordingState s;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final set = ref.watch(settingsProvider);
    final f = s.fix;
    Widget tile(String l, String v) => Expanded(
      child: SCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l, style: SText.caption),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(v, style: SText.metric.copyWith(fontSize: 23)),
            ),
          ],
        ),
      ),
    );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 16),
        child: Column(
          children: [
            _Header(s: s),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 18),
                      _Telemetry(s: s, settings: set),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          tile('Distance', set.distance(s.distanceM)),
                          const SizedBox(width: 12),
                          tile(
                            'Elevation',
                            f?.altitudeM == null
                                ? '–'
                                : '${f!.altitudeM!.round()} m',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          tile(
                            'Accuracy',
                            f == null ? '–' : '±${f.haccM.round()} m',
                          ),
                          const SizedBox(width: 12),
                          tile(
                            'Heading',
                            f?.courseDeg == null || f!.courseDeg! < 0
                                ? '–'
                                : '${compass(f.courseDeg!)} ${f.courseDeg!.round()}°',
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        alignment: WrapAlignment.center,
                        children: [
                          SecondaryButton(
                            icon: Icons.add_location_alt_rounded,
                            label: 'Waypoint',
                            onTap: s.active
                                ? () => c.note('waypoint', '')
                                : null,
                          ),
                          SecondaryButton(
                            icon: Icons.edit_note_rounded,
                            label: 'Note',
                            onTap: s.active
                                ? () async {
                                    final t = await askText(
                                      context,
                                      'Add a note',
                                      '',
                                    );
                                    if (t != null) await c.note('note', t);
                                  }
                                : null,
                          ),
                          SecondaryButton(
                            icon: Icons.photo_camera_outlined,
                            label: 'Photo',
                            onTap: s.active ? _photo : null,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            _GpsControls(c: c, s: s, onStop: onStop),
          ],
        ),
      ),
    );
  }

  Future<void> _photo() async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera);
    if (x != null) await c.note('photo', x.path);
  }
}

class _GpsControls extends StatelessWidget {
  const _GpsControls({required this.c, required this.s, required this.onStop});
  final RecordingController c;
  final RecordingState s;
  final VoidCallback onStop;
  @override
  Widget build(BuildContext context) {
    if (s.phase == NativeState.ready) {
      return PrimaryButton(
        label: 'Start survey',
        icon: Icons.near_me_rounded,
        onTap: () => c.start('GPS survey'),
      );
    }
    if (!s.active) {
      return const SizedBox(
        height: 56,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Pressable(
          label: 'Stop survey',
          onTap: onStop,
          child: const RecordRing(size: 76, stop: true),
        ),
        const SizedBox(width: 40),
        CircleButton(
          icon: s.phase == NativeState.paused
              ? Icons.play_arrow_rounded
              : Icons.pause_rounded,
          label: s.phase == NativeState.paused ? 'Resume' : 'Pause',
          onTap: c.togglePause,
        ),
      ],
    );
  }
}
