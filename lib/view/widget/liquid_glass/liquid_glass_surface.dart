import 'dart:math' as math;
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
              p.isDark ? const Color(0xF51C1C1E) : const Color(0xF8FFFFFF),
              p.isDark ? const Color(0xF5141416) : const Color(0xF8F2F2F7),
            ]
          : [p.dockTop, p.dockBottom],
    );

    final sheenGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      stops: const [0.0, 0.34, 0.68, 1.0],
      colors: [
        Colors.white.withValues(alpha: p.isDark ? 0.12 : 0.28),
        Colors.white.withValues(alpha: p.isDark ? 0.02 : 0.04),
        Colors.transparent,
        Colors.white.withValues(alpha: p.isDark ? 0.05 : 0.10),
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
            blurRadius: p.isDark ? 34 : 26,
            offset: Offset(0, p.isDark ? 14 : 10),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: p.isDark ? 0.34 : 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: clipped,
    );
  }
}

/// Paints a crisp specular refraction edge around a rounded glass surface.
class _SpecularGlassBorderPainter extends CustomPainter {
  const _SpecularGlassBorderPainter({
    required this.borderRadius,
    required this.topColor,
    required this.sideColor,
    required this.bottomColor,
  });

  static const _strokeWidth = 0.85;

  final BorderRadius borderRadius;
  final Color topColor;
  final Color sideColor;
  final Color bottomColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect).deflate(_strokeWidth / 2);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth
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

/// Native iOS 26 canvas rendered behind transparent Scaffolds: pure OLED black
/// (`#000000`) in dark mode and grouped light gray (`#F2F2F7`) in light mode.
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
    final hasOrbs =
        !highContrast && (p.orbA.a > 0 || p.orbB.a > 0 || p.orbC.a > 0);

    if (!hasOrbs &&
        p.canvasTop == p.canvasMid &&
        p.canvasMid == p.canvasBottom) {
      return ColoredBox(color: p.canvasSolid, child: child);
    }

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
              child: hasOrbs
                  ? CustomPaint(
                      painter: _AmbientOrbPainter(
                        orbA: p.orbA,
                        orbB: p.orbB,
                        orbC: p.orbC,
                      ),
                      size: Size.infinite,
                    )
                  : const SizedBox.expand(),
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

/// Apple iOS 26 native-style squircle icon badge (Icon Scheme 1): vibrant
/// top-to-bottom system gradient tile with subtle top specular rim, soft
/// colored elevation shadow, and crisp pure-white filled vector glyph.
class LiquidGlassIconBadge extends StatelessWidget {
  const LiquidGlassIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.bottomColor,
    this.size = LiquidGlassTheme.iconBadgeSize,
    this.iconSize,
  });

  final IconData icon;
  final Color color;
  final Color? bottomColor;
  final double size;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final radius = BorderRadius.circular(size * 0.28);
    final effectiveIconSize =
        iconSize ??
        (size *
            (LiquidGlassTheme.iconBadgeGlyphSize /
                LiquidGlassTheme.iconBadgeSize));
    final top = Color.lerp(color, Colors.white, p.isDark ? 0.10 : 0.14)!;
    final bottom =
        bottomColor ?? Color.lerp(color, Colors.black, p.isDark ? 0.22 : 0.16)!;
    final glyphColor = color.computeLuminance() > 0.72
        ? Colors.black.withValues(alpha: 0.85)
        : Colors.white;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: p.isDark ? 0.18 : 0.42),
          width: 0.6,
        ),
        boxShadow: [
          BoxShadow(
            color: bottom.withValues(alpha: p.isDark ? 0.28 : 0.24),
            blurRadius: 8,
            offset: const Offset(0, 3),
            spreadRadius: -1,
          ),
        ],
      ),
      child: Icon(icon, size: effectiveIconSize, color: glyphColor),
    );
  }
}

/// Native iOS 26 24pt inset-grouped card container (`#1C1C1E` dark / `#FFFFFF`
/// light) with razor-thin edge definition and clean concentric radius.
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
    final fillColor = highContrast
        ? (p.isDark ? const Color(0xFF1F1F22) : const Color(0xFFFFFFFF))
        : p.cardTop;

    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: borderRadius,
        border: Border.all(color: p.cardBorder, width: 0.5),
        boxShadow: p.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x0A000000),
                  blurRadius: 6,
                  offset: Offset(0, 1),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          type: MaterialType.transparency,
          child: padding == null
              ? child
              : Padding(padding: padding!, child: child),
        ),
      ),
    );

    if (margin != null) {
      card = Padding(padding: margin!, child: card);
    }
    return card;
  }
}

/// Lightweight matte-smoked pill or circular container for top bar controls
/// (`<`, `+`, `•••`, status pill) without heavy glass glare.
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
    final bg = highContrast
        ? (p.isDark ? const Color(0xFF222328) : const Color(0xFFFFFFFF))
        : p.ctrlTop;
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        color: bg,
        border: Border.all(color: p.ctrlBorder, width: 0.5),
        boxShadow: p.isDark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x07000000),
                  blurRadius: 10,
                  offset: Offset(0, 2),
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

