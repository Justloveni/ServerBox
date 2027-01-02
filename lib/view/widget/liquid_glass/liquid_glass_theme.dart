import 'package:fl_lib/fl_lib.dart';
import 'package:fl_lib/theme.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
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
    // A restrained atmospheric wash keeps the grouped iOS canvas from
    // reading as a flat grey sheet, while remaining quiet behind content.
    orbA: Color(0x16007AFF),
    orbB: Color(0x0D8E7CFF),
    orbC: Color(0x0A30B0C7),
    cardTop: Color(0xFFFFFFFF),
    cardBottom: Color(0xFFFFFFFF),
    cardBorder: Color(0x0D000000),
    cardSpecular: Color(0x0F000000),
    dockTop: Color(0x50FFFFFF),
    dockBottom: Color(0x38F2F4F8),
    dockBorder: Color(0x24000000),
    dockSpecular: Color(0xFFFFFFFF),
    dockBottomRim: Color(0x14000000),
    dockShadow: Color(0x180F172A),
    lensTop: Color(0x18007AFF),
    lensBottom: Color(0x0E007AFF),
    lensSpecular: Color(0xE6FFFFFF),
    ctrlTop: Color(0xE0FFFFFF),
    ctrlBottom: Color(0xD4F8F8FA),
    ctrlBorder: Color(0x10000000),
    fieldBg: Color(0xFFFFFFFF),
    sheetBg: Color(0xF8F2F2F7),
    hairline: Color(0x1F3C3C43),
    blue: Color(0xFF007AFF),
    green: Color(0xFF34C759),
    orange: Color(0xFFFF8524),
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
    // Near-black remains the terminal canvas; these low-opacity glows only
    // add depth to the surrounding app surfaces and never tint SSH output.
    orbA: Color(0x120A84FF),
    orbB: Color(0x0A5E5CE6),
    orbC: Color(0x0830B0C7),
    cardTop: Color(0xFF141418),
    cardBottom: Color(0xFF141418),
    cardBorder: Color(0x14FFFFFF),
    cardSpecular: Color(0x14FFFFFF),
    dockTop: Color(0x6426262C),
    dockBottom: Color(0x68141418),
    dockBorder: Color(0x28FFFFFF),
    dockSpecular: Color(0x52FFFFFF),
    dockBottomRim: Color(0x1EFFFFFF),
    dockShadow: Color(0x9E000000),
    lensTop: Color(0x14FFFFFF),
    lensBottom: Color(0x08FFFFFF),
    lensSpecular: Color(0x22FFFFFF),
    ctrlTop: Color(0xD61C1D22),
    ctrlBottom: Color(0xCC18191E),
    ctrlBorder: Color(0x18FFFFFF),
    fieldBg: Color(0xFF141418),
    sheetBg: Color(0xF8141418),
    hairline: Color(0x16FFFFFF),
    blue: Color(0xFF0A84FF),
    green: Color(0xFF30D158),
    orange: Color(0xFFFF8524),
    indigo: Color(0xFF5E5CE6),
    teal: Color(0xFF40C8E0),
    purple: Color(0xFFBF5AF2),
    red: Color(0xFFFF453A),
    gray: Color(0xFF8E8E93),
    label: Color(0xFFFFFFFF),
    secondaryLabel: Color(0xFF8E919A),
    tertiaryLabel: Color(0xFF555861),
    dockInactiveIcon: Color(0xF0FFFFFF),
    dockInactiveLabel: Color(0xE0FFFFFF),
  );

  /// Smoked crystal glass used for dark overlays (such as over SSH terminals).
  static const darkOverlay = dark;

  /// Active theme accent color (follows user's Theme / Color Seed setting).
  Color get accent => blue;

  /// High-contrast foreground color painted on top of solid [accent] surfaces.
  Color get onAccent =>
      accent.computeLuminance() > 0.56 ? Colors.black : Colors.white;

  /// Neutral matte surface for flat in-page icon squircles (zero heavy glass).
  Color get iconTileFill =>
      isDark ? const Color(0xFF1E1F25) : const Color(0xFFF0F1F5);

  /// Whisper-thin border for flat matte icon squircles.
  Color get iconTileBorder =>
      isDark ? const Color(0x14FFFFFF) : const Color(0x0F000000);

  /// Returns a copy tinted with the live [accentColor] and optional custom
  /// theme surfaces when a user applies a custom Theme Package preset.
  LiquidGlassPalette resolveWith({
    required Color accentColor,
    Color? canvasColor,
    Color? cardColor,
    Color? labelColor,
    Color? secondaryLabelColor,
  }) {
    final effectiveCanvas = canvasColor ?? canvasSolid;
    final effectiveCard = cardColor ?? cardTop;
    return LiquidGlassPalette(
      isDark: isDark,
      canvasSolid: effectiveCanvas,
      canvasTop: effectiveCanvas,
      canvasMid: effectiveCanvas,
      canvasBottom: effectiveCanvas,
      orbA: orbA,
      orbB: orbB,
      orbC: orbC,
      cardTop: effectiveCard,
      cardBottom: effectiveCard,
      cardBorder: cardBorder,
      cardSpecular: cardSpecular,
      dockTop: dockTop,
      dockBottom: dockBottom,
      dockBorder: dockBorder,
      dockSpecular: dockSpecular,
      dockBottomRim: dockBottomRim,
      dockShadow: dockShadow,
      lensTop: isDark ? lensTop : accentColor.withValues(alpha: 0.14),
      lensBottom: isDark ? lensBottom : accentColor.withValues(alpha: 0.07),
      lensSpecular: lensSpecular,
      ctrlTop: ctrlTop,
      ctrlBottom: ctrlBottom,
      ctrlBorder: ctrlBorder,
      fieldBg: cardColor ?? fieldBg,
      sheetBg: sheetBg,
      hairline: hairline,
      blue: accentColor,
      green: green,
      orange: orange,
      indigo: indigo,
      teal: teal,
      purple: purple,
      red: red,
      gray: gray,
      label: labelColor ?? label,
      secondaryLabel: secondaryLabelColor ?? secondaryLabel,
      tertiaryLabel: tertiaryLabel,
      dockInactiveIcon: dockInactiveIcon,
      dockInactiveLabel: dockInactiveLabel,
    );
  }
}

