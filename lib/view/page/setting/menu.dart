import 'package:fl_lib/fl_lib.dart';
import 'package:fl_lib/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:server_box/core/extension/context/locale.dart';
import 'package:server_box/data/model/app/feature.dart';
import 'package:server_box/data/model/app/keybinding.dart';
import 'package:server_box/data/model/app/tab.dart';
import 'package:server_box/data/provider/app/keybindings.dart';
import 'package:server_box/data/store/setting.dart';
import 'package:server_box/data/store/stores.dart';
import 'package:server_box/view/page/home_tab.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_surface.dart';
import 'package:server_box/view/widget/liquid_glass/liquid_glass_theme.dart';
import 'package:server_box/view/widget/marked_title.dart';
import 'package:server_box/view/widget/search_pill.dart';


/// One row of the settings menu.
///
/// A branch has children and opens; a leaf has a page and selects. Never both:
/// a row that expands *and* shows something is two meanings on one tap, and the
/// user has to learn which they got. A group whose own settings need a home
/// gets a [libL10n.setting] leaf under itself instead.
final class SettingsNode {
  final String id;
  final String title;
  final IconData icon;
  final List<SettingsNode> children;
  final Widget Function()? builder;

  /// The feature this page is, whose mark is drawn after [title] wherever
  /// the node is listed.
  final Feature? feature;

  /// Drawn in [icon]'s place, sized to it: the account's avatar.
  final Widget Function(double size)? leading;

  /// A line under [title] in the narrow list, keeping itself up to date: who
  /// is signed in.
  final Widget Function()? subtitle;

  /// Optional compact trailing badge (e.g. plugin update count).
  final Widget Function()? badge;

  /// Extra search terms for standalone embedded pages whose rows are not built
  /// by [AppSettingsPage].
  final String? keywords;

  /// Section heading rendered above this top-level subject in the settings
  /// menu and list.
  final String? groupTitle;

  /// Whether [feature] is still in beta.
  bool get beta => feature?.beta ?? false;

  /// [title] with its mark, for a row that lists this node.
  Widget titleWidget({TextStyle? style}) =>
      MarkedTitle(
        title,
        style: style,
        // The same warning as the page's own title carries.
        mark: feature?.mark(tip: l10n.betaTip),
      );

  const SettingsNode.leaf({
    required this.id,
    required this.title,
    required this.icon,
    required Widget Function() page,
    this.feature,
    this.leading,
    this.subtitle,
    this.badge,
    this.keywords,
    this.groupTitle,
  }) : builder = page,
       children = const [];

  const SettingsNode.branch({
    required this.id,
    required this.title,
    required this.icon,
    required this.children,
    this.badge,
    this.keywords,
    this.groupTitle,
  }) : builder = null,
       feature = null,
       leading = null,
       subtitle = null;

  bool get isLeaf => builder != null;

  /// The first leaf at or under this node, which is what selecting a branch
  /// means when the content has to show something.
  SettingsNode? get firstLeaf {
    if (isLeaf) return this;
    for (final child in children) {
      final leaf = child.firstLeaf;
      if (leaf != null) return leaf;
    }
    return null;
  }

  /// Depth-first, this node included.
  Iterable<SettingsNode> get flattened sync* {
    yield this;
    for (final child in children) {
      yield* child.flattened;
    }
  }
}

/// A settings page the search found, and the subject it is under.
final class SettingsHit {
  const SettingsHit({required this.leaf, this.parent});

  final SettingsNode leaf;

  /// Null for a page that is its own subject — Container, About.
  ///
  /// Which is also why the row under a result is the subject's name alone and
  /// not a trail from the root: there is one level above a page here, and a
  /// breadcrumb starting at "Settings" would repeat the window's own title on
  /// every row.
  final SettingsNode? parent;
}

/// Names the menu — the column beside the content, or the list a narrow
/// window starts on. Only ever one of them is in the tree.
const settingsMenuKey = ValueKey('settings_menu');

/// Names the floating tab bar. Several of its labels are also words in the
/// settings behind it, so finding one means saying which of the two is meant.
const settingsTabsKey = ValueKey('settings_tabs');