/// Full-pill iOS 26 search field with clean `#1C1C1E` / light grouped fill.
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
      height: 46,
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: p.cardBorder, width: 0.5),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          Icon(Icons.search_rounded, size: 21, color: p.secondaryLabel),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              onChanged: onChanged,
              style: TextStyle(
                fontSize: 16,
                color: p.label,
                height: 1.2,
              ),
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: 16,
                  color: p.secondaryLabel,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 11),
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
                    size: 18,
                    color: p.secondaryLabel,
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

/// Tag filter pill styled as vibrant iOS blue when selected or clean `#1C1C1E`
/// / white grouped pill when inactive.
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
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        height: 34,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: selected ? p.accent : p.cardTop,
          border: Border.all(
            color: selected ? Colors.transparent : p.cardBorder,
            width: 0.5,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.15,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? p.onAccent : p.secondaryLabel,
          ),
        ),
      ),
    );
  }
}

/// Primary theme-accent capsule CTA button.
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
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: p.accent,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: p.onAccent),
              const SizedBox(width: 7),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
                color: p.onAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Subtle smoked-crystal active capsule inside the floating bottom TabBar
/// (matching native iOS 26 dark-frosted highlight without a milky bright blob).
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
                ? Colors.black.withValues(alpha: 0.24)
                : p.blue.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 1.5),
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
    final rrect = borderRadius.toRRect(rect).deflate(0.35);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.38, 1.0],
        colors: [
          topColor,
          topColor.withValues(alpha: topColor.a * 0.14),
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

/// The 4 root bottom bar glyphs matching the approved iOS 26 preview 1:1.
enum LiquidGlassTabIconKind { hosts, terminal, files, settings }

/// Vector-painted bottom tab bar icon replicating the approved iOS 26 preview
/// glyphs (`hosts`, `terminal`, `files`, `settings`) with balanced optical
/// weight and crisp Retina anti-aliasing.
class LiquidGlassTabIcon extends StatelessWidget {
  const LiquidGlassTabIcon({
    super.key,
    required this.kind,
    this.size = 26.0,
    this.color,
  });

  final LiquidGlassTabIconKind kind;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedColor = color ?? iconTheme.color ?? Colors.white;
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _LiquidGlassTabIconPainter(kind: kind, color: resolvedColor),
      ),
    );
  }
}

class _LiquidGlassTabIconPainter extends CustomPainter {
  const _LiquidGlassTabIconPainter({required this.kind, required this.color});

