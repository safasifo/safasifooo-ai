import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../widgets/components.dart';
import '../capture/capture_sheet.dart';
import 'trip_tile.dart';

class TripsScreen extends ConsumerStatefulWidget {
  const TripsScreen({super.key});
  @override
  ConsumerState<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends ConsumerState<TripsScreen> {
  TripMode? _mode;

  @override
  Widget build(BuildContext context) {
    final mine = ref.watch(tripsProvider(false));
    final demo = ref.watch(tripsProvider(true)).value ?? const [];
    return SafeArea(
      bottom: false,
      child: mine.when(
        loading: () => const StateMessage(
          icon: Icons.route_rounded,
          title: 'Loading trips',
          loading: true,
        ),
        error: (_, _) => StateMessage(
          icon: Icons.error_outline_rounded,
          title: 'Trips could not be read',
          action: SecondaryButton(
            label: 'Try again',
            onTap: () => ref.invalidate(tripsProvider(false)),
          ),
        ),
        data: (all) {
          final shown = [
            for (final t in all)
              if (_mode == null || t.mode == _mode) t,
          ];
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              Row(
                children: [
                  const Expanded(child: Text('Trips', style: SText.large)),
                  BarButton(
                    icon: Icons.photo_library_rounded,
                    label: 'Photo gallery',
                    onTap: () => context.push('/gallery'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (all.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final m in [null, ...TripMode.values])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: SChip(
                            label: m?.label ?? 'All',
                            selected: _mode == m,
                            onTap: () => setState(() => _mode = m),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              for (final t in shown)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TripTile(t),
                ),
              if (shown.isEmpty)
                SCard(
                  child: StateMessage(
                    icon: Icons.add_road_rounded,
                    title: all.isEmpty
                        ? 'No recordings yet'
                        : 'Nothing recorded in this mode',
                    body: 'Your trips, photos and surveys stay on this iPhone.',
                    action: SecondaryButton(
                      label: 'Start a recording',
                      onTap: () => showCaptureSheet(context),
                    ),
                  ),
                ),
              const SizedBox(height: 26),
              const Wrap(
                spacing: 10,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('Sample journeys', style: SText.title),
                  SampleBadge(),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Kept apart from your own recordings and totals.',
                style: SText.small,
              ),
              const SizedBox(height: 12),
              for (final t in demo)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TripTile(t),
                ),
            ],
          );
        },
      ),
    );
  }
}
