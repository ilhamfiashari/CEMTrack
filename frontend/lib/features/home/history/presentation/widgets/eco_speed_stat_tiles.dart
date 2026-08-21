import '../../../../../imports.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';

/// Dua tile ringkas: kecepatan rata-rata dan skor eco rata-rata - dipisah
/// dari [TravelStatsSection] (bukan bagian tab-nya) supaya tetap terlihat
/// di layar tanpa perlu buka tab "Ringkasan" dulu. "Total Jarak" dan
/// "Total Emisi" sengaja tidak diulang di sini karena sudah ada di grid
/// ringkasan (WeeklyStatsGrid) tepat di atasnya.
class EcoSpeedStatTiles extends StatelessWidget {
  const EcoSpeedStatTiles({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        final trends = state.trends;

        // Belum ada di weekly_stats (yang sudah dihitung sekali oleh
        // backend untuk minggu berjalan) - dihitung di sini secara
        // sederhana dari seluruh titik data trend yang sedang ditampilkan
        // (mengikuti filter periode aktif di TravelStatsSection), bukan
        // cuma minggu ini. Ini pendekatan aproksimasi (rata-rata polos
        // antar titik data), bukan rata-rata berbobot jarak/waktu tempuh.
        final speedValues = (trends?.avgSpeed ?? [])
            .expand((item) => item.breakdown)
            .map((b) => b.value)
            .where((v) => v > 0)
            .toList();
        final avgSpeed = speedValues.isEmpty
            ? 0.0
            : speedValues.reduce((a, b) => a + b) / speedValues.length;

        final scoreValues = (trends?.efficiencyScore ?? [])
            .expand((item) => item.breakdown)
            .map((b) => b.value)
            .where((v) => v > 0)
            .toList();
        final avgScore = scoreValues.isEmpty
            ? 0.0
            : scoreValues.reduce((a, b) => a + b) / scoreValues.length;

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
                  value: '${avgSpeed.toStringAsFixed(1)} km/jam',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _ecoScoreTile(avgScore)),
            ],
          ),
        );
      },
    );
  }

  /// Gaya card sengaja disamakan persis dengan `_StatCard` di
  /// [WeeklyStatsGrid] (weekly_stats_grid.dart) - badge ikon 36x36, border,
  /// padding 14 - supaya kedua baris tile ini terlihat sebagai satu grid
  /// yang seragam, bukan dua desain berbeda yang ditumpuk.
  Widget _statTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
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
        ],
      ),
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

  Widget _ecoScoreTile(double avgScore) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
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
      child: Row(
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
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Skor Eco Rata-rata',
                    style: TextStyle(fontSize: 11, color: greyColor)),
                const SizedBox(height: 2),
                Text(
                  _scoreLabel(avgScore),
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: scoreColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
