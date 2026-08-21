import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';

/// Dua tile ringkas: kecepatan rata-rata dan skor eco rata-rata minggu ini
/// (vs minggu lalu, dihitung backend di ChemTrackingController::dailyRecap()
/// - sama seperti 4 kartu di WeeklyStatsGrid tepat di atasnya) - dipisah
/// dari [TravelStatsSection] (bukan bagian tab-nya) supaya tetap terlihat
/// di layar tanpa perlu buka tab "Ringkasan" dulu. "Total Jarak" dan
/// "Total Emisi" sengaja tidak diulang di sini karena sudah ada di
/// WeeklyStatsGrid.
class EcoSpeedStatTiles extends StatelessWidget {
  const EcoSpeedStatTiles({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final stats = state.recap?.weeklyStats;

        // IntrinsicHeight + stretch supaya kedua card tingginya sama
        // persis (defaultnya card kanan lebih pendek karena isinya cuma
        // satu baris, sedangkan card kiri 3 baris).
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _statTile(
                  icon: Icons.speed,
                  iconColor: const Color(0xFF3B14B7),
                  label: 'Rata-rata Kecepatan',
                  value: stats == null
                      ? '-'
                      : '${stats.avgSpeed.value.toStringAsFixed(1)} km/jam',
                  metric: stats?.avgSpeed,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ecoScoreTile(stats?.efficiencyScore),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Gaya card sengaja disamakan persis dengan `_StatCard` di
  /// [WeeklyStatsGrid] (weekly_stats_grid.dart) - badge ikon 36x36, border,
  /// padding 14, baris arrow+persentase - supaya kedua baris tile ini
  /// terlihat sebagai satu grid yang seragam, bukan dua desain berbeda
  /// yang ditumpuk.
  Widget _statTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    StatMetricEntity? metric,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(20),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(label, style: TextStyle(fontSize: 12, color: greyColor)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: textColor),
          ),
          if (metric != null) ...[
            const SizedBox(height: 4),
            _changeRow(metric),
          ],
        ],
      ),
    );
  }

  Widget _changeRow(StatMetricEntity metric) {
    return Row(
      children: [
        Icon(
          metric.isIncrease
              ? Icons.arrow_upward_rounded
              : Icons.arrow_downward_rounded,
          size: 12,
          color: metric.isIncrease ? colorDanger : colorSuccess,
        ),
        const SizedBox(width: 2),
        Expanded(
          child: Text(
            '${metric.changePct.abs().toStringAsFixed(1)}% dari minggu lalu',
            style: TextStyle(
              fontSize: 10,
              color: metric.isIncrease ? colorDanger : colorSuccess,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Label kualitatif skor efisiensi 1-5 - band yang sama dengan yang
  /// dipakai backend (efficiencyScoreFromGramPerKm di
  /// ChemTrackingController.php) supaya teksnya konsisten dengan angka.
  String _scoreLabel(double avgScore) {
    final rounded = avgScore.round();
    switch (rounded) {
      case 5:
        return 'Sangat Baik';
      case 4:
        return 'Baik';
      case 3:
        return 'Cukup';
      case 2:
        return 'Kurang';
      case 1:
        return 'Buruk';
      default:
        return 'Belum ada data';
    }
  }

  Widget _ecoScoreTile(StatMetricEntity? metric) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final avgScore = metric?.value ?? 0;
    final scoreColor = avgScore >= 4
        ? colorSuccess
        : avgScore >= 3
            ? const Color(0xFFFFA000)
            : colorDanger;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 36,
            height: 36,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: avgScore / 5,
                  strokeWidth: 3,
                  backgroundColor:
                      isDark ? Colors.white24 : Colors.grey.shade300,
                  valueColor: AlwaysStoppedAnimation(scoreColor),
                ),
                Text(
                  avgScore.toStringAsFixed(1),
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: textColor),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text('Skor Eco Rata-rata',
              style: TextStyle(fontSize: 12, color: greyColor)),
          const SizedBox(height: 2),
          Text(
            _scoreLabel(avgScore),
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: scoreColor),
          ),
          if (metric != null) ...[
            const SizedBox(height: 4),
            _changeRow(metric),
          ],
        ],
      ),
    );
  }
}
