import 'dart:async' show unawaited;

import 'package:fl_lib/fl_lib.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart';
import 'package:server_box/data/model/app/scripts/cmd_types.dart';
import 'package:server_box/data/model/app/tab.dart';
import 'package:server_box/data/model/server/capabilities.dart';
import 'package:server_box/data/model/server/server.dart';
import 'package:server_box/data/model/server/server_private_info.dart';
import 'package:server_box/data/provider/app/session_requests.dart';
import 'package:server_box/data/provider/server/metric.dart';
import 'package:server_box/data/provider/server/reading_fmt.dart';
import 'package:server_box/data/provider/server/single.dart';
import 'package:server_box/data/res/chart_palette.dart';
import 'package:server_box/data/store/setting.dart';
import 'package:server_box/data/store/stores.dart';
import 'package:server_box/src/rust/api/bmc.dart';
import 'package:server_box/view/page/server/card/name_hero.dart';
import 'package:server_box/view/page/server/card/style.dart';
import 'package:server_box/view/page/server/card/title.dart';
import 'package:server_box/view/page/server/state_ui.dart';
import 'package:server_box/view/widget/dist_icon.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';
import 'package:server_box/view/widget/status/sizes.dart';
import 'package:server_box/view/widget/status/status_shell.dart';

/// A compact row for one server in `rows` density, switching to a two-line
/// phone layout below [ServerCardSizes.rowNarrowBreakpoint].
class ServerCardLine extends StatelessWidget {
  const ServerCardLine({
    super.key,
    required this.srv,
    required this.readings,
    required this.focus,
    this.rowPosition = RowCardPosition.single,
    this.stale,
    this.selected,
    this.heroName = false,
    this.bmcPower,
    this.bmcPowering = false,
    this.onBmcPowerOn,
  });

  final ServerState srv;
  final PowerState? bmcPower;
  final bool bmcPowering;
  final VoidCallback? onBmcPowerOn;
  final RowCardPosition rowPosition;
  final bool heroName;
  final ServerCardReadings? readings;
  final ServerMetric? focus;
  final DateTime? stale;
  final bool? selected;

  bool get _isBmcOff =>
      srv.conn == ServerConn.failed && bmcPower == PowerState.off;

  Color get _dotColor {
    if (isIOS) {
      return srv.conn == ServerConn.finished && stale == null
          ? StatePalette.running
          : StatePalette.idle;
    }
    return _isBmcOff
        ? StatePalette.idle
        : serverStateDot(srv, readings: readings);
  }

  @override
  Widget build(BuildContext context) {
    final readings = this.readings;
    final focus = this.focus;
    final (word, wordColor) = _lineState(stale);
    final liquidGlass = LiquidGlassTheme.isActive(context);

    return LayoutBuilder(
      builder: (context, cons) {
        final wide = cons.maxWidth;
        final narrow = wide < ServerCardSizes.rowNarrowBreakpoint;
        if (narrow && liquidGlass) {
          return _buildLiquidGlassNarrow(
            context,
            readings: readings,
            focus: focus,
            word: word,
          );
        }
        final border = rowPosition.isFirst
            ? null
            : Border(top: BorderSide(color: Hairline.color(context)));
        return DecoratedBox(
          decoration: BoxDecoration(border: border),
          child: narrow
              ? _buildNarrow(
                  context,
                  readings: readings,
                  focus: focus,
                  word: word,
                  wordColor: wordColor,
                )
              : _buildWide(
                  context,
                  wide: wide,
                  readings: readings,
                  focus: focus,
                  word: word,
                  wordColor: wordColor,
                ),
        );
      },
    );
  }

