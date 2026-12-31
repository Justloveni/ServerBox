import 'dart:async' show unawaited;
import 'dart:ui' show lerpDouble;

import 'package:fl_lib/fl_lib.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';
import 'package:server_box/view/widget/nav_rail.dart';

/// The bar's geometry.
///
/// Not `NavigationBar`'s: that one gives every destination an equal share of
/// the width and has to light one of them, so a "more" could be neither a
/// small button at the edge nor something that is not a place. The glyph and
/// the pill are M3's own measurements, so the two read the same.
abstract final class NavBarMetrics {
  /// Above the system's own inset. What `NavigationBar` was given here.
  static const height = kBottomNavigationBarHeight * 1.1;

  static const indicatorWidth = 64.0;
  static const indicatorHeight = 32.0;
  static const iconSize = 24.0;

  /// Between the pill and the name under it.
  static const labelGap = 4.0;

  /// What the trailing button takes at the right edge.
  static const trailingWidth = 48.0;

  /// How many tabs a bar [width] wide draws beside the trailing button: each
  /// its whole pill. The rest are behind that button.
  static int capacity(double width) {
    final fit = (width - trailingWidth) ~/ indicatorWidth;
    return fit < 1 ? 1 : fit;
  }

  /// Above the pill and below the name, once large text has made the bar
  /// taller than [height]. Small enough that at the default text size the
  /// bar is [height] exactly, as it was.
  static const labelInset = 4.0;
}

