import 'dart:async';
import 'dart:io';

import 'package:fl_lib/fl_lib.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart' as app_locale;
import 'package:server_box/data/model/app/tab.dart';
import 'package:server_box/data/model/server/server.dart';
import 'package:server_box/data/provider/app/session_requests.dart';
import 'package:server_box/data/provider/server/metric.dart';
import 'package:server_box/data/provider/server/reading_fmt.dart';
import 'package:server_box/data/provider/server/single.dart';
import 'package:server_box/data/res/status.dart';
import 'package:server_box/data/store/stores.dart';
import 'package:server_box/generated/l10n/l10n.dart';
import 'package:server_box/view/page/home.dart';
import 'package:server_box/view/page/server/card/compact.dart';
import 'package:server_box/view/page/server/edit/edit.dart';
import 'package:server_box/view/page/server/tab/empty.dart';
import 'package:server_box/view/page/server/tab/liquid_glass_hosts.dart';
import 'package:server_box/view/page/setting/entry.dart';
import 'package:server_box/view/page/setting/menu.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';
import 'package:server_box/view/widget/nav_bar.dart';
import 'package:server_box/view/widget/nav_rail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/route_fixture.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    Paths.doc = Directory.systemTemp.createTempSync('sbm-liquid-glass-').path;
  });

  tearDownAll(() => Directory(Paths.doc).deleteSync(recursive: true));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await PrefStore.shared.init();
    FlutterSecureStorage.setMockInitialValues({});
    SqliteDb.openInMemory();
    await Stores.init();
    Stores.setting.iosLiquidGlass.put(true);
  });

  tearDown(() async {
    await getIt.reset();
    await SqliteDb.close();
  });

  Widget wrap(
    Widget child, {
    Brightness brightness = Brightness.light,
    ProviderContainer? container,
  }) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final theme = LiquidGlassTheme.applyTheme(
      base,
      enabled: true,
      hasCustomBackground: false,
    );
    final app = MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [...app_locale.appLocalizationsDelegates],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: theme,
      home: Builder(
        builder: (context) {
          app_locale.l10n = AppLocalizations.of(context)!;
          context.setLibL10n();
          return Scaffold(body: child);
        },
      ),
    );
    return container == null
        ? ProviderScope(child: app)
        : UncontrolledProviderScope(container: container, child: app);
  }

  testWidgets('AppNavBar renders 4-slot floating Liquid Glass pill without add button', (
    tester,
  ) async {
    var selected = 0;
    var settingsTapped = false;

    await tester.pumpWidget(
      wrap(
        Align(
          alignment: Alignment.bottomCenter,
          child: AppNavBar(
            items: const [
              NavRailItem(
                icon: Icon(Icons.dns_outlined),
                selectedIcon: Icon(Icons.dns),
                label: 'Hosts',
              ),
              NavRailItem(
                icon: Icon(Icons.terminal_outlined),
                selectedIcon: Icon(Icons.terminal),
                label: 'Terminal',
              ),
              NavRailItem(
                icon: Icon(Icons.folder_outlined),
                selectedIcon: Icon(Icons.folder),
                label: 'Files',
              ),
            ],
            selectedIndex: selected,
            onSelected: (i) => selected = i,
            settingsItem: const NavRailItem(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: 'Settings',
            ),
            onSettingsTap: () => settingsTapped = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidGlassSurface), findsOneWidget);
    expect(find.text('Hosts'), findsOneWidget);
    expect(find.text('Terminal'), findsOneWidget);
    expect(find.text('Files'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsNothing);

    await tester.tap(find.text('Terminal'));
    await tester.pump();
    expect(selected, 1);

    await tester.tap(find.text('Settings'));
    await tester.pump();
    expect(settingsTapped, isTrue);
  });

  testWidgets('AppNavBar hides floating Liquid Glass pill when keyboard inset is open', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(390, 844),
            viewInsets: EdgeInsets.only(bottom: 300),
          ),
          child: AppNavBar(
            items: const [
              NavRailItem(
                icon: Icon(Icons.dns_outlined),
                selectedIcon: Icon(Icons.dns),
                label: 'Hosts',
              ),
            ],
            selectedIndex: 0,
            onSelected: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidGlassSurface), findsNothing);
  });

  testWidgets('LiquidGlassSurface falls back cleanly under highContrast accessibility', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const MediaQuery(
          data: MediaQueryData(size: Size(390, 844), highContrast: true),
          child: LiquidGlassSurface(
            height: 60,
            child: Center(child: Text('Glass')),
          ),
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Glass'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('ServerCardLine Liquid Glass narrow row toggles minimal meters and quick SSH', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final spi = seedSshServer(id: 'srv-lg', name: 'Tokyo Edge', host: '10.2.3.4');
    final srv = ServerState(
      spi: spi,
      conn: ServerConn.finished,
      status: InitStatus.status,
    );
    const cpu = ServerMetric(
      kind: ServerMetricKind.cpu,
      label: 'CPU',
      icon: Icons.memory,
      value: '28%',
      note: '',
      bigNote: '',
      samples: [28.0],
      times: [1000],
      format: ReadingFmt.pct,
      percent: 0.28,
    );
    const mem = ServerMetric(
      kind: ServerMetricKind.mem,
      label: 'Memory',
      icon: Icons.memory,
      value: '54%',
      note: '',
      bigNote: '',
      samples: [54.0],
      times: [1000],
      format: ReadingFmt.pct,
      percent: 0.54,
    );
    final readings = (shown: [cpu, mem], all: [cpu, mem]);

    await tester.pumpWidget(
      wrap(
        SizedBox(
          width: 360,
          child: ServerCardLine(srv: srv, readings: readings, focus: cpu),
        ),
        container: container,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tokyo Edge'), findsOneWidget);
    expect(find.text('28%'), findsOneWidget);
    expect(find.text('54%'), findsOneWidget);
    expect(find.byIcon(Icons.terminal_rounded), findsOneWidget);

    Stores.setting.iosMinimalHostList.put(true);
    await tester.pumpAndSettle();
    expect(find.text('28%'), findsNothing);
    expect(find.text('54%'), findsNothing);

    await tester.tap(find.byIcon(Icons.terminal_rounded));
    await tester.pump();
    expect(container.read(homeTabRequestProvider), AppTab.ssh);
    expect(container.read(terminalRequestsProvider), hasLength(1));
  });

  testWidgets('SettingsList renders Liquid Glass grouped badges and toggles advanced modules', (
    tester,
  ) async {
    Stores.setting.homeTabs.put(AppTab.iosDefaultOrder);
    final nodes = [
      SettingsNode.leaf(
        id: 'app',
        title: 'App',
        icon: Icons.tune,
        groupTitle: 'Preferences',
        page: () => const SizedBox.shrink(),
      ),
      SettingsNode.leaf(
        id: 'server',
        title: 'Server',
        icon: Icons.dns_outlined,
        page: () => const SizedBox.shrink(),
      ),
    ];

    await tester.pumpWidget(
      wrap(
        SettingsList(
          nodes: nodes,
          onTap: (_) {},
          search: const SizedBox(height: 36),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidGlassIconBadge), findsWidgets);
    expect(find.text('Advanced modules'), findsOneWidget);

    final firstSwitch = find.byType(Switch).first;
    await tester.ensureVisible(firstSwitch);
    await tester.tap(firstSwitch);
    await tester.pumpAndSettle();

    expect(Stores.setting.homeTabs.fetch(), contains(AppTab.agent));
  });

  testWidgets('LiquidGlassTheme.applyTheme overrides pink seed with Apple iOS Blue', (
    tester,
  ) async {
    final pinkBase = ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFFFF80AB),
        brightness: Brightness.dark,
      ),
      useMaterial3: true,
    );
    final applied = LiquidGlassTheme.applyTheme(
      pinkBase,
      enabled: true,
      hasCustomBackground: false,
    );
    expect(applied.colorScheme.primary, LiquidGlassPalette.dark.blue);
    expect(applied.colorScheme.onPrimary, Colors.white);
  });

  testWidgets('ServerListEmpty renders translucent LiquidGlassCard without opaque EmptyPane', (
    tester,
  ) async {
    var manualTapped = false;
    await tester.pumpWidget(
      wrap(
        ServerListEmpty(
          query: '',
          tag: '',
          onClearSearch: () {},
          onClearFilter: () {},
          onAdd: (_) {},
          onAddManual: () => manualTapped = true,
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EmptyPane), findsNothing);
    expect(find.byType(LiquidGlassCard), findsOneWidget);
    expect(find.byType(LiquidGlassPrimaryButton), findsOneWidget);

    await tester.tap(find.byType(LiquidGlassPrimaryButton));
    await tester.pump();
    expect(manualTapped, isTrue);
  });

  testWidgets('LiquidGlassHostsHeader renders Large Hosts title, search pill, and tag filter pills', (
    tester,
  ) async {
    final search = InlineSearchController();
    addTearDown(search.dispose);
    var selectedTag = '';

    await tester.pumpWidget(
      wrap(
        LiquidGlassHostsHeader(
          search: search,
          tags: const ['Prod', 'Home'],
          currentTag: selectedTag,
          onSelectTag: (t) => selectedTag = t,
          onManageTags: () {},
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hosts'), findsOneWidget);
    expect(find.byType(LiquidGlassSearchPill), findsOneWidget);
    expect(find.byType(LiquidGlassTagPill), findsNWidgets(3));

    await tester.enterText(find.byType(TextField), 'tokyo');
    expect(search.needle, 'tokyo');

    await tester.tap(find.text('Prod'));
    expect(selectedTag, 'Prod');
  });

  testWidgets('LiquidGlassTheme uses OLED black canvas, #1C1C1E cards, and 16pt form CardTheme', (
    tester,
  ) async {
    final darkBase = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    final applied = LiquidGlassTheme.applyTheme(
      darkBase,
      enabled: true,
      hasCustomBackground: false,
    );

    expect(LiquidGlassPalette.dark.canvasSolid, const Color(0xFF000000));
    expect(LiquidGlassPalette.dark.cardTop, const Color(0xFF1C1C1E));
    expect(applied.scaffoldBackgroundColor, const Color(0xFF000000));
    expect(applied.cardTheme.color, const Color(0xFF1C1C1E));
    final shape = applied.cardTheme.shape! as RoundedRectangleBorder;
    expect(
      shape.borderRadius,
      BorderRadius.circular(LiquidGlassTheme.formCardRadius),
    );
    expect(LiquidGlassTheme.cardRadius, 24.0);
    expect(LiquidGlassTheme.dockHeight, 64.0);
  });

  testWidgets('LiquidGlassTabIcon renders all 4 preview glyphs at 26pt size', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LiquidGlassTabIcon(kind: LiquidGlassTabIconKind.hosts),
            LiquidGlassTabIcon(kind: LiquidGlassTabIconKind.terminal),
            LiquidGlassTabIcon(kind: LiquidGlassTabIconKind.files),
            LiquidGlassTabIcon(kind: LiquidGlassTabIconKind.settings),
          ],
        ),
        brightness: Brightness.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LiquidGlassTabIcon), findsNWidgets(4));
    expect(
      tester.getSize(find.byType(LiquidGlassTabIcon).first),
      const Size(26, 26),
    );
  });

  testWidgets('ServerEditPage uses inset-grouped LiquidGlassGroupedCard form layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(const ServerEditPage(), brightness: Brightness.dark),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.byType(LiquidGlassGroupedCard), findsAtLeastNWidgets(3));
    expect(find.byType(LiquidGlassFormInputRow), findsAtLeastNWidgets(4));
    expect(find.byType(LiquidGlassIconBadge), findsAtLeastNWidgets(4));
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets('HomePage keeps floating LiquidGlass dock on root Settings and hides on pushed sub-routes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    Stores.setting.homeTabs.put(AppTab.iosDefaultOrder);
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const [...app_locale.appLocalizationsDelegates],
          supportedLocales: AppLocalizations.supportedLocales,
          builder: ResponsivePoints.builder,
          theme: LiquidGlassTheme.applyTheme(
            ThemeData(brightness: Brightness.dark, useMaterial3: true),
            enabled: true,
            hasCustomBackground: false,
          ),
          home: Builder(
            builder: (context) {
              app_locale.l10n = AppLocalizations.of(context)!;
              context.setLibL10n();
              return const HomePage();
            },
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));

    // Root tab shows the 4 custom preview icons inside the floating dock.
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(find.byType(LiquidGlassTabIcon), findsNWidgets(4));
    double animatedOpacity() =>
        tester.widget<AnimatedOpacity>(
          find.ancestor(
            of: find.byType(AppNavBar),
            matching: find.byType(AnimatedOpacity),
          ),
        ).opacity;
    expect(animatedOpacity(), 1.0);

    // Opening Settings keeps the floating dock visible and omits top BackButton.
    container.read(settingsRequestProvider.notifier).go();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SettingsPage), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);
    expect(animatedOpacity(), 1.0);

    // Navigating into a Settings sub-section hides the floating dock.
    container.read(settingsAtRootProvider.notifier).setAtRoot(false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(animatedOpacity(), 0.0);

    // Returning to root Settings shows the floating dock again.
    container.read(settingsAtRootProvider.notifier).setAtRoot(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(animatedOpacity(), 1.0);

    // Tapping Hosts returns from Settings cleanly and shows Hosts tab.
    await tester.tap(find.text('Hosts').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(SettingsPage), findsNothing);
    expect(animatedOpacity(), 1.0);

    // Pushing ServerEditPage onto the Hosts tab's NestedNavigator hides the dock.
    final serverCtx = tester.element(find.byType(LiquidGlassHostsHeader));
    unawaited(ServerEditPage.route.go(serverCtx));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ServerEditPage), findsOneWidget);
    expect(animatedOpacity(), 0.0);

    // Popping ServerEditPage restores the floating dock cleanly.
    Navigator.of(serverCtx).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(ServerEditPage), findsNothing);
    expect(animatedOpacity(), 1.0);

    // Clean unmount + settle sync timer.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
  });
}
