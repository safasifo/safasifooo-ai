import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/geo.dart';
import '../../domain/models.dart';
import '../../domain/trip_data.dart';
import '../../widgets/components.dart';
import '../map/map_model.dart';
import '../map/survey_map.dart';
import '../replay/replay_screen.dart' show AssetThumb, leave, compass;
import '../trips/trip_actions.dart';
import '../trips/trip_tile.dart' show formatDate;

final _historyProvider = FutureProvider.autoDispose
    .family<List<AssetRevision>, (String, String)>(
      (ref, k) =>
          ref.watch(repositoryProvider).revisionHistory(k.$1, k.$2),
    );

/// Everything known about one object, and the place to correct its position.
class AssetScreen extends ConsumerStatefulWidget {
  const AssetScreen({
    super.key,
    required this.tripId,
    required this.observationKey,
  });
  final String tripId;
  final String observationKey;
  @override
  ConsumerState<AssetScreen> createState() => _AssetScreenState();
}

class _AssetScreenState extends ConsumerState<AssetScreen> {
  bool _editing = false;
  GeoPoint? _draft;
  bool _saving = false;

  void _refresh() {
    ref
      ..invalidate(tripProvider(widget.tripId))
      ..invalidate(scopeProvider)
      ..invalidate(_historyProvider((widget.tripId, widget.observationKey)));
  }

