import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../app/theme.dart';

/// Scales slightly while pressed. Every tappable surface uses it.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.label,
    this.selected,
    this.haptic = true,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  final bool? selected;
  final bool haptic;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: widget.onTap != null,
    selected: widget.selected,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _set(true),
      onTapCancel: () => _set(false),
      onTapUp: (_) => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap!();
            },
      child: AnimatedScale(
        scale: _down ? .965 : 1,
        duration: SMotion.fast,
        curve: SMotion.curve,
        child: AnimatedOpacity(
          opacity: widget.onTap == null ? .45 : 1,
          duration: SMotion.fast,
          child: widget.child,
        ),
      ),
    ),
  );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.trailing = false,
    this.height = 56,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool trailing;
  final double height;
  @override
  Widget build(BuildContext context) {
    final i = icon == null
        ? null
        : Icon(icon, color: SColors.navyDeep, size: 24);
    return Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: SRadius.pill,
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF4DF0D7), Color(0xFF35DBC2)],
          ),
          boxShadow: [
            BoxShadow(
              color: SColors.teal.withValues(alpha: .22),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (i != null && !trailing) ...[i, const SizedBox(width: 10)],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: SText.heading.copyWith(
                  fontSize: 19,
                  color: SColors.navyDeep,
                ),
              ),
            ),
            if (i != null && trailing) ...[const SizedBox(width: 14), i],
          ],
        ),
      ),
    );
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.destructive = false,
  });
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final c = destructive ? SColors.red : SColors.white;
    return Pressable(
      label: label,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 50),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: SColors.surface,
          borderRadius: SRadius.pill,
          border: Border.all(color: SColors.hairline),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: c),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(label, style: SText.body.copyWith(color: c)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Raised navy panel with a hairline edge.
class SCard extends StatelessWidget {
  const SCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(SSpace.l),
    this.color,
    this.borderColor,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: color ?? SColors.card,
      borderRadius: SRadius.card,
      border: Border.all(color: borderColor ?? SColors.hairline, width: .8),
      boxShadow: const [
        BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8)),
      ],
    ),
    child: child,
  );
}

/// Dark translucent capsule used over video and maps.
class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: SRadius.pill,
    child: BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: SColors.navyDeep.withValues(alpha: .72),
          borderRadius: SRadius.pill,
          border: Border.all(color: SColors.white.withValues(alpha: .14)),
        ),
        child: child,
      ),
    ),
  );
}

class CircleButton extends StatelessWidget {
  const CircleButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 54,
    this.active = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final bool active;
  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? SColors.teal : SColors.navy.withValues(alpha: .82),
        border: Border.all(
          color: active ? SColors.teal : const Color(0xFF3B4D5F),
          width: 1.6,
        ),
      ),
      child: Icon(
        icon,
        size: size * .46,
        color: active ? SColors.navyDeep : SColors.white,
      ),
    ),
  );
}

/// Title bar shared by all pushed screens.
class STopBar extends StatelessWidget {
  const STopBar({super.key, required this.title, this.onBack, this.trailing});
  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 52,
    child: Row(
      children: [
        SizedBox(
          width: 52,
          child: onBack == null
              ? null
              : BarButton(
                  icon: Icons.arrow_back_ios_new_rounded,
                  label: 'Back',
                  onTap: onBack!,
                ),
        ),
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.3),
            style: SText.title,
          ),
        ),
        SizedBox(width: 52, child: trailing),
      ],
    ),
  );
}

class BarButton extends StatelessWidget {
  const BarButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    onTap: onTap,
    child: SizedBox(
      width: 48,
      height: 48,
      child: Icon(icon, size: 25, color: SColors.white),
    ),
  );
}

class SegmentedPill<T> extends StatelessWidget {
  const SegmentedPill({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: SColors.navyDeep.withValues(alpha: .86),
      borderRadius: SRadius.pill,
      border: Border.all(color: const Color(0xFF35495C)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final e in options.entries)
          Flexible(
            child: Pressable(
              label: e.value,
              selected: e.key == value,
              onTap: () => onChanged(e.key),
              child: AnimatedContainer(
                duration: SMotion.normal,
                curve: SMotion.curve,
                constraints: const BoxConstraints(minHeight: 38),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: e.key == value ? SColors.teal : Colors.transparent,
                  borderRadius: SRadius.pill,
                ),
                child: Text(
                  e.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.25),
                  style: SText.small.copyWith(
                    fontWeight: FontWeight.w600,
                    color: e.key == value ? SColors.navyDeep : SColors.white,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class SChip extends StatelessWidget {
  const SChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  @override
  Widget build(BuildContext context) => Pressable(
    label: label,
    selected: selected,
    onTap: onTap,
    child: AnimatedContainer(
      duration: SMotion.fast,
      constraints: const BoxConstraints(minHeight: 40),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: selected
            ? SColors.teal.withValues(alpha: .16)
            : SColors.surface.withValues(alpha: .9),
        borderRadius: SRadius.pill,
        border: Border.all(
          color: selected ? SColors.teal : SColors.hairline,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 17,
              color: selected ? SColors.teal : SColors.muted,
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: SText.small.copyWith(
              color: selected ? SColors.teal : SColors.white,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Used for loading, empty and error states alike.
class StateMessage extends StatelessWidget {
  const StateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.action,
    this.loading = false,
  });
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final bool loading;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (loading)
            const SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(strokeWidth: 3),
            )
          else
            Icon(icon, size: 40, color: SColors.teal),
          const SizedBox(height: 16),
          Text(title, style: SText.heading, textAlign: TextAlign.center),
          if (body != null) ...[
            const SizedBox(height: 6),
            Text(body!, style: SText.small, textAlign: TextAlign.center),
          ],
          if (action != null) ...[const SizedBox(height: 18), action!],
        ],
      ),
    ),
  );
}

class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key, this.label = 'Sample'});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color: SColors.amber,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Text(
      label,
      textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
      style: SText.caption.copyWith(
        color: SColors.navyDeep,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));

String clock(int us, {bool hours = false}) {
  final s = us ~/ 1000000;
  String two(int v) => v.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  return hours || h > 0
      ? '${two(h)}:${two(s ~/ 60 % 60)}:${two(s % 60)}'
      : '${two(s ~/ 60)}:${two(s % 60)}';
}
