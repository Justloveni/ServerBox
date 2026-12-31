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
      center: Offset(size.width * 0.90, size.height * 0.08),
      radius: size.shortestSide * 0.68,
      color: orbA,
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.02, size.height * 0.44),
      radius: size.shortestSide * 0.66,
      color: orbB,
    );
    _drawOrb(
      canvas,
      center: Offset(size.width * 0.84, size.height * 0.88),
      radius: size.shortestSide * 0.72,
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
        stops: const [0.0, 0.48, 1.0],
        colors: [
          color,
          color.withValues(alpha: color.a * 0.42),
          color.withValues(alpha: 0),
        ],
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
            Color.lerp(color, Colors.white, 0.16)!,
            color,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.28),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Icon(icon, size: iconSize, color: Colors.white),
    );
  }
}

/// Translucent 22pt concentric Liquid Glass card container for inset-grouped
/// lists, empty states, and summary blocks without heavy nested backdrop blurs.
class LiquidGlassCard extends StatelessWidget {
  const LiquidGlassCard({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(
      Radius.circular(LiquidGlassTheme.cardRadius),
    ),
    this.padding,
    this.margin,
    this.forceDark = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final bool forceDark;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context, forceDark: forceDark);
    final highContrast = LiquidGlassTheme.reducedTransparency(context);
    final fillColors = highContrast
        ? [
            p.isDark ? const Color(0xF51D212B) : const Color(0xFAFFFFFF),
            p.isDark ? const Color(0xF5161922) : const Color(0xFAF4F7FC),
          ]
        : [p.cardTop, p.cardBottom];

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: fillColors,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.34 : 0.06),
            blurRadius: p.isDark ? 24 : 20,
            offset: Offset(0, p.isDark ? 10 : 7),
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: CustomPaint(
          foregroundPainter: _SpecularGlassBorderPainter(
            borderRadius: borderRadius,
            topColor: p.cardSpecular,
            sideColor: p.cardBorder,
            bottomColor: p.cardBorder.withValues(alpha: p.cardBorder.a * 0.45),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: padding == null
                ? child
                : Padding(padding: padding!, child: child),
          ),
        ),
      ),
    );

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }
    return card;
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
    final highContrast = LiquidGlassTheme.reducedTransparency(context);
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: highContrast
              ? [
                  p.isDark ? const Color(0xF5252A36) : const Color(0xFAFFFFFF),
                  p.isDark ? const Color(0xF51D212B) : const Color(0xFAF2F5FA),
                ]
              : [p.ctrlTop, p.ctrlBottom],
        ),
        border: Border.all(color: p.ctrlBorder, width: 0.85),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.32 : 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
            spreadRadius: -2,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// Interactive floating Liquid Glass pill or circular button with soft spring
/// press feedback, used for top navigation controls (`+`, `•••`, status chip,
/// and `< Back` capsules).
class LiquidGlassControl extends StatefulWidget {
  const LiquidGlassControl({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.tooltip,
    this.padding,
    this.width,
    this.height,
    this.forceDark = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? tooltip;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final bool forceDark;

  @override
  State<LiquidGlassControl> createState() => _LiquidGlassControlState();
}

class _LiquidGlassControlState extends State<LiquidGlassControl> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final interactive = widget.onTap != null || widget.onLongPress != null;
    Widget control = AnimatedScale(
      scale: _pressed ? 0.93 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: LiquidGlassCapsule(
        width: widget.width,
        height: widget.height,
        padding: widget.padding,
        forceDark: widget.forceDark,
        child: Center(widthFactor: 1, child: widget.child),
      ),
    );

    if (interactive) {
      control = Semantics(
        button: true,
        label: widget.tooltip,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          child: control,
        ),
      );
    }

    if (widget.tooltip case final tip? when tip.isNotEmpty) {
      control = Tooltip(message: tip, child: control);
    }
    return control;
  }
}

/// Full-pill translucent Liquid Glass search field matching iOS 26 HIG.
class LiquidGlassSearchPill extends StatelessWidget {
  const LiquidGlassSearchPill({
    super.key,
    required this.controller,
    required this.hint,
    this.focusNode,
    this.onChanged,
    this.onClear,
  });

  final TextEditingController controller;
  final String hint;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.cardBorder, width: 0.85),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.22 : 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
            spreadRadius: -2,
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 13),
          Icon(Icons.search_rounded, size: 18, color: p.secondaryLabel),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 14.5,
                color: p.label,
                height: 1.2,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 14.5,
                  color: p.secondaryLabel,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 9),
              ),
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (_, val, _) {
              if (val.text.isEmpty) return const SizedBox(width: 12);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  controller.clear();
                  onChanged?.call('');
                  onClear?.call();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  child: Icon(
                    Icons.cancel_rounded,
                    size: 17,
                    color: p.tertiaryLabel,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Tag filter chip styled as either a glowing iOS blue Liquid Glass pill when
/// selected or a frosted glass pill when inactive.
class LiquidGlassTagPill extends StatelessWidget {
  const LiquidGlassTagPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    if (!selected) {
      return LiquidGlassControl(
        onTap: onTap,
        onLongPress: onLongPress,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12.5,
            height: 1.15,
            fontWeight: FontWeight.w500,
            color: p.secondaryLabel,
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              p.blue,
              Color.lerp(p.blue, const Color(0xFF0056CC), 0.25)!,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.30),
            width: 0.8,
          ),
          boxShadow: [
            BoxShadow(
              color: p.blue.withValues(alpha: 0.32),
              blurRadius: 12,
              offset: const Offset(0, 4),
              spreadRadius: -2,
            ),
          ],
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12.5,
            height: 1.15,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}

/// Primary glowing Apple iOS blue Liquid Glass capsule CTA button.
class LiquidGlassPrimaryButton extends StatelessWidget {
  const LiquidGlassPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(p.blue, Colors.white, 0.08)!,
              Color.lerp(p.blue, const Color(0xFF0055CC), 0.22)!,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.34),
            width: 0.85,
          ),
          boxShadow: [
            BoxShadow(
              color: p.blue.withValues(alpha: 0.38),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: -3,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Paints a soft top-only specular highlight for the sliding active lens inside
/// the floating bottom Liquid Glass pill without a harsh full oval stroke.
class LiquidGlassLensDecoration extends StatelessWidget {
  const LiquidGlassLensDecoration({
    super.key,
    required this.borderRadius,
    required this.palette,
  });

  final BorderRadius borderRadius;
  final LiquidGlassPalette palette;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [p.lensTop, p.lensBottom],
        ),
        boxShadow: [
          BoxShadow(
            color: p.isDark
                ? Colors.black.withValues(alpha: 0.26)
                : p.blue.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(
        foregroundPainter: _TopSpecularRimPainter(
          borderRadius: borderRadius,
          topColor: p.lensSpecular,
        ),
      ),
    );
  }
}

class _TopSpecularRimPainter extends CustomPainter {
  const _TopSpecularRimPainter({
    required this.borderRadius,
    required this.topColor,
  });

  final BorderRadius borderRadius;
  final Color topColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(0.45);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.42, 1.0],
        colors: [
          topColor,
          topColor.withValues(alpha: topColor.a * 0.18),
          Colors.transparent,
        ],
      ).createShader(rect);
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_TopSpecularRimPainter oldDelegate) =>
      oldDelegate.borderRadius != borderRadius ||
      oldDelegate.topColor != topColor;
}
