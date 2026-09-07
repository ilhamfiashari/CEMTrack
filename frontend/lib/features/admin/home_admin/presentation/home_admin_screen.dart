// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/report/admin_report_widget.dart';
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

  final _widgets = <Widget>[
    const DashboardWidget(),
    const UsersWidget(),
    const VehiclesWidget(),
    const AdminReportWidget(),
    const AdminProfileWidget(),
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

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;
        final useExtendedNavigation =
            _manualRailExtended ?? (constraints.maxWidth >= 1440);
        final pageContent = _buildPageContent();

        return Scaffold(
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
          bottomNavigationBar:
              isDesktop ? null : _buildMobileBottomNavigation(),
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
              CommonUtils.clearSecureStorage();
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
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async => context
                .read<HomeAdminBloc>()
                .add(const HomeAdminEvent.getDashboardData()),
            child: Skeletonizer(
              enabled: state.isLoading,
              // IndexedStack (bukan _widgets[_currentIndex] langsung) -
              // sebelumnya setiap pindah tab (mis. Dashboard -> Manajemen
              // User) me-unmount widget tab lama sepenuhnya, jadi
              // initState() tab yang dituju SELALU jalan ulang dari nol
              // (fetch users/vehicles dari server lagi) walau baru saja
              // dibuka sebelumnya. IndexedStack menjaga kelima widget tab
              // tetap hidup di memori sekaligus, cuma menyembunyikan yang
              // tidak aktif - jadi fetch data cuma sekali per sesi kecuali
              // ditarik-refresh manual, sama seperti pola di HomeScreen
              // (sisi User).
              child: IndexedStack(
                index: _currentIndex,
                children: _widgets,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesktopNavigation(bool extended) {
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
                tooltip: extended ? 'Ciutkan menu' : 'Perluas menu',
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
                      _buildBrandMark(),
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
              : _buildBrandMark(),
        ),
        onDestinationSelected: (value) {
          if (_currentIndex == value) return;
          setState(() => _currentIndex = value);
        },
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: Text('Dashboard'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.people_outline_rounded),
            selectedIcon: Icon(Icons.people_rounded),
            label: Text('Manajemen User'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car_rounded),
            label: Text('Kendaraan'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: Text('Laporan AI'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.account_circle_outlined),
            selectedIcon: Icon(Icons.account_circle_rounded),
            label: Text('Profil'),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandMark() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: kPrimaryColor,
        borderRadius: BorderRadius.circular(13),
        boxShadow: [
          BoxShadow(
            color: kPrimaryColor.withAlpha(36),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: const Icon(Icons.eco_rounded, color: Colors.white, size: 25),
    );
  }

  Widget _buildMobileBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      onTap: (value) => setState(() => _currentIndex = value),
      selectedItemColor: kPrimaryColor,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      selectedFontSize: 10,
      unselectedFontSize: 10,
      iconSize: 22,
      items: const [
        BottomNavigationBarItem(
            icon: Icon(Icons.grid_view), label: 'Dashboard'),
        BottomNavigationBarItem(
            icon: Icon(Icons.person_outline), label: 'User'),
        BottomNavigationBarItem(
            icon: Icon(Icons.directions_car_outlined), label: 'Kendaraan'),
        BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined), label: 'Laporan'),
        BottomNavigationBarItem(
            icon: Icon(Icons.account_circle_outlined), label: 'Profile'),
      ],
    );
  }
}