/// Names the row over the content on a wide window — what the floating bar is
/// there instead of, and named separately for the same reason.
const settingsHeaderKey = ValueKey('settings_header');

/// Names what the search found. The page it is drawn over is still in the
/// tree under it, and half these rows are on that page too — so finding one
/// means saying which of the two is meant.
const settingsResultsKey = ValueKey('settings_results');

/// One row of the narrow list.
///
/// A card with a tile in it, which is what every row of the settings it leads
/// to is — on a whole screen, getting there and being there read the same way.
/// The wide menu is a strip beside the content and keeps its rail.
final class _SettingsRow extends StatelessWidget {
  final SettingsNode node;
  final Widget? trailing;
  final VoidCallback onTap;

  const _SettingsRow({required this.node, required this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return CardX(
      child: ListTile(
        leading: node.leading?.call(32) ?? ThemedIcon(node.icon, size: 20),
        title: node.titleWidget(
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        subtitle: node.subtitle?.call(),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }
}

/// The first thing a narrow window shows: what settings there are.
///
/// Flat, and every row goes somewhere. A branch is a door rather than a fold:
/// there is only the one screen here, and the level behind it arrives as the
/// bar of tabs over the page.
final class SettingsList extends StatelessWidget {
  final List<SettingsNode> nodes;
  final void Function(SettingsNode node) onTap;

  /// The field, above the list it searches.
  final Widget search;

  /// What that field found, in the list's place. Null while nothing is typed.
  final Widget? results;

  const SettingsList({super.key, 
    required this.nodes,
    required this.onTap,
    required this.search,
    this.results,
  });

  @override
  Widget build(BuildContext context) {
    final liquidGlass = LiquidGlassTheme.isActive(context);
    final p = LiquidGlassTheme.paletteOf(context);
    return ListView(
      key: settingsMenuKey,
      padding: EdgeInsets.fromLTRB(
        liquidGlass ? 16 : 13,
        liquidGlass ? 4 : 8,
        liquidGlass ? 16 : 13,
        liquidGlass ? LiquidGlassTheme.navBarClearance : 8,
      ),
      children: [
        if (liquidGlass)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              libL10n.setting,
              style: TextStyle(
                fontSize: 28,
                height: 1.15,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                color: p.label,
              ),
            ),
          ),
        Padding(padding: const EdgeInsets.only(bottom: 10), child: search),
        if (results case final results?)
          results
        else if (liquidGlass)
          ..._buildLiquidGlassSections(context)
        else
          for (final (index, node) in nodes.indexed) ...[
            if (node.groupTitle case final groupTitle?)
              _SettingsGroupHeading(
                groupTitle,
                first: index == 0,
                compact: false,
              ),
            _SettingsRow(
              node: node,
              onTap: () => onTap(node),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (node.badge case final badge?) badge(),
                  const Icon(Icons.keyboard_arrow_right, size: 18),
                ],
              ),
            ),
          ],
      ],
    );
  }

  List<Widget> _buildLiquidGlassSections(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    final sections = <({String? title, List<SettingsNode> items})>[];
    for (final node in nodes) {
      if (node.groupTitle != null || sections.isEmpty) {
        sections.add((title: node.groupTitle, items: [node]));
      } else {
        sections.last.items.add(node);
      }
    }

    final out = <Widget>[];
    for (final (secIndex, sec) in sections.indexed) {
      if (sec.title case final groupTitle?) {
        out.add(
          _SettingsGroupHeading(
            groupTitle,
            first: secIndex == 0,
            compact: false,
          ),
        );
      }
      out.add(
        LiquidGlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (rowIndex, node) in sec.items.indexed) ...[
                if (rowIndex > 0)
                  Divider(
                    height: 0.5,
                    thickness: 0.5,
                    indent: 56,
                    color: p.hairline,
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 1,
                  ),
                  horizontalTitleGap: 12,
                  leading:
                      node.leading?.call(30) ??
                      LiquidGlassIconBadge(
                        icon: node.icon,
                        color: _badgeColor(node.id, p),
                      ),
                  title: node.titleWidget(
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      letterSpacing: -0.2,
                      color: p.label,
                    ),
                  ),
                  subtitle: node.subtitle?.call(),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      if (node.badge case final badge?) badge(),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: p.tertiaryLabel,
                      ),
                    ],
                  ),
                  onTap: () => onTap(node),
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (getIt.isRegistered<SettingStore>()) {
      out.add(
        _SettingsGroupHeading(
          l10n.advancedModules,
          first: false,
          compact: false,
        ),
      );
      out.add(const _AdvancedModulesQuickCard());
    }
    out.add(const SizedBox(height: 16));
    return out;
  }

  static Color _badgeColor(String id, LiquidGlassPalette p) => switch (id) {
    'app' => p.blue,
    'plugins' => p.purple,
    'ai' => p.indigo,
    'server' => p.teal,
    'terminal' => p.isDark ? const Color(0xFF48484A) : const Color(0xFF3A3A3C),
    'file' => p.blue,
    'container' => p.teal,
    'credentials' => p.orange,
    'network' => p.green,
    'backup' => p.indigo,
    'about' => p.gray,
    _ => p.blue,
  };
}