/// Curated accent swatches offered in Appearance / Settings quick controls.
final class LiquidGlassAccentPreset {
  const LiquidGlassAccentPreset(this.nameZh, this.nameEn, this.color);

  final String nameZh;
  final String nameEn;
  final Color color;

  static const List<LiquidGlassAccentPreset> presets = [
    LiquidGlassAccentPreset('苹果蓝', 'Blue', Color(0xFF0A84FF)),
    LiquidGlassAccentPreset('琥珀橙', 'Amber', Color(0xFFFF8524)),
    LiquidGlassAccentPreset('薄荷绿', 'Mint', Color(0xFF30D158)),
    LiquidGlassAccentPreset('星云紫', 'Indigo', Color(0xFF7C6CFF)),
    LiquidGlassAccentPreset('珊瑚红', 'Coral', Color(0xFFFF453A)),
    LiquidGlassAccentPreset('钛银灰', 'Titanium', Color(0xFF8E95A3)),
  ];
}

/// Global helpers for checking and applying the iOS 26 Liquid Glass theme.
abstract final class LiquidGlassTheme {
  /// Upstream `fl_lib` stock `primaryColor` default (`0xFF8872DF`).
  static const int defaultFlLibColorSeed = 4287106639;

  static const double cardRadius = 24.0;
  static const double formCardRadius = 18.0;
  static const double dockHeight = 62.0;
  static const double dockRadius = 31.0;
  static const double dockHorizontalMargin = 16.0;
  static const double dockBottomGap = 8.0;

  /// Enlarged Apple-native iOS 26 icon, title & control metrics.
  static const double iconBadgeSize = 38.0;
  static const double iconBadgeGlyphSize = 20.5;
  static const double topControlSize = 40.0;
  static const double largeTitleSize = 34.0;
  static const double rowTitleSize = 17.0;

  /// Extra bottom scroll clearance reserved below content so scrollable pages
  /// flow cleanly behind the floating smoked-crystal tab pill.
  static const double navBarClearance = dockHeight + dockBottomGap + 24.0;

