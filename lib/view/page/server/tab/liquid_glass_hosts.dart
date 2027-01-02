import 'dart:async' show unawaited;

import 'package:fl_lib/fl_lib.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart';
import 'package:server_box/core/route/spi_route_query.dart';
import 'package:server_box/data/model/app/tab.dart';
import 'package:server_box/data/model/route/node.dart';
import 'package:server_box/data/model/server/server.dart';
import 'package:server_box/data/provider/app/session_requests.dart';
import 'package:server_box/data/provider/private_key.dart';
import 'package:server_box/data/provider/server/all.dart';
import 'package:server_box/data/provider/server/monitor_overview.dart';
import 'package:server_box/data/provider/server/single.dart';
import 'package:server_box/data/provider/snippet.dart';
import 'package:server_box/view/page/private_key/list.dart';
import 'package:server_box/view/page/snippet/list.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';

/// Floating iOS 26 Liquid Glass top controls bar for the narrow phone Hosts
/// screen: left translucent status pill (`Online X / Y`) + right circular
/// `•••` tools and iOS blue `+` add glass buttons.
class LiquidGlassHostsTopBar extends ConsumerWidget
    implements PreferredSizeWidget {
  const LiquidGlassHostsTopBar({
    super.key,
    required this.onStatusTap,
    required this.onMoreTap,
    required this.onAddTap,
  });

  static const double height = 52.0;

  final VoidCallback onStatusTap;
  final VoidCallback onMoreTap;
  final ValueChanged<BuildContext> onAddTap;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LiquidGlassTheme.paletteOf(context);
    final serverOrder = ref.watch(serversProvider.select((s) => s.serverOrder));
    final total = serverOrder.length;
    var online = 0;
    for (final id in serverOrder) {
      final conn = ref.watch(serverProvider(id).select((s) => s.conn));
      if (conn == ServerConn.finished) online++;
    }

    final hasOnline = online > 0;
    final dotColor = total == 0
        ? p.gray
        : (hasOnline ? p.green : p.orange);
    final statusLabel = total == 0
        ? l10n.hostsCountEmpty
        : l10n.hostsOnlineSummary(online, total);

    return WindowControlsInset(
      safeArea: true,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onStatusTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: dotColor,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        statusLabel,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.15,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.6,
                          color: hasOnline ? dotColor : p.secondaryLabel,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              LiquidGlassControl(
                width: LiquidGlassTheme.topControlSize,
                height: LiquidGlassTheme.topControlSize,
                tooltip: libL10n.more,
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onMoreTap();
                },
                child: Icon(
                  Icons.more_horiz_rounded,
                  size: 21,
                  color: p.label,
                ),
              ),
              const SizedBox(width: 10),
              Builder(
                builder: (btnCtx) => Tooltip(
                  message: libL10n.add,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      unawaited(HapticFeedback.lightImpact());
                      onAddTap(btnCtx);
                    },
                    child: Container(
                      width: LiquidGlassTheme.topControlSize,
                      height: LiquidGlassTheme.topControlSize,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.label,
                      ),
                      child: Icon(
                        Icons.add_rounded,
                        size: 23,
                        color: p.isDark ? Colors.black : Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Scrollable iOS 26 Hosts header: large bold `主机` title, matte Swiss
/// search bar, and horizontal scrollable tag filter pills.
class LiquidGlassHostsHeader extends StatelessWidget {
  const LiquidGlassHostsHeader({
    super.key,
    required this.search,
    required this.tags,
    required this.currentTag,
    required this.onSelectTag,
    required this.onManageTags,
  });

  final InlineSearchController search;
  final List<String> tags;
  final String currentTag;
  final ValueChanged<String> onSelectTag;
  final VoidCallback onManageTags;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final allSelected = currentTag.isEmpty || currentTag == TagSwitcher.kDefaultTag;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.hostsTab,
            style: TextStyle(
              fontSize: LiquidGlassTheme.largeTitleSize,
              height: 1.08,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.0,
              color: p.label,
            ),
          ),
          const SizedBox(height: 10),
          LiquidGlassSearchPill(
            controller: search.text,
            hint: l10n.searchHostsPlaceholder,
            onChanged: (v) => search.value = v.isEmpty ? null : v,
            onClear: search.end,
          ),
          if (tags.isNotEmpty || !allSelected) ...[
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              child: Row(
                children: [
                  LiquidGlassTagPill(
                    label: libL10n.all,
                    selected: allSelected,
                    onTap: () {
                      unawaited(HapticFeedback.selectionClick());
                      onSelectTag(TagSwitcher.kDefaultTag);
                    },
                    onLongPress: onManageTags,
                  ),
                  for (final tag in tags) ...[
                    const SizedBox(width: 8),
                    LiquidGlassTagPill(
                      label: tag,
                      selected: currentTag == tag,
                      onTap: () {
                        unawaited(HapticFeedback.selectionClick());
                        onSelectTag(tag);
                      },
                      onLongPress: onManageTags,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Compact entry to the existing Monitor experience, kept on the Hosts page
/// so the four-item iPhone dock does not need a fifth destination.
class LiquidGlassMonitorSummaryCard extends ConsumerWidget {
  const LiquidGlassMonitorSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(serversProvider);
    final agents = [
      for (final id in all.serverOrder)
        if (all.servers[id] case final spi? when
            SpiRouteQuery.hasEnabledKind(spi, NodeKind.monitor))
          spi,
    ];
    if (agents.isEmpty) return const SizedBox.shrink();

    var online = 0;
    var firing = 0;
    var unread = 0;
    for (final spi in agents) {
      final conn = ref.watch(serverProvider(spi.id).select((s) => s.conn));
      if (conn == ServerConn.finished) {
        online++;
      }
      final overview = ref.watch(monitorOverviewProvider(spi.id));
      firing += overview.alerts?.alerts.length ?? 0;
      unread += overview.notices?.unread ?? 0;
    }

    final p = LiquidGlassTheme.paletteOf(context);
    final summary = '$online/${agents.length}  ·  '
        '${l10n.monitorStatFiring} $firing  ·  '
        '${l10n.monitorStatUnread} $unread';

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 10),
      child: LiquidGlassControl(
        height: 62,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        onTap: () => ref
            .read(homeTabRequestProvider.notifier)
            .go(AppTab.monitor),
        child: Row(
          children: [
            LiquidGlassIconBadge(
              icon: Icons.monitor_heart_outlined,
              color: p.blue,
              bottomColor: p.blue,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.monitorOverview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: LiquidGlassTheme.rowTitleSize,
                      fontWeight: FontWeight.w600,
                      color: p.label,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: p.secondaryLabel),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.tertiaryLabel),
          ],
        ),
      ),
    );
  }
}
/// Inset-grouped 24pt "Quick Assets" section (`SSH 密钥` & `代码片段`)
/// displayed below the Hosts list / empty hero card.
class LiquidGlassQuickAssetsCard extends ConsumerWidget {
  const LiquidGlassQuickAssetsCard({super.key});

  void _openKeys(BuildContext context) {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => const _QuickAssetRouteShell(
          kind: _QuickAssetKind.privateKey,
        ),
      ),
    );
  }

  void _openSnippets(BuildContext context) {
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => const _QuickAssetRouteShell(
          kind: _QuickAssetKind.snippet,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyCount = ref.watch(privateKeyProvider.select((s) => s.keys.length));
    final snippetCount = ref.watch(
      snippetProvider.select((s) => s.snippets.length),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LiquidGlassSectionHeader(l10n.quickAssets),
          Row(
            children: [
              Expanded(
                child: _QuickAssetBentoTile(
                  eyebrow: 'SSH KEYS',
                  title: l10n.privateKey,
                  count: '$keyCount',
                  onTap: () => _openKeys(context),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAssetBentoTile(
                  eyebrow: 'SNIPPETS',
                  title: libL10n.snippet,
                  count: '$snippetCount',
                  onTap: () => _openSnippets(context),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAssetBentoTile extends StatelessWidget {
  const _QuickAssetBentoTile({
    required this.eyebrow,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final String eyebrow;
  final String title;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return LiquidGlassCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(LiquidGlassTheme.cardRadius),
        onTap: () {
          unawaited(HapticFeedback.selectionClick());
          onTap();
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                eyebrow,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  height: 1.1,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  color: p.secondaryLabel,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: p.label,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    count,
                    style: TextStyle(
                      fontSize: 22,
                      height: 1.0,
                      fontWeight: FontWeight.w900,
                      color: p.label,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _QuickAssetKind { privateKey, snippet }

class _QuickAssetRouteShell extends StatelessWidget {
  const _QuickAssetRouteShell({required this.kind});

  final _QuickAssetKind kind;

  @override
  Widget build(BuildContext context) {
    final paintAmbient = LiquidGlassTheme.shouldPaintAmbientBackdrop(context);
    final title = switch (kind) {
      _QuickAssetKind.privateKey => l10n.privateKey,
      _QuickAssetKind.snippet => libL10n.snippet,
    };
    final body = switch (kind) {
      _QuickAssetKind.privateKey => const PrivateKeysListPage(),
      _QuickAssetKind.snippet => const SnippetListPage(),
    };
    return LiquidGlassAmbientBackdrop(
      enabled: paintAmbient,
      child: Scaffold(
        backgroundColor: paintAmbient ? Colors.transparent : null,
        appBar: CustomAppBar(title: Text(title)),
        body: body,
      ),
    );
  }
}
