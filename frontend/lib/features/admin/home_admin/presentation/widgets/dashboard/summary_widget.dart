import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import '../../bloc/home_admin_bloc.dart';
import '../../bloc/home_admin_state.dart';
import '../../dashboard_colors.dart';
import 'summary_card_widget.dart';

class SummarySection extends StatelessWidget {
  final AdminDashboardResponse data;

  const SummarySection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeAdminBloc, HomeAdminState>(
      builder: (context, state) {
        final data = state.dashboardData ?? this.data;
        final trends = data.summaryTrends;

        return LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;
            final crossAxisCount = isMobile ? 2 : 4;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // Tinggi kartu dipatok tetap (bukan childAspectRatio, yang
                  // tingginya ikut menyusut mengikuti lebar layar) supaya
                  // judul dua baris seperti "Rata-rata Eco Score" tetap
                  // punya cukup ruang di layar HP sungguhan yang sempit -
                  // sebelumnya teks trennya meluber sampai keluar kotak
                  // kartu karena tingginya kurang di lebar layar sekecil itu.
                  // Dinaikkan ke 196 (dari 168) supaya kartu terburuk
                  // tetap muat: "Rata-rata Eco Score" judulnya makan 2
                  // baris, dan baris trennya sekarang juga boleh 2 baris
                  // (bukan dipotong elipsis). Diukur lewat widget test -
                  // 184 masih kurang 5px untuk kombinasi itu.
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 196,
                  ),
                  children: [
                    SummaryCardWidget(
                      title: 'Total User',
                      value: (data.summaryCards['total_user'] ?? 0)
                          .toInt()
                          .toString(),
                      iconData: Icons.people_alt_outlined,
                      iconColor: DashboardColors.iconBlue,
                      trend: trends['total_user'],
                      formatChange: (c) => '+${c.toInt()}',
                    ),
                    SummaryCardWidget(
                      title: 'Total Perjalanan',
                      value: (data.summaryCards['total_trips'] ?? 0)
                          .toInt()
                          .toString(),
                      iconData: Icons.directions_car_filled_outlined,
                      iconColor: DashboardColors.iconPurple,
                      trend: trends['total_trips'],
                      formatChange: (c) =>
                          '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toInt()}',
                    ),
                    SummaryCardWidget(
                      title: 'Total Jarak',
                      value:
                          '${(data.summaryCards['total_distance_km'] ?? 0).toStringAsFixed(1)} km',
                      iconData: Icons.route_outlined,
                      iconColor: DashboardColors.iconOrange,
                      trend: trends['total_distance_km'],
                      formatChange: (c) =>
                          '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toStringAsFixed(1)} km',
                    ),
                    SummaryCardWidget(
                      title: 'Total Kendaraan',
                      value: (data.summaryCards['total_vehicle'] ?? 0)
                          .toInt()
                          .toString(),
                      iconData: Icons.directions_car_filled_outlined,
                      iconColor: DashboardColors.iconPurple,
                      trend: trends['total_vehicle'],
                      formatChange: (c) => '+${c.toInt()}',
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Ringkasan Emisi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: DashboardColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  // Tinggi kartu dipatok tetap (bukan childAspectRatio, yang
                  // tingginya ikut menyusut mengikuti lebar layar) supaya
                  // judul dua baris seperti "Rata-rata Eco Score" tetap
                  // punya cukup ruang di layar HP sungguhan yang sempit -
                  // sebelumnya teks trennya meluber sampai keluar kotak
                  // kartu karena tingginya kurang di lebar layar sekecil itu.
                  // Dinaikkan ke 196 (dari 168) supaya kartu terburuk
                  // tetap muat: "Rata-rata Eco Score" judulnya makan 2
                  // baris, dan baris trennya sekarang juga boleh 2 baris
                  // (bukan dipotong elipsis). Diukur lewat widget test -
                  // 184 masih kurang 5px untuk kombinasi itu.
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    mainAxisExtent: 196,
                  ),
                  children: [
                    SummaryCardWidget(
                      title: 'CO₂',
                      value:
                          '${(data.summaryCards['avg_co2_kg'] ?? 0).toStringAsFixed(2)} kg',
                      iconData: Icons.cloud_outlined,
                      iconColor: DashboardColors.co2Green,
                      iconCircle: true,
                      trend: trends['avg_co2_kg'],
                      favorableWhenUp: false,
                    ),
                    SummaryCardWidget(
                      title: 'CH₄',
                      value:
                          '${(data.summaryCards['avg_ch4_kg'] ?? 0).toStringAsFixed(2)} kg',
                      iconData: Icons.local_fire_department_outlined,
                      iconColor: DashboardColors.ch4Blue,
                      iconCircle: true,
                      trend: trends['avg_ch4_kg'],
                      favorableWhenUp: false,
                    ),
                    SummaryCardWidget(
                      title: 'N₂O',
                      value:
                          '${(data.summaryCards['avg_n2o_kg'] ?? 0).toStringAsFixed(2)} kg',
                      iconData: Icons.blur_circular_outlined,
                      iconColor: DashboardColors.n2oPurple,
                      iconCircle: true,
                      trend: trends['avg_n2o_kg'],
                      favorableWhenUp: false,
                    ),
                    SummaryCardWidget(
                      title: 'Rata-rata Eco Score',
                      value:
                          '${(data.summaryCards['avg_eco_score_pct'] ?? 0).toStringAsFixed(0)}%',
                      iconData: Icons.eco_outlined,
                      iconColor: DashboardColors.co2Green,
                      iconCircle: true,
                      trend: trends['avg_eco_score_pct'],
                      formatChange: (c) =>
                          '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toStringAsFixed(0)}%',
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}