  /// Whether the user setting enables Liquid Glass.
  // The iPhone redesign is the app's native presentation, not an opt-in
  // experiment. Keep it enabled on iOS so an older persisted false value
  // cannot silently leave the redesigned build looking like the legacy app.
  // Other platforms retain their existing appearance.
  static bool get settingEnabled =>
      isIOS ||
      (getIt.isRegistered<SettingStore>()
          ? Stores.setting.iosLiquidGlass.fetch()
          : false);

  /// Whether the compact host list hides mini CPU/memory bars for minimal rows.
  static bool get minimalHostList => getIt.isRegistered<SettingStore>()
      ? Stores.setting.iosMinimalHostList.fetch()
      : false;

  /// Whether Liquid Glass chrome should render in [context].
  static bool isActive(BuildContext context) => settingEnabled;

  static bool _hasPalette(Map<String, int>? palette) =>
      palette != null && palette.isNotEmpty;

  /// Whether a theme package with its own palette or background is active.
  static bool hasCustomThemeActive({bool? dark}) {
    if (!getIt.isRegistered<SettingStore>()) return false;
    final source = AppThemeSource.current();
    if (source.hasBackground) return true;
    if (dark != null) {
      return _hasPalette(dark ? source.paletteDark : source.paletteLight);
    }
    return _hasPalette(source.paletteDark) || _hasPalette(source.paletteLight);
  }

  /// Whether the quick accent swatch [presetColor] matches the active accent.
  static bool isAccentPresetSelected(BuildContext context, Color presetColor) {
    final isDark = context.isDark;
    if (hasCustomThemeActive(dark: isDark)) {
      return Theme.of(context).colorScheme.primary.toARGB32() ==
          presetColor.toARGB32();
    }
    if (!getIt.isRegistered<SettingStore>()) {
      return Theme.of(context).colorScheme.primary.toARGB32() ==
          presetColor.toARGB32();
    }
    final stored = Stores.setting.colorSeed.fetch();
    if (stored == defaultFlLibColorSeed) {
      return presetColor.toARGB32() ==
          LiquidGlassAccentPreset.presets.first.color.toARGB32();
    }
    return stored == presetColor.toARGB32();
  }

  /// Whether the Terminal tab is currently showing a dark live terminal
  /// session (false on the Terminal launchpad or over a light terminal theme).
  static final ValueNotifier<bool> terminalDarkOverlay = ValueNotifier<bool>(
    false,
  );

  /// Status-bar and system navigation-bar overlay style matching [dark].
  ///
  /// Transparent AppBars evaluate to `Brightness.dark` in Flutter by default
  /// (`0x00000000`), which leaves white status-bar text on Light iOS screens
  /// unless an explicit [SystemUiOverlayStyle] is supplied.
  static SystemUiOverlayStyle overlayStyleFor({required bool dark}) =>
      (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        systemNavigationBarIconBrightness:
            dark ? Brightness.light : Brightness.dark,
      );

  /// Whether the built-in iOS 26 canvas backdrop should paint behind
  /// transparent Scaffolds (disabled when a custom theme background or custom
  /// theme palette is active so the user's chosen theme renders cleanly).
  static bool shouldPaintAmbientBackdrop(BuildContext context) =>
      isActive(context) && !hasCustomThemeActive(dark: context.isDark);

  /// Whether reduced transparency / high contrast accessibility is requested.
  static bool reducedTransparency(BuildContext context) =>
      MediaQuery.highContrastOf(context);

  static Color _resolveAccent(Color? seed, {required bool dark}) {
    final fallback =
        dark ? LiquidGlassPalette.dark.blue : LiquidGlassPalette.light.blue;
    if (seed == null || seed.toARGB32() == defaultFlLibColorSeed) {
      return fallback;
    }
    final hsl = HSLColor.fromColor(seed);
    if (dark && hsl.lightness < 0.45) {
      return hsl.withLightness(0.58).toColor();
    }
    if (!dark && hsl.lightness > 0.52) {
      // Neutral/desaturated accents (e.g. Titanium Gray) need deeper contrast
      // on light frosted surfaces while vivid hues stay vibrant at 0.46.
      final target = hsl.saturation < 0.2 ? 0.38 : 0.46;
      return hsl.withLightness(target).toColor();
    }
    return seed;
  }

