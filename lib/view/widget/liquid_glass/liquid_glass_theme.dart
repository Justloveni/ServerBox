import 'package:fl_lib/fl_lib.dart';
import 'package:fl_lib/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/data/store/setting.dart';
import 'package:server_box/data/store/stores.dart';

/// Color tokens and geometry for the iOS 26 Liquid Glass design language.
final class LiquidGlassPalette {
  const LiquidGlassPalette({
    required this.isDark,
    required this.canvasSolid,
    required this.canvasTop,
    required this.canvasMid,
    required this.canvasBottom,
    required this.orbA,
    required this.orbB,
    required this.orbC,
    required this.cardTop,
    required this.cardBottom,
    required this.cardBorder,
    required this.cardSpecular,
    required this.dockTop,
    required this.dockBottom,
    required this.dockBorder,
    required this.dockSpecular,
    required this.dockBottomRim,
    required this.dockShadow,
    required this.lensTop,
    required this.lensBottom,
    required this.lensSpecular,
    required this.ctrlTop,
    required this.ctrlBottom,
    required this.ctrlBorder,
    required this.fieldBg,
    required this.sheetBg,
    required this.hairline,
    required this.blue,
    required this.green,
    required this.orange,
    required this.indigo,
    required this.teal,
    required this.purple,
    required this.red,
    required this.gray,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.dockInactiveIcon,
    required this.dockInactiveLabel,
  });

  final bool isDark;
  final Color canvasSolid;
  final Color canvasTop;
  final Color canvasMid;
  final Color canvasBottom;
  final Color orbA;
  final Color orbB;
  final Color orbC;
  final Color cardTop;
  final Color cardBottom;
  final Color cardBorder;
  final Color cardSpecular;
  final Color dockTop;
  final Color dockBottom;
  final Color dockBorder;
  final Color dockSpecular;
  final Color dockBottomRim;
  final Color dockShadow;
  final Color lensTop;
  final Color lensBottom;
  final Color lensSpecular;
  final Color ctrlTop;
  final Color ctrlBottom;
  final Color ctrlBorder;
  final Color fieldBg;
  final Color sheetBg;
  final Color hairline;
  final Color blue;
  final Color green;
  final Color orange;
  final Color indigo;
  final Color teal;
  final Color purple;
  final Color red;
  final Color gray;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color dockInactiveIcon;
  final Color dockInactiveLabel;

  static const light = LiquidGlassPalette(
    isDark: false,
    canvasSolid: Color(0xFFF2F2F7),
    canvasTop: Color(0xFFF2F2F7),
    canvasMid: Color(0xFFF2F2F7),
    canvasBottom: Color(0xFFF2F2F7),
    orbA: Color(0x00000000),
    orbB: Color(0x00000000),
    orbC: Color(0x00000000),
    cardTop: Color(0xFFFFFFFF),
    cardBottom: Color(0xFFFFFFFF),
    cardBorder: Color(0x0D000000),
    cardSpecular: Color(0x0F000000),
    dockTop: Color(0xC2FFFFFF),
    dockBottom: Color(0xB0F2F4F8),
    dockBorder: Color(0x18000000),
    dockSpecular: Color(0xFAFFFFFF),
    dockBottomRim: Color(0x14000000),
    dockShadow: Color(0x220F172A),
    lensTop: Color(0x1F007AFF),
    lensBottom: Color(0x12007AFF),
    lensSpecular: Color(0xE0FFFFFF),
    ctrlTop: Color(0xDBFFFFFF),
    ctrlBottom: Color(0xCCFFFFFF),
    ctrlBorder: Color(0x14000000),
    fieldBg: Color(0x1F767680),
    sheetBg: Color(0xF5F2F2F7),
    hairline: Color(0x243C3C43),
    blue: Color(0xFF007AFF),
    green: Color(0xFF34C759),
    orange: Color(0xFFFF9500),
    indigo: Color(0xFF5856D6),
    teal: Color(0xFF30B0C7),
    purple: Color(0xFFAF52DE),
    red: Color(0xFFFF3B30),
    gray: Color(0xFF8E8E93),
    label: Color(0xFF000000),
    secondaryLabel: Color(0xFF6C6C70),
    tertiaryLabel: Color(0xFFC7C7CC),
    dockInactiveIcon: Color(0xDE1C1C1E),
    dockInactiveLabel: Color(0xCC1C1C1E),
  );

  static const dark = LiquidGlassPalette(
    isDark: true,
    canvasSolid: Color(0xFF000000),
    canvasTop: Color(0xFF000000),
    canvasMid: Color(0xFF000000),
    canvasBottom: Color(0xFF000000),
    orbA: Color(0x00000000),
    orbB: Color(0x00000000),
    orbC: Color(0x00000000),
    cardTop: Color(0xFF1C1C1E),
    cardBottom: Color(0xFF1C1C1E),
    cardBorder: Color(0x0EFFFFFF),
    cardSpecular: Color(0x14FFFFFF),
    dockTop: Color(0x942C2C32),
    dockBottom: Color(0xB016161A),
    dockBorder: Color(0x2BFFFFFF),
    dockSpecular: Color(0x5CFFFFFF),
    dockBottomRim: Color(0x26FFFFFF),
    dockShadow: Color(0xB8000000),
    lensTop: Color(0x22FFFFFF),
    lensBottom: Color(0x10FFFFFF),
    lensSpecular: Color(0x38FFFFFF),
    ctrlTop: Color(0xB3323238),
    ctrlBottom: Color(0xBD1E1E22),
    ctrlBorder: Color(0x26FFFFFF),
    fieldBg: Color(0xFF1C1C1E),
    sheetBg: Color(0xF51C1C1E),
    hairline: Color(0x18FFFFFF),
    blue: Color(0xFF0A84FF),
    green: Color(0xFF30D158),
    orange: Color(0xFFFF9F0A),
    indigo: Color(0xFF5E5CE6),
    teal: Color(0xFF40C8E0),
    purple: Color(0xFFBF5AF2),
    red: Color(0xFFFF453A),
    gray: Color(0xFF8E8E93),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xFF8E8E93),
    tertiaryLabel: Color(0xFF545458),
    dockInactiveIcon: Color(0xF2FFFFFF),
    dockInactiveLabel: Color(0xE6FFFFFF),
  );

  /// Smoked crystal glass used for dark overlays (such as over SSH terminals).
  static const darkOverlay = dark;
}

