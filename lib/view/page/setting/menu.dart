import 'dart:async' show unawaited;

import 'package:fl_lib/fl_lib.dart';
import 'package:fl_lib/theme.dart';
import 'package:flutter/services.dart' show HapticFeedback;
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
    final bottomClearance = liquidGlass
        ? LiquidGlassTheme.navBarClearance + MediaQuery.paddingOf(context).bottom
        : 8.0;
    return ListView(
      key: settingsMenuKey,
      padding: EdgeInsets.fromLTRB(
        liquidGlass ? 16 : 13,
        liquidGlass ? 12 : 8,
        liquidGlass ? 16 : 13,
        bottomClearance,
      ),
      children: [
        if (liquidGlass)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              libL10n.setting,
              style: TextStyle(
                fontSize: LiquidGlassTheme.largeTitleSize,
                height: 1.08,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
                color: p.label,
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(bottom: liquidGlass ? 14 : 10),
          child: search,
        ),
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
    if (getIt.isRegistered<SettingStore>()) {
      out.add(LiquidGlassSectionHeader(libL10n.theme, first: true));
      out.add(const _AppearanceQuickCard());
    }
    for (final (secIndex, sec) in sections.indexed) {
      if (sec.title case final groupTitle?) {
        out.add(
          LiquidGlassSectionHeader(
            groupTitle,
            first: secIndex == 0 && !getIt.isRegistered<SettingStore>(),
          ),
        );
      } else if (secIndex > 0 || getIt.isRegistered<SettingStore>()) {
        out.add(const SizedBox(height: 16));
      }
      out.add(
        LiquidGlassGroupedCard(
          dividerIndent: 68,
          children: [
            for (final node in sec.items)
              _buildLiquidGlassRow(context, node, p),
          ],
        ),
      );
    }

    if (getIt.isRegistered<SettingStore>()) {
      out.add(LiquidGlassSectionHeader(l10n.advancedModules));
      out.add(const _AdvancedModulesQuickCard());
    }
    out.add(const SizedBox(height: 20));
    return out;
  }

  Widget _buildLiquidGlassRow(
    BuildContext context,
    SettingsNode node,
    LiquidGlassPalette p,
  ) {
    final (top, bottom) = _badgeGradient(node.id, p);
    return InkWell(
      onTap: () => onTap(node),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
          child: Row(
            children: [
              node.leading?.call(LiquidGlassTheme.iconBadgeSize) ??
                  LiquidGlassIconBadge(
                    icon: node.icon,
                    color: top,
                    bottomColor: bottom,
                  ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    node.titleWidget(
                      style: TextStyle(
                        fontSize: LiquidGlassTheme.rowTitleSize,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                        color: p.label,
                      ),
                    ),
                    if (node.subtitle case final sub?) ...[
                      const SizedBox(height: 2),
                      sub(),
                    ],
                  ],
                ),
              ),
              if (node.badge case final badge?) ...[
                const SizedBox(width: 8),
                badge(),
              ],
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: p.tertiaryLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  static (Color, Color) _badgeGradient(String id, LiquidGlassPalette p) =>
      switch (id) {
        'app' => const (Color(0xFF4E8EFF), Color(0xFF2563EB)),
        'plugins' => const (Color(0xFFE76DC3), Color(0xFFC23F9B)),
        'ai' => const (Color(0xFF8B7BFF), Color(0xFF5B46E6)),
        'server' => const (Color(0xFF4BB8FF), Color(0xFF1985E6)),
        'terminal' => const (Color(0xFF5EDB4B), Color(0xFF2CB427)),
        'file' => const (Color(0xFF5AC8DE), Color(0xFF2A99B3)),
        'container' => const (Color(0xFFF7A13B), Color(0xFFE3781E)),
        'credentials' => const (Color(0xFFF8CA45), Color(0xFFE39B16)),
        'network' => const (Color(0xFF5EDB4B), Color(0xFF2CB427)),
        'backup' => const (Color(0xFF4BB8FF), Color(0xFF1985E6)),
        'about' => const (Color(0xFFF27B55), Color(0xFFD64B2A)),
        _ => (p.blue, Color.lerp(p.blue, Colors.black, 0.16)!),
      };
}

final class _AppearanceQuickCard extends StatelessWidget {
  const _AppearanceQuickCard();

  void _setThemeMode(int mode) {
    if (ThemePackages.activeTheme?.lockedMode != null) return;
    unawaited(HapticFeedback.selectionClick());
    Stores.setting.themeMode.put(mode);
    if (Stores.setting.appThemePreset.fetch() == ThemePackages.customPreset) {
      ThemePackages.saveCustomTheme();
    }
    unawaited(RNodes.app.notify());
  }

  void _setAccent(Color color) {
    unawaited(HapticFeedback.selectionClick());
    Stores.setting.useSystemPrimaryColor.put(false);
    Stores.setting.appThemePaletteEnabled.put(false);
    Stores.setting.colorSeed.put(color.toARGB32());
    UIs.colorSeed = color;
    UIs.primaryColor = color;
    if (Stores.setting.appThemePreset.fetch() == ThemePackages.customPreset) {
      ThemePackages.saveCustomTheme();
    }
    unawaited(RNodes.app.notify());
  }

  void _setMinimalHostList(bool minimal) {
    unawaited(HapticFeedback.selectionClick());
    Stores.setting.iosMinimalHostList.put(minimal);
  }

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return LiquidGlassGroupedCard(
      dividerIndent: 16,
      children: [
        ValBuilder(
          listenable: Stores.setting.themeMode.listenable(),
          builder: (mode) {
            final locked = ThemePackages.activeTheme?.lockedMode;
            final activeMode = locked?.index ?? mode;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  const LiquidGlassIconBadge(
                    icon: Icons.dark_mode_rounded,
                    color: Color(0xFF6366F1),
                    bottomColor: Color(0xFF4F46E5),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      libL10n.themeMode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: LiquidGlassTheme.rowTitleSize,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                        color: p.label,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _QuickSegmentedBar<int>(
                    value: activeMode,
                    disabled: locked != null,
                    options: [
                      (0, libL10n.auto),
                      (1, libL10n.bright),
                      (2, libL10n.dark),
                    ],
                    onSelected: _setThemeMode,
                  ),
                ],
              ),
            );
          },
        ),
        ValBuilder(
          listenable: Stores.setting.colorSeed.listenable(),
          builder: (_) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  const LiquidGlassIconBadge(
                    icon: Icons.palette_rounded,
                    color: Color(0xFF3898FF),
                    bottomColor: Color(0xFF0066FF),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final preset in LiquidGlassAccentPreset.presets)
                          Builder(
                            builder: (context) {
                              final selected =
                                  LiquidGlassTheme.isAccentPresetSelected(
                                    context,
                                    preset.color,
                                  );
                              return GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => _setAccent(preset.color),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: preset.color,
                                    border: Border.all(
                                      color: selected
                                          ? p.label
                                          : Colors.transparent,
                                      width: selected ? 2.2 : 0,
                                    ),
                                  ),
                                  child: selected
                                      ? Icon(
                                          Icons.check_rounded,
                                          size: 15,
                                          color:
                                              preset.color.computeLuminance() >
                                                  0.56
                                              ? Colors.black
                                              : Colors.white,
                                        )
                                      : null,
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        ValBuilder(
          listenable: Stores.setting.iosMinimalHostList.listenable(),
          builder: (minimal) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  const LiquidGlassIconBadge(
                    icon: Icons.view_headline_rounded,
                    color: Color(0xFF64748B),
                    bottomColor: Color(0xFF475569),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.iosMinimalHostList,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: LiquidGlassTheme.rowTitleSize,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -0.2,
                        color: p.label,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _QuickSegmentedBar<bool>(
                    value: minimal,
                    options: [
                      (false, l10n.status),
                      (true, libL10n.fold),
                    ],
                    onSelected: _setMinimalHostList,
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

final class _QuickSegmentedBar<T> extends StatelessWidget {
  const _QuickSegmentedBar({
    required this.value,
    required this.options,
    required this.onSelected,
    this.disabled = false,
  });

  final T value;
  final List<(T, String)> options;
  final ValueChanged<T> onSelected;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final p = LiquidGlassTheme.paletteOf(context);
    return Opacity(
      opacity: disabled ? 0.45 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: p.iconTileFill,
          border: Border.all(color: p.iconTileBorder, width: 0.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (optVal, label) in options)
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: disabled ? null : () => onSelected(optVal),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: optVal == value ? p.label : Colors.transparent,
                  ),
                  child: Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.1,
                      fontWeight:
                          optVal == value ? FontWeight.w700 : FontWeight.w500,
                      color: optVal == value
                          ? (p.isDark ? Colors.black : Colors.white)
                          : p.secondaryLabel,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AdvancedModulesQuickCard extends StatelessWidget {
  const _AdvancedModulesQuickCard();

  static IconData _iconFor(AppTab tab) => switch (tab) {
    AppTab.agent => Icons.auto_awesome_rounded,
    AppTab.virt => Icons.layers_rounded,
    AppTab.remoteDesktop => Icons.desktop_windows_rounded,
    AppTab.monitor => Icons.monitor_heart_rounded,
    AppTab.workspace => Icons.view_quilt_rounded,
    AppTab.snippet => Icons.code_rounded,
    _ => Icons.extension_rounded,
  };

  static (Color, Color) _gradientFor(AppTab tab) => switch (tab) {
    AppTab.agent => const (Color(0xFF8B7BFF), Color(0xFF5B46E6)),
    AppTab.virt => const (Color(0xFFE76DC3), Color(0xFFC23F9B)),
    AppTab.remoteDesktop => const (Color(0xFF5AC8DE), Color(0xFF2A99B3)),
    AppTab.monitor => const (Color(0xFF5EDB4B), Color(0xFF2CB427)),
    AppTab.workspace => const (Color(0xFF4E8EFF), Color(0xFF2563EB)),
    AppTab.snippet => const (Color(0xFFF7A13B), Color(0xFFE3781E)),
    _ => const (Color(0xFF6E7687), Color(0xFF484E5C)),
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
        return LiquidGlassGroupedCard(
          dividerIndent: 66,
          children: [
            for (final tab in AppTab.advancedModules)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 54),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      LiquidGlassIconBadge(
                        icon: _iconFor(tab),
                        color: _gradientFor(tab).$1,
                        bottomColor: _gradientFor(tab).$2,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: DefaultTextStyle.merge(
                          style: TextStyle(
                            fontSize: LiquidGlassTheme.rowTitleSize,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.2,
                            color: p.label,
                          ),
                          child: tab.listTitle,
                        ),
                      ),
                      Switch(
                        value: enabledSet.contains(tab),
                        onChanged: (v) => _toggle(tab, v),
                      ),
                    ],
                  ),
                ),
              ),
          ],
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
