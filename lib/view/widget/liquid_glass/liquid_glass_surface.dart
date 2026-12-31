import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';

/// Reusable iOS 26 Liquid Glass surface with backdrop blur, multi-stop
/// vertical translucent tint, 1px diagonal specular refraction rim, and
/// unclipped ambient elevation shadow.
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(LiquidGlassTheme.dockRadius),
    ),
    this.blurSigma = 24.0,
    this.forceDark = false,
    this.grouped = false,
    this.elevated = true,
    this.padding,
    this.height,
    this.width,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double blurSigma;
  final bool forceDark;
  final bool grouped;
  final bool elevated;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context, forceDark: forceDark);
    final highContrast = LiquidGlassTheme.reducedTransparency(context);
    final effectiveSigma = highContrast ? 0.0 : blurSigma;

    final fillGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: highContrast
          ? [
              p.isDark ? const Color(0xF51C1F28) : const Color(0xF8FFFFFF),
              p.isDark ? const Color(0xF5161820) : const Color(0xF8F4F7FC),
            ]
          : [p.dockTop, p.dockBottom],
    );

    final sheenGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0.0, 0.36, 0.65, 1.0],
      colors: [
        Colors.white.withValues(alpha: p.isDark ? 0.16 : 0.34),
        Colors.white.withValues(alpha: p.isDark ? 0.03 : 0.05),
        Colors.transparent,
        Colors.white.withValues(alpha: p.isDark ? 0.07 : 0.14),
      ],
    );

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: fillGradient,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: sheenGradient,
        ),
        child: CustomPaint(
          foregroundPainter: _SpecularGlassBorderPainter(
            borderRadius: borderRadius,
            topColor: p.dockSpecular,
            sideColor: p.dockBorder,
            bottomColor: p.dockBottomRim,
          ),
          child: padding == null
              ? child
              : Padding(padding: padding!, child: child),
        ),
      ),
    );

    if (effectiveSigma > 0) {
      final filter = ImageFilter.blur(
        sigmaX: effectiveSigma,
        sigmaY: effectiveSigma,
      );
      surface = grouped
          ? BackdropFilter.grouped(filter: filter, child: surface)
          : BackdropFilter(filter: filter, child: surface);
    }

    Widget clipped = ClipRRect(
      borderRadius: borderRadius,
      child: surface,
    );

    if (width != null || height != null) {
      clipped = SizedBox(width: width, height: height, child: clipped);
    }

    if (!elevated) return clipped;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: p.dockShadow,
            blurRadius: p.isDark ? 30 : 24,
            offset: Offset(0, p.isDark ? 12 : 8),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.24 : 0.06),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: clipped,
    );
  }
}

/// Paints a subtle 1px specular refraction edge around a rounded glass surface.
class _SpecularGlassBorderPainter extends CustomPainter {
  const _SpecularGlassBorderPainter({
    required this.borderRadius,
    required this.topColor,
    required this.sideColor,
    required this.bottomColor,
  });

  final BorderRadius borderRadius;
  final Color topColor;
  final Color sideColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(0.5);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.35, 0.72, 1.0],
        colors: [topColor, sideColor, bottomColor, sideColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_SpecularGlassBorderPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.topColor != topColor ||
      oldDelegate.sideColor != sideColor ||
      oldDelegate.bottomColor != bottomColor;
}

/// Subtle iOS 26 ambient canvas rendered behind translucent pages and floating
/// Liquid Glass bars so glass elements visibly refract color and depth.
class LiquidGlassAmbientBackdrop extends StatelessWidget {
  const LiquidGlassAmbientBackdrop({
    super.key,
    required this.child,
    this.enabled = true,
  });

  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    final p = LiquidGlassTheme.paletteOf(context);
    final highContrast = LiquidGlassTheme.reducedTransparency(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: const [0.0, 0.46, 1.0],
                  colors: [p.canvasTop, p.canvasMid, p.canvasBottom],
                ),
              ),
              child: highContrast
                  ? const SizedBox.expand()
                  : CustomPaint(
                      painter: _AmbientOrbPainter(
                        orbA: p.orbA,
                        orbB: p.orbB,
                        orbC: p.orbC,
                      ),
                      size: Size.infinite,
                    ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _AmbientOrbPainter extends CustomPainter {
  const _AmbientOrbPainter({
    required this.orbA,
    required this.orbB,
    required this.orbC,
  });

  final Color orbA;
  final Color orbB;
  final Color orbC;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.92, size.height * 0.08),
      radius: size.shortestSide * 0.52,
      color: orbA,
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.04, size.height * 0.44),
      radius: size.shortestSide * 0.50,
      color: orbB,
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.88, size.height * 0.88),
      radius: size.shortestSide * 0.56,
      color: orbC,
    );
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_AmbientOrbPainter oldDelegate) =>
      oldDelegate.orbA != orbA ||
      oldDelegate.orbB != orbB ||
      oldDelegate.orbC != orbC;
}

/// Compact iOS Settings-style 28x28 colored rounded-square icon badge.
class LiquidGlassIconBadge extends StatelessWidget {
  const LiquidGlassIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 28,
    this.iconSize = 16,
  });

  final IconData icon;
  final Color color;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.27),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(color, Colors.white, 0.14)!,
            color,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.24),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: iconSize, color: Colors.white),
    );
  }
}

/// Translucent Liquid Glass pill/capsule container for top bar controls,
/// search fields, and path bars without nested heavy blurs in long lists.
class LiquidGlassCapsule extends StatelessWidget {
  const LiquidGlassCapsule({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(999)),
    this.padding,
    this.height,
    this.width,
    this.forceDark = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double? width;
  final bool forceDark;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context, forceDark: forceDark);
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.ctrlTop, p.ctrlBottom],
        ),
        border: Border.all(color: p.ctrlBorder, width: 0.8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.26 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}
