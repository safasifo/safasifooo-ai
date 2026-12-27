import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/settings.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../platform/files.dart';
import '../../platform/survey_service.dart';
import '../../widgets/asset_icons.dart';
import '../../widgets/components.dart';
import '../map/map_style.dart';
import '../replay/replay_screen.dart' show leave;
import '../trips/trip_actions.dart';

final _storageProvider = FutureProvider.autoDispose<(int, Capabilities)>((
  ref,
) async {
  return (
    await FileStore.usedBytes(),
    await ref.watch(surveyServiceProvider).capabilities(),
  );
});

String formatBytes(int b) => b < 1e6
    ? '${(b / 1e3).round()} KB'
    : b < 1e9
    ? '${(b / 1e6).round()} MB'
    : '${(b / 1e9).toStringAsFixed(1)} GB';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(settingsProvider);
    void save(AppSettings n) => ref.read(settingsProvider.notifier).set(n);
    final store = ref.watch(_storageProvider).value;
    final native = ref.watch(surveyServiceProvider).isSupported;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            STopBar(title: 'Settings', onBack: () => leave(context)),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
                children: [
                  _Section('Objects', [
                    const Text(
                      'Show only these. Nothing selected shows everything.',
                      style: SText.small,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final k in AssetClass.values)
                          SChip(
                            icon: k.icon,
                            label: k.plural,
                            selected: s.classes.contains(k),
                            onTap: () => save(
                              s.copyWith(
                                classes: s.classes.contains(k)
                                    ? ({...s.classes}..remove(k))
                                    : {...s.classes, k},
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Confidence at least ${(s.minConfidence * 100).round()}%',
                      style: SText.body,
                    ),
                    Slider(
                      value: s.minConfidence,
                      min: AppSettings.inferenceCutoff,
                      max: .95,
                      divisions: 14,
                      label: '${(s.minConfidence * 100).round()}%',
                      onChanged: (v) => save(s.copyWith(minConfidence: v)),
                    ),
                    Text(
                      'Changes what is shown. Stored results stay complete. Trees, '
                      'billboards and buildings score lower, so they show from '
                      '${(AssetClass.tree.threshold(s.minConfidence) * 100).round()}%.',
                      style: SText.caption,
                    ),
                  ]),
                  _Section('Recording', [
                    _Toggle(
                      'Find objects while recording',
                      'Off saves battery. Objects are then found afterwards.',
                      s.liveDetection,
                      (v) => save(s.copyWith(liveDetection: v)),
                    ),
                    const SizedBox(height: 14),
                    _Toggle(
                      'Full HD video',
                      'Off records 720p in about half the space.',
                      s.fullHd,
                      (v) => save(s.copyWith(fullHd: v)),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Sound is never recorded.',
                      style: SText.caption,
                    ),
                  ]),
                  _Section('Units', [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SegmentedPill(
                        options: const {
                          SpeedUnit.kmh: 'Kilometres',
                          SpeedUnit.mph: 'Miles',
                        },
                        value: s.unit,
                        onChanged: (v) => save(s.copyWith(unit: v)),
                      ),
                    ),
                  ]),
                  _Section('Offline maps', [
                    for (final r in mapRegions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.offline_pin_rounded,
                              color: SColors.teal,
                              size: 21,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(r.name, style: SText.body)),
                            const Text('Included', style: SText.small),
                          ],
                        ),
                      ),
                    const Text(
                      'Elsewhere a coordinate grid is shown. Routes and '
                      'positions still work.',
                      style: SText.caption,
                    ),
                  ]),
                  _Section('Storage', [
                    _Line(
                      'Recordings',
                      !native
                          ? 'iPhone only'
                          : store == null
                          ? '…'
                          : formatBytes(store.$1),
                    ),
                    if (native && store != null)
                      _Line(
                        'Free on this iPhone',
                        formatBytes(store.$2.freeBytes),
                      ),
                    const SizedBox(height: 6),
                    const Text(
                      'Recordings are kept until you delete them. They are not '
                      'uploaded and are left out of iPhone backups.',
                      style: SText.caption,
                    ),
                    const SizedBox(height: 14),
                    SecondaryButton(
                      label: 'Delete all my recordings',
                      icon: Icons.delete_rounded,
                      destructive: true,
                      onTap: () => _deleteAll(context, ref),
                    ),
                  ]),
                  if (native && store != null)
                    _Section('Diagnostics', [
                      _Line(
                        'Object detector',
                        store.$2.modelReady ? 'Ready' : 'Not available',
                      ),
                      if (store.$2.modelError != null)
                        Text(store.$2.modelError!, style: SText.caption),
                      _Line(
                        'Model file',
                        store.$2.modelSha256 == null
                            ? 'Not checked'
                            : store.$2.modelSha256 == bundledModel.sha256
                            ? 'Verified'
                            : 'Does not match',
                      ),
                      _Line(
                        'Temperature',
                        const ['Normal', 'Warm', 'Hot', 'Critical'][store
                            .$2
                            .thermalLevel
                            .clamp(0, 3)],
                      ),
                    ]),
                  Pressable(
                    label: 'About Safasifooo AI',
                    onTap: () => context.push('/about'),
                    child: const SCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'About Safasifooo AI',
                              style: SText.heading,
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: SColors.faint,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAll(BuildContext context, WidgetRef ref) async {
    final trips = await ref.read(tripsProvider(false).future);
    if (!context.mounted) return;
    if (trips.isEmpty) {
      return showMessage(context, 'There is nothing to delete');
    }
    final ok = await confirm(
      context,
      title: 'Delete ${trips.length} recordings?',
      body:
          'All your trips, photos, surveys and reviewed positions are removed '
          'from this iPhone. This cannot be undone.',
      action: 'Delete all',
    );
    if (!ok) return;
    for (final t in trips) {
      await ref.read(processorProvider.notifier).delete(t.id);
    }
    ref.invalidate(_storageProvider);
    if (context.mounted) showMessage(context, 'All recordings were deleted');
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: SCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: SText.heading),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    ),
  );
}

class _Toggle extends StatelessWidget {
  const _Toggle(this.title, this.body, this.value, this.onChanged);
  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: SText.body),
              Text(body, style: SText.caption),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeTrackColor: SColors.teal,
          thumbColor: const WidgetStatePropertyAll(SColors.white),
        ),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  const _Line(this.name, this.value);
  final String name;
  final String value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        Expanded(child: Text(name, style: SText.body)),
        Text(value, style: SText.number.copyWith(color: SColors.muted)),
      ],
    ),
  );
}