  final LiquidGlassTabIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 24.0;
    final dx = (size.width - 24.0 * s) / 2.0;
    final dy = (size.height - 24.0 * s) / 2.0;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(s, s);

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    switch (kind) {
      case LiquidGlassTabIconKind.hosts:
        canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.0, 3.5, 18.0, 7.0),
            const Radius.circular(2.4),
          ),
          fill,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.0, 13.5, 18.0, 7.0),
            const Radius.circular(2.4),
          ),
          fill,
        );
        final punch = Paint()
          ..blendMode = BlendMode.clear
          ..isAntiAlias = true;
        canvas.drawCircle(const Offset(7.2, 7.0), 1.3, punch);
        canvas.drawCircle(const Offset(7.2, 17.0), 1.3, punch);
        canvas.restore();

      case LiquidGlassTabIconKind.terminal:
        canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(2.5, 4.0, 19.0, 16.0),
            const Radius.circular(3.4),
          ),
          fill,
        );
        final strokePunch = Paint()
          ..blendMode = BlendMode.clear
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.05
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..isAntiAlias = true;
        final chevron = Path()
          ..moveTo(7.4, 9.2)
          ..lineTo(10.8, 12.0)
          ..lineTo(7.4, 14.8);
        canvas.drawPath(chevron, strokePunch);
        canvas.drawLine(
          const Offset(12.6, 14.8),
          const Offset(16.6, 14.8),
          strokePunch,
        );
        canvas.restore();

      case LiquidGlassTabIconKind.files:
        final path = Path()
          ..moveTo(3.0, 6.8)
          ..cubicTo(3.0, 5.25, 4.25, 4.0, 5.8, 4.0)
          ..lineTo(9.7, 4.0)
          ..cubicTo(10.45, 4.0, 11.17, 4.3, 11.7, 4.83)
          ..lineTo(12.87, 6.0)
          ..lineTo(18.2, 6.0)
          ..cubicTo(19.75, 6.0, 21.0, 7.25, 21.0, 8.8)
          ..lineTo(21.0, 17.2)
          ..cubicTo(21.0, 18.75, 19.75, 20.0, 18.2, 20.0)
          ..lineTo(5.8, 20.0)
          ..cubicTo(4.25, 20.0, 3.0, 18.75, 3.0, 17.2)
          ..close();
        canvas.drawPath(path, fill);

      case LiquidGlassTabIconKind.settings:
        canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
        const cx = 12.0;
        const cy = 12.0;
        const teeth = 8;
        const outerR = 9.4;
        const valleyR = 6.9;
        final gear = Path();
        for (var i = 0; i < teeth; i++) {
          final base = (i * 2 * math.pi) / teeth - math.pi / 2;
          final a0 = base - 0.17;
          final a1 = base + 0.17;
          final a2 = base + math.pi / teeth - 0.17;
          final a3 = base + math.pi / teeth + 0.17;
          final p0 = Offset(cx + outerR * math.cos(a0), cy + outerR * math.sin(a0));
          final p1 = Offset(cx + outerR * math.cos(a1), cy + outerR * math.sin(a1));
          final p2 = Offset(cx + valleyR * math.cos(a2), cy + valleyR * math.sin(a2));
          final p3 = Offset(cx + valleyR * math.cos(a3), cy + valleyR * math.sin(a3));
          if (i == 0) {
            gear.moveTo(p0.dx, p0.dy);
          } else {
            gear.lineTo(p0.dx, p0.dy);
          }
          gear
            ..lineTo(p1.dx, p1.dy)
            ..lineTo(p2.dx, p2.dy)
            ..lineTo(p3.dx, p3.dy);
        }
        gear.close();
        canvas.drawPath(gear, fill);
        final hole = Paint()
          ..blendMode = BlendMode.clear
          ..isAntiAlias = true;
        canvas.drawCircle(const Offset(cx, cy), 3.1, hole);
        canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(_LiquidGlassTabIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// Native iOS 26 inset-grouped section heading (`13.5pt` muted label aligned
/// to card inner text, with optional trailing control such as segmented tabs).
class LiquidGlassSectionHeader extends StatelessWidget {
  const LiquidGlassSectionHeader(
    this.title, {
    super.key,
    this.first = false,
    this.trailing,
    this.tip,
  });

  final String title;
  final bool first;
  final Widget? trailing;
  final Widget? tip;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, first ? 6 : 20, 12, 8),
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w500,
                letterSpacing: -0.1,
                color: p.secondaryLabel,
              ),
            ),
          ),
          if (tip != null) ...[
            const SizedBox(width: 5),
            tip!,
          ],
          if (trailing != null) ...[
            const Spacer(),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Groups multiple rows inside a single 24pt `#1C1C1E` / `#FFFFFF`
/// [LiquidGlassCard] separated by crisp `0.5pt` inset hairlines.
class LiquidGlassGroupedCard extends StatelessWidget {
  const LiquidGlassGroupedCard({
    super.key,
    required this.children,
    this.dividerIndent = 16.0,
    this.margin,
  });

  final List<Widget> children;
  final double dividerIndent;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final p = LiquidGlassTheme.paletteOf(context);
    return LiquidGlassCard(
      margin: margin,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              Divider(
                height: 0.5,
                thickness: 0.5,
                indent: dividerIndent,
                color: p.hairline,
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// Native iOS 26 inset-grouped form text input row (left label + right-aligned
/// borderless text input with optional monospace font, password visibility
/// toggle, and trailing suffix).
class LiquidGlassFormInputRow extends StatefulWidget {
  const LiquidGlassFormInputRow({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.focusNode,
    this.keyboardType,
    this.obscureText = false,
    this.onReveal,
    this.onSubmitted,
    this.autoCorrect = false,
    this.enableSuggestions = false,
    this.monospace = false,
    this.suffix,
    this.errorHighlight = false,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Future<void> Function()? onReveal;
  final ValueChanged<String>? onSubmitted;
  final bool autoCorrect;
  final bool enableSuggestions;
  final bool monospace;
  final Widget? suffix;
  final bool errorHighlight;

  @override
  State<LiquidGlassFormInputRow> createState() =>
      _LiquidGlassFormInputRowState();
}

class _LiquidGlassFormInputRowState extends State<LiquidGlassFormInputRow> {
  late bool _obscured = widget.obscureText;

  Future<void> _toggleObscured() async {
    if (_obscured && widget.onReveal != null) {
      await widget.onReveal!();
    }
    if (!mounted) return;
    setState(() => _obscured = !_obscured);
  }

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: Row(
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 72, maxWidth: 120),
              child: Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: widget.errorHighlight ? p.red : p.label,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                keyboardType: widget.keyboardType,
                obscureText: _obscured,
                autocorrect: widget.autoCorrect,
                enableSuggestions: widget.enableSuggestions,
                onSubmitted: widget.onSubmitted,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: widget.monospace ? 'monospace' : null,
                  color: p.label,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  hintText: widget.hint,
                  hintStyle: TextStyle(
                    fontSize: 15.5,
                    fontFamily: widget.monospace ? 'monospace' : null,
                    color: p.tertiaryLabel,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (widget.suffix != null) ...[
              const SizedBox(width: 6),
              widget.suffix!,
            ],
            if (widget.obscureText)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _toggleObscured,
                child: Padding(
                  padding: const EdgeInsets.only(left: 10, top: 8, bottom: 8),
                  child: Icon(
                    _obscured
                        ? Icons.visibility_off_rounded
                        : Icons.visibility_rounded,
                    size: 20,
                    color: p.secondaryLabel,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
