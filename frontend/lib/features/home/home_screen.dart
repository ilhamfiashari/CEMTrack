import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:smart_emission_tracker/core/widgets/account_scope.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/auto_drive_controller.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/dashboard_widget.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/history_widget.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/saved_trip_highlight.dart';
import 'package:smart_emission_tracker/features/home/overview/presentation/user_overview_widget.dart';
import 'package:smart_emission_tracker/features/home/vehicles/presentation/desktop_vehicles_dashboard.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/home/statistics/presentation/desktop_statistics_dashboard.dart';
import 'package:smart_emission_tracker/features/settings/presentation/settings_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Layar utama setelah pengguna berhasil masuk.
///
/// Menu bawah HP berisi lima tab kerja; Profil dan Pengaturan dibuka dari foto
/// akun di header. Sidebar desktop memuat semuanya.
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

  /// Penanda navigasi yang membuka layar ini. Nilainya berganti di setiap
  /// `context.go`, tetapi tetap sama saat rute hanya dibangun ulang (ganti
  /// tema atau bahasa).
  final Object? visit;

  const HomeScreen({super.key, this.initialIndex = 0, this.visit});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const double _desktopBreakpoint = AccountScope.sidebarWidth;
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

  /// Perjalanan yang baru tersimpan, ditunjuk selama Riwayat masih terbuka.
  SavedTrip? _savedTrip;

  bool _measuring = false;

  void _onTripSaved(int? tripId) {
    _savedTrip = SavedTrip(tripId);
    _onTabChanged(2);
  }

  static const _profileTab = 5;
  static const _settingsTab = 6;

  final _settings = GlobalKey<SettingsWidgetState>();

  /// Tab kerja terakhir, tujuan tombol kembali di Profil dan Pengaturan.
  int _workTab = 0;

  void _leaveAccountPage() => _onTabChanged(_workTab);

  void _onTabChanged(int value) {
    // Memilih Pengaturan selalu membuka daftarnya, juga dari halaman di
    // dalamnya.
    if (value == _settingsTab) _settings.currentState?.closeSubPage();
    _index = value;
    if (value < _profileTab) _workTab = value;
    if (value != 2) _savedTrip = null;
    if (value == 0 || value == 2 || value == 3 || value == 4 || value == 5) {
      _historyBloc.add(const HistoryEvent.fetchRecap());
    }
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    if (_index < _profileTab) _workTab = _index;
  }

  @override
  void didUpdateWidget(covariant HomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Ganti tema atau bahasa membangun ulang rute tanpa berpindah halaman:
    // tab yang sedang dibuka harus tetap.
    if (identical(widget.visit, oldWidget.visit) &&
        widget.initialIndex == oldWidget.initialIndex) {
      return;
    }
    // context.go(Routes.home, extra: index) dari layar lain (mis. bottom
    // nav di Ubah Password / Bantuan & FAQ) menuju path yang sama membuat
    // GoRouter/Navigator memakai ulang State ini (bukan bikin baru), jadi
    // `late _index` di atas tidak ke-reset. Sinkronkan di SETIAP navigasi
    // (bukan hanya saat initialIndex berubah nilai) - karena bottom nav internal
    // widget ini juga bisa mengubah _index langsung tanpa lewat GoRouter,
    // sehingga initialIndex baru bisa saja kebetulan sama nilainya dengan
    // yang lama padahal _index sudah menyimpang gara-gara tap tab internal.
    _onTabChanged(widget.initialIndex);
  }

  /// Tombol back Android: semua tab hidup di satu rute (IndexedStack), jadi
  /// tanpa ini back langsung menutup aplikasi. Halaman di dalam Pengaturan
  /// ditutup lebih dulu, lalu Profil dan Pengaturan kembali ke tab asalnya,
  /// tab lain ke Beranda; baru dari Beranda aplikasi boleh keluar.
  ///
  /// Selama siaga atau mengukur, aplikasi disembunyikan dan bukan ditutup:
  /// menutupnya menghentikan GPS.
  void _onBackPressed() {
    if (_index == 0) {
      FlutterForegroundTask.minimizeApp();
      return;
    }
    if (_index == _settingsTab &&
        (_settings.currentState?.closeSubPage() ?? false)) {
      return;
    }
    _index >= _profileTab ? _leaveAccountPage() : _onTabChanged(0);
  }

  @override
  void dispose() {
    _historyBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auto = AutoDriveController.instance;
    return auto == null
        ? _buildShell(working: false)
        : ListenableBuilder(
            listenable: auto,
            builder: (context, _) =>
                _buildShell(working: auto.phase != AutoDrivePhase.off),
          );
  }

  Widget _buildShell({required bool working}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= _desktopBreakpoint;
        final useExtendedRail =
            _manualRailExtended ??
            (constraints.maxWidth >= _extendedRailBreakpoint);
        final pageContent = _buildPageContent();

        return AccountScope(
          onProfile: () => _onTabChanged(_profileTab),
          onSettings: () => _onTabChanged(_settingsTab),
          child: PopScope(
            canPop: _index == 0 && !working,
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
                        _buildDesktopNavigation(useExtendedRail),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: _desktopMaxContentWidth,
                              ),
                              child: MediaQuery(
                                data: MediaQuery.of(
                                  context,
                                ).copyWith(textScaler: TextScaler.noScaling),
                                child: pageContent,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : pageContent,
              // Halaman lewat di bawah dok; pagePadding memberi ruang di ujungnya.
              bottomNavigationBar: isDesktop ? null : _buildMobileBottomNav(),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPageContent() {
    return KeyedSubtree(
      key: _pageContentKey,
      child: AppTabTransition(
        index: _index,
        child: IndexedStack(
          index: _index,
          children: [
            BlocProvider<HistoryBloc>.value(
              value: _historyBloc,
              // Pemandangan di beranda beristirahat selama tab lain terbuka.
              child: TickerMode(
                enabled: _index == 0,
                child: UserOverviewWidget(
                  onStartMeasurement: () => _onTabChanged(1),
                  onHistoryTap: () => _onTabChanged(2),
                ),
              ),
            ),
            BlocProvider<DashboardBloc>(
              create: (context) => sl(),
              child: DashboardWidget(
                onTripSaved: _onTripSaved,
                onMeasuringChanged: (measuring) =>
                    setState(() => _measuring = measuring),
                onAutoStarted: () => _onTabChanged(1),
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
                savedTrip: _savedTrip,
                onSavedTripDismissed: () => setState(() => _savedTrip = null),
              ),
            ),
            BlocProvider<HistoryBloc>.value(
              value: _historyBloc,
              child: BlocBuilder<HistoryBloc, HistoryState>(
                builder: (context, state) =>
                    DesktopStatisticsDashboard(recap: state.recap),
              ),
            ),
            BlocProvider<HistoryBloc>.value(
              value: _historyBloc,
              child: BlocBuilder<HistoryBloc, HistoryState>(
                builder: (context, state) => DesktopVehiclesDashboard(
                  vehicles: state.recap?.vehicles ?? const [],
                  failed:
                      state.recap == null &&
                      !state.isLoading &&
                      state.errorMessage != null,
                  totalEmissionGram:
                      state.recap?.weeklyStats?.totalEmission.value ?? 0,
                  onRefresh: () =>
                      _historyBloc.add(const HistoryEvent.fetchRecap()),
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
                    onBack: _leaveAccountPage,
                  ),
                ),
              ),
            ),
            SettingsWidget(key: _settings, onBack: _leaveAccountPage),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktopNavigation(bool extended) {
    final l10n = AppLocalizations.of(context)!;
    return AppSidebar(
      destinations: userDestinations(l10n),
      selectedIndex: _index,
      onSelected: _onTabChanged,
      extended: extended,
      onToggle: () => setState(() => _manualRailExtended = !extended),
      caption: l10n.navPengukuranEmisi,
      accountFrom: _profileTab,
    );
  }

  Widget _buildMobileBottomNav() {
    return UserBottomBar(tab: _index, onTab: _onTabChanged, live: _measuring);
  }
}
