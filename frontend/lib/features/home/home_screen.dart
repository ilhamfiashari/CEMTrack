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
class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _index = widget.initialIndex;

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
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.zero,
        child: AppBar(),
      ),
      body: IndexedStack(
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
      ),
      bottomNavigationBar: BottomNavigationBar(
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
          ]),
    );
  }
}
