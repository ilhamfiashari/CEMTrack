import '../../imports.dart';
import 'copyright_overlay.dart';

/// One place in the app: what the sidebar and the bottom bar show for it.
@immutable
class AppDestination {
  const AppDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Navigation of wide screens, shared by the user app and the admin console.
///
/// It lies on the page ground, so the panels beside it are the brightest
/// thing on the screen. The items from [accountFrom] on (profile, security,
/// settings) are about the account and stand at the foot.
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.extended,
    required this.onToggle,
    required this.caption,
    required this.accountFrom,
  });

  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// With labels, or icons only.
  final bool extended;
  final VoidCallback onToggle;

  /// Line under the product name.
  final String caption;
  final int accountFrom;

  static const extendedWidth = 236.0;
  static const collapsedWidth = 72.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget item(int index) => _SidebarItem(
      destination: destinations[index],
      selected: index == selectedIndex,
      extended: extended,
      onTap: () => onSelected(index),
    );

    return Container(
      width: extended ? extendedWidth : collapsedWidth,
      decoration: BoxDecoration(
        color: p.ground,
        border: Border(right: BorderSide(color: p.line)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          right: false,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    // The copyright label of the window stands under the menu.
                    padding: const EdgeInsets.fromLTRB(12, 18, 12, 30),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _brand(context, p),
                        const SizedBox(height: 22),
                        for (var i = 0; i < accountFrom; i++) item(i),
                        const Spacer(),
                        const SizedBox(height: 16),
                        for (var i = accountFrom; i < destinations.length; i++)
                          item(i),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brand(BuildContext context, AppPalette p) {
    final l10n = AppLocalizations.of(context)!;
    final toggle = IconButton(
      tooltip: extended ? l10n.adminCollapseMenu : l10n.adminExpandMenu,
      onPressed: onToggle,
      icon: Icon(
        extended
            ? Icons.keyboard_double_arrow_left_rounded
            : Icons.keyboard_double_arrow_right_rounded,
      ),
      iconSize: 18,
      color: p.inkFaint,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      padding: EdgeInsets.zero,
    );
    if (!extended) {
      return Column(
        children: [
          const ShortCopyright(
            child: CemTrackEmblem(size: 40),
          ),
          const SizedBox(height: 6),
          toggle,
        ],
      );
    }
    return Row(
      children: [
        const CemTrackEmblem(size: 40),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const CemTrackWordmark(fontSize: 18),
              const SizedBox(height: 4),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: p.inkFaint, fontSize: 12),
              ),
            ],
          ),
        ),
        toggle,
      ],
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final radius = BorderRadius.circular(AppPalette.controlRadius);
    final icon = Icon(
      selected ? destination.selectedIcon : destination.icon,
      size: 20,
      color: selected ? p.accent : p.inkSoft,
    );
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Ink(
        decoration: BoxDecoration(
          color: selected ? _selectedFill(p) : null,
          borderRadius: radius,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          hoverColor: p.ink.withAlpha(10),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 42),
            child: extended
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        icon,
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            destination.label,
                            style: TextStyle(
                              color: selected ? p.ink : p.inkSoft,
                              fontSize: 14,
                              height: 1.25,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                : Center(child: icon),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: extended ? null : destination.label,
      child: extended
          ? row
          : Tooltip(
              message: destination.label,
              excludeFromSemantics: true,
              preferBelow: false,
              child: row,
            ),
    );
  }
}

/// A step darker than [AppPalette.ground] on light, lighter on dark.
Color _selectedFill(AppPalette p) =>
    Color.alphaBlend(p.ink.withAlpha(18), p.ground);

