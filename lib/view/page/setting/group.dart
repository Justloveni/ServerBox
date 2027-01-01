import 'package:fl_lib/fl_lib.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/view/page/setting/platform/platform_pub.dart';
import 'package:server_box/view/widget/group_title.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';

/// What a settings form is spaced by, which is the design's 17 minus what a
/// `CardX` already carries: a `Card` brings a margin of 4 on every side, so 13
/// here is 17 on screen at the edges and 9 between two columns is 17 between
/// them.
const kSettingsGridPadding = EdgeInsets.all(13);
const kSettingsGridSpacing = 9.0;


/// One row of a settings group.
///
/// [label] is what the search reads and [build] is what is drawn. They are
/// given separately, and the row is built lazily, for two reasons the same
/// shape: a label can be a `TipText`, a value a `ValBuilder` and a control a
/// `StoreSwitch`, none of which a search can read out of a widget without
/// building it — and a row that asks the platform whether notifications are
/// allowed must not do so once per keystroke while somebody types in the
/// search field.
///
/// So [label] is passed in by the row's own builder, from the same variable
/// its title is built from. Writing it twice is what would go stale.
final class SettingsRow {
  const SettingsRow(this.label, this.build, {this.keywords, this.id});

  final String label;

  final Widget Function() build;

  /// Anything else this row answers to — a tip, a unit, the English word for
  /// something this locale spells differently.
  final String? keywords;

  /// Optional unique key when multiple rows in one animated list share [label].
  final String? id;

  bool matches(String needle) =>
      label.toLowerCase().contains(needle) ||
      (keywords?.toLowerCase().contains(needle) ?? false);
}

/// A row described by a file this one is imported by — see [SettingsRowSpec].
extension SettingsRowSpecX on SettingsRowSpec {
  SettingsRow get row => SettingsRow(label, build);
}

/// One named group of settings: a heading, and a card of rows under it.
///
/// A group is what the form is read in. Before this every row was its own
/// card, which on a wide window was a column of identical rounded rectangles
/// with nothing saying which of them belonged together — and the things that
/// did belong together were behind a tile called "More".
final class SettingsGroup {
  const SettingsGroup(
    this.title,
    this.rows, {
    this.carded = true,
    this.right,
    this.onTitleTap,
  });

  final String title;

  final List<SettingsRow> rows;

  /// Whether the rows go in one card.
  ///
  /// False for a group whose single row draws its own surfaces — the
  /// diagnostics picker is a list of cards, and a card round it is a card
  /// round cards.
  final bool carded;

  /// Optional summary shown at the far end of the group heading rule.
  final String? right;

  /// Optional tap handler on the group heading (used by search results to jump
  /// to the owning section).
  final VoidCallback? onTitleTap;
}

/// Dims and blocks interaction for dependent settings rows when their parent
/// toggle or prerequisite is off.
final class SettingsDisabledScope extends StatelessWidget {
  const SettingsDisabledScope({
    super.key,
    required this.enabled,
    required this.child,
  });

  final bool enabled;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ExcludeFocus(
      excluding: !enabled,
      child: IgnorePointer(
        ignoring: !enabled,
        child: AnimatedOpacity(
          opacity: enabled ? 1.0 : 0.45,
          duration: context.motion(Durations.short3),
          child: Semantics(enabled: enabled, child: child),
        ),
      ),
    );
  }
}

/// The coloured icon square at the head of an iOS settings row.
///
/// Soft, low-saturation tints rather than the saturated system colours: a
/// page of twenty rows should read as one quiet list with a little colour
/// in it, not as twenty competing badges. The tint is picked from [seed]
/// (the row's label) so neighbouring rows differ and a row keeps its colour
/// between visits; an explicit [color] — a destructive row's red, say —
/// wins over the palette.
///
/// Off iOS this is the plain [Icon] it replaces, so a call site can use it
/// unconditionally and other platforms keep their rows exactly as they were.
final class SettingsRowIconBadge extends StatelessWidget {
  const SettingsRowIconBadge(this.icon, {super.key, this.color, this.seed});

  final IconData icon;
  final Color? color;
  final String? seed;

  static const _palette = <Color>[
    Color(0xFF6B93D6), // soft blue
    Color(0xFF4FA8A0), // teal
    Color(0xFF7BA05B), // sage
    Color(0xFFD9A441), // muted amber
    Color(0xFFD97B6C), // muted coral
    Color(0xFF8B7FD4), // lavender
    Color(0xFFC97B9A), // muted rose
    Color(0xFF5E9BB8), // steel cyan
    Color(0xFF7C8DA6), // slate
  ];

