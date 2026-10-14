import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/emission_chart_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../domain/models/dashboard_dummy.dart';
import '../bloc/home_admin_state.dart';
import 'dashboard/distribution_widget.dart';
import 'dashboard/header_widget.dart';
import 'dashboard/recent_activity_widget.dart';
import 'dashboard/summary_widget.dart';
import 'dashboard/top_users_widget.dart';
import 'dashboard/total_emission_widget.dart';
import 'dashboard/visits_chart_widget.dart';

class DashboardWidget extends StatefulWidget {
  const DashboardWidget({super.key});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  final dummy = DashboardDummyData.getDummyData();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<HomeAdminBloc>().add(
              const HomeAdminEvent.getDashboardData(),
            );
      },
      child: BlocBuilder<HomeAdminBloc, HomeAdminState>(
        builder: (context, state) {
          final data = state.dashboardData ?? dummy;

          // Skeleton hanya berlaku pada dashboard. Pointer tetap diterima
          // agar daftar bisa digulir sewaktu refresh sedang berlangsung.
          return Skeletonizer(
            enabled: state.isLoading,
            ignorePointers: false,
            child: SingleChildScrollView(
              // Sama persis dengan padding luar Manajemen User/Kendaraan/
              // Laporan AI dan sisi User (28 kiri-kanan, 22 atas, 28 bawah) -
              // sebelumnya 24 rata di semua sisi, beda sendiri dari 3 menu
              // admin lainnya.
              padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const HeaderSection(),
                  const SizedBox(height: 24),
                  SummarySection(data: data),
                  const SizedBox(height: 24),
                  // Grafik kunjungan user - mandiri dari HomeAdminBloc
                  // (login_logs sungguhan, bukan data emisi), jadi taruh di
                  // luar BlocBuilder/skeleton dashboard emisi di atas.
                  const VisitsChartSection(),
                  const SizedBox(height: 24),
                  // Baris grafik: tren emisi (lebih lebar) | distribusi per
                  // gas | total emisi per gas - sejajar 3 kolom seperti
                  // mockup, bukan ditumpuk vertikal seperti sebelumnya.
                  _ThreeColumnRow(
                    first: const EmissionsChartSection(),
                    firstFlex: 2,
                    second: EmissionDistributionPieCard(data: data),
                    third: TotalEmissionsSection(data: data),
                  ),
                  const SizedBox(height: 24),
                  // Baris peringkat: top kendaraan | top user | aktivitas
                  // terbaru - sama-sama sejajar 3 kolom.
                  _ThreeColumnRow(
                    first: TopVehiclesRankCard(data: data),
                    second: TopUsersSection(data: data),
                    third: RecentActivityCard(data: data),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// 3 kartu sejajar horizontal di layar lebar (>= 1100px), ditumpuk vertikal
/// di layar sempit - dipakai dua kali (baris grafik & baris peringkat) di
/// atas supaya perilaku responsifnya konsisten satu sama lain.
class _ThreeColumnRow extends StatelessWidget {
  final Widget first;
  final Widget second;
  final Widget third;
  final int firstFlex;

  const _ThreeColumnRow({
    required this.first,
    required this.second,
    required this.third,
    this.firstFlex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 1100;

        if (isWide) {
          // stretch (bukan start) - supaya ketiga kartu SAMA TINGGINYA,
          // mengikuti kartu yang paling tinggi kontennya (biasanya grafik
          // di kolom pertama), bukan masing-masing menciut sesuai
          // kontennya sendiri seperti sebelumnya.
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: firstFlex, child: first),
                const SizedBox(width: 16),
                Expanded(child: second),
                const SizedBox(width: 16),
                Expanded(child: third),
              ],
            ),
          );
        }

        return Column(
          children: [
            first,
            const SizedBox(height: 16),
            second,
            const SizedBox(height: 16),
            third,
          ],
        );
      },
    );
  }
}