/// Global helpers for checking and applying the iOS 26 Liquid Glass theme.
abstract final class LiquidGlassTheme {
  static const double cardRadius = 24.0;
  static const double formCardRadius = 16.0;
  static const double dockHeight = 64.0;
  static const double dockRadius = 32.0;
  static const double dockHorizontalMargin = 14.0;
  static const double dockBottomGap = 8.0;

  /// Harmonious amplified icon & control metrics matching native iOS 26.
  static const double iconBadgeSize = 34.0;
  static const double iconBadgeGlyphSize = 19.5;
  static const double topControlSize = 40.0;
  static const double largeTitleSize = 34.0;
  static const double rowTitleSize = 16.5;

  /// Extra bottom scroll clearance reserved below content so scrollable pages
  /// flow cleanly behind the floating smoked-crystal tab pill.
  static const double navBarClearance = dockHeight + dockBottomGap + 24.0;

  /// Whether the user setting enables Liquid Glass.
  static bool get settingEnabled => getIt.isRegistered<SettingStore>()
      ? Stores.setting.iosLiquidGlass.fetch()
      : false;

  /// Whether the compact host list hides mini CPU/memory bars for minimal rows.
  static bool get minimalHostList => getIt.isRegistered<SettingStore>()
      ? Stores.setting.iosMinimalHostList.fetch()
      : false;

  /// Whether Liquid Glass chrome should render in [context].
  static bool isActive(BuildContext context) => settingEnabled;

  /// Whether the built-in iOS 26 canvas backdrop should paint behind
  /// transparent Scaffolds (disabled when a custom theme background is
  /// configured so the user's wallpaper shines through).
  static bool shouldPaintAmbientBackdrop(BuildContext context) =>
      isActive(context) && !AppThemeSource.current().hasBackground;

  /// Whether reduced transparency / high contrast accessibility is requested.
  static bool reducedTransparency(BuildContext context) =>
      MediaQuery.highContrastOf(context);

  static LiquidGlassPalette paletteOf(
    BuildContext context, {
    bool forceDark = false,
  }) {
    if (forceDark) return LiquidGlassPalette.darkOverlay;
    return context.isDark ? LiquidGlassPalette.dark : LiquidGlassPalette.light;
  }

  /// Applies iOS 26 Liquid Glass surfaces, Apple iOS blue accent cohesion,
  /// pure OLED dark / native light inset-grouped cards, and ripple-free touch
  /// styling onto [base] while preserving fl_lib's swipe-back transitions.
  static ThemeData applyTheme(
    ThemeData base, {
    required bool enabled,
    required bool hasCustomBackground,
  }) {
    if (!enabled) return base;
    final dark = base.brightness == Brightness.dark;
    final p = dark ? LiquidGlassPalette.dark : LiquidGlassPalette.light;
    final cs = base.colorScheme;
    final scheme = cs.copyWith(
      primary: p.blue,
      onPrimary: Colors.white,
      primaryContainer: p.blue.withValues(alpha: dark ? 0.22 : 0.14),
      onPrimaryContainer: p.blue,
      secondary: p.indigo,
      onSecondary: Colors.white,
      secondaryContainer: p.indigo.withValues(alpha: dark ? 0.22 : 0.14),
      onSecondaryContainer: p.indigo,
      tertiary: p.teal,
      onTertiary: Colors.white,
      error: p.red,
      onError: Colors.white,
      surface: p.canvasSolid,
      surfaceContainerLowest: dark ? const Color(0xFF0E0E10) : Colors.white,
      surfaceContainerLow: p.cardBottom,
      surfaceContainer: p.cardTop,
      surfaceContainerHigh: dark ? const Color(0xFF2C2C2E) : const Color(0xFFE5E5EA),
      surfaceContainerHighest: dark ? const Color(0xFF3A3A3C) : const Color(0xFFE5E5EA),
      outlineVariant: p.hairline,
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(formCardRadius),
      side: BorderSide(color: p.cardBorder, width: 0.5),
    );
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      colorScheme: scheme,
      primaryColor: p.blue,
      scaffoldBackgroundColor: hasCustomBackground
          ? Colors.transparent
          : p.canvasSolid,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: (dark ? Colors.white : Colors.black).withValues(
        alpha: 0.05,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: p.cardTop,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(
        color: p.hairline,
        thickness: 0.5,
        space: 0.5,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
      listTileTheme: base.listTileTheme.copyWith(shape: tileShape),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.sheetBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.green;
          return dark ? const Color(0xFF39393D) : const Color(0xFFE5E5EA);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