  static LiquidGlassPalette paletteOf(
    BuildContext context, {
    bool forceDark = false,
  }) {
    final theme = Theme.of(context);
    final isDark = forceDark || context.isDark;
    final base = isDark ? LiquidGlassPalette.dark : LiquidGlassPalette.light;
    final primary = forceDark && !context.isDark
        ? _resolveAccent(theme.colorScheme.primary, dark: true)
        : theme.colorScheme.primary;
    final useCustomSurface =
        !forceDark && hasCustomThemeActive(dark: isDark);
    return base.resolveWith(
      accentColor: primary,
      canvasColor: useCustomSurface ? theme.colorScheme.surface : null,
      cardColor: useCustomSurface
          ? (theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow)
          : null,
      labelColor: useCustomSurface ? theme.colorScheme.onSurface : null,
      secondaryLabelColor: useCustomSurface
          ? theme.colorScheme.onSurfaceVariant
          : null,
    );
  }

  /// Applies clean pure OLED dark / native light matte surfaces and ripple-free
  /// iOS 26 polish onto [base] while honoring the user's selected color seed,
  /// ThemeMode, custom Theme Packages, and custom backgrounds.
  static ThemeData applyTheme(
    ThemeData base, {
    required bool enabled,
    required bool hasCustomBackground,
    Color? seed,
    bool hasCustomThemePalette = false,
  }) {
    if (!enabled) return base;
    final dark = base.brightness == Brightness.dark;
    final p = dark ? LiquidGlassPalette.dark : LiquidGlassPalette.light;
    final cs = base.colorScheme;

    // Respect Theme Package palettes completely; otherwise keep clean OLED/Light
    // matte surfaces while honoring any custom color seed picked by the user.
    final accent = hasCustomThemePalette
        ? cs.primary
        : _resolveAccent(seed, dark: dark);
    final onAccent =
        accent.computeLuminance() > 0.56 ? Colors.black : Colors.white;

    final scheme = hasCustomThemePalette
        ? cs
        : cs.copyWith(
            primary: accent,
            onPrimary: onAccent,
            primaryContainer: accent.withValues(alpha: dark ? 0.22 : 0.14),
            onPrimaryContainer: accent,
            error: p.red,
            onError: Colors.white,
            surface: p.canvasSolid,
            surfaceContainerLowest:
                dark ? const Color(0xFF0A0A0D) : Colors.white,
            surfaceContainerLow: p.cardBottom,
            surfaceContainer: p.cardTop,
            surfaceContainerHigh:
                dark ? const Color(0xFF1F2026) : const Color(0xFFE8E8ED),
            surfaceContainerHighest:
                dark ? const Color(0xFF2C2D35) : const Color(0xFFE2E2E8),
            outlineVariant: p.hairline,
          );

    final effectiveCardColor = hasCustomThemePalette
        ? (base.cardTheme.color ?? scheme.surfaceContainerLow)
        : p.cardTop;
    final effectiveCanvas = hasCustomBackground
        ? Colors.transparent
        : (hasCustomThemePalette ? base.scaffoldBackgroundColor : p.canvasSolid);

    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(formCardRadius),
      side: BorderSide(
        color: hasCustomThemePalette
            ? scheme.outlineVariant.withValues(alpha: 0.45)
            : p.cardBorder,
        width: 0.5,
      ),
    );
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    return base.copyWith(
      colorScheme: scheme,
      primaryColor: scheme.primary,
      scaffoldBackgroundColor: effectiveCanvas,
      splashFactory: NoSplash.splashFactory,
      splashColor: Colors.transparent,
      highlightColor: (dark ? Colors.white : Colors.black).withValues(
        alpha: 0.05,
      ),
      cardTheme: base.cardTheme.copyWith(
        color: effectiveCardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: cardShape,
      ),
      dividerTheme: DividerThemeData(
        color: hasCustomThemePalette ? scheme.outlineVariant : p.hairline,
        thickness: 0.5,
        space: 0.5,
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: overlayStyleFor(dark: dark),
      ),
      listTileTheme: base.listTileTheme.copyWith(shape: tileShape),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor:
            hasCustomThemePalette ? scheme.surfaceContainer : p.sheetBg,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      switchTheme: SwitchThemeData(
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return dark ? const Color(0xFF32333A) : const Color(0xFFE5E5EA);
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}
