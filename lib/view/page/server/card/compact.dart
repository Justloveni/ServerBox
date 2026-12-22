import 'package:fl_lib/fl_lib.dart';
import 'package:icons_plus/icons_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart';
import 'package:server_box/core/route/spi_route_query.dart';
import 'package:server_box/data/model/app/scripts/cmd_types.dart';
import 'package:server_box/data/model/server/server.dart';
import 'package:server_box/data/provider/server/metric.dart';
import 'package:server_box/data/provider/server/reading_fmt.dart';
import 'package:server_box/data/provider/server/single.dart';
import 'package:server_box/src/rust/api/bmc.dart';
import 'package:server_box/view/page/server/card/name_hero.dart';
import 'package:server_box/view/page/server/card/style.dart';
import 'package:server_box/view/page/server/card/title.dart';
import 'package:server_box/view/page/server/state_ui.dart';
import 'package:server_box/view/widget/dist_icon.dart';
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

  Color get _dotColor => _isBmcOff
      ? StatePalette.idle
      : serverStateDot(srv, readings: readings);

  @override
  Widget build(BuildContext context) {
    final readings = this.readings;
    final focus = this.focus;
    final (word, wordColor) = _lineState(stale);
    final border = rowPosition.isFirst
        ? null
        : Border(top: BorderSide(color: Hairline.color(context)));

    return DecoratedBox(
      decoration: BoxDecoration(border: border),
      child: LayoutBuilder(
        builder: (context, cons) {
          final wide = cons.maxWidth;
          final narrow = wide < ServerCardSizes.rowNarrowBreakpoint;
          if (narrow) {
            return _buildNarrow(
              context,
              readings: readings,
              focus: focus,
              word: word,
              wordColor: wordColor,
            );
          }
          return _buildWide(
            context,
            wide: wide,
            readings: readings,
            focus: focus,
            word: word,
            wordColor: wordColor,
          );
        },
      ),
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
            over: metric.over,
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
              color: metric.over ? StatePalette.warn : null,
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
                  color: (metric?.over ?? false) ? StatePalette.warn : null,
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
          over: metric?.over ?? false,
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
      style: TextStyle(fontSize: 12, height: 1.1, color: color),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// Surge-style gradient tile for `grid` density: a coloured card per host,
/// mark top-left, state dot and latency top-right, name and address at the
/// bottom-left — the policy-group card layout, carrying this server's data.
class ServerCardTile extends StatelessWidget {
  const ServerCardTile({
    super.key,
    required this.srv,
    required this.readings,
    required this.focus,
    this.gridFocus = ServerGridFocusKind.cpu,
    this.stale = false,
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
  final bool heroName;
  final ServerCardReadings? readings;
  final ServerMetric? focus;
  final ServerGridFocusKind gridFocus;
  final bool stale;
  final bool? selected;

  bool get _isBmcOff =>
      srv.conn == ServerConn.failed && bmcPower == PowerState.off;

  Color get _dotColor =>
      _isBmcOff ? StatePalette.idle : serverStateDot(srv, readings: readings);

  /// Card gradients, assigned by a stable hash of the server id so a host
  /// keeps its colour between launches and list reorders.
  static const _gradients = <(Color, Color)>[
    (Color(0xFF12B06E), Color(0xFF96DC3C)),
    (Color(0xFF10346E), Color(0xFF14AAC0)),
    (Color(0xFF7846DC), Color(0xFF2890F0)),
    (Color(0xFF10B4AA), Color(0xFF82D75A)),
    (Color(0xFF823CE6), Color(0xFF32A0FA)),
    (Color(0xFFF5781E), Color(0xFFFAAF46)),
    (Color(0xFF1E505A), Color(0xFF468C8C)),
    (Color(0xFFB03CD2), Color(0xFFF0607A)),
  ];

  (Color, Color) get _gradient {
    if (srv.conn == ServerConn.failed || srv.conn == ServerConn.disconnected) {
      return (const Color(0xFF54606E), const Color(0xFF8494A4));
    }
    var hash = 0;
    for (final unit in srv.spi.id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return _gradients[hash % _gradients.length];
  }

  ServerMetric? _resolvedMetric() {
    final all = readings?.all;
    if (all == null || all.isEmpty) return focus;
    return all.firstWhereOrNull((m) => m.kind == gridFocus.metricKind) ??
        focus ??
        all.first;
  }

  @override
  Widget build(BuildContext context) {
    final active = _resolvedMetric();
    final collapsed = active == null;
    final (c1, c2) = _gradient;
    final latency = srv.latencyMs;
    final topRight = latency != null
        ? '$latency ms'
        : active != null
        ? active.value
        : _tileWord;
    final addr = SpiRouteQuery.displayAddrOf(srv.spi);
    final cpu = readings?.all.firstWhereOrNull(
      (m) => m.kind == ServerMetricKind.cpu,
    );
    final subtitle = [
      if (addr.isNotEmpty) addr,
      if (cpu != null) 'CPU ${cpu.value}',
    ].join(' · ');
    final mark =
        distIcon(srv.spi.id, size: 30) ??
        const Icon(BoxIcons.bx_server, size: 30, color: Colors.white);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [c1, c2],
          ),
          border: selected == true
              ? Border.all(color: Colors.white, width: 2.5)
              : null,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Stack(
          children: [
            // Soft translucent discs, as on the reference cards.
            Positioned(
              right: -46,
              top: -58,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
            ),
            Positioned(
              left: -58,
              bottom: -72,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.10),
                ),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: ServerCardSizes.tile,
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(15, 13, 15, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (selected case final sel?) ...[
                          ServerCardCheck(selected: sel),
                          const SizedBox(width: 6),
                        ],
                        mark,
                        const Spacer(),
                        if (collapsed)
                          ServerCardConnAction(
                            srv: srv,
                            selected: selected,
                            bmcPower: bmcPower,
                            bmcPowering: bmcPowering,
                            onBmcPowerOn: onBmcPowerOn,
                          )
                        else ...[
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: stale
                                  ? StatePalette.warn
                                  : const Color(0xFF6EEB3C),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            topRight,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 1.2,
                              color: Colors.white,
                              fontFeatures: kTabularFigures,
                            ),
                            maxLines: 1,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),
                    ServerNameHero(
                      id: srv.spi.id,
                      enabled: heroName,
                      child: Text(
                        srv.spi.name,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.15,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.25,
                          color: Colors.white.withValues(alpha: 0.85),
                          fontFeatures: kTabularFigures,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
}
