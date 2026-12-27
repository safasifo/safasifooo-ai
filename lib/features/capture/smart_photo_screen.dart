import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../platform/survey_service.dart';
import '../../widgets/components.dart';
import '../replay/detection_overlay.dart';
import '../replay/replay_screen.dart' show leave;
import 'recording_controller.dart';
import 'recording_screen.dart' show gpsStatus;
import 'zoom.dart';

class SmartPhotoScreen extends ConsumerStatefulWidget {
  const SmartPhotoScreen({super.key});
  @override
  ConsumerState<SmartPhotoScreen> createState() => _SmartPhotoScreenState();
}

class _SmartPhotoScreenState extends ConsumerState<SmartPhotoScreen> {
  late final RecordingController _c;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _c = RecordingController(
      ref.read(surveyServiceProvider),
      ref.read(settingsProvider),
      gpsOnly: false,
    )..prepare(withoutLocation: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _finish(Future<PhotoResult> Function(String id) make) async {
    if (_busy) return;
    setState(() => _busy = true);
    final id = const Uuid().v4();
    try {
      await make(id);
      final done = await ref
          .read(processorProvider.notifier)
          .importJournal('trips/$id/journal.jsonl');
      if (!mounted) return;
      if (done == null) throw StateError('import');
      context.pushReplacement('/photo/$done');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showMessage(
        context,
        e is PlatformException && e.message != null
            ? e.message!
            : 'The photo could not be analysed. Try again.',
      );
    }
  }

  Future<void> _import() async {
    // Full metadata keeps the original EXIF time and place.
    final x = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: true,
    );
    if (x == null) return;
    await _finish((id) => _c.service.importPhoto(id, x.path));
  }

  @override
  Widget build(BuildContext context) {
    final minConfidence = ref.watch(settingsProvider).minConfidence;
    return Scaffold(
      backgroundColor: SColors.navyDeep,
      body: ValueListenableBuilder(
        valueListenable: _c,
        builder: (context, s, _) {
          final blocked = s.block != CaptureBlock.none;
          final unsupported = s.block == CaptureBlock.unsupported;
          final g = gpsStatus(s);
          return SafeArea(
            child: Column(
              children: [
                STopBar(title: 'Smart photo', onBack: () => leave(context)),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: ClipRRect(
                      borderRadius: SRadius.card,
                      child: blocked
                          ? ColoredBox(
                              color: SColors.card,
                              child: StateMessage(
                                icon: unsupported
                                    ? Icons.phone_iphone_rounded
                                    : Icons.no_photography_rounded,
                                title: unsupported
                                    ? 'Smart photo needs an iPhone'
                                    : 'The camera is not available',
                                body: unsupported
                                    ? 'Detection runs on the iPhone itself.'
                                    : 'You can still import a picture, or allow '
                                          'the camera in the Settings app.',
                              ),
                            )
                          : LayoutBuilder(
                              builder: (_, box) => Stack(
                                fit: StackFit.expand,
                                children: [
                                  _c.service.buildPreview(context),
                                  CustomPaint(
                                    painter: DetectionPainter(
                                      detections: [
                                        for (final b in s.boxes)
                                          if (b.confidence >=
                                              b.cls.threshold(minConfidence))
                                            b,
                                      ],
                                      transform: FrameTransform(
                                        s.aspect >= 1
                                            ? const Size(1280, 720)
                                            : const Size(720, 1280),
                                        box.biggest,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    left: 12,
                                    top: 12,
                                    child: GlassPill(
                                      child: Row(
                                        children: [
                                          Icon(
                                            g.icon,
                                            size: 16,
                                            color: g.color,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(g.text, style: SText.small),
                                        ],
                                      ),
                                    ),
                                  ),
                                  PinchZoom(controller: _c),
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    bottom: 12,
                                    child: Center(
                                      child: ZoomBar(controller: _c, state: s),
                                    ),
                                  ),
                                  if (_busy)
                                    const ColoredBox(
                                      color: Color(0x99040C15),
                                      child: StateMessage(
                                        icon: Icons.auto_awesome_rounded,
                                        title: 'Finding objects',
                                        loading: true,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CircleButton(
                        icon: Icons.photo_library_outlined,
                        label: 'Import a photo',
                        onTap: unsupported || _busy ? null : _import,
                      ),
                      Pressable(
                        label: 'Take photo',
                        onTap: blocked || _busy
                            ? null
                            : () {
                                HapticFeedback.mediumImpact();
                                _finish(_c.service.takePhoto);
                              },
                        child: Container(
                          width: 76,
                          height: 76,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: SColors.white,
                              width: 3.4,
                            ),
                          ),
                          child: const DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: SColors.white,
                            ),
                          ),
                        ),
                      ),
                      CircleButton(
                        icon: Icons.collections_rounded,
                        label: 'Photo gallery',
                        onTap: () => context.push('/gallery'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
