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
/// thing on the screen. The items from [accountFrom] on (profile, settings)
/// are about the account and stand at the foot.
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
        extended ? AppIcons.caretDoubleLeft : AppIcons.caretDoubleRight,
      ),
      iconSize: 18,
      color: p.inkFaint,
      constraints: const BoxConstraints.tightFor(width: 36, height: 36),
      padding: EdgeInsets.zero,
    );
    if (!extended) {
      return Column(
        children: [
          const ShortCopyright(child: CemTrackEmblem(size: 40)),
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

/// Navigation of phones and tablets: a dock that floats over the page, with a
/// mark that slides to the open tab.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.primary,
    this.live = false,
  });

  final List<AppDestination> destinations;

  /// Outside the range when the open page has no place in the dock.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The one action the app is about: a raised button instead of a tab.
  final int? primary;

  /// What [primary] starts is running.
  final bool live;

  static const _height = 66.0;
  static const _button = 58.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final dark = identical(p, AppPalette.dark);
    final primary = this.primary;
    final marked =
        selectedIndex >= 0 &&
        selectedIndex < destinations.length &&
        selectedIndex != primary;
    // The raised button stands inside the box of the dock, or the part of it
    // above the bar could not be tapped.
    final rise = primary == null ? 0.0 : 18.0;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 560),
          height: _height + rise,
          margin: const EdgeInsets.symmetric(horizontal: 12),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const inset = 6.0;
              final slot =
                  (constraints.maxWidth - inset * 2) / destinations.length;
              double centre(int index) => inset + slot * (index + .5);
              return Stack(
                children: [
                  Positioned.fill(
                    top: rise,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: p.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: dark ? p.lineStrong : p.line),
                        boxShadow: [
                          BoxShadow(
                            color: Color(dark ? 0x66000000 : 0x2415301F),
                            blurRadius: 26,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedPositioned(
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : AppMotion.settle,
                    curve: AppMotion.curve,
                    left: centre(marked ? selectedIndex : primary ?? 0) - 25,
                    top: rise + 8,
                    width: 50,
                    height: 30,
                    child: AnimatedOpacity(
                      opacity: marked ? 1 : 0,
                      duration: AppMotion.quick,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: p.accentTint,
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(width: inset),
                          for (final (index, d) in destinations.indexed)
                            Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  top: index == primary ? 0 : rise,
                                ),
                                child: _DockItem(
                                  destination: d,
                                  selected: index == selectedIndex,
                                  primary: index == primary,
                                  live: live,
                                  onTap: () => onSelected(index),
                                ),
                              ),
                            ),
                          const SizedBox(width: inset),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    required this.destination,
    required this.selected,
    required this.primary,
    required this.live,
    required this.onTap,
  });

  final AppDestination destination;
  final bool selected;
  final bool primary;
  final bool live;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = selected ? p.accent : p.inkSoft;
    final label = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      // The dock keeps its height, so the label shrinks rather than wraps
      // when text is set larger.
      child: ExcludeSemantics(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            destination.label,
            maxLines: 1,
            textScaler: MediaQuery.textScalerOf(
              context,
            ).clamp(maxScaleFactor: 1.3),
            style: TextStyle(
              color: color,
              fontSize: 11,
              height: 1.25,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: destination.label,
      child: Tooltip(
        message: destination.label,
        excludeFromSemantics: true,
        child: primary
            ? _raised(p, label)
            : InkResponse(
                onTap: onTap,
                radius: 34,
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 30,
                      child: AnimatedSwitcher(
                        duration: AppMotion.quick,
                        child: Icon(
                          selected
                              ? destination.selectedIcon
                              : destination.icon,
                          key: ValueKey(selected),
                          size: 23,
                          color: color,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    label,
                  ],
                ),
              ),
      ),
    );
  }

  Widget _raised(AppPalette p, Widget label) => GestureDetector(
    // The label belongs to the button and is tapped like it.
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: AppPressScale(
      scale: .94,
      child: Column(
        children: [
          _LiveRing(
            on: live,
            color: AppPalette.light.danger,
            child: Container(
              width: AppBottomBar._button,
              height: AppBottomBar._button,
              decoration: BoxDecoration(
                color: live ? AppPalette.light.danger : p.button,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.surface, width: 4),
              ),
              child: Icon(
                destination.selectedIcon,
                size: 27,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 1),
          label,
        ],
      ),
    ),
  );
}

/// One slow ring that leaves the button while a measurement is running.
class _LiveRing extends StatefulWidget {
  const _LiveRing({required this.on, required this.color, required this.child});

  final bool on;
  final Color color;
  final Widget child;

  @override
  State<_LiveRing> createState() => _LiveRingState();
}

class _LiveRingState extends State<_LiveRing>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(_LiveRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final run = widget.on && !MediaQuery.disableAnimationsOf(context);
    if (run && !_controller.isAnimating) _controller.repeat();
    if (!run && _controller.isAnimating) _controller.reset();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) {
      final t = Curves.easeOut.transform(_controller.value);
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20 + 10 * t),
          boxShadow: _controller.value == 0
              ? null
              : [
                  BoxShadow(
                    color: widget.color.withValues(alpha: .38 * (1 - t)),
                    spreadRadius: 4 + 10 * t,
                  ),
                ],
        ),
        child: child,
      );
    },
    child: widget.child,
  );
}

