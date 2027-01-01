import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// One tab entry passed to the native iOS 26+ `UITabBar` platform view.
final class NativeTabBarItem {
  const NativeTabBarItem({
    required this.title,
    required this.symbol,
    required this.selectedSymbol,
  });

  final String title;
  final String symbol;
  final String selectedSymbol;

  Map<String, Object> toMap() => {
    'title': title,
    'symbol': symbol,
    'selectedSymbol': selectedSymbol,
  };
}

/// Capability probe and host widget for the native iOS 26+ Liquid Glass
/// `UITabBar` (`ios/Runner/LiquidGlassTabBar.swift`).
///
/// On iOS 26+, this renders Apple's authentic system `UITabBar` with true
/// optical refraction, dynamic light/dark adaptation, and interactive lens
/// scrubbing. On older iOS versions, non-iOS platforms, and widget tests,
/// [supported] remains `false` so callers automatically fall back to the
/// Flutter glass bar.
abstract final class LiquidGlassNativeTabBar {
  static const viewType = 'tech.lolli.toolbox/liquid_glass_tab_bar_view';
  static const _capabilityChannel = MethodChannel(
    'tech.lolli.toolbox/liquid_glass_tab_bar',
  );

  /// Whether the running device supports native iOS 26+ Liquid Glass `UITabBar`.
  static final ValueNotifier<bool> supported = ValueNotifier<bool>(false);

  static bool _probed = false;

  /// Probes iOS once for iOS 26+ support. Safe to call repeatedly; no-op off iOS.
  static void ensureProbed() {
    if (_probed) return;
    _probed = true;
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    unawaited(_probe());
  }

  static Future<void> _probe() async {
    try {
      final ok = await _capabilityChannel.invokeMethod<bool>('isSupported');
      if (ok == true && !supported.value) {
        supported.value = true;
      }
    } on MissingPluginException {
      // Expected in widget tests and non-iOS harnesses.
    } on PlatformException {
      // Fall back quietly to Flutter glass bar.
    }
  }

  @visibleForTesting
  static void setSupportedForTest(bool value) {
    _probed = true;
    supported.value = value;
  }

  @visibleForTesting
  static void resetForTest() {
    _probed = false;
    supported.value = false;
  }
}

/// Native iOS 26+ `UITabBar` hosted inside a fixed-height `UiKitView`.
///
/// Visibility transitions are animated natively inside UIKit (instead of via a
/// Flutter `Transform` / `SlideTransition`) to prevent Impeller platform-view
/// double-paint ghosting.
class NativeLiquidGlassTabBar extends StatefulWidget {
  const NativeLiquidGlassTabBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.isDark,
    required this.accentColor,
    required this.visible,
    required this.onSelect,
    this.onLongPress,
  });

  final List<NativeTabBarItem> items;
  final int selectedIndex;
  final bool isDark;
  final Color accentColor;
  final bool visible;
  final ValueChanged<int> onSelect;
  final ValueChanged<int>? onLongPress;

  @override
  State<NativeLiquidGlassTabBar> createState() =>
      _NativeLiquidGlassTabBarState();
}

class _NativeLiquidGlassTabBarState extends State<NativeLiquidGlassTabBar> {
  MethodChannel? _channel;

  Map<String, Object> _payload() => {
    'items': [for (final item in widget.items) item.toMap()],
    'selectedIndex': widget.selectedIndex,
    'isDark': widget.isDark,
    'accentArgb': widget.accentColor.toARGB32(),
    'visible': widget.visible,
  };

  void _onPlatformViewCreated(int viewId) {
    final channel = MethodChannel(
      'tech.lolli.toolbox/liquid_glass_tab_bar_$viewId',
    );
    _channel = channel;
    channel.setMethodCallHandler(_handleNativeCall);
    // Sync immediately in case widget props changed before view creation finished.
    unawaited(_pushUpdate());
  }

  Future<Object?> _handleNativeCall(MethodCall call) async {
    if (!mounted) return null;
    switch (call.method) {
      case 'onSelect':
        if (call.arguments case final int idx) {
          widget.onSelect(idx);
        }
      case 'onLongPress':
        if (call.arguments case final int idx) {
          widget.onLongPress?.call(idx);
        }
    }
    return null;
  }

  Future<void> _pushUpdate() async {
    final ch = _channel;
    if (ch == null) return;
    try {
      await ch.invokeMethod<void>('update', _payload());
    } on MissingPluginException {
      // Ignored during teardown.
    } on PlatformException {
      // Ignored if native view is tearing down.
    }
  }

  @override
  void didUpdateWidget(covariant NativeLiquidGlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    unawaited(_pushUpdate());
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    _channel = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final barHeight = textScale > 1.25
        ? 76.0 + (textScale - 1.25) * 14.0
        : 76.0;

    // The native UITabBar already participates in UIKit's bottom safe-area
    // layout. Do not wrap it in Flutter SafeArea as well: that moves the whole
    // platform view above the home-indicator inset and UIKit then reserves the
    // same inset a second time, making the dock float conspicuously too high.
    // Give the native view the full bottom region and let UIKit place its
    // Liquid Glass platter relative to the home indicator.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: SizedBox(
          width: double.infinity,
          height: barHeight + bottomInset,
          child: UiKitView(
            viewType: LiquidGlassNativeTabBar.viewType,
            layoutDirection: Directionality.of(context),
            creationParams: _payload(),
            creationParamsCodec: const StandardMessageCodec(),
            onPlatformViewCreated: _onPlatformViewCreated,
          ),
        ),
      ),
    );
  }
}
