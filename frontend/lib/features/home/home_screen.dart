import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/dashboard_widget.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/history_widget.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Layar utama setelah pengguna berhasil masuk.
///
/// Menyediakan tab navigasi untuk Dashboard, Riwayat, dan Profil.
///
/// Di layar lebar (web/desktop, >= 1024px) tampilannya beralih ke shell
/// ala desktop yang sama dengan Admin Console (lihat HomeAdminScreen) -
/// NavigationRail di kiri, konten dipusatkan dengan lebar maksimum, dan
/// teks sedikit diperbesar lewat TextScaler - supaya tidak lagi terlihat
/// seperti tampilan HP yang cuma diregangkan di layar lebar. Di HP asli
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
  static const double _extendedRailBreakpoint = 1440;
  static const double _desktopMaxContentWidth = 1200;
  static const double _desktopTextScale = 1.15;

  late int _index = widget.initialIndex;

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
    if (value == 1) {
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

        return Scaffold(
          backgroundColor:
              isDesktop ? DashboardColors.background : null,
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
                              textScaler:
                                  const TextScaler.linear(_desktopTextScale),
                            ),
                            child: pageContent,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : pageContent,
          bottomNavigationBar: isDesktop ? null : _buildMobileBottomNav(),
        );
      },
    );
  }

  Widget _buildPageContent() {
    return IndexedStack(
      index: _index,
      children: [
        BlocProvider<DashboardBloc>(
          create: (context) => sl(),
          child: DashboardWidget(
            onHistoryTap: () => _onTabChanged(1),
          ),
        ),
        BlocProvider<HistoryBloc>.value(
          value: _historyBloc,
          // Sengaja bukan const - kalau const, instance widget-nya
          // identical() di tiap rebuild HomeScreen, jadi Flutter skip
          // build() subtree ini sama sekali dan perubahan tema (dark/
          // light) tidak pernah sampai ke sini sampai hard refresh.
          // ignore: prefer_const_constructors
          child: HistoryWidget(),
        ),
        BlocProvider<ProfileBloc>(
          create: (context) => sl(),
          child: ProfileWidget(
            onHistoryTap: () {
              _onTabChanged(1);
            },
          ),
        ),
      ],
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
                              'Pengukuran Emisi',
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
        onDestinationSelected: _onTabChanged,
        destinations: const [
          NavigationRailDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: Text('Home'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history_rounded),
            label: Text('Riwayat'),
          ),
          NavigationRailDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded),
            label: Text('Profile'),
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

  Widget _buildMobileBottomNav() {
    return BottomNavigationBar(
        currentIndex: _index,
        selectedItemColor: kPrimaryColor,
        unselectedItemColor: Colors.grey,
        onTap: _onTabChanged,
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined), label: 'Home'),
          BottomNavigationBarItem(
              icon: Icon(Icons.history_outlined), label: 'Riwayat'),
          BottomNavigationBarItem(
              icon: Icon(Icons.person_outline), label: 'Profile'),
        ]);
  }
}