  Future<void> _save(Observation o) async {
    final p = _draft;
    if (p == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(repositoryProvider)
          .addRevision(
            widget.tripId,
            o.key,
            point: p,
            label: o.reviewed?.label ?? o.cls.label,
            source: 'manual',
          );
      _refresh();
      if (!mounted) return;
      setState(() {
        _editing = false;
        _draft = null;
      });
      showMessage(context, 'Reviewed position saved');
    } catch (_) {
      if (mounted) showMessage(context, 'The position could not be saved');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(tripProvider(widget.tripId));
    final d = trip.value;
    final o = d?.observation(widget.observationKey);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            STopBar(title: o?.cls.label ?? 'Object', onBack: () => leave(context)),
            Expanded(
              child: d == null && trip.isLoading
                  ? const StateMessage(
                      icon: Icons.place_rounded,
                      title: 'Opening object',
                      loading: true,
                    )
                  : o == null
                  ? const StateMessage(
                      icon: Icons.search_off_rounded,
                      title: 'This object is no longer here',
                      body: 'The trip was analysed again since you opened it.',
                    )
                  : _body(d!, o),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body(TripData d, Observation o) {
    final l = o.location;
    final reviewed = o.reviewed?.point;
    final shown = _draft ?? reviewed;
    final set = ref.watch(settingsProvider);
    final history =
        ref.watch(_historyProvider((widget.tripId, o.key))).value ?? const [];
    String coord(GeoPoint p) =>
        '${p.lat.toStringAsFixed(6)}, ${p.lon.toStringAsFixed(6)}';
    final photo = d.summary.mode == TripMode.photo;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
      children: [
        AspectRatio(
          aspectRatio: 1.63,
          child: AssetThumb(path: o.thumbnailPath, cls: o.cls),
        ),
        const SizedBox(height: 14),
        SCard(
          child: Column(
            children: [
              _Fact(
                'Confidence',
                '${(o.confidence * 100).round()}%',
                color: SColors.teal,
              ),
              if (!photo) _Fact('Best seen at', clock(o.playbackUs)),
              if (!photo) _Fact('Seen in', '${o.hits} analysed frames'),
              _Fact(
                'Seen from',
                l == null ? 'GPS unavailable' : coord(l.point),
              ),
              if (l != null) ...[
                _Fact(
                  'GPS quality',
                  '${l.method.label}, ±${l.haccM < 1 ? l.haccM.toStringAsFixed(1) : l.haccM.round()} m',
                ),
                if (l.speedKmh != null)
                  _Fact(
                    'Phone speed',
                    '${set.speed(l.speedKmh!).round()} ${set.speedLabel}',
                  ),
                if (l.courseDeg != null)
                  _Fact(
                    'Phone heading',
                    '${compass(l.courseDeg!)} ${l.courseDeg!.round()}°',
                  ),
              ],
              _Fact('Detected by', d.modelName ?? 'Unknown', last: true),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SCard(
          borderColor: _editing ? SColors.amber : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Position', style: SText.heading),
              const SizedBox(height: 4),
              Text(
                _editing
                    ? 'Tap the map where the ${o.cls.label.toLowerCase()} really stands.'
                    : reviewed != null
                    ? 'The amber square is the position you reviewed. The '
                          'circle is where the phone was.'
                    : 'The circle is where the phone was, not where the '
                          '${o.cls.label.toLowerCase()} is.',
                style: SText.small,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: _editing ? 340 : 230,
                child: ClipRRect(
                  borderRadius: SRadius.tile,
                  child: ref.watch(surveyMapProvider)(
                    MapContent(
                      travelled: [
                        for (final p in d.timeline.routePieces)
                          [for (final f in p.fixes) f.point],
                      ],
                      points: [
                        if (l != null)
                          MapPoint(
                            key: 'observer',
                            point: l.point,
                            cls: o.cls,
                            selected: true,
                          ),
                        if (shown != null)
                          MapPoint(
                            key: 'reviewed',
                            point: shown,
                            cls: o.cls,
                            reviewed: true,
                          ),
                      ],
                    ),
                    initialBounds: _around(l?.point ?? shown),
                    onTap: _editing
                        ? (p, _) => setState(() => _draft = p)
                        : null,
                  ),
                ),
              ),
              if (shown != null) ...[
                const SizedBox(height: 12),
                Text(
                  _draft != null ? 'New position' : 'Reviewed position',
                  style: SText.caption,
                ),
                Text(coord(shown), style: SText.number),
                if (l != null)
                  Text(
                    '${distanceM(l.point, shown).round()} m from the phone',
                    style: SText.caption,
                  ),
              ],
              const SizedBox(height: 14),
              if (_editing)
                Row(
                  children: [
                    Expanded(
                      child: SecondaryButton(
                        label: 'Cancel',
                        onTap: () => setState(() {
                          _editing = false;
                          _draft = null;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: PrimaryButton(
                        label: 'Save',
                        height: 50,
                        onTap: _draft == null || _saving ? null : () => _save(o),
                      ),
                    ),
                  ],
                )
              else if (o.cls.isStationary)
                SecondaryButton(
                  icon: Icons.edit_location_alt_rounded,
                  label: reviewed == null
                      ? 'Set the real position'
                      : 'Correct the position',
                  onTap: () => setState(() => _editing = true),
                )
              else
                Text(
                  '${o.cls.plural} move, so they do not get a fixed position.',
                  style: SText.caption,
                ),
              if (!_editing && history.isNotEmpty) ...[
                const SizedBox(height: 10),
                SecondaryButton(
                  icon: Icons.undo_rounded,
                  label: 'Undo last change',
                  onTap: () async {
                    await ref
                        .read(repositoryProvider)
                        .undoRevision(widget.tripId, o.key);
                    _refresh();
                  },
                ),
              ],
            ],
          ),
        ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 14),
          SCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Changes', style: SText.heading),
                for (final r in history.reversed)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text(
                      '${formatDate(r.createdUtcUs)}\n'
                      '${r.point == null ? 'Reviewed position removed' : coord(r.point!)}'
                      '${r.source == 'manual' ? '' : ' (${r.source})'}',
                      style: SText.small,
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        if (!photo)
          PrimaryButton(
            label: 'Show in replay',
            icon: Icons.play_arrow_rounded,
            onTap: () => context.go(
              '/trip/${d.summary.id}?t=${o.playbackUs}&select=${Uri.encodeQueryComponent(o.key)}',
            ),
          ),
        const SizedBox(height: 10),
        SecondaryButton(
          icon: Icons.ios_share_rounded,
          label: 'Export this trip',
          onTap: () => showExportSheet(context, d),
        ),
      ],
    );
  }

  static GeoBounds? _around(GeoPoint? p) => p == null
      ? null
      : GeoBounds(p.lon - .0011, p.lat - .0008, p.lon + .0011, p.lat + .0008);
}

class _Fact extends StatelessWidget {
  const _Fact(this.name, this.value, {this.color, this.last = false});
  final String name;
  final String value;
  final Color? color;
  final bool last;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: last
        ? null
        : const BoxDecoration(
            border: Border(bottom: BorderSide(color: SColors.hairline, width: .7)),
          ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: SText.small),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: SText.number.copyWith(fontSize: 14.5, color: color),
          ),
        ),
      ],
    ),
  );
}
