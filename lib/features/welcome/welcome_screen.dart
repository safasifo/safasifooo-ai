import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../app/theme.dart';
import '../../widgets/brand.dart';
import '../../widgets/components.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});
  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  late final _a = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _a.value = 1;
    } else if (!_a.isAnimating && _a.value == 0) {
      _a.forward();
    }
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  Widget _rise(double from, Widget child) {
    final c = CurvedAnimation(
      parent: _a,
      curve: Interval(from, (from + .5).clamp(0, 1), curve: SMotion.curve),
    );
    return FadeTransition(
      opacity: c,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, .06),
          end: Offset.zero,
        ).animate(c),
        child: child,
      ),
    );
  }

  Future<void> _start() async {
    final s = ref.read(settingsProvider);
    await ref
        .read(settingsProvider.notifier)
        .set(s.copyWith(onboarded: true));
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF04111D),
    body: LayoutBuilder(
      builder: (_, c) {
        final wide = c.maxWidth > c.maxHeight;
        final pad = MediaQuery.paddingOf(context);
        final hero = ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.white, Colors.white, Colors.transparent],
            stops: [0, .34, .84, 1],
          ).createShader(r),
          blendMode: BlendMode.dstIn,
          child: Image.asset(
            'assets/images/welcome.jpg',
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            semanticLabel: 'Illustration of a city highway at dusk',
          ),
        );
        final u = wide ? c.maxHeight / 430 : (c.maxHeight / 852).clamp(.72, 1.15);
        final brand = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rise(0, SLogo(size: 160 * u)),
            SizedBox(height: 28 * u),
            _rise(
              .12,
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Semantics(header: true, child: SWordmark(size: 44 * u)),
              ),
            ),
            SizedBox(height: 14 * u),
            _rise(.24, SSignature(size: 48 * u)),
          ],
        );
        final button = _rise(
          .4,
          PrimaryButton(
            label: 'Start exploring',
            icon: Icons.arrow_forward_rounded,
            trailing: true,
            height: 58,
            onTap: _start,
          ),
        );
        if (wide) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: c.maxWidth * .55,
                child: hero,
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: c.maxWidth * .44,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [brand, const SizedBox(height: 20), button],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: c.maxHeight * .6,
              child: hero,
            ),
            Positioned(
              left: 24,
              right: 24,
              top: pad.top + c.maxHeight * .075,
              child: brand,
            ),
            Positioned(
              left: 32,
              right: 32,
              bottom: pad.bottom + 28,
              child: button,
            ),
          ],
        );
      },
    ),
  );
}