/// The app's bottom bar: [AppNavRail]'s counterpart on a phone.
///
/// A tab shows its name only while it is the one open, as the rail shows it
/// only while open. The trailing button is an action, never a place — it is
/// not lit, and [selectedIndex] never points at it.
class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.trailing,
    this.onTrailingTap,
    this.settingsItem,
    this.settingsSelected = false,
    this.onSettingsTap,
    this.onSettingsLongPress,
    this.darkOverlay = false,
  });

  final List<NavRailItem> items;

  /// Which item is lit. Out of range lights none: the tab that is open is
  /// behind [trailing].
  final int selectedIndex;

  final ValueChanged<int> onSelected;

  /// A glyph-only button against the right edge.
  final NavRailItem? trailing;
  final VoidCallback? onTrailingTap;

  /// Dedicated settings tab rendered as an equal slot in the iOS Liquid Glass
  /// floating pill bar (keeping a single centered pill without extra buttons).
  final NavRailItem? settingsItem;
  final bool settingsSelected;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onSettingsLongPress;

  /// Renders the floating Liquid Glass pill in dark obsidian glass, used when
  /// hovering over dark terminal views in light theme.
  final bool darkOverlay;

  /// As tall as the selected tab's pill and name need, and never shorter than
  /// [NavBarMetrics.height].
  ///
  /// The name is laid out at the text scale the system asks for, which the
  /// fixed height did not allow for: at twice the size it overflowed the bar.
  static final _heightCache = <
    (double?, double?, String?, FontWeight?, FontStyle?, String?, TextScaler),
    double
  >{};

  double _height(BuildContext context) {
    final style = _labelStyle(context);
    final scaler = MediaQuery.textScalerOf(context);
    final key = (
      style?.fontSize,
      style?.height,
      style?.fontFamily,
      style?.fontWeight,
      style?.fontStyle,
      style?.fontFamilyFallback?.join('\x00'),
      scaler,
    );
    if (_heightCache[key] case final cached?) return cached;
    final painter = TextPainter(
      text: TextSpan(text: 'M', style: style),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    final label = painter.height;
    painter.dispose();
    final needed =
        NavBarMetrics.indicatorHeight +
        NavBarMetrics.labelGap +
        label +
        2 * NavBarMetrics.labelInset;
    final height = needed > NavBarMetrics.height ? needed : NavBarMetrics.height;
    if (_heightCache.length >= 8) _heightCache.clear();
    _heightCache[key] = height;
    return height;
  }

  @override
  Widget build(BuildContext context) {
    if (LiquidGlassTheme.isActive(context)) {
      return _buildLiquidGlassBar(context);
    }
    final scheme = Theme.of(context).colorScheme;
    final barTheme = NavigationBarTheme.of(context);
    return Material(
      // `NavigationBar`'s own defaults, so a theme that sets nothing sees no
      // change.
      color: barTheme.backgroundColor ?? scheme.surfaceContainer,
      elevation: barTheme.elevation ?? 3,
      shadowColor: barTheme.shadowColor ?? Colors.transparent,
      surfaceTintColor: barTheme.surfaceTintColor ?? Colors.transparent,
      // The home indicator's room kept under the keyboard too: `padding` gives
      // it back only as the keyboard's last stretch goes down, so the page
      // above, sized by the larger of the two, grew past its height and then
      // shrank back by it.
      child: SafeArea(
        top: false,
        maintainBottomViewPadding: true,
        child: SizedBox(
          height: _height(context),
          child: Row(
            children: [
              for (final (at, item) in items.indexed)
                Expanded(
                  child: _NavBarTile(
                    item: item,
                    selected: at == selectedIndex,
                    onTap: () => onSelected(at),
                  ),
                ),
              if (trailing case final trailing?)
                SizedBox(
                  width: NavBarMetrics.trailingWidth,
                  child: _NavBarTrailing(
                    item: trailing,
                    onTap: onTrailingTap ?? () {},
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLiquidGlassBar(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 40) {
      return const SizedBox.shrink();
    }

    final p = LiquidGlassTheme.paletteOf(context, forceDark: darkOverlay);
    final slots = <_LiquidGlassSlot>[
      for (final (at, item) in items.indexed)
        _LiquidGlassSlot(
          item: item,
          selected: !settingsSelected && at == selectedIndex,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            onSelected(at);
          },
          onLongPress: item.onMenu == null ? null : () => item.onMenu!(null),
        ),
      if (settingsItem case final settings?)
        _LiquidGlassSlot(
          item: settings,
          selected: settingsSelected,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            onSettingsTap?.call();
          },
          onLongPress: onSettingsLongPress,
        )
      else if (trailing case final trailing?)
        _LiquidGlassSlot(
          item: trailing,
          selected: false,
          onTap: () {
            unawaited(HapticFeedback.selectionClick());
            onTrailingTap?.call();
          },
        ),
    ];

    final activeIndex = slots.indexWhere((slot) => slot.selected);
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final barHeight = textScale > 1.25
        ? LiquidGlassTheme.dockHeight + (textScale - 1.25) * 18
        : LiquidGlassTheme.dockHeight;

    return SafeArea(
      top: false,
      maintainBottomViewPadding: true,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LiquidGlassTheme.dockHorizontalMargin,
          4,
          LiquidGlassTheme.dockHorizontalMargin,
          LiquidGlassTheme.dockBottomGap,
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: LiquidGlassSurface(
              height: barHeight,
              borderRadius: BorderRadius.circular(barHeight / 2),
              blurSigma: 26,
              forceDark: darkOverlay,
              padding: const EdgeInsets.all(5),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final count = slots.length;
                  final slotWidth =
                      count > 0 ? constraints.maxWidth / count : 0.0;
                  return Stack(
                    children: [
                      if (activeIndex >= 0 && count > 0)
                        AnimatedPositioned(
                          duration: context.motion(
                            const Duration(milliseconds: 280),
                          ),
                          curve: Curves.easeOutCubic,
                          left: activeIndex * slotWidth,
                          top: 0,
                          bottom: 0,
                          width: slotWidth,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  (barHeight - 10) / 2,
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [p.lensTop, p.lensBottom],
                                ),
                                border: Border.all(
                                  color: p.lensSpecular,
                                  width: 0.9,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: p.blue.withValues(
                                      alpha: p.isDark ? 0.16 : 0.10,
                                    ),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      Row(
                        children: [
                          for (final slot in slots)
                            Expanded(
                              child: _LiquidGlassNavTile(
                                slot: slot,
                                palette: p,
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// What a selected tab's name is drawn in, from the bar's theme and then M3's.
TextStyle? _labelStyle(BuildContext context) {
  final theme = Theme.of(context);
  return NavigationBarTheme.of(
        context,
      ).labelTextStyle?.resolve({WidgetState.selected}) ??
      theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface);
}

/// The colours an item is drawn in, from the bar's theme and then M3's.
Color? _iconColor(BuildContext context, bool selected) {
  final scheme = Theme.of(context).colorScheme;
  final states = {if (selected) WidgetState.selected};
  return NavigationBarTheme.of(context).iconTheme?.resolve(states)?.color ??
      (selected ? scheme.onSecondaryContainer : scheme.onSurfaceVariant);
}

class _NavBarTile extends StatelessWidget {
  const _NavBarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final NavRailItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // How far this item is the one being looked at, 0 to 1 — the pill, the
    // glyph's colour and the name arriving under it are one movement.
    return TweenAnimationBuilder<double>(
      tween: Tween(end: selected ? 1.0 : 0.0),
      duration: context.motion(Durations.short4),
      curve: Curves.easeOut,
      builder: (context, on, _) => _build(context, on),
    );
  }

  Widget _build(BuildContext context, double on) {
    final theme = Theme.of(context);
    final barTheme = NavigationBarTheme.of(context);
    final shape = barTheme.indicatorShape ?? const StadiumBorder();
    final labelStyle = _labelStyle(context);
    // The count while there is one, and otherwise the mark while selected —
    // on the pill's corner, the one place the bar has for either. A row of
    // beta tabs is not a row of marks.
    final corner = item.badge?.call(1) ?? (on > 0.5 ? item.mark?.call(on) : null);

    final pill = SizedBox(
      width: NavBarMetrics.indicatorWidth,
      height: NavBarMetrics.indicatorHeight,
      child: DecoratedBox(
        decoration: ShapeDecoration(
          shape: shape,
          color: Color.lerp(
            Colors.transparent,
            barTheme.indicatorColor ?? theme.colorScheme.secondaryContainer,
            on,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            IconTheme.merge(
              data: IconThemeData(
                size: NavBarMetrics.iconSize,
                color: Color.lerp(
                  _iconColor(context, false),
                  _iconColor(context, true),
                  on,
                ),
              ),
              child: on > 0.5 ? item.selectedIcon : item.icon,
            ),
            if (corner != null) Positioned(top: -4, right: 2, child: corner),
          ],
        ),
      ),
    );

    final tile = InkWell(
      onTap: onTap,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Semantics(
        selected: selected,
        button: true,
        label: item.label,
        excludeSemantics: true,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            pill,
            // Grown in rather than switched on, so the pill rises to make
            // room as the name arrives instead of jumping.
            SizedBox(height: lerpDouble(0, NavBarMetrics.labelGap, on)),
            ClipRect(
              child: Align(
                heightFactor: on,
                child: Text(
                  item.label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle?.copyWith(
                    color: labelStyle.color?.withValues(
                      alpha: (labelStyle.color?.a ?? 1) * on,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return switch (item.onMenu) {
      null => tile,
      // Translucent, so the tap that switches tabs still reaches the ink
      // response under it; the long press wins the arena by holding past the
      // timeout. The same as a rail item.
      final onMenu => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onLongPress: () => onMenu(null),
        child: tile,
      ).onSecondary(onMenu),
    };
  }
}

class _NavBarTrailing extends StatelessWidget {
  const _NavBarTrailing({required this.item, required this.onTap});

  final NavRailItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: item.label,
      waitDuration: Durations.long2,
      child: InkResponse(
        onTap: onTap,
        radius: NavBarMetrics.trailingWidth / 2,
        child: Semantics(
          button: true,
          label: item.label,
          excludeSemantics: true,
          child: Center(
            child: IconTheme.merge(
              data: IconThemeData(
                size: NavBarMetrics.iconSize,
                color: _iconColor(context, false),
              ),
              child: item.icon,
            ),
          ),
        ),
      ),
    );
  }
}

final class _LiquidGlassSlot {
  const _LiquidGlassSlot({
    required this.item,
    required this.selected,
    required this.onTap,
    this.onLongPress,
  });

  final NavRailItem item;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
}

class _LiquidGlassNavTile extends StatelessWidget {
  const _LiquidGlassNavTile({required this.slot, required this.palette});

  final _LiquidGlassSlot slot;
  final LiquidGlassPalette palette;

  @override
  Widget build(BuildContext context) {
    final item = slot.item;
    final selected = slot.selected;
    final fg = selected ? palette.blue : palette.secondaryLabel;
    final corner = item.badge?.call(1) ?? (selected ? item.mark?.call(1) : null);

    Widget content = Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  AnimatedScale(
                    scale: selected ? 1.04 : 1.0,
                    duration: context.motion(const Duration(milliseconds: 220)),
                    curve: Curves.easeOutCubic,
                    child: IconTheme.merge(
                      data: IconThemeData(size: 21, color: fg),
                      child: selected ? item.selectedIcon : item.icon,
                    ),
                  ),
                  if (corner != null)
                    Positioned(top: -5, right: -10, child: corner),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1.15,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: -0.1,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    content = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: slot.onTap,
      onLongPress: slot.onLongPress,
      child: content,
    );

    return switch (item.onMenu) {
      null => content,
      final onMenu => content.onSecondary(onMenu),
    };
  }
}
