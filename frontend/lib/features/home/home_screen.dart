import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/dashboard_widget.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/history_widget.dart';
import 'package:smart_emission_tracker/features/home/overview/presentation/user_overview_widget.dart';
import 'package:smart_emission_tracker/features/home/vehicles/presentation/desktop_vehicles_dashboard.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/home/statistics/presentation/desktop_statistics_dashboard.dart';
import 'package:smart_emission_tracker/features/settings/presentation/settings_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Layar utama setelah pengguna berhasil masuk.
///
/// Menyediakan tab navigasi untuk Beranda, Pengukuran Emisi, Riwayat, dan
/// Profil.
///
/// Di layar lebar (web/desktop, >= 1024px) tampilannya beralih ke shell
/// ala desktop yang sama dengan Admin Console (lihat HomeAdminScreen) -
/// NavigationRail di kiri dan konten dipusatkan dengan lebar maksimum supaya
/// tidak lagi terlihat seperti tampilan HP yang cuma diregangkan di layar
/// lebar. Di HP asli
/// (APK/iOS) atau jendela browser sempit, tampilannya TETAP seperti
/// sebelumnya (bottom nav, tanpa scaling tambahan) - constraint lebar dari
/// LayoutBuilder ini yang membedakan keduanya, bukan platform.
class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _desktopBreakpoint = 1024;
  // Gunakan sidebar panjang mulai lebar laptop/desktop umum. Sebelumnya 1440
  // membuat Beranda dan Pengukuran dapat memakai bentuk rail berbeda ketika
  // lebar browser berubah sedikit, sehingga area konten kanan tampak tidak
  // konsisten walau keduanya berada dalam HomeScreen yang sama.
  static const double _extendedRailBreakpoint = 1200;
  static const double _desktopMaxContentWidth = 1760;

  late int _index = widget.initialIndex;

  // GlobalKey stabil untuk subtree IndexedStack (lihat _buildPageContent) -
  // tanpa ini, begitu lebar layar melewati _desktopBreakpoint, widget yang
  // membungkus IndexedStack berubah TIPE (Row saat desktop vs IndexedStack
  // polos saat mobile) di slot Scaffold.body yang sama. Flutter tidak bisa
  // mencocokkan Row dengan IndexedStack (Widget.canUpdate gagal), jadi
  // seluruh subtree lama di-unmount dan dibuat ulang dari nol - termasuk
  // semua State tab di dalamnya (mis. _DashboardWidgetState/
  // _UserOverviewWidgetState beserta MapController, posisi GPS yang sudah
  // didapat, dan stream/timer trackingnya). Efeknya: begitu jendela di-
  // resize melewati breakpoint ini, GPS yang tadinya sudah aktif terlihat
  // "hilang"/tidak terdeteksi lagi karena widget-nya benar-benar dibuat
  // ulang dan mulai meminta lokasi dari awal. GlobalKey di sini membuat
  // Flutter mengenali subtree yang sama lewat key-nya dan MEMINDAHKAN
  // elemen tersebut alih-alih membongkarnya, walau leluhurnya berubah
  // bentuk (Row->Expanded->Align->... vs langsung).
  final GlobalKey _pageContentKey = GlobalKey();

  /// Override manual dari tombol ciutkan/perluas menu di sidebar - null
  /// berarti ikuti breakpoint lebar layar otomatis ([_extendedRailBreakpoint]
  /// ke atas), non-null berarti pengguna sudah menekan tombolnya sendiri
  /// dan pilihannya menang atas lebar layar berapa pun (sampai jendela
  /// diresize ulang memicu rebuild - lihat _buildDesktopNavigation).
  bool? _manualRailExtended;

  // Dipindah jadi field (bukan dibuat inline lewat BlocProvider) supaya bisa
  // diakses dari sini untuk memicu refresh setiap tab Riwayat dibuka - tab
  // ini tetap hidup selamanya di IndexedStack (state UI dipertahankan saat
  // pindah tab), jadi initState HistoryWidget cuma jalan sekali dan tidak
  // pernah tahu ada data baru (mis. selesai pengukuran emisi).
  late final HistoryBloc _historyBloc = sl();

  void _onTabChanged(int value) {
    _index = value;
    if (value == 0 || value == 2 || value == 3 || value == 4 || value == 5) {
      _historyBloc.add(const HistoryEvent.fetchRecap());
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // context.go(Routes.home, extra: index) dari layar lain (mis. bottom
    // nav di Ubah Password / Bantuan & FAQ) menuju path yang sama membuat
    // GoRouter/Navigator memakai ulang State ini (bukan bikin baru), jadi
    // `late _index` di atas tidak ke-reset. Sinkronkan TANPA syarat (bukan
    // hanya saat initialIndex berubah nilai) - karena bottom nav internal
    // widget ini juga bisa mengubah _index langsung tanpa lewat GoRouter,
    // sehingga initialIndex baru bisa saja kebetulan sama nilainya dengan
    // yang lama padahal _index sudah menyimpang gara-gara tap tab internal.
    _onTabChanged(widget.initialIndex);
  }

  /// Tombol back Android: semua tab hidup di satu rute (IndexedStack), jadi
  /// tanpa ini back langsung menutup aplikasi. Pengaturan kembali ke Profil,
  /// tab lain kembali ke Beranda; baru dari Beranda aplikasi boleh keluar.
  void _onBackPressed() {
    _onTabChanged(_index == 6 ? 5 : 0);
  }

  @override
  void dispose() {
    _historyBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;
        final useExtendedRail = _manualRailExtended ??
            (constraints.maxWidth >= _extendedRailBreakpoint);
        final pageContent = _buildPageContent();

        return PopScope(
          canPop: _index == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBackPressed();
          },
          child: Scaffold(
            backgroundColor: isDesktop ? DashboardColors.background : null,
            appBar: PreferredSize(
              preferredSize: Size.zero,
              child: AppBar(),
            ),
            body: isDesktop
                ? Row(
                    children: [
                      _buildDesktopNavigation(useExtendedRail),
                      Expanded(
                        child: Align(
                          alignment: Alignment.topCenter,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: _desktopMaxContentWidth,
                            ),
                            child: MediaQuery(
                              data: MediaQuery.of(context).copyWith(
                                textScaler: TextScaler.noScaling,
                              ),
                              child: pageContent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : pageContent,
            // Bottom nav cuma punya 6 item (index 0-5) - Pengaturan (index 6)
            // sengaja tidak dapat slot supaya ikon tidak padat di layar
            // sempit (lihat SettingsWidget.onBack untuk cara kembali).
            bottomNavigationBar:
                (isDesktop || _index > 5) ? null : _buildMobileBottomNav(),
          ),
        );
      },
    );
  }

  Widget _buildPageContent() {
    return KeyedSubtree(
      key: _pageContentKey,
      child: IndexedStack(
        index: _index,
        children: [
          BlocProvider<HistoryBloc>.value(
            value: _historyBloc,
            child: UserOverviewWidget(
              onStartMeasurement: () => _onTabChanged(1),
              onHistoryTap: () => _onTabChanged(2),
              onProfileTap: () => _onTabChanged(5),
              onVehiclesTap: () => _onTabChanged(4),
            ),
          ),
          BlocProvider<DashboardBloc>(
            create: (context) => sl(),
            child: DashboardWidget(
              onHistoryTap: () => _onTabChanged(2),
              onProfileTap: () => _onTabChanged(5),
              onVehiclesTap: () => _onTabChanged(4),
            ),
          ),
          BlocProvider<HistoryBloc>.value(
            value: _historyBloc,
            // Sengaja bukan const - kalau const, instance widget-nya
            // identical() di tiap rebuild HomeScreen, jadi Flutter skip
            // build() subtree ini sama sekali dan perubahan tema (dark/
            // light) tidak pernah sampai ke sini sampai hard refresh.
            // ignore: prefer_const_constructors
            child: HistoryWidget(
              onProfileTap: () => _onTabChanged(5),
              onVehiclesTap: () => _onTabChanged(4),
            ),
          ),
          BlocProvider<HistoryBloc>.value(
            value: _historyBloc,
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) => DesktopStatisticsDashboard(
                recap: state.recap,
                onProfileTap: () => _onTabChanged(5),
                onHistoryTap: () => _onTabChanged(2),
                onVehiclesTap: () => _onTabChanged(4),
              ),
            ),
          ),
          BlocProvider<HistoryBloc>.value(
            value: _historyBloc,
            child: BlocBuilder<HistoryBloc, HistoryState>(
              builder: (context, state) => DesktopVehiclesDashboard(
                vehicles: state.recap?.vehicles ?? const [],
                totalEmissionGram:
                    state.recap?.weeklyStats?.totalEmission.value ?? 0,
                onRefresh: () =>
                    _historyBloc.add(const HistoryEvent.fetchRecap()),
                onProfileTap: () => _onTabChanged(5),
                onHistoryTap: () => _onTabChanged(2),
              ),
            ),
          ),
          BlocProvider<ProfileBloc>(
            create: (context) => sl(),
            child: BlocProvider<HistoryBloc>.value(
              value: _historyBloc,
              child: BlocBuilder<HistoryBloc, HistoryState>(
                builder: (context, state) => ProfileWidget(
                  recap: state.recap,
                  onHistoryTap: () {
                    _onTabChanged(2);
                  },
                  onVehiclesTap: () => _onTabChanged(4),
                  onSettingsTap: () => _onTabChanged(6),
                ),
              ),
            ),
          ),
          SettingsWidget(
            onBack: () => _onTabChanged(5),
            onHistoryTap: () => _onTabChanged(2),
            onProfileTap: () => _onTabChanged(5),
            onVehiclesTap: () => _onTabChanged(4),
          ),
        ],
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
        minWidth: 80,
        minExtendedWidth: 248,
        backgroundColor: DashboardColors.cardBackground,
        selectedIndex: _index,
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
                              AppLocalizations.of(context)!.navPengukuranEmisi,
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
        onDestinationSelected: _onTabChanged,
        destinations: [
          NavigationRailDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: Text(AppLocalizations.of(context)!.navBeranda),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.eco_outlined),
            selectedIcon: const Icon(Icons.eco_rounded),
            label: Text(AppLocalizations.of(context)!.navPengukuranEmisi),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.history_outlined),
            selectedIcon: const Icon(Icons.history_rounded),
            label: Text(AppLocalizations.of(context)!.navRiwayatPerjalanan),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.bar_chart_outlined),
            selectedIcon: const Icon(Icons.bar_chart_rounded),
            label: Text(AppLocalizations.of(context)!.navStatistik),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.directions_car_outlined),
            selectedIcon: const Icon(Icons.directions_car_filled_rounded),
            label: Text(AppLocalizations.of(context)!.navKendaraanSaya),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.person_outline),
            selectedIcon: const Icon(Icons.person_rounded),
            label: Text(AppLocalizations.of(context)!.navProfile),
          ),
          NavigationRailDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: Text(AppLocalizations.of(context)!.navPengaturan),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBottomNav() {
    final l10n = AppLocalizations.of(context)!;
    return BottomNavigationBar(
        currentIndex: _index,
        type: BottomNavigationBarType.fixed,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onTabChanged,
        items: [
          BottomNavigationBarItem(
              icon: const Icon(Icons.home_outlined),
              label: l10n.navBerandaShort),
          BottomNavigationBarItem(
              icon: const Icon(Icons.eco_outlined), label: l10n.navUkurEmisi),
          BottomNavigationBarItem(
              icon: const Icon(Icons.history_outlined),
              label: l10n.navRiwayatShort),
          BottomNavigationBarItem(
              icon: const Icon(Icons.bar_chart_outlined),
              label: l10n.navStatistikShort),
          BottomNavigationBarItem(
              icon: const Icon(Icons.directions_car_outlined),
              label: l10n.navKendaraanShort),
          BottomNavigationBarItem(
              icon: const Icon(Icons.person_outline),
              label: l10n.navProfileShort),
        ]);
  }
}
