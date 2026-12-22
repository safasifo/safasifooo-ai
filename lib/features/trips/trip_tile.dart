import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/components.dart';
import '../replay/replay_screen.dart' show AssetThumb;
import 'trip_actions.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String formatDate(int utcUs) {
  final d = DateTime.fromMicrosecondsSinceEpoch(utcUs, isUtc: true).toLocal();
  return '${d.day} ${_months[d.month - 1]} ${d.year}, '
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

String pathFor(TripSummary t) =>
    t.mode == TripMode.photo ? '/photo/${t.id}' : '/trip/${t.id}';

class TripTile extends ConsumerWidget {
  const TripTile(this.trip, {super.key});
  final TripSummary trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = trip;
    final progress = ref.watch(processorProvider)[t.id];
    final set = ref.watch(settingsProvider);
    final (String, Color)? state = progress != null
        ? (progress == 0 ? 'Waiting for analysis' : 'Analysing ${(progress * 100).round()}%', SColors.teal)
        : t.state == TripState.recoverable
        ? ('Recovered, part may be missing', SColors.amber)
        : switch (t.analysis) {
            AnalysisState.pending => ('Not analysed', SColors.amber),
            AnalysisState.running => ('Analysis interrupted', SColors.amber),
            AnalysisState.partial => ('Partly analysed', SColors.amber),
            AnalysisState.failed => ('Analysis failed', SColors.amber),
            _ => null,
          };
    final meta = [
      if (t.mode != TripMode.photo) clock(t.durationUs),
      if (t.mode != TripMode.photo) set.distance(t.distanceM),
      if (t.gapCount > 0) '${t.gapCount} ${t.gapCount == 1 ? 'gap' : 'gaps'}',
    ].join('  ·  ');
    return Pressable(
      label: '${t.title}, ${formatDate(t.startedUtcUs)}, $meta'
          '${state == null ? '' : ', ${state.$1}'}',
      onTap: () => context.push(pathFor(t)),
      child: SCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            AssetThumb(path: t.thumbnailPath, cls: null, width: 104, height: 72),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: SText.body.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    t.isDemo && t.id == dubaiDemoId
                        ? 'Simulated drive'
                        : formatDate(t.startedUtcUs),
                    style: SText.caption,
                  ),
                  if (meta.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      meta,
                      style: SText.small.copyWith(
                        color: SColors.white,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  if (state != null) ...[
                    const SizedBox(height: 4),
                    Text(state.$1, style: SText.caption.copyWith(color: state.$2)),
                  ],
                  if (progress != null && progress > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 3,
                        backgroundColor: SColors.track,
                      ),
                    ),
                ],
              ),
            ),
            Pressable(
              label: 'More for ${t.title}',
              onTap: () => showTripMenu(context, ref, t),
              child: const SizedBox(
                width: 44,
                height: 56,
                child: Icon(Icons.more_vert_rounded, color: SColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