  /// The palette colour [seed] lands on. A hand-rolled hash, because
  /// [String.hashCode] is not promised stable between runs and a row that
  /// changed colour on relaunch would look like a different row.
  static Color colorFor(String? seed) {
    if (seed == null || seed.isEmpty) return _palette.first;
    var hash = 0;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x3fffffff;
    }
    return _palette[hash % _palette.length];
  }

  @override
  Widget build(BuildContext context) {
    if (!isIOS) return Icon(icon, color: color);
    return LiquidGlassIconBadge(icon: icon, color: color ?? colorFor(seed));
  }
}

/// [leading] as an iOS settings row wants it: a plain [Icon] becomes a
/// [SettingsRowIconBadge], anything else (an avatar, a thumbnail, a badge
/// already) is left alone. For rows built inside a builder, which
/// [SettingsGroupView] cannot see into to restyle itself.
Widget settingsLeadingBadge(Widget leading, {String? seed}) {
  if (!isIOS || leading is! Icon || leading.icon == null) return leading;
  return SettingsRowIconBadge(leading.icon!, color: leading.color, seed: seed);
}

/// A group, drawn.
final class SettingsGroupView extends StatelessWidget {
  const SettingsGroupView(this.group, {super.key, this.animated = false});

  final SettingsGroup group;

  /// Whether the rows arrive and leave rather than appear and vanish.
  ///
  /// For the search, where the list is rebuilt from what has been typed and
  /// what changed between two of those builds is the one thing a reader cannot
  /// see happen. Off everywhere else: a group's rows there change when a
  /// platform answers or a profile is installed, which is rare enough that an
  /// animation would be the first anyone knew of it.
  final bool animated;

  /// The row metrics the design gives this form.
  ///
  /// Scoped to the settings rather than raised into the app's own tile theme:
  /// a row here is one of twenty on a page whose whole job is to be read down,
  /// and the app's tiles are rows of two or three on a page that is mostly
  /// something else. Four points a row is half a screen over a group.
  static const _rowTheme = ListTileThemeData(
    contentPadding: EdgeInsets.symmetric(horizontal: 13),
    horizontalTitleGap: 11,
    minLeadingWidth: 0,
    minVerticalPadding: 7,
    minTileHeight: 40,
  );