/// Navigation of phones and tablets. Icons only; the labels are read by
/// screen readers and shown on a long press.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<AppDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: p.surface,
      shape: Border(top: BorderSide(color: p.line)),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            children: [
              for (final (index, d) in destinations.indexed)
                Expanded(
                  child: Semantics(
                    container: true,
                    button: true,
                    selected: index == selectedIndex,
                    label: d.label,
                    child: Tooltip(
                      message: d.label,
                      excludeFromSemantics: true,
                      child: InkResponse(
                        onTap: () => onSelected(index),
                        radius: 34,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              curve: Curves.easeOut,
                              width: 44,
                              height: 28,
                              decoration: BoxDecoration(
                                color: index == selectedIndex
                                    ? p.accentTint
                                    : p.accentTint.withAlpha(0),
                                borderRadius: BorderRadius.circular(
                                  AppPalette.controlRadius,
                                ),
                              ),
                              child: Icon(
                                index == selectedIndex
                                    ? d.selectedIcon
                                    : d.icon,
                                size: 21,
                                color: index == selectedIndex
                                    ? p.accent
                                    : p.inkSoft,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 2,
                              ),
                              // The bar keeps its height, so the label shrinks
                              // rather than wraps when text is set larger.
                              child: ExcludeSemantics(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    d.label,
                                    maxLines: 1,
                                    textScaler: MediaQuery.textScalerOf(
                                      context,
                                    ).clamp(maxScaleFactor: 1.3),
                                    style: TextStyle(
                                      color: index == selectedIndex
                                          ? p.accent
                                          : p.inkSoft,
                                      fontSize: 11,
                                      height: 1.25,
                                      fontWeight: index == selectedIndex
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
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

/// Where the user app can go; the first six fit the bottom bar.
List<AppDestination> userDestinations(
  AppLocalizations l10n, {
  bool short = false,
}) => [
  AppDestination(
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
    label: short ? l10n.navBerandaShort : l10n.navBeranda,
  ),
  AppDestination(
    icon: Icons.eco_outlined,
    selectedIcon: Icons.eco_rounded,
    label: short ? l10n.navUkurEmisi : l10n.navPengukuranEmisi,
  ),
  AppDestination(
    icon: Icons.history_rounded,
    selectedIcon: Icons.history_rounded,
    label: short ? l10n.navRiwayatShort : l10n.navRiwayatPerjalanan,
  ),
  AppDestination(
    icon: Icons.bar_chart_rounded,
    selectedIcon: Icons.bar_chart_rounded,
    label: short ? l10n.navStatistikShort : l10n.navStatistik,
  ),
  AppDestination(
    icon: Icons.directions_car_outlined,
    selectedIcon: Icons.directions_car_filled_rounded,
    label: short ? l10n.navKendaraanShort : l10n.navKendaraanSaya,
  ),
  AppDestination(
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    label: short ? l10n.navProfileShort : l10n.navProfile,
  ),
  if (!short)
    AppDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: l10n.navPengaturan,
    ),
];

/// Where the admin console can go; the first five fit the bottom bar.
List<AppDestination> adminDestinations(
  AppLocalizations l10n, {
  bool short = false,
}) => [
  const AppDestination(
    icon: Icons.grid_view_outlined,
    selectedIcon: Icons.grid_view_rounded,
    label: 'Dashboard',
  ),
  AppDestination(
    icon: Icons.people_outline_rounded,
    selectedIcon: Icons.people_rounded,
    label: short ? l10n.navUsersShort : l10n.adminUsersTitle,
  ),
  AppDestination(
    icon: Icons.directions_car_outlined,
    selectedIcon: Icons.directions_car_filled_rounded,
    label: short ? l10n.navKendaraanShort : l10n.adminVehiclesTitle,
  ),
  AppDestination(
    icon: Icons.assessment_outlined,
    selectedIcon: Icons.assessment_rounded,
    label: l10n.adminReportTitle,
  ),
  AppDestination(
    icon: Icons.person_outline_rounded,
    selectedIcon: Icons.person_rounded,
    label: l10n.profileTitle,
  ),
  if (!short) ...[
    AppDestination(
      icon: Icons.shield_outlined,
      selectedIcon: Icons.shield_rounded,
      label: l10n.navKeamananAkses,
    ),
    AppDestination(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings_rounded,
      label: l10n.navPengaturan,
    ),
  ],
];
