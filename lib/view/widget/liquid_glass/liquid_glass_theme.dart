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

  static const light = LiquidGlassPalette(
    isDark: false,
    canvasSolid: Color(0xFFEDF2FB),
    canvasTop: Color(0xFFE4EEFC),
    canvasMid: Color(0xFFF3F5FB),
    canvasBottom: Color(0xFFE3F2FA),
    orbA: Color(0x4A3898FF),
    orbB: Color(0x3B8A74FF),
    orbC: Color(0x3830D1B2),
    cardTop: Color(0xCCFFFFFF),
    cardBottom: Color(0xA6FFFFFF),
    cardBorder: Color(0xE0FFFFFF),
    cardSpecular: Color(0xF7FFFFFF),
    dockTop: Color(0xC2FFFFFF),
    dockBottom: Color(0x94F2F7FF),
    dockBorder: Color(0xE6FFFFFF),
    dockSpecular: Color(0xFAFFFFFF),
    dockBottomRim: Color(0x2E7896D2),
    dockShadow: Color(0x26102448),
    lensTop: Color(0xF5FFFFFF),
    lensBottom: Color(0xC4EBF3FF),
    lensSpecular: Color(0xFFFFFFFF),
    ctrlTop: Color(0xC7FFFFFF),
    ctrlBottom: Color(0x8CFFFFFF),
    ctrlBorder: Color(0xE0FFFFFF),
    fieldBg: Color(0x9EFFFFFF),
    sheetBg: Color(0xEBF6F8FC),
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
    secondaryLabel: Color(0xB33C3C43),
    tertiaryLabel: Color(0x7D3C3C43),
  );

  static const dark = LiquidGlassPalette(
    isDark: true,
    canvasSolid: Color(0xFF070B14),
    canvasTop: Color(0xFF070C18),
    canvasMid: Color(0xFF0A0E19),
    canvasBottom: Color(0xFF060E16),
    orbA: Color(0x5C0A84FF),
    orbB: Color(0x4A5E5CE6),
    orbC: Color(0x4030D1B2),
    cardTop: Color(0xA32C3140),
    cardBottom: Color(0x8C1B1E28),
    cardBorder: Color(0x2BFFFFFF),
    cardSpecular: Color(0x40FFFFFF),
    dockTop: Color(0xAD3A3F4F),
    dockBottom: Color(0x991E212C),
    dockBorder: Color(0x3DFFFFFF),
    dockSpecular: Color(0x5EFFFFFF),
    dockBottomRim: Color(0x2B0A84FF),
    dockShadow: Color(0x96000000),
    lensTop: Color(0x36FFFFFF),
    lensBottom: Color(0x1C78AFFF),
    lensSpecular: Color(0x59FFFFFF),
    ctrlTop: Color(0xA3424859),
    ctrlBottom: Color(0x8A262A36),
    ctrlBorder: Color(0x38FFFFFF),
    fieldBg: Color(0x8F2D3242),
    sheetBg: Color(0xE61E222D),
    hairline: Color(0x21FFFFFF),
    blue: Color(0xFF0A84FF),
    green: Color(0xFF30D158),
    orange: Color(0xFFFF9F0A),
    indigo: Color(0xFF5E5CE6),
    teal: Color(0xFF40C8E0),
    purple: Color(0xFFBF5AF2),
    red: Color(0xFFFF453A),
    gray: Color(0xFF98989D),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xB3EBEBF5),
    tertiaryLabel: Color(0x78EBEBF5),
  );

  /// Smoked obsidian glass used for dark overlays (such as over SSH terminals).
  static const darkOverlay = LiquidGlassPalette(
    isDark: true,
    canvasSolid: Color(0xFF080B10),
    canvasTop: Color(0xFF080B10),
    canvasMid: Color(0xFF080B10),
    canvasBottom: Color(0xFF080B10),
    orbA: Color(0x330A84FF),
    orbB: Color(0x2630D1B2),
    orbC: Color(0x245E5CE6),
    cardTop: Color(0xA62B303E),
    cardBottom: Color(0x94181B24),
    cardBorder: Color(0x2EFFFFFF),
    cardSpecular: Color(0x47FFFFFF),
    dockTop: Color(0xB3363B4B),
    dockBottom: Color(0xA11C1F29),
    dockBorder: Color(0x3DFFFFFF),
    dockSpecular: Color(0x59FFFFFF),
    dockBottomRim: Color(0x265AC8FA),
    dockShadow: Color(0x99000000),
    lensTop: Color(0x38FFFFFF),
    lensBottom: Color(0x1E78AFFF),
    lensSpecular: Color(0x59FFFFFF),
    ctrlTop: Color(0xA33B4152),
    ctrlBottom: Color(0x8C222630),
    ctrlBorder: Color(0x36FFFFFF),
    fieldBg: Color(0x8F282C38),
    sheetBg: Color(0xE81C2029),
    hairline: Color(0x24FFFFFF),
    blue: Color(0xFF5AC8FA),
    green: Color(0xFF30D158),
    orange: Color(0xFFFF9F0A),
    indigo: Color(0xFF5E5CE6),
    teal: Color(0xFF40C8E0),
    purple: Color(0xFFBF5AF2),
    red: Color(0xFFFF453A),
    gray: Color(0xFF98989D),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xB5EBEBF5),
    tertiaryLabel: Color(0x78EBEBF5),
  );
}

/// Global helpers for checking and applying the iOS 26 Liquid Glass theme.
abstract final class LiquidGlassTheme {
  static const double cardRadius = 22.0;
  static const double dockHeight = 58.0;
  static const double dockRadius = 29.0;
  static const double dockHorizontalMargin = 16.0;
  static const double dockBottomGap = 8.0;

  /// Extra bottom scroll clearance reserved below content so scrollable pages
  /// flow under the floating glass tab pill without trapping the last item.
  static const double navBarClearance = dockHeight + dockBottomGap + 18.0;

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

  /// Whether the built-in iOS 26 ambient gradient + glowing orbs should paint
  /// behind transparent Scaffolds (disabled when a custom theme background is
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
  /// concentric radii, and ripple-free touch styling onto [base] while
  /// preserving fl_lib's swipe-back transitions.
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
      primaryContainer: p.blue.withValues(alpha: dark ? 0.24 : 0.14),
      onPrimaryContainer: p.blue,
      secondary: p.indigo,
      onSecondary: Colors.white,
      secondaryContainer: p.indigo.withValues(alpha: dark ? 0.24 : 0.14),
      onSecondaryContainer: p.indigo,
      tertiary: p.teal,
      onTertiary: Colors.white,
      error: p.red,
      onError: Colors.white,
      surface: p.canvasSolid,
      surfaceContainerLowest: dark ? const Color(0xFF141720) : Colors.white,
      surfaceContainerLow: p.cardBottom,
      surfaceContainer: p.cardTop,
      surfaceContainerHigh: p.ctrlTop,
      surfaceContainerHighest: p.fieldBg,
      outlineVariant: p.hairline,
    );

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(cardRadius),
      side: BorderSide(color: p.cardBorder, width: 0.8),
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
        centerTitle: false,
      ),
      listTileTheme: base.listTileTheme.copyWith(shape: tileShape),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.sheetBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      switchTheme: SwitchThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return p.green;
          return (dark ? Colors.white : Colors.black).withValues(alpha: 0.18);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
