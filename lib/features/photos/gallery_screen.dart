import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../domain/models.dart';
import '../../platform/files.dart';
import '../../widgets/components.dart';
import '../replay/replay_screen.dart' show leave;

/// One picture: a Smart Photo, or a photo taken during a trip.
typedef GalleryItem = ({
  String path,
  String tripId,
  String title,
  int? atUs,
  bool fromTrip,
});

final galleryProvider = FutureProvider.autoDispose<List<GalleryItem>>((
  ref,
) async {
  final trips = await ref.watch(tripsProvider(false).future);
  final repo = ref.watch(repositoryProvider);
  final out = <GalleryItem>[];
  for (final t in trips) {
    final d = await repo.loadTrip(t.id);
    if (d == null) continue;
    if (t.mode == TripMode.photo) {
      final p = d.timeline.segments.firstOrNull?.mediaPath;
      if (p != null) {
        out.add((
          path: p,
          tripId: t.id,
          title: t.title,
          atUs: null,
          fromTrip: false,
        ));
      }
      continue;
    }
    for (final e in d.events) {
      final p = e.details['path'];
      if (e.kind != 'snapshot' || p is! String) continue;
      out.add((
        path: p,
        tripId: t.id,
        title: t.title,
        atUs: e.segmentId == null
            ? null
            : d.timeline.toPlayback(e.segmentId!, e.localUs),
        fromTrip: true,
      ));
    }
  }
  return out;
});

class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          STopBar(title: 'Photos', onBack: () => leave(context)),
          Expanded(
            child: ref
                .watch(galleryProvider)
                .when(
                  loading: () => const StateMessage(
                    icon: Icons.photo_library_rounded,
                    title: 'Loading photos',
                    loading: true,
                  ),
                  error: (_, _) => StateMessage(
                    icon: Icons.error_outline_rounded,
                    title: 'Photos could not be read',
                    action: SecondaryButton(
                      label: 'Try again',
                      onTap: () => ref.invalidate(galleryProvider),
                    ),
                  ),
                  data: (l) => l.isEmpty
                      ? StateMessage(
                          icon: Icons.photo_library_outlined,
                          title: 'No photos yet',
                          body:
                              'Smart photos and pictures taken during a trip '
                              'are collected here.',
                          action: SecondaryButton(
                            label: 'Take a smart photo',
                            onTap: () => context.push('/smart-photo'),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 190,
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                              ),
                          itemCount: l.length,
                          itemBuilder: (_, i) => _Tile(l[i]),
                        ),
                ),
          ),
        ],
      ),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile(this.p);
  final GalleryItem p;
  @override
  Widget build(BuildContext context) {
    final img = FileStore.image(p.path);
    return Pressable(
      label: p.fromTrip
          ? 'Photo from ${p.title}${p.atUs == null ? '' : ' at ${clock(p.atUs!)}'}'
          : 'Smart photo ${p.title}',
      onTap: () => context.push(
        p.fromTrip
            ? '/trip/${p.tripId}${p.atUs == null ? '' : '?t=${p.atUs}'}'
            : '/photo/${p.tripId}',
      ),
      child: ClipRRect(
        borderRadius: SRadius.tile,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: SColors.surface),
            if (img != null)
              Image(
                image: ResizeImage(img, width: 480),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.broken_image_rounded,
                  color: SColors.faint,
                ),
              ),
            if (p.fromTrip)
              Positioned(
                left: 8,
                bottom: 8,
                child: GlassPill(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  child: Text(
                    p.atUs == null ? 'Trip' : clock(p.atUs!),
                    style: SText.caption.copyWith(color: SColors.white),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
