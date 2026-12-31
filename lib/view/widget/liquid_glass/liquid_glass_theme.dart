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
    canvasSolid: Color(0xFFF1F4FA),
    canvasTop: Color(0xFFEBF2FC),
    canvasMid: Color(0xFFF4F5FA),
    canvasBottom: Color(0xFFE8F3FA),
    orbA: Color(0x3D3898FF),
    orbB: Color(0x2E8A74FF),
    orbC: Color(0x2B30D1B2),
    cardTop: Color(0xC7FFFFFF),
    cardBottom: Color(0xA8FFFFFF),
    cardBorder: Color(0xD6FFFFFF),
    cardSpecular: Color(0xF2FFFFFF),
    dockTop: Color(0xB8FFFFFF),
    dockBottom: Color(0x8AF4F8FF),
    dockBorder: Color(0xDEFFFFFF),
    dockSpecular: Color(0xF5FFFFFF),
    dockBottomRim: Color(0x297896D2),
    dockShadow: Color(0x24102448),
    lensTop: Color(0xF2FFFFFF),
    lensBottom: Color(0xBAEBF3FF),
    lensSpecular: Color(0xFFFFFFFF),
    ctrlTop: Color(0xC2FFFFFF),
    ctrlBottom: Color(0x85FFFFFF),
    ctrlBorder: Color(0xDBFFFFFF),
    fieldBg: Color(0x94FFFFFF),
    sheetBg: Color(0xE8F6F8FC),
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
    secondaryLabel: Color(0xAD3C3C43),
    tertiaryLabel: Color(0x7A3C3C43),
  );

  static const dark = LiquidGlassPalette(
    isDark: true,
    canvasSolid: Color(0xFF070A12),
    canvasTop: Color(0xFF060912),
    canvasMid: Color(0xFF090C14),
    canvasBottom: Color(0xFF050B11),
    orbA: Color(0x420A84FF),
    orbB: Color(0x385E5CE6),
    orbC: Color(0x2930D1B2),
    cardTop: Color(0x9E262A36),
    cardBottom: Color(0x871A1D26),
    cardBorder: Color(0x26FFFFFF),
    cardSpecular: Color(0x38FFFFFF),
    dockTop: Color(0xA6363A48),
    dockBottom: Color(0x941C1F2A),
    dockBorder: Color(0x38FFFFFF),
    dockSpecular: Color(0x52FFFFFF),
    dockBottomRim: Color(0x260A84FF),
    dockShadow: Color(0x8C000000),
    lensTop: Color(0x3BFFFFFF),
    lensBottom: Color(0x2178AFFF),
    lensSpecular: Color(0x61FFFFFF),
    ctrlTop: Color(0x993E4352),
    ctrlBottom: Color(0x82252834),
    ctrlBorder: Color(0x36FFFFFF),
    fieldBg: Color(0x8A2F3442),
    sheetBg: Color(0xE01F232D),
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
    secondaryLabel: Color(0xADEBEBF5),
    tertiaryLabel: Color(0x73EBEBF5),
  );

  /// Smoked obsidian glass used for dark overlays (such as over SSH terminals).
  static const darkOverlay = LiquidGlassPalette(
    isDark: true,
    canvasSolid: Color(0xFF080B10),
    canvasTop: Color(0xFF080B10),
    canvasMid: Color(0xFF080B10),
    canvasBottom: Color(0xFF080B10),
    orbA: Color(0x290A84FF),
    orbB: Color(0x1F30D1B2),
    orbC: Color(0x1A5E5CE6),
    cardTop: Color(0xA62B303E),
    cardBottom: Color(0x94181B24),
    cardBorder: Color(0x2EFFFFFF),
    cardSpecular: Color(0x47FFFFFF),
    dockTop: Color(0xAD363A48),
    dockBottom: Color(0x9E1C1F28),
    dockBorder: Color(0x38FFFFFF),
    dockSpecular: Color(0x52FFFFFF),
    dockBottomRim: Color(0x265AC8FA),
    dockShadow: Color(0x99000000),
    lensTop: Color(0x3DFFFFFF),
    lensBottom: Color(0x2478AFFF),
    lensSpecular: Color(0x61FFFFFF),
    ctrlTop: Color(0x9E3A404F),
    ctrlBottom: Color(0x8A222630),
    ctrlBorder: Color(0x33FFFFFF),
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
  static const double cardRadius = 20.0;
  static const double dockHeight = 62.0;
  static const double dockRadius = 31.0;
  static const double dockHorizontalMargin = 16.0;
  static const double dockBottomGap = 10.0;

  /// Extra bottom scroll clearance reserved below content so scrollable pages
  /// flow under the floating glass tab pill without trapping the last item.
  static const double navBarClearance = dockHeight + dockBottomGap + 14.0;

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

  /// Applies iOS 26 Liquid Glass surfaces, concentric radii, and ripple-free
  /// touch styling onto [base] while preserving fl_lib's swipe-back transitions.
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
