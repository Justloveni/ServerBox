part of '../home.dart';

/// The settings: a page pushed where a tab is shown, over the tabs and beside
/// the rail, so the rail stays the way back out.
extension _HomePageSettings on _HomePageState {
  /// The tabs, and what is pushed over them in place of a tab: the settings.
  ///
  /// A navigator of its own rather than the window's, which would cover the
  /// rail. The tabs are its first page, so they stay mounted under the
  /// settings — every terminal, scroll and route they hold — and the settings
  /// arrive, leave and are swiped back like any other page.
  ///
  /// The bar is the tabs', so the settings cover it as they arrive; their own
  /// bar is the way out.
  Widget _buildArea({required Widget Function(bool visible)? barBuilder}) {
    final liquidGlass = LiquidGlassTheme.isActive(context);
    final areaNavigator = NestedNavigator(
      navigatorKey: _areaNavKey,
      observers: [_areaRoutes, AgentScreen.settingsObserver],
      // Always a `Scaffold`, the bar or not: a different widget here would
      // mount the tabs again. Its own messenger, so a tab's snack bar stands
      // over the bar rather than on it.
      rootBuilder: (_) => Consumer(
        builder: (_, ref, child) {
          final settingsOpen = ref.watch(
            _homeUiProvider(_stateKey).select((s) => s.settingsRoute != null),
          );
          return ExcludeFocus(excluding: settingsOpen, child: child!);
        },
        child: ScaffoldMessenger(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: _buildTabPages(),
            bottomNavigationBar: liquidGlass ? null : barBuilder?.call(true),
          ),
        ),
      ),
    );

    if (!liquidGlass || barBuilder == null) return areaNavigator;

    return Stack(
      fit: StackFit.expand,
      children: [
        areaNavigator,
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Consumer(
            builder: (ctx, ref, _) {
              final settingsOpen = ref.watch(
                _homeUiProvider(_stateKey).select((s) => s.settingsRoute != null),
              );
              final settingsAtRoot = ref.watch(settingsAtRootProvider);
              return ListenableBuilder(
                listenable: Listenable.merge([
                  _selectIndex,
                  _tabDepthVersion,
                  LiquidGlassNativeTabBar.supported,
                  LiquidGlassTheme.terminalDarkOverlay,
                ]),
                builder: (ctx, _) {
                  final currentTab = _selectIndex.value >= 0 &&
                          _selectIndex.value < _tabs.length
                      ? _tabs[_selectIndex.value]
                      : null;
                  // An active dark SSH session owns the bottom interaction
                  // zone: its session dock and virtual-key row must remain
                  // reachable, rather than being covered by the app-wide dock.
                  final terminalOwnsBottomEdge =
                      !settingsOpen &&
                      currentTab == AppTab.ssh &&
                      LiquidGlassTheme.terminalDarkOverlay.value;
                  final showBar = !_isServerFullscreenMode &&
                      !_wantsWindow &&
                      !terminalOwnsBottomEdge &&
                      (settingsOpen
                          ? settingsAtRoot
                          : _currentTabPageDepth == 0);
                  final useNativeBar = LiquidGlassNativeTabBar.supported.value;
                  final p = LiquidGlassTheme.paletteOf(ctx);
                  final fadeBase = p.canvasSolid;
                  final bar = barBuilder(showBar);
                  return IgnorePointer(
                    ignoring: !showBar,
                    child: AnimatedSlide(
                      // Native iOS 26 UITabBar animates slide/fade inside UIKit
                      // to prevent Impeller platform-view double-paint ghosting.
                      offset: useNativeBar || showBar
                          ? Offset.zero
                          : const Offset(0, 1.35),
                      duration: ctx.motion(const Duration(milliseconds: 280)),
                      curve: Curves.easeOutCubic,
                      child: AnimatedOpacity(
                        opacity: showBar ? 1.0 : 0.0,
                        duration: ctx.motion(const Duration(milliseconds: 200)),
                        curve: Curves.easeOut,
                        child: Stack(
                          alignment: Alignment.bottomCenter,
                          children: [
                            if (!useNativeBar)
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        stops: const [0.0, 0.55, 1.0],
                                        colors: [
                                          fadeBase.withValues(alpha: 0.0),
                                          fadeBase.withValues(
                                            alpha: p.isDark ? 0.08 : 0.10,
                                          ),
                                          fadeBase.withValues(
                                            alpha: p.isDark ? 0.22 : 0.26,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            bar,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Puts the settings away, once what they hold agreed to go; false when
  /// something refused.
  Future<bool> _closeSettings() async {
    final nav = _areaNavKey.currentState;
    if (nav == null || !_settingsOpen) return true;
    return nav.popUntilGuarded((route) => route.isFirst);
  }

  void _openSettings() {
    if (_settingsOpen) return;
    final nav = _areaNavKey.currentState;
    if (nav == null) return;
    _dropFocus();
    ref.read(settingsAtRootProvider.notifier).setAtRoot(true);
    final route = AppPageRoute<void>(
      settings: const RouteSettings(name: AgentScreen.settingsRoute),
      builder: (_) => const SettingsPage(),
    );
    final pushFuture = nav.push(route);
    _onSettingsRoute(route);
    unawaited(pushFuture);
  }

  /// [route] is the settings now, or none is when null.
  void _onSettingsRoute(Route<dynamic>? route) {
    _uiNotifier.setSettingsRoute(route);
  }
}

/// Hears the settings leave [_HomePageSettings._buildArea]'s navigator,
/// however they leave: a back, a swipe, a tab picked on the rail.
final class _AreaRoutes extends NavigatorObserver {
  _AreaRoutes(this.onGone);

  final void Function(Route<dynamic> route) onGone;

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => onGone(route);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) => onGone(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (oldRoute != null) onGone(oldRoute);
  }
}

/// Tracks the pushed [PageRoute] depth inside one tab's [NestedNavigator] so
/// the floating Liquid Glass TabBar hides automatically on pushed sub-pages
/// (such as [ServerEditPage] and [ServerDetailPage]).
final class _TabPageDepthObserver extends NavigatorObserver {
  _TabPageDepthObserver(this.onDepthChanged);

  final void Function(int depth) onDepthChanged;
  final Set<Route<dynamic>> _pages = <Route<dynamic>>{};

  void _emit() {
    final depth = math.max(0, _pages.length - 1);
    onDepthChanged(depth);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic>) {
      _pages.add(route);
      _emit();
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic> && _pages.remove(route)) {
      _emit();
    }
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute<dynamic> && _pages.remove(route)) {
      _emit();
    }
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    var changed = false;
    if (oldRoute is PageRoute<dynamic> && _pages.remove(oldRoute)) {
      changed = true;
    }
    if (newRoute is PageRoute<dynamic> && _pages.add(newRoute)) {
      changed = true;
    }
    if (changed) _emit();
  }
}