  @override
  Widget build(BuildContext context) {
    if (isIOS) return _buildIos(context);
    final rows = [for (final row in group.rows) row.build()];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Four, not nothing and not the design's 17: the grid puts nine
        // between two groups and a `CardX` carries four of its own, so four
        // here is the seventeen the design draws.
        GroupTitle(
          group.title,
          right: group.right,
          onTap: group.onTitleTap,
          padding: const EdgeInsets.fromLTRB(3, 4, 3, 7),
        ),
        ListTileTheme.merge(
          contentPadding: _rowTheme.contentPadding,
          horizontalTitleGap: _rowTheme.horizontalTitleGap,
          minLeadingWidth: _rowTheme.minLeadingWidth,
          minVerticalPadding: _rowTheme.minVerticalPadding,
          minTileHeight: _rowTheme.minTileHeight,
          child: group.carded
              // Clipped, so a row growing into the card does not paint past
              // its rounded corners on the way in.
              ? CardX(child: _rows(context, rows))
              : _rows(context, rows),
        ),
      ],
    );
  }

  /// The iOS inset-grouped form: a small grey heading over one rounded
  /// card, hairlines between rows indented to the titles, and every row
  /// the same height with a coloured icon square at its head — the same
  /// metrics as the root settings list, so going one level in does not
  /// change what a row looks like.
  ///
  /// Rows that are a plain [ListTile] are redrawn from their parts (see
  /// [_iosRow]); rows that draw themselves — sliders, pickers, chip
  /// sections — are left as they are inside the card. The tile theme below
  /// is for the second kind when they contain a [ListTile] of their own
  /// behind a builder, so those still land on the same padding and height.
  Widget _buildIos(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final rows = [
      for (final row in group.rows) _iosRow(context, row, row.build()),
    ];
    final divider = Divider(
      height: 0.5,
      thickness: 0.5,
      indent: 66,
      color: p.hairline,
    );
    final Widget body;
    if (!group.carded) {
      body = _rows(context, rows);
    } else if (animated) {
      body = LiquidGlassCard(
        child: AnimatedColumn(
          duration: context.motion(Durations.medium2),
          separator: divider,
          children: [
            for (final (at, row) in rows.indexed)
              KeyedSubtree(
                key: ValueKey(group.rows[at].id ?? group.rows[at].label),
                child: row,
              ),
          ],
        ),
      );
    } else {
      body = LiquidGlassGroupedCard(dividerIndent: 66, children: rows);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupTitle(
          group.title,
          right: group.right,
          onTap: group.onTitleTap,
          padding: const EdgeInsets.fromLTRB(3, 4, 3, 7),
        ),
        ListTileTheme.merge(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          horizontalTitleGap: 14,
          minLeadingWidth: LiquidGlassTheme.iconBadgeSize,
          minVerticalPadding: 9,
          minTileHeight: 54,
          titleTextStyle: TextStyle(
            fontSize: LiquidGlassTheme.rowTitleSize,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.2,
            color: p.label,
          ),
          subtitleTextStyle: TextStyle(fontSize: 13, color: p.secondaryLabel),
          leadingAndTrailingTextStyle: TextStyle(
            fontSize: 15,
            color: p.secondaryLabel,
          ),
          iconColor: p.secondaryLabel,
          child: body,
        ),
      ],
    );
  }

  /// One row in the iOS form, redrawn from the [ListTile] it was built as.
  ///
  /// The parts are the tile's own — title, subtitle, trailing control and
  /// tap handler move across untouched, so what the row does cannot drift
  /// from what it did. Only the chrome changes: the icon gains its square,
  /// the arrow becomes the grouped list's chevron, and the height, padding
  /// and type match every other row. A row with no leading widget keeps a
  /// square's worth of space so its title still lines up with the rest.
  Widget _iosRow(BuildContext context, SettingsRow spec, Widget row) {
    if (row is! ListTile) return row;
    final p = LiquidGlassTheme.paletteOf(context);
    final leading = switch (row.leading) {
      null => const SizedBox(width: LiquidGlassTheme.iconBadgeSize),
      Icon(:final icon?, :final color) => SettingsRowIconBadge(
        icon,
        color: color,
        seed: spec.label,
      ),
      final other => other,
    };
    final trailing = switch (row.trailing) {
      Icon(icon: Icons.keyboard_arrow_right) ||
      Icon(icon: Icons.chevron_right) ||
      Icon(icon: Icons.arrow_forward_ios) => Icon(
        Icons.chevron_right_rounded,
        size: 21,
        color: p.tertiaryLabel,
      ),
      final other => other,
    };
    Widget content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (row.title case final title?)
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: LiquidGlassTheme.rowTitleSize,
                        fontWeight: FontWeight.w400,
                        letterSpacing: -0.2,
                        color: p.label,
                      ),
                      child: title,
                    ),
                  if (row.subtitle case final subtitle?) ...[
                    const SizedBox(height: 2),
                    DefaultTextStyle.merge(
                      style: TextStyle(
                        fontSize: 13,
                        color: p.secondaryLabel,
                      ),
                      child: subtitle,
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              // A right-hand value reads grey; a control with a style of
              // its own (a switch, a button) is unaffected.
              DefaultTextStyle.merge(
                style: TextStyle(fontSize: 15, color: p.secondaryLabel),
                child: trailing,
              ),
            ],
          ],
        ),
      ),
    );
    if (row.selected) {
      content = Ink(
        decoration: BoxDecoration(color: p.blue.withValues(alpha: 0.08)),
        child: content,
      );
    }
    final result = InkWell(
      key: row.key,
      onTap: row.enabled ? row.onTap : null,
      onLongPress: row.enabled ? row.onLongPress : null,
      onFocusChange: row.onFocusChange,
      mouseCursor: row.mouseCursor,
      focusColor: row.focusColor,
      hoverColor: row.hoverColor,
      splashColor: row.splashColor,
      focusNode: row.focusNode,
      autofocus: row.autofocus,
      enableFeedback: row.enableFeedback ?? true,
      child: content,
    );
    if (row.enabled) return result;
    return Opacity(opacity: 0.45, child: result);
  }

  /// The rows, separated rather than each carded.
  ///
  /// A hairline between two rows of one card is what says they are one thing;
  /// a gap between two cards says the opposite.
  Widget _rows(BuildContext context, List<Widget> rows) {
    final separator = group.carded
        ? Divider(
            height: Hairline.thickness,
            thickness: Hairline.thickness,
            color: Hairline.color(context),
          )
        : null;

    if (animated) {
      // Keyed by the row's own name, which is what says a row survived the
      // keystroke that rebuilt the list. The separator is [AnimatedColumn]'s
      // to place, so that a row leaving takes its own line with it.
      return AnimatedColumn(
        duration: context.motion(Durations.medium2),
        separator: separator,
        children: [
          for (final (at, row) in rows.indexed)
            KeyedSubtree(
              key: ValueKey(group.rows[at].id ?? group.rows[at].label),
              child: row,
            ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (at, row) in rows.indexed) ...[
          if (at > 0 && separator != null) separator,
          row,
        ],
      ],
    );
  }
}