/// The dock of the user app, in terms of the tabs of the home screen.
///
/// Measuring stands raised in the middle. The profile and the settings open
/// from the photo at the top of every page, so that five places are enough.
class UserBottomBar extends StatelessWidget {
  const UserBottomBar({
    super.key,
    required this.tab,
    required this.onTab,
    this.live = false,
  });

  final int tab;
  final ValueChanged<int> onTab;
  final bool live;

  static const _tabs = [0, 2, 1, 3, 4];

  @override
  Widget build(BuildContext context) {
    final all = userDestinations(AppLocalizations.of(context)!, short: true);
    return AppBottomBar(
      destinations: [for (final tab in _tabs) all[tab]],
      selectedIndex: _tabs.indexOf(tab),
      onSelected: (index) => onTab(_tabs[index]),
      primary: 2,
      live: live,
    );
  }
}

/// Where the user app can go.
List<AppDestination> userDestinations(
  AppLocalizations l10n, {
  bool short = false,
}) => [
  AppDestination(
    icon: AppIcons.house,
    selectedIcon: AppIcons.houseFill,
    label: short ? l10n.navBerandaShort : l10n.navBeranda,
  ),
  AppDestination(
    icon: AppIcons.gauge,
    selectedIcon: AppIcons.gaugeFill,
    label: short ? l10n.navUkurEmisi : l10n.navPengukuranEmisi,
  ),
  AppDestination(
    icon: AppIcons.clockCounterClockwise,
    selectedIcon: AppIcons.clockCounterClockwiseFill,
    label: short ? l10n.navRiwayatShort : l10n.navRiwayatPerjalanan,
  ),
  AppDestination(
    icon: AppIcons.chartBar,
    selectedIcon: AppIcons.chartBarFill,
    label: short ? l10n.navStatistikShort : l10n.navStatistik,
  ),
  AppDestination(
    icon: AppIcons.carProfile,
    selectedIcon: AppIcons.carProfileFill,
    label: short ? l10n.navKendaraanShort : l10n.navKendaraanSaya,
  ),
  AppDestination(
    icon: AppIcons.userCircle,
    selectedIcon: AppIcons.userCircleFill,
    label: short ? l10n.navProfileShort : l10n.navProfile,
  ),
  if (!short)
    AppDestination(
      icon: AppIcons.gearSix,
      selectedIcon: AppIcons.gearSixFill,
      label: l10n.navPengaturan,
    ),
];

/// Where the admin console can go. The bottom bar takes the five places of
/// work; the profile and the settings open from the photo in the header.
List<AppDestination> adminDestinations(
  AppLocalizations l10n, {
  bool short = false,
}) => [
  const AppDestination(
    icon: AppIcons.squaresFour,
    selectedIcon: AppIcons.squaresFourFill,
    label: 'Dashboard',
  ),
  AppDestination(
    icon: AppIcons.usersThree,
    selectedIcon: AppIcons.usersThreeFill,
    label: short ? l10n.navUsersShort : l10n.adminUsersTitle,
  ),
  AppDestination(
    icon: AppIcons.carProfile,
    selectedIcon: AppIcons.carProfileFill,
    label: short ? l10n.navKendaraanShort : l10n.adminVehiclesTitle,
  ),
  AppDestination(
    icon: AppIcons.chartLineUp,
    selectedIcon: AppIcons.chartLineUpFill,
    label: l10n.adminReportTitle,
  ),
  AppDestination(
    icon: AppIcons.shieldCheck,
    selectedIcon: AppIcons.shieldCheckFill,
    label: short ? l10n.navKeamananShort : l10n.navKeamananAkses,
  ),
  if (!short) ...[
    AppDestination(
      icon: AppIcons.userCircle,
      selectedIcon: AppIcons.userCircleFill,
      label: l10n.navProfile,
    ),
    AppDestination(
      icon: AppIcons.gearSix,
      selectedIcon: AppIcons.gearSixFill,
      label: l10n.navPengaturan,
    ),
  ],
];