  Widget _buildWide(
    BuildContext context, {
    required double wide,
    required ServerCardReadings? readings,
    required ServerMetric? focus,
    required String word,
    required Color wordColor,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final cols = ServerCardSizes.rowLayout(wide);
    final mark =
        distIcon(srv.spi.id, size: 15) ??
        Icon(
          BoxIcons.bx_server,
          size: 15,
          color: scheme.onSurfaceVariant,
        );
    final cpu = _metricOf(readings, ServerMetricKind.cpu);
    final mem = _metricOf(readings, ServerMetricKind.mem);
    final disk = _metricOf(readings, ServerMetricKind.disk);
    final netVal =
        readings?.all
            .firstWhereOrNull((m) => m.kind == ServerMetricKind.netSpeed)
            ?.value ??
        '';
    final subMeta = _rowSubtitle(readings);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: ServerCardSizes.row),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 5),
        child: Row(
          children: [
            if (selected case final sel?) ServerCardCheck(selected: sel),
            SizedBox(
              width: cols.nameWidth,
              child: Row(
                children: [
                  Container(
                    width: ServerCardSizes.dot,
                    height: ServerCardSizes.dot,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _dotColor,
                    ),
                  ),
                  const SizedBox(width: 9),
                  mark,
                  const SizedBox(width: 7),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ServerNameHero(
                          id: srv.spi.id,
                          enabled: heroName,
                          child: Text(
                            srv.spi.name,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (subMeta != null)
                          Text(
                            subMeta,
                            style: TextStyle(
                              fontSize: 10,
                              height: 1.15,
                              color: scheme.outline,
                              fontFeatures: kTabularFigures,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 11),
            if (focus == null)
              Expanded(child: _lineMiddle())
            else
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: _meterColumn(
                        context,
                        metric: cpu ?? focus,
                        stale: stale != null,
                      ),
                    ),
                    SizedBox(width: cols.meterGap),
                    Expanded(
                      child: _meterColumn(
                        context,
                        metric: mem,
                        stale: stale != null,
                      ),
                    ),
                    SizedBox(width: cols.meterGap),
                    Expanded(
                      child: _meterColumn(
                        context,
                        metric: disk,
                        stale: stale != null,
                      ),
                    ),
                  ],
                ),
              ),
            if (cols.showNet) ...[
              const SizedBox(width: 11),
              SizedBox(
                width: cols.netWidth,
                child: Text(
                  netVal,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    color: scheme.onSurfaceVariant,
                    fontFeatures: kTabularFigures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            const SizedBox(width: 11),
            SizedBox(
              width: cols.statusWidth,
              child: Text(
                word,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  color: wordColor,
                  fontFeatures: kTabularFigures,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 5),
            if (srv.conn.busy)
              const SizedBox(width: ServerCardSizes.action)
            else
              ServerCardConnAction(
                srv: srv,
                selected: selected,
                bmcPower: bmcPower,
                bmcPowering: bmcPowering,
                onBmcPowerOn: onBmcPowerOn,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildNarrow(
    BuildContext context, {
    required ServerCardReadings? readings,
    required ServerMetric? focus,
    required String word,
    required Color wordColor,
  }) {
    final cpu = _metricOf(readings, ServerMetricKind.cpu);
    final mem = _metricOf(readings, ServerMetricKind.mem);
    final disk = _metricOf(readings, ServerMetricKind.disk);
    final custom = srv.conn == ServerConn.finished && stale == null
        ? srv.cardTopRight
        : null;
    final line = custom == null
        ? word
        : word.isEmpty
        ? custom
        : '$custom · $word';

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: focus == null
            ? ServerCardSizes.row
            : ServerCardSizes.rowNarrow,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 11,
          vertical: focus == null ? 4 : 7,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (selected case final sel?) ServerCardCheck(selected: sel),
                Container(
                  width: ServerCardSizes.dot,
                  height: ServerCardSizes.dot,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _dotColor,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ServerNameHero(
                    id: srv.spi.id,
                    enabled: heroName,
                    child: Text(
                      srv.spi.name,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (line.isNotEmpty) ...[
                  const SizedBox(width: 7),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: custom == null ? 88 : 160,
                    ),
                    child: Text(
                      line,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontSize: 11,
                        height: 1,
                        color: wordColor,
                        fontFeatures: kTabularFigures,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
                const SizedBox(width: 3),
                if (srv.conn.busy)
                  const SizedBox(width: ServerCardSizes.action)
                else
                  ServerCardConnAction(
                    srv: srv,
                    selected: selected,
                    bmcPower: bmcPower,
                    bmcPowering: bmcPowering,
                    onBmcPowerOn: onBmcPowerOn,
                  ),
              ],
            ),
            SizedBox(height: focus == null ? 2 : 6),
            Padding(
              padding: const EdgeInsets.only(left: 15),
              child: focus == null
                  ? _lineMiddle()
                  : Row(
                      children: [
                        Expanded(
                          child: _narrowMeterCell(
                            context,
                            label: 'CPU',
                            metric: cpu ?? focus,
                            stale: stale != null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _narrowMeterCell(
                            context,
                            label: shortMetricName(libL10n.memory),
                            metric: mem,
                            stale: stale != null,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _narrowMeterCell(
                            context,
                            label: shortMetricName(libL10n.disk),
                            metric: disk,
                            stale: stale != null,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLiquidGlassNarrow(
    BuildContext context, {
    required ServerCardReadings? readings,
    required ServerMetric? focus,
    required String word,
  }) {
    Widget buildRow(bool minimal) {
      final p = LiquidGlassTheme.paletteOf(context);
      final cpu = _metricOf(readings, ServerMetricKind.cpu);
      final mem = _metricOf(readings, ServerMetricKind.mem);
      final online = srv.conn == ServerConn.finished && stale == null;
      // One calm dot: green when the host is answering, grey otherwise. The
      // word beside it already says which grey it is; a red or amber dot on
      // top of that is a warning about nothing new.
      final dotColor = online ? p.green : p.gray;
      // No address under the name: the hosts page is read by name, and an IP
      // or hostname there is noise (and not something to show around).
      final subtitle = word;
      final showQuickSsh =
          selected == null &&
          !srv.conn.busy &&
          srv.conn != ServerConn.failed &&
          !srv.needsInteractiveAuth &&
          ServerCapabilities.ofSpi(srv.spi, granted: srv.agentAccess).shell;
      final showMeters = !minimal && focus != null;

      final badgeColor = online
          ? IosHostColors.accentOf(srv.spi.name, dark: p.isDark)
          : srv.conn == ServerConn.failed
          ? p.gray
          : p.secondaryLabel;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!rowPosition.isFirst)
            Padding(
              padding: const EdgeInsets.only(left: 66),
              child: Divider(
                height: 0.5,
                thickness: 0.5,
                color: p.hairline,
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 13, 14, 13),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    if (selected case final sel?)
                      ServerCardCheck(selected: sel),
                    LiquidGlassIconBadge(
                      icon: BoxIcons.bx_server,
                      color: badgeColor,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: ServerNameHero(
                                  id: srv.spi.id,
                                  enabled: heroName,
                                  child: Text(
                                    srv.spi.name,
                                    style: TextStyle(
                                      fontSize: LiquidGlassTheme.rowTitleSize,
                                      height: 1.2,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: -0.25,
                                      color: p.label,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 7),
                              Container(
                                width: 8.5,
                                height: 8.5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: dotColor,
                                  boxShadow: online
                                      ? [
                                          BoxShadow(
                                            color: dotColor.withValues(
                                              alpha: 0.55,
                                            ),
                                            blurRadius: 6,
                                            spreadRadius: 0.5,
                                          ),
                                        ]
                                      : null,
                                ),
                              ),
                            ],
                          ),
                          if (subtitle.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 12.5,
                                height: 1.15,
                                color: p.secondaryLabel,
                                fontFeatures: kTabularFigures,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    if (showQuickSsh)
                      _LiquidGlassQuickSshButton(spi: srv.spi)
                    else if (srv.conn.busy)
                      const SizedBox(width: ServerCardSizes.action)
                    else
                      ServerCardConnAction(
                        srv: srv,
                        selected: selected,
                        bmcPower: bmcPower,
                        bmcPowering: bmcPowering,
                        onBmcPowerOn: onBmcPowerOn,
                      ),
                  ],
                ),
                if (showMeters) ...[
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: Row(
                      children: [
                        Expanded(
                          child: _liquidGlassMeter(
                            context,
                            palette: p,
                            label: 'CPU',
                            metric: cpu ?? focus,
                            color: IosHostColors.accentOf(
                              srv.spi.name,
                              dark: p.isDark,
                            ),
                            stale: stale != null,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _liquidGlassMeter(
                            context,
                            palette: p,
                            label: shortMetricName(libL10n.memory),
                            metric: mem,
                            color: IosHostColors.accentOf(
                              srv.spi.name,
                              dark: p.isDark,
                            ).withValues(alpha: 0.55),
                            stale: stale != null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 7),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: _IosNetRates(srv: srv),
                  ),
                ] else if (focus == null &&
                    (srv.conn.busy || srv.conn == ServerConn.failed)) ...[
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.only(left: 48),
                    child: _lineMiddle(),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
    }

    if (!getIt.isRegistered<SettingStore>()) {
      return buildRow(false);
    }
    return ValBuilder(
      listenable: Stores.setting.iosMinimalHostList.listenable(),
      builder: buildRow,
    );
  }

  Widget _liquidGlassMeter(
    BuildContext context, {
    required LiquidGlassPalette palette,
    required String label,
    required ServerMetric? metric,
    required Color color,
    required bool stale,
  }) {
    // No orange at the alert line: the number and the full bar already say
    // it, and a page of hosts should not light up over one busy machine.
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                height: 1,
                fontWeight: FontWeight.w600,
                color: palette.tertiaryLabel,
              ),
              maxLines: 1,
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                metric?.value ?? '—',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 11,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: palette.secondaryLabel,
                  fontFeatures: kTabularFigures,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        MiniProgressBar(
          value: metric?.percent ?? 0,
          height: 3.5,
          color: color,
          backgroundColor: palette.isDark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.black.withValues(alpha: 0.06),
          stale: stale,
        ),
      ],
    );
  }

  Widget _meterColumn(
    BuildContext context, {
    required ServerMetric? metric,
    required bool stale,
  }) {
    final scheme = Theme.of(context).colorScheme;
    if (metric == null) {
      return Text(
        '—',
        textAlign: TextAlign.end,
        style: TextStyle(fontSize: 11, color: scheme.outline),
      );
    }

    return Row(
      children: [
        Expanded(
          child: MiniProgressBar(
            value: metric.percent ?? 0,
            height: 4.5,
            over: metric.over && !isIOS,
            stale: stale,
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 40,
          child: Text(
            metric.value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.5,
              height: 1,
              fontWeight: metric.over ? FontWeight.w600 : FontWeight.w500,
              color: metric.over && !isIOS ? StatePalette.warn : null,
              fontFeatures: kTabularFigures,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _narrowMeterCell(
    BuildContext context, {
    required String label,
    required ServerMetric? metric,
    required bool stale,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 9.5,
                height: 1,
                fontWeight: FontWeight.w600,
                color: scheme.outline,
              ),
              maxLines: 1,
            ),
            const SizedBox(width: 3),
            Expanded(
              child: Text(
                metric?.value ?? '—',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: (metric?.over ?? false) && !isIOS
                      ? StatePalette.warn
                      : null,
                  fontFeatures: kTabularFigures,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3.5),
        MiniProgressBar(
          value: metric?.percent ?? 0,
          height: 2.5,
          over: (metric?.over ?? false) && !isIOS,
          stale: stale,
        ),
      ],
    );
  }

  ServerMetric? _metricOf(
    ServerCardReadings? readings,
    ServerMetricKind kind,
  ) => readings?.all.firstWhereOrNull((m) => m.kind == kind);

  /// Under the name: the user's own `server_card_top_right` output first,
  /// followed by temperature and cores.
  String? _rowSubtitle(ServerCardReadings? readings) {
    // As the narrow row: a stale server's last output is not shown as now.
    final custom = srv.conn == ServerConn.finished && stale == null
        ? srv.cardTopRight
        : null;
    final tempVal = readings?.all
        .firstWhereOrNull((m) => m.kind == ServerMetricKind.temp)
        ?.value;
    final cores = srv.status.cpu.coresCount;
    final parts = <String>[
      ?custom,
      ?tempVal,
      if (cores > 0) '${cores}c',
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// Extracts a compact uptime token (`21d`, `5h`, `42m`) so the `UPTIME`
  /// column never duplicates temperature or ellipsizes.
  static String compactUptime(String? raw) {
    if (raw == null) return '';
    final s = raw.trim();
    if (s.isEmpty) return '';
    final days = RegExp(r'(\d+)\s*(?:days?|d)\b', caseSensitive: false)
        .firstMatch(s);
    if (days != null) return '${days.group(1)}d';
    final hours = RegExp(r'(\d+)\s*(?:hours?|hrs?|h)\b', caseSensitive: false)
        .firstMatch(s);
    if (hours != null) return '${hours.group(1)}h';
    final hm = RegExp(r'\b(\d+):(\d{2})\b').firstMatch(s);
    if (hm != null) {
      final h = int.tryParse(hm.group(1)!) ?? 0;
      return h > 0 ? '${h}h' : '${int.tryParse(hm.group(2)!) ?? 0}m';
    }
    final mins = RegExp(r'(\d+)\s*(?:mins?|minutes?|m)\b', caseSensitive: false)
        .firstMatch(s);
    if (mins != null) return '${mins.group(1)}m';
    return s;
  }

  (String, Color) _lineState(DateTime? stale) {
    final state = _lineStateRaw(stale);
    // The word carries the state on iOS; it does not need to shout it.
    return isIOS ? (state.$1, Colors.grey) : state;
  }

  (String, Color) _lineStateRaw(DateTime? stale) {
    if (srv.needsInteractiveAuth) return ('', StatePalette.warn);
    return switch (srv.conn) {
      ServerConn.disconnected => ('', Colors.grey),
      ServerConn.connecting ||
      ServerConn.connected ||
      ServerConn.loading => (l10n.connecting, Colors.grey),
      ServerConn.failed when _isBmcOff => (l10n.bmcPowerOff, StatePalette.idle),
      ServerConn.failed => (libL10n.retry, StatePalette.failed),
      ServerConn.finished when stale != null => (
        serverStaleAgo(stale),
        StatePalette.warn,
      ),
      ServerConn.finished => (
        compactUptime(srv.status.more[StatusCmdType.uptime]),
        Colors.grey,
      ),
    };
  }

  Widget _lineMiddle() {
    if (srv.conn.busy) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: LinearProgressIndicator(
          minHeight: ServerCardSizes.bar,
          borderRadius: BorderRadius.all(
            Radius.circular(ServerCardSizes.bar),
          ),
        ),
      );
    }

    final err = srv.status.err;
    final (text, color) = switch (srv) {
      _ when _isBmcOff => (l10n.bmcPowerOff, StatePalette.idle),
      _ when srv.needsInteractiveAuth => (libL10n.tapToAuth, StatePalette.warn),
      _ when err != null => (
        err.solution ?? err.message ?? libL10n.fail,
        StatePalette.failed,
      ),
      _ => (libL10n.disconnected, Colors.grey),
    };
    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        height: 1.1,
        color: isIOS ? Colors.grey : color,
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Readable status tile for `grid` density (headline + sparkline + 3
/// independent bars). On iOS it is the two-column host card instead: name,
/// status dot, CPU and memory meters, and the up/down rates — the soft
/// per-host gradient behind it is painted by `ServerCard`.
class ServerCardTile extends StatelessWidget {
  const ServerCardTile({
    super.key,
    required this.srv,
    required this.readings,
    required this.focus,
    this.gridFocus = ServerGridFocusKind.cpu,
    this.stale = false,
    this.selected,
    this.highlighted = false,
    this.heroName = false,
    this.bmcPower,
    this.bmcPowering = false,
    this.onBmcPowerOn,
  });

  final ServerState srv;
  final PowerState? bmcPower;
  final bool bmcPowering;
  final VoidCallback? onBmcPowerOn;
  final bool heroName;
  final ServerCardReadings? readings;
  final ServerMetric? focus;
  final ServerGridFocusKind gridFocus;
  final bool stale;
  final bool? selected;
  final bool highlighted;

  bool get _isBmcOff =>
      srv.conn == ServerConn.failed && bmcPower == PowerState.off;

  Color get _dotColor => _isBmcOff
      ? StatePalette.idle
      : serverStateDot(srv, readings: readings);

  ServerMetric? _resolvedMetric() {
    final all = readings?.all;
    if (all == null || all.isEmpty) return focus;
    return all.firstWhereOrNull((m) => m.kind == gridFocus.metricKind) ??
        focus ??
        all.first;
  }

  /// The iOS card's contents. Every row is reserved whether or not the host
  /// answered — meters read as dashes, rates as dashes — so cards in a
  /// column share one height and an offline host does not step the grid.
  Widget _buildIos(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final accent = IosHostColors.accentOf(srv.spi.name, dark: p.isDark);
    final cpu = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.cpu,
    );
    final mem = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.mem,
    );
    final online = srv.conn == ServerConn.finished && !stale;
    final status = online
        ? ServerCardLine.compactUptime(srv.status.more[StatusCmdType.uptime])
        : stale
        ? ''
        : _tileWord;
    final outlined = highlighted || (selected ?? false);

    Widget meter(String label, ServerMetric? metric, Color color) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10.5,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  color: p.tertiaryLabel,
                ),
                maxLines: 1,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  metric?.value ?? '—',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1,
                    fontWeight: FontWeight.w600,
                    color: p.secondaryLabel,
                    fontFeatures: kTabularFigures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3.5),
          MiniProgressBar(
            value: metric?.percent ?? 0,
            height: 3.5,
            color: color,
            backgroundColor: p.isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.black.withValues(alpha: 0.06),
            stale: stale,
          ),
        ],
      );
    }

    final card = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: ServerCardSizes.iosTileHeightFor(
          MediaQuery.textScalerOf(context),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 11, 12, 11),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 23,
              child: Row(
                children: [
                  if (selected case final sel?)
                    ServerCardCheck(selected: sel),
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: online ? p.green : p.gray,
                      boxShadow: online
                          ? [
                              BoxShadow(
                                color: p.green.withValues(alpha: 0.55),
                                blurRadius: 6,
                                spreadRadius: 0.5,
                              ),
                            ]
                          : null,
                    ),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: ServerNameHero(
                      id: srv.spi.id,
                      enabled: heroName,
                      child: Text(
                        srv.spi.name,
                        style: TextStyle(
                          fontSize: 13.5,
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                          color: p.label,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  if (readings == null)
                    ServerCardConnAction(
                      srv: srv,
                      selected: selected,
                      bmcPower: bmcPower,
                      bmcPowering: bmcPowering,
                      onBmcPowerOn: onBmcPowerOn,
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 15,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.15,
                    color: p.secondaryLabel,
                    fontFeatures: kTabularFigures,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(height: 7),
            meter('CPU', cpu, accent),
            const SizedBox(height: 7),
            meter(
              shortMetricName(libL10n.memory),
              mem,
              accent.withValues(alpha: 0.55),
            ),
            const SizedBox(height: 8),
            _IosNetRates(srv: srv),
          ],
        ),
      ),
    );

    if (!outlined) return card;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.2),
        borderRadius: const BorderRadius.all(Radius.circular(18)),
      ),
      child: card,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isIOS) return _buildIos(context);
    final active = _resolvedMetric();
    final cpu = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.cpu,
    );
    final mem = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.mem,
    );
    final disk = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.disk,
    );

    final isFail =
        srv.conn == ServerConn.failed &&
        !_isBmcOff &&
        !srv.needsInteractiveAuth;
    final hasAlert = readings?.all.any((m) => m.over) ?? false;
    final collapsed = active == null;

    final valueText = active?.value ?? _tileWord;
    final valueColor = active == null
        ? _tileWordColor
        : (active.over ? StatePalette.warn : null);
    final kindLabel = active != null ? shortMetricName(active.label) : '';

    return StatusGridTileShell(
      selected: selected,
      compact: collapsed,
      action: collapsed
          ? ServerCardConnAction(
              srv: srv,
              selected: selected,
              bmcPower: bmcPower,
              bmcPowering: bmcPowering,
              onBmcPowerOn: onBmcPowerOn,
            )
          : null,
      dotColor: _dotColor,
      borderColor: isFail
          ? StatePalette.failed.withValues(alpha: 0.45)
          : hasAlert || (srv.conn == ServerConn.failed && srv.needsInteractiveAuth)
          ? StatePalette.warn.withValues(alpha: 0.45)
          : null,
      title: ServerNameHero(
        id: srv.spi.id,
        enabled: heroName,
        child: StatusGridTileShell.defaultTitle(srv.spi.name),
      ),
      tagText: kindLabel,
      valueText: valueText,
      valueColor: valueColor,
      valueCompact: collapsed,
      sparkline:
          active != null && MiniSparkline.hasDrawableSamples(active.samples, 12)
          ? MiniSparkline(
              samples: active.samples,
              color: stale
                  ? StatePalette.idle
                  : active.over
                  ? StatePalette.warn
                  : ChartPalette.accent,
              strokeWidth: 1.5,
              maxSamples: 12,
              ceiling: active.format == ReadingFmt.pct ? 100.0 : null,
            )
          : null,
      bottom: Row(
        children: [
          Expanded(
            child: MiniProgressBar(
              value: cpu?.percent ?? 0,
              height: 3.5,
              color: ChartPalette.accent,
              over: cpu?.over ?? false,
              stale: stale,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: MiniProgressBar(
              value: mem?.percent ?? 0,
              height: 3.5,
              color: ChartPalette.mem,
              over: mem?.over ?? false,
              stale: stale,
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: MiniProgressBar(
              value: disk?.percent ?? 0,
              height: 3.5,
              color: ChartPalette.diskRead,
              over: disk?.over ?? false,
              stale: stale,
            ),
          ),
        ],
      ),
    );
  }

  String get _tileWord => switch (srv.conn) {
    ServerConn.failed when _isBmcOff => l10n.bmcPowerOff,
    ServerConn.failed =>
      srv.needsInteractiveAuth ? l10n.authShort : libL10n.fail,
    ServerConn.connecting ||
    ServerConn.connected ||
    ServerConn.loading => l10n.connecting,
    ServerConn.disconnected => libL10n.disconnected,
    _ => '—',
  };

  Color get _tileWordColor => switch (srv.conn) {
    ServerConn.failed when _isBmcOff => StatePalette.idle,
    ServerConn.failed =>
      srv.needsInteractiveAuth ? StatePalette.warn : StatePalette.failed,
    _ => Colors.grey,
  };
}

/// Upload and download as two equal halves, never one combined figure:
/// `↑ 1.2 MB/s` on the left, `↓ 340 KB/s` on the right, dashes until the
/// host is answering with a network device to measure.
class _IosNetRates extends StatelessWidget {
  const _IosNetRates({required this.srv});

  final ServerState srv;

  String _rate({required bool up}) {
    final net = srv.status.netSpeed;
    if (srv.conn != ServerConn.finished || net.devices.isEmpty) return '—';
    return ReadingFmt.rate(
      up ? net.speedOutBytesOf() : net.speedInBytesOf(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final style = TextStyle(
      fontSize: 11,
      height: 1.15,
      fontWeight: FontWeight.w500,
      color: p.secondaryLabel,
      fontFeatures: kTabularFigures,
    );
    return Row(
      children: [
        Expanded(
          child: Text(
            '↑ ${_rate(up: true)}',
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '↓ ${_rate(up: false)}',
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LiquidGlassQuickSshButton extends ConsumerWidget {
  const _LiquidGlassQuickSshButton({required this.spi});

  final Spi spi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = LiquidGlassTheme.paletteOf(context);
    return Tooltip(
      message: libL10n.terminal,
      child: Semantics(
        button: true,
        label: '${libL10n.terminal} ${spi.name}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            unawaited(HapticFeedback.lightImpact());
            ref.read(terminalRequestsProvider.notifier).add(spi);
            ref.read(homeTabRequestProvider.notifier).go(AppTab.ssh);
          },
          child: Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: p.iconTileFill,
              border: Border.all(color: p.iconTileBorder, width: 0.5),
            ),
            child: Icon(Icons.terminal_rounded, size: 19, color: p.accent),
          ),
        ),
      ),
    );
  }
}
