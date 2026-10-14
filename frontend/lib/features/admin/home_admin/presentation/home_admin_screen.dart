// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/report/admin_report_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/settings/admin_settings_widget.dart';
import 'package:smart_emission_tracker/features/admin/security/presentation/security_access_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/vehicles_widget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/home_admin_bloc.dart';
import 'bloc/home_admin_event.dart';
import 'bloc/home_admin_state.dart';
import 'widgets/dashboard_widget.dart';
import 'widgets/user_widget.dart';

class HomeAdminScreen extends StatefulWidget {
  final int initialIndex;

  const HomeAdminScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeAdminScreen> createState() => _HomeAdminScreenState();
}

class _HomeAdminScreenState extends State<HomeAdminScreen> {
  @override
  void initState() {
    super.initState();
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.getDashboardData());
  }

  // Seluruh tab dipertahankan oleh IndexedStack agar data/form tidak hilang
  // saat admin berpindah menu. Keamanan & Akses (index 5) dan Pengaturan
  // (index 6, bergeser dari 5 semula) hanya ada di rail desktop; di mobile
  // dibuka dari Profil dan harus punya jalan kembali sendiri.
  late final _widgets = <Widget>[
    const DashboardWidget(),
    const UsersWidget(),
    const VehiclesWidget(),
    const AdminReportWidget(),
    const AdminProfileWidget(),
    const SecurityAccessScreen(),
    AdminSettingsWidget(
      onBack: () => _goToTab(4),
    ),
  ];

  late int _currentIndex = widget.initialIndex;

  /// Override manual dari tombol ciutkan/perluas menu di sidebar - null
  /// berarti ikuti breakpoint lebar layar otomatis ([useExtendedNavigation]
  /// di build(), >= 1440px), non-null berarti pengguna sudah menekan
  /// tombolnya sendiri dan pilihannya menang atas lebar layar berapa pun.
  bool? _manualRailExtended;

  @override
  void didUpdateWidget(covariant HomeAdminScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // context.go(Routes.adminHome, extra: index) dari layar lain (mis.
    // bottom nav di Edit Bantuan & FAQ) menuju path yang sama membuat
    // GoRouter/Navigator memakai ulang State ini (bukan bikin baru), jadi
    // `late _currentIndex` di atas tidak ke-reset. Sinkronkan TANPA syarat
    // (bukan hanya saat initialIndex berubah nilai) - karena tab bottom
    // nav internal widget ini juga bisa mengubah _currentIndex secara
    // langsung tanpa lewat GoRouter, sehingga initialIndex yang baru bisa
    // saja kebetulan sama nilainya dengan initialIndex lama padahal
    // _currentIndex sudah menyimpang gara-gara tap tab internal tadi.
    _currentIndex = widget.initialIndex;
  }

  /// Tombol back Android: tab hidup di satu rute (IndexedStack), jadi tanpa
  /// ini back langsung menutup aplikasi. Keamanan & Akses dan Pengaturan
  /// kembali ke Profil, tab lain kembali ke Dashboard; baru dari Dashboard
  /// aplikasi boleh keluar.
  void _onBackPressed() =>
      _goToTab((_currentIndex == 5 || _currentIndex == 6) ? 4 : 0);

  /// Pindah tab sekaligus menyinkronkan `extra` GoRouter. Tanpa itu, `extra`
  /// lama (mis. 5 dari tombol Pengaturan) tertinggal, sehingga
  /// `context.go(Routes.adminHome, extra: 5)` berikutnya dianggap tidak
  /// berubah oleh GoRouter dan tombol Pengaturan tidak bereaksi.
  void _goToTab(int index) {
    setState(() => _currentIndex = index);
    context.go(Routes.adminHome, extra: index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final useExtendedNavigation =
            _manualRailExtended ?? (constraints.maxWidth >= 1440);
        final pageContent = _buildPageContent();

        return PopScope(
          canPop: _currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBackPressed();
          },
          child: Scaffold(
            backgroundColor: DashboardColors.background,
            appBar: PreferredSize(
              preferredSize: Size.zero,
              child: AppBar(),
            ),
            body: isDesktop
                ? Row(
                    children: [
                      _buildDesktopNavigation(useExtendedNavigation),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1680),
                            child: pageContent,
                          ),
                        ),
                      ),
                    ],
                  )
                : pageContent,
            // Bottom navigation mobile hanya memiliki tab 0-4. Keamanan &
            // Akses (index 5) dan Pengaturan (index 6) dibuka dari Profil,
            // jadi nav harus disembunyikan saat salah satu tab itu aktif;
            // sebelumnya currentIndex=5 dipakai terhadap lima item dan
            // membuat state navigasi/gesture tidak valid.
            bottomNavigationBar:
                (isDesktop || _currentIndex == 5 || _currentIndex == 6)
                ? null
                : _buildMobileBottomNavigation(),
          ),
        );
      },
    );
  }

  Widget _buildPageContent() {
    return MultiBlocListener(
      listeners: [
        BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state.logoutSuccess) {
              context.go(Routes.login);
              sl<AuthSession>().signOut();
            } else if (state.errorMessage != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.errorMessage!)),
              );
            }
          },
        ),
      ],
      child: BlocConsumer<HomeAdminBloc, HomeAdminState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            CommonUtils.showSnackbar(
              context: context,
              content: state.errorMessage!,
              bgColor: colorDanger,
            );
          }
        },
        builder: (_, __) {
          // Jangan bungkus IndexedStack dengan RefreshIndicator/Skeletonizer
          // global. Skeletonizer secara default mengabaikan pointer saat
          // loading; akibatnya request dashboard yang masih berjalan ikut
          // mengunci scroll, tombol, dan nav Pengaturan. Refresh/skeleton
          // untuk dashboard ditangani oleh DashboardWidget saja.
          return IndexedStack(
            index: _currentIndex,
            children: _widgets,
          );
        },
      ),
    );
  }

  Widget _buildDesktopNavigation(bool extended) {
    final l10n = AppLocalizations.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        border: Border(right: BorderSide(color: DashboardColors.border)),
      ),
      child: NavigationRail(
        extended: extended,
        minWidth: 80,
        minExtendedWidth: 248,
        backgroundColor: DashboardColors.cardBackground,
        trailing: Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: IconButton(
                tooltip:
                    extended ? l10n.adminCollapseMenu : l10n.adminExpandMenu,
                onPressed: () =>
                    setState(() => _manualRailExtended = !extended),
                icon: Icon(
                  extended ? Icons.chevron_left : Icons.chevron_right,
                ),
                color: DashboardColors.textSecondary,
              ),
            ),
          ),
        ),
        selectedIndex: _currentIndex,
        useIndicator: true,
        indicatorColor: kPrimaryColor.withAlpha(24),
        selectedIconTheme: const IconThemeData(
          color: kPrimaryColor,
          size: 25,
        ),
        unselectedIconTheme: IconThemeData(
          color: DashboardColors.textSecondary,
          size: 23,
        ),
        selectedLabelTextStyle: const TextStyle(
          color: kPrimaryColor,
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          color: DashboardColors.textSecondary,
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        groupAlignment: -0.78,
        leading: Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 28),
          child: extended
              ? SizedBox(
                  width: 208,
                  child: Row(
                    children: [
                      const AppLogo(width: 54, height: 54),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CEMTrack',
                              style: TextStyle(
                                color: DashboardColors.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.4,
                              ),
                            ),
                            Text(
                              'Admin Console',
                              style: TextStyle(
                                color: DashboardColors.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : const AppLogo(width: 54, height: 54),
        ),
        onDestinationSelected: (value) {
          if (_currentIndex == value) return;
          _goToTab(value);
        },
        destinations: [
          const NavigationRailDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: Text('Dashboard'),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.people_outline_rounded),
            selectedIcon: const Icon(Icons.people_rounded),
            label: Text(l10n.adminUsersTitle),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.directions_car_outlined),
            selectedIcon: const Icon(Icons.directions_car_rounded),
            label: Text(l10n.adminVehiclesTitle),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.analytics_outlined),
            selectedIcon: const Icon(Icons.analytics_rounded),
            label: Text(l10n.adminReportTitle),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.account_circle_outlined),
            selectedIcon: const Icon(Icons.account_circle_rounded),
            label: Text(l10n.profileTitle),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.shield_outlined),
            selectedIcon: const Icon(Icons.shield_rounded),
            label: Text(l10n.navKeamananAkses),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: Text(l10n.navPengaturan),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomNavigation() {
    // Tanpa label teks (cuma ikon) - diminta langsung, sebelumnya tiap ikon
    // dibarengi teks (Dashboard/User/Kendaraan/Laporan/Profile) yang
    // membuat baris nav lebih padat dari perlu di layar sempit. Label di
    // bawah tetap diisi (diterjemahkan) walau tersembunyi - dipakai
    // pembaca layar/aksesibilitas, bukan cuma dekorasi mati.
    final l10n = AppLocalizations.of(context)!;
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: _goToTab,
      selectedItemColor: kPrimaryColor,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      showSelectedLabels: false,
      showUnselectedLabels: false,
      iconSize: 24,
      items: [
        const BottomNavigationBarItem(
            icon: Icon(Icons.grid_view), label: 'Dashboard'),
        BottomNavigationBarItem(
            icon: const Icon(Icons.person_outline),
            label: l10n.adminUsersTitle),
        BottomNavigationBarItem(
            icon: const Icon(Icons.directions_car_outlined),
            label: l10n.adminVehiclesTitle),
        BottomNavigationBarItem(
            icon: const Icon(Icons.assignment_outlined),
            label: l10n.adminReportTitle),
        BottomNavigationBarItem(
            icon: const Icon(Icons.account_circle_outlined),
            label: l10n.profileTitle),
      ],
    );
  }
}