class _AdvancedModulesQuickCard extends StatelessWidget {
  const _AdvancedModulesQuickCard();

  static IconData _iconFor(AppTab tab) => switch (tab) {
    AppTab.agent => Icons.auto_awesome_outlined,
    AppTab.virt => Icons.layers_outlined,
    AppTab.remoteDesktop => Icons.desktop_windows_outlined,
    AppTab.monitor => Icons.monitor_heart_outlined,
    AppTab.workspace => Icons.view_quilt_outlined,
    AppTab.snippet => Icons.code_rounded,
    _ => Icons.extension_outlined,
  };

  static Color _colorFor(AppTab tab, LiquidGlassPalette p) => switch (tab) {
    AppTab.agent => p.indigo,
    AppTab.virt => p.purple,
    AppTab.remoteDesktop => p.teal,
    AppTab.monitor => p.green,
    AppTab.workspace => p.blue,
    AppTab.snippet => p.orange,
    _ => p.gray,
  };

  void _toggle(AppTab tab, bool enable) {
    final current = List<AppTab>.from(Stores.setting.homeTabs.fetch());
    if (enable) {
      if (!current.contains(tab)) {
        current.add(tab);
      }
    } else {
      if (current.length <= 1) return;
      current.remove(tab);
    }
    Stores.setting.homeTabs.put(current);
  }

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return ValBuilder(
      listenable: Stores.setting.homeTabs.listenable(),
      builder: (enabledTabs) {
        final enabledSet = enabledTabs.toSet();
        return LiquidGlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, tab) in AppTab.advancedModules.indexed) ...[
                if (index > 0)
                  Divider(
                    height: 0.5,
                    thickness: 0.5,
                    indent: 56,
                    color: p.hairline,
                  ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 1,
                  ),
                  horizontalTitleGap: 12,
                  leading: LiquidGlassIconBadge(
                    icon: _iconFor(tab),
                    color: _colorFor(tab, p),
                  ),
                  title: tab.listTitle,
                  trailing: Switch(
                    value: enabledSet.contains(tab),
                    onChanged: (v) => _toggle(tab, v),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The field over the menu, which is where a search starts from.
///
/// Always there rather than behind a button: what it searches is a tree nine
/// subjects wide, and the whole point is to reach a page without having to
/// know which subject somebody filed it under.
final class SettingsSearchField extends StatelessWidget {
  const SettingsSearchField({super.key, 
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = ComponentStyles.of(context).search;
    final iconColor = style.iconColor ?? scheme.outline;
    return SearchPill(
      controller: controller,
      focusNode: focusNode,
      hint: '${libL10n.search} ${libL10n.setting}',
      compact: true,
      onChanged: onChanged,
      onClear: onClear,
      emptyTrailing: isDesktop
          ? Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Consumer(
                builder: (_, ref, _) => Text(
                  ref
                      .watch(keybindingsProvider)
                      .labelOf(KbCommand.settingsSearch),
                  style: TextStyle(fontSize: 10, height: 1, color: iconColor),
                ),
              ),
            )
          : null,
    );
  }
}

/// One row of the settings menu.
///
/// Not [SideBarTile], which is the rail every *list* column in this app has:
/// those index instances of one thing and keep a column on the leading edge
/// for the mark that says one is running. This indexes subjects, nine of them,
/// and is drawn to the same numbers as the tabs over the content beside it —
/// a 36pt row, a 19pt icon, a 13pt name, and the count the fold used to stand
/// for on the end.
final class _SettingsMenuRow extends StatelessWidget {
  const _SettingsMenuRow({
    required this.node,
    required this.selected,
    required this.onTap,
  });

  final SettingsNode node;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bar = ComponentStyles.of(context).sidebar;
    final fg = selected
        ? bar.selectedTextColor ?? scheme.onSecondaryContainer
        : bar.textColor ?? scheme.onSurface;
    final radius = BorderRadius.circular(bar.radius ?? 9);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Ink(
            height: 36,
            padding: bar.padding ?? const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              borderRadius: radius,
              color: selected
                  ? bar.selectedColor ?? scheme.secondaryContainer
                  : bar.backgroundColor,
            ),
            child: Row(
              children: [
                node.leading?.call(19) ??
                    Icon(
                      node.icon,
                      size: 19,
                      color: selected
                          ? bar.selectedIconColor ?? fg
                          : bar.iconColor ?? scheme.outline,
                    ),
                const SizedBox(width: 9),
                Expanded(
                  child: node.titleWidget(
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.2,
                      fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                      color: fg,
                    ),
                  ),
                ),
                if (node.badge case final badge?) ...[
                  badge(),
                  const SizedBox(width: 6),
                ],
                // How many pages the subject holds, which is what the fold
                // used to say before it was opened.
                if (node.children.isNotEmpty)
                  Text(
                    '${node.children.length}',
                    style: TextStyle(
                      fontSize: 11,
                      // With the theme's side bar colors, the row's own; they
                      // may not read against `outline`.
                      color: bar.textColor != null || bar.selectedTextColor != null
                          ? fg
                          : scheme.outline,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The settings menu: one row per subject, and nothing folded.
///
/// The rail the terminal, file, server and snippet pages have beside their
/// panes, and now the same shape as theirs. It used to be a tree that opened in
/// place — a subject's row above its own pages, both saying "Application", both
/// selectable, and the count of rows in the column changing under the reader
/// every time one was opened. What is inside a subject is a row of tabs over
/// the content instead, so this column only ever answers one question.
///
/// A row carries how many pages the subject holds, which is what the fold used
/// to say before it was opened.
final class SettingsMenu extends StatelessWidget {
  final List<SettingsNode> nodes;
  final String? selectedId;
  final void Function(SettingsNode node) onSelect;

  /// The field, above the menu it searches.
  final Widget search;

  const SettingsMenu({super.key, 
    required this.nodes,
    required this.selectedId,
    required this.onSelect,
    required this.search,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(9, 9, 9, 4), child: search),
        Expanded(
          child: ListView(
            key: settingsMenuKey,
            padding: const EdgeInsets.fromLTRB(9, 4, 9, 13),
            children: [
              for (final (index, node) in nodes.indexed) ...[
                if (node.groupTitle case final groupTitle?)
                  _SettingsGroupHeading(
                    groupTitle,
                    first: index == 0,
                    compact: true,
                  ),
                _SettingsMenuRow(
                  node: node,
                  // A subject is lit while what is showing is inside it, which
                  // for a subject with one page is the page itself.
                  selected: node.flattened.any((e) => e.id == selectedId),
                  onTap: () => onSelect(node),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

final class _SettingsGroupHeading extends StatelessWidget {
  const _SettingsGroupHeading(
    this.title, {
    required this.first,
    required this.compact,
  });

  final String title;
  final bool first;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bar = ComponentStyles.of(context).sidebar;
    final color = compact
        ? (bar.iconColor ?? scheme.outline)
        : scheme.outline;
    return Padding(
      padding: compact
          ? EdgeInsets.fromLTRB(9, first ? 4 : 14, 9, 4)
          : EdgeInsets.fromLTRB(6, first ? 4 : 14, 6, 4),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: compact ? 11 : 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.3,
          color: color,
        ),
      ),
    );
  }
}
