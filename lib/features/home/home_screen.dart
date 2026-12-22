import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../platform/files.dart';
import '../../widgets/brand.dart';
import '../../widgets/components.dart';
import '../trips/trip_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(tripsProvider(false)).value ?? const <TripSummary>[];
    final demo = ref.watch(tripsProvider(true)).value ?? const <TripSummary>[];
    final dubai = demo.where((t) => t.id == dubaiDemoId).firstOrNull;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Row(
            children: [
              const SLogo(size: 38, brackets: false),
              const SizedBox(width: 10),
              const Expanded(child: SWordmark(size: 23)),
              BarButton(
                icon: Icons.settings_rounded,
                label: 'Settings',
                onTap: () => context.push('/settings'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _StartTrip(onTap: () => context.push('/record')),
          const SizedBox(height: 12),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _Quick(
                    icon: Icons.photo_camera_rounded,
                    title: 'Smart photo',
                    body: 'Detect and place',
                    onTap: () => context.push('/smart-photo'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Quick(
                    icon: Icons.near_me_rounded,
                    title: 'GPS survey',
                    body: 'Route without video',
                    onTap: () => context.push('/record?mode=gps'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),
          if (dubai != null) ...[
            const Text('See it in action', style: SText.title),
            const SizedBox(height: 12),
            _DemoCard(dubai),
            const SizedBox(height: 26),
          ],
          Row(
            children: [
              const Expanded(child: Text('Recent trips', style: SText.title)),
              if (mine.isNotEmpty)
                Pressable(
                  label: 'All trips',
                  onTap: () => context.go('/trips'),
                  child: SizedBox(
                    height: 44,
                    child: Center(
                      child: Text(
                        'See all',
                        style: SText.body.copyWith(color: SColors.teal),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (mine.isEmpty)
            const SCard(
              child: Row(
                children: [
                  Icon(Icons.add_road_rounded, color: SColors.teal, size: 30),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Your recordings appear here. They stay on this iPhone.',
                      style: SText.small,
                    ),
                  ),
                ],
              ),
            )
          else
            for (final t in mine.take(3))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TripTile(t),
              ),
        ],
      ),
    );
  }
}

class _StartTrip extends StatelessWidget {
  const _StartTrip({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Start trip. Record video, GPS and objects together',
    onTap: onTap,
    child: ClipRRect(
      borderRadius: SRadius.card,
      child: SizedBox(
        height: 150 + MediaQuery.textScalerOf(context).scale(46),
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/welcome.jpg',
                fit: BoxFit.cover,
                alignment: const Alignment(0, .42),
                excludeFromSemantics: true,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x22040C15), Color(0xF2040C15)],
                    stops: [.1, .95],
                  ),
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Start trip',
                          style: SText.large.copyWith(fontSize: 27),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Record video, GPS and objects together',
                          style: SText.small.copyWith(color: SColors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  const RecordRing(size: 64),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// White ring with a red centre, as on the recording screen.
class RecordRing extends StatelessWidget {
  const RecordRing({super.key, this.size = 72, this.stop = false});
  final double size;
  final bool stop;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: SColors.white, width: size * .045),
    ),
    child: AnimatedContainer(
      duration: SMotion.normal,
      curve: SMotion.curve,
      width: stop ? size * .42 : size * .76,
      height: stop ? size * .42 : size * .76,
      decoration: BoxDecoration(
        color: SColors.red,
        borderRadius: BorderRadius.circular(stop ? size * .09 : size),
      ),
    ),
  );
}

class _Quick extends StatelessWidget {
  const _Quick({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String body;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    label: '$title. $body',
    onTap: onTap,
    child: SCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SColors.teal.withValues(alpha: .15),
            ),
            child: Icon(icon, color: SColors.teal, size: 22),
          ),
          const SizedBox(height: 12),
          Text(title, style: SText.heading),
          Text(body, style: SText.caption),
        ],
      ),
    ),
  );
}

class _DemoCard extends StatelessWidget {
  const _DemoCard(this.t);
  final TripSummary t;
  @override
  Widget build(BuildContext context) => Pressable(
    label: 'Open demo. ${t.title}. Simulated sample',
    onTap: () => context.push('/trip/${t.id}'),
    child: SCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: SRadius.card,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 2.3,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (FileStore.image(t.thumbnailPath) case final img?)
                    Image(image: img, fit: BoxFit.cover, excludeFromSemantics: true),
                  Center(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0x73102030),
                        border: Border.all(color: SColors.white, width: 2.4),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        size: 34,
                        color: SColors.white,
                      ),
                    ),
                  ),
                  const Positioned(
                    left: 12,
                    top: 12,
                    child: SampleBadge(label: 'Simulated sample'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Open demo', style: SText.heading),
                        const SizedBox(height: 2),
                        Text(t.title, style: SText.small),
                      ],
                    ),
                  ),
                  Text(
                    clock(t.durationUs),
                    style: SText.number.copyWith(color: SColors.teal),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
