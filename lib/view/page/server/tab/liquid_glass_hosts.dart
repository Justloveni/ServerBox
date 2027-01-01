import 'dart:async' show unawaited;

import 'package:fl_lib/fl_lib.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart';
import 'package:server_box/core/route/spi_route_query.dart';
import 'package:server_box/data/model/app/tab.dart';
import 'package:server_box/data/model/route/node.dart';
import 'package:server_box/data/provider/app/session_requests.dart';
import 'package:server_box/data/provider/server/monitor_overview.dart';
import 'package:server_box/data/model/server/server.dart';
import 'package:server_box/data/provider/private_key.dart';
import 'package:server_box/data/provider/server/all.dart';
import 'package:server_box/data/provider/server/single.dart';
import 'package:server_box/data/provider/snippet.dart';
import 'package:server_box/view/page/private_key/list.dart';
import 'package:server_box/view/page/snippet/list.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';
import 'package:server_box/view/widget/status/density.dart';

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
              LiquidGlassControl(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                onTap: () {
                  unawaited(HapticFeedback.selectionClick());
                  onStatusTap();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: dotColor,
                        boxShadow: hasOnline
                            ? [
                                BoxShadow(
                                  color: dotColor.withValues(alpha: 0.65),
                                  blurRadius: 7,
                                  spreadRadius: 0.5,
                                ),
                              ]
                            : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      statusLabel,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 13.5,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: p.label.withValues(alpha: 0.88),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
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
                  size: 22,
                  color: p.label,
                ),
              ),
              const SizedBox(width: 10),
              Builder(
                builder: (btnCtx) => LiquidGlassControl(
                  width: LiquidGlassTheme.topControlSize,
                  height: LiquidGlassTheme.topControlSize,
                  tooltip: libL10n.add,
                  onTap: () {
                    unawaited(HapticFeedback.lightImpact());
                    onAddTap(btnCtx);
                  },
                  child: Icon(
                    Icons.add_rounded,
                    size: 25,
                    color: p.blue,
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

/// Scrollable iOS 26 Hosts header: large bold `主机` title, full-pill Liquid
/// Glass search bar, and horizontal scrollable Liquid Glass tag filter pills.
class LiquidGlassHostsHeader extends StatelessWidget {
  const LiquidGlassHostsHeader({
    super.key,
    required this.search,
    required this.tags,
    required this.currentTag,
    required this.onSelectTag,
    required this.onManageTags,
    this.density,
    this.onSelectDensity,
  });

  final InlineSearchController search;
  final List<String> tags;
  final String currentTag;
  final ValueChanged<String> onSelectTag;
  final VoidCallback onManageTags;

  /// What the list is currently drawn as, for the card/list toggle beside
  /// the title. Null hides the toggle (nothing to lay out yet).
  final ServerListDensity? density;
  final ValueChanged<ServerListDensity>? onSelectDensity;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final allSelected = currentTag.isEmpty || currentTag == TagSwitcher.kDefaultTag;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  l10n.hostsTab,
                  style: TextStyle(
                    fontSize: LiquidGlassTheme.largeTitleSize,
                    height: 1.12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.7,
                    color: p.label,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (density case final current?)
                _HostsDensityToggle(
                  density: current,
                  onSelect: onSelectDensity,
                ),
            ],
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

/// Cards or list, as two equal segments in one pill beside the title — the
/// same choice the density sheet offers, where a thumb can find it. The
/// fuller densities (auto, large cards) stay in that sheet; this only flips
/// between the two layouts the page is read in.
class _HostsDensityToggle extends StatelessWidget {
  const _HostsDensityToggle({required this.density, required this.onSelect});

  final ServerListDensity density;
  final ValueChanged<ServerListDensity>? onSelect;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    // Large cards are still cards; anything that is not rows reads as the
    // card side of the toggle.
    final asList = density == ServerListDensity.rows;

    Widget segment({
      required ServerListDensity value,
      required bool selected,
    }) {
      return Semantics(
        button: true,
        selected: selected,
        label: value.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: selected
              ? null
              : () {
                  unawaited(HapticFeedback.selectionClick());
                  onSelect?.call(value);
                },
          child: Container(
            width: 44,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? p.cardTop : Colors.transparent,
              borderRadius: BorderRadius.circular(15),
              border: selected
                  ? Border.all(color: p.hairline, width: 0.5)
                  : null,
            ),
            child: Icon(
              value.icon,
              size: 18,
              color: selected ? p.label : p.secondaryLabel,
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: p.fieldBg,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: p.hairline, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          segment(value: ServerListDensity.grid, selected: !asList),
          segment(value: ServerListDensity.rows, selected: asList),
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          LiquidGlassSectionHeader(l10n.quickAssets),
          LiquidGlassGroupedCard(
            dividerIndent: 64,
            children: [
              _QuickAssetTile(
                icon: Icons.vpn_key_rounded,
                badgeTop: const Color(0xFFF8CA45),
                badgeBottom: const Color(0xFFE39B16),
                title: l10n.privateKey,
                count: '$keyCount',
                onTap: () => _openKeys(context),
              ),
              _QuickAssetTile(
                icon: Icons.code_rounded,
                badgeTop: const Color(0xFFE76DC3),
                badgeBottom: const Color(0xFFC23F9B),
                title: libL10n.snippet,
                count: '$snippetCount',
                onTap: () => _openSnippets(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickAssetTile extends StatelessWidget {
  const _QuickAssetTile({
    required this.icon,
    required this.badgeTop,
    required this.badgeBottom,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final Color badgeTop;
  final Color badgeBottom;
  final String title;
  final String count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              LiquidGlassIconBadge(
                icon: icon,
                color: badgeTop,
                bottomColor: badgeBottom,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: LiquidGlassTheme.rowTitleSize,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.2,
                    color: p.label,
                  ),
                ),
              ),
              Text(
                count,
                style: TextStyle(
                  fontSize: 14.5,
                  color: p.secondaryLabel,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 21,
                color: p.tertiaryLabel,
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
