// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/core/widgets/account_scope.dart';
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
    if (_currentIndex < _profileTab) _workTab = _currentIndex;
    context.read<HomeAdminBloc>().add(const HomeAdminEvent.getDashboardData());
  }

  static const _profileTab = 5;
  static const _settingsTab = 6;

  final _settings = GlobalKey<AdminSettingsWidgetState>();

  // Seluruh tab dipertahankan oleh IndexedStack agar data/form tidak hilang
  // saat admin berpindah menu. Lima yang pertama ada di menu bawah HP; Profil
  // dan Pengaturan dibuka dari foto akun di header.
  late final _widgets = <Widget>[
    const DashboardWidget(),
    const UsersWidget(),
    const VehiclesWidget(),
    const AdminReportWidget(),
    const SecurityAccessScreen(),
    AdminProfileWidget(onBack: _leaveAccountPage),
    AdminSettingsWidget(key: _settings, onBack: _leaveAccountPage),
  ];

  late int _currentIndex = widget.initialIndex;

  /// Tab kerja terakhir, tujuan tombol kembali di Profil dan Pengaturan.
  int _workTab = 0;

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
    if (_currentIndex < _profileTab) _workTab = _currentIndex;
  }

  /// Tombol back Android: tab hidup di satu rute (IndexedStack), jadi tanpa
  /// ini back langsung menutup aplikasi. Halaman di dalam Pengaturan ditutup
  /// lebih dulu, lalu Profil dan Pengaturan kembali ke tab asalnya, tab lain
  /// ke Dashboard; baru dari Dashboard aplikasi boleh keluar.
  void _onBackPressed() {
    if (_currentIndex == _settingsTab &&
        (_settings.currentState?.closeSubPage() ?? false)) {
      return;
    }
    if (_currentIndex >= _profileTab) {
      _leaveAccountPage();
    } else {
      _goToTab(0);
    }
  }

  void _leaveAccountPage() => _goToTab(_workTab);

  /// Pindah tab sekaligus menyinkronkan `extra` GoRouter. Tanpa itu, `extra`
  /// lama (mis. 5 dari tombol Pengaturan) tertinggal, sehingga
  /// `context.go(Routes.adminHome, extra: 5)` berikutnya dianggap tidak
  /// berubah oleh GoRouter dan tombol Pengaturan tidak bereaksi.
  void _goToTab(int index) {
    // Memilih Pengaturan selalu membuka daftarnya, juga dari halaman di
    // dalamnya.
    if (index == _settingsTab) _settings.currentState?.closeSubPage();
    setState(() {
      _currentIndex = index;
      if (index < _profileTab) _workTab = index;
    });
    context.go(Routes.adminHome, extra: index);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= AccountScope.sidebarWidth;
        final useExtendedNavigation =
            _manualRailExtended ?? (constraints.maxWidth >= 1440);
        final pageContent = _buildPageContent();

        return AccountScope(
          onProfile: () => _goToTab(_profileTab),
          onSettings: () => _goToTab(_settingsTab),
          child: PopScope(
            canPop: _currentIndex == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) _onBackPressed();
            },
            child: Scaffold(
              backgroundColor: AppPalette.of(context).ground,
              appBar: PreferredSize(preferredSize: Size.zero, child: AppBar()),
              extendBody: true,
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
              bottomNavigationBar: isDesktop
                  ? null
                  : _buildMobileBottomNavigation(),
            ),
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
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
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
          return AppTabTransition(
            index: _currentIndex,
            child: IndexedStack(
              index: _currentIndex,
              children: [
                // The scene on the dashboard rests while another tab is open.
                for (final (i, page) in _widgets.indexed)
                  TickerMode(
                    enabled: i != 0 || _currentIndex == 0,
                    child: page,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDesktopNavigation(bool extended) {
    return AppSidebar(
      destinations: adminDestinations(AppLocalizations.of(context)!),
      selectedIndex: _currentIndex,
      onSelected: _goToTab,
      extended: extended,
      onToggle: () => setState(() => _manualRailExtended = !extended),
      caption: 'Admin Console',
      accountFrom: _profileTab,
    );
  }

  Widget _buildMobileBottomNavigation() {
    return AppBottomBar(
      destinations: adminDestinations(
        AppLocalizations.of(context)!,
        short: true,
      ),
      selectedIndex: _currentIndex,
      onSelected: _goToTab,
    );
  }
}
