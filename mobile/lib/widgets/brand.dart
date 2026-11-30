/// Brand visuals: the "ploughed field" header, icon tiles, stat chips and the hero card.
///
/// The signature motif is a set of gently curving furrow lines, like a field seen from a
/// drone, drawn by [FurrowPainter]. It is decorative only, so screen readers skip it.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Curved furrow lines plus a soft sun glow, painted over a dark field gradient.
class FurrowPainter extends CustomPainter {
  const FurrowPainter({this.lineColor = const Color(0x22C6F432), this.glow = true, this.seed = 0});

  final Color lineColor;
  final bool glow;
  final double seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (glow) {
      final centre = Offset(size.width * 0.86, size.height * 0.08);
      final radius = math.max(size.width, size.height) * 0.55;
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..shader = RadialGradient(colors: [wheatGold.withValues(alpha: 0.28), wheatGold.withValues(alpha: 0.0)])
              .createShader(Rect.fromCircle(center: centre, radius: radius)),
      );
    }
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    const rows = 14;
    for (var i = 0; i < rows; i++) {
      final t = i / (rows - 1);
      final y0 = size.height * (0.15 + t * 1.15);
      final path = Path()..moveTo(-20, y0);
      final bend = size.height * (0.22 + 0.06 * math.sin(i * 0.9 + seed));
      path.cubicTo(size.width * 0.3, y0 - bend, size.width * 0.65, y0 - bend * 1.6, size.width + 20, y0 - bend * 2.2);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(FurrowPainter old) => old.lineColor != lineColor || old.glow != glow || old.seed != seed;
}

/// Dark field background with furrows, used behind app bars and hero cards.
class FieldBackground extends StatelessWidget {
  const FieldBackground({super.key, this.child, this.borderRadius, this.gradient = fieldGradient, this.seed = 0});

  final Widget? child;
  final BorderRadius? borderRadius;
  final Gradient gradient;
  final double seed;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: gradient),
        child: CustomPaint(
          painter: FurrowPainter(seed: seed),
          child: child ?? const SizedBox.expand(),
        ),
      ),
    );
  }
}

/// A rounded tile holding an icon, tinted with [color].
class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, this.color, this.size = 44, this.onDark = false});

  final IconData icon;
  final Color? color;
  final double size;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.1) : c.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.34),
        border: onDark ? Border.all(color: Colors.white.withValues(alpha: 0.14)) : null,
      ),
      child: Icon(icon, size: size * 0.52, color: onDark ? freshLime : c),
    );
  }
}

/// Small rounded label with an optional icon, for ratings and statuses.
class StatChip extends StatelessWidget {
  const StatChip({super.key, required this.label, this.icon, this.color, this.onDark = false});

  final String label;
  final IconData? icon;
  final Color? color;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    final fg = onDark ? Colors.white : c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.12) : c.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 15, color: fg), const SizedBox(width: 5)],
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// A big dark card with the field motif, for the main fact on a screen.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.seed = 1});

  final Widget child;
  final EdgeInsets padding;
  final double seed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Radii.xl),
          boxShadow: [
            BoxShadow(color: nightField.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 12)),
          ],
        ),
        child: FieldBackground(
          seed: seed,
          borderRadius: BorderRadius.circular(Radii.xl),
          child: Padding(
            padding: padding,
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: Colors.white),
              child: IconTheme.merge(
                data: const IconThemeData(color: Colors.white),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Animates its child in once: a short fade and rise (skipped when motion is reduced).
class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.child, this.delay = 0});

  final Widget child;
  final int delay; // order on screen, staggers by 45 ms

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + delay * 45),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: child),
      ),
      child: child,
    );
  }
}
