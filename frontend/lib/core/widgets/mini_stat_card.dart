import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Kartu statistik kecil (ikon + label + angka [+ satuan] [+ catatan])
/// dipakai SATU-SATUNYA implementasi untuk seluruh grid "4 kartu ringkasan
/// di atas" - sebelumnya Riwayat, Kendaraan Saya, Statistik, Pengukuran
/// Emisi, Profil, dan Pengaturan masing-masing punya salinan sendiri (nyaris
/// identik tapi ukuran ikon/font/padding-nya sedikit beda-beda), yang bikin
/// tampilannya kelihatan tidak seragam padahal maksudnya sama.
///
/// Semua teks (label, nilai, subjudul, label tren) BOLEH membungkus ke baris
/// berikutnya - tidak pernah dipotong dengan "..." karena teks Indonesia/
/// Inggris yang panjang (mis. "Diperbarui Otomatis", "Total Emission
/// Estimate") tidak boleh menjadi tidak terbaca di kolom sempit. Supaya
/// kartu yang membungkus tidak membuat barisnya berantakan, [StatCardGrid]
/// menyamakan tinggi semua kartu dalam satu baris.
class MiniStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String unit;
  final Color? valueColor;
  final String? subtitle;

  /// Persentase perubahan dibanding periode sebelumnya (mis. minggu lalu) -
  /// kalau diisi, sebaris indikator panah naik/turun + persen + [trendLabel]
  /// dirender di bawah value/subtitle. `null` (default) berarti tidak ada
  /// indikator tren sama sekali.
  final double? trendChangePct;

  /// Alternatif [trendChangePct] untuk tren yang BUKAN persentase (mis.
  /// "+2 user baru", "-7.9 km") - dipakai kartu ringkasan admin yang
  /// datanya selisih mentah (backend menandai `is_direct_diff: true`),
  /// bukan persen. Kalau diisi, MENGGANTIKAN [trendChangePct] sepenuhnya
  /// (arah panah & warna dihitung dari tanda nilai ini, bukan dari
  /// trendChangePct); [trendFormatChange] menentukan bagaimana angkanya
  /// dituliskan (default: dibulatkan 1 desimal apa adanya, tanpa "%").
  final num? trendChangeValue;
  final String Function(num change)? trendFormatChange;

  /// Apakah kenaikan angka ini artinya "baik" (hijau) - dipakai untuk
  /// menentukan warna indikator tren. Contoh: naik itu baik untuk "Total
  /// Perjalanan" (goodWhenUp: true), tapi TURUN yang baik untuk "Total
  /// Emisi" (goodWhenUp: false, supaya turun tetap tampil hijau, bukan
  /// merah). Diabaikan kalau [trendChangePct] null.
  final bool trendGoodWhenUp;

  final String trendLabel;

  const MiniStatCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.unit = '',
    this.valueColor,
    this.subtitle,
    this.trendChangePct,
    this.trendChangeValue,
    this.trendFormatChange,
    this.trendGoodWhenUp = true,
    // Sengaja TIDAK diberi default berbahasa Indonesia - pemanggil yang
    // menyetel trendChangePct/trendChangeValue WAJIB mengirim trendLabel
    // dari AppLocalizations sendiri supaya ikut berubah sesuai locale (lihat
    // insiden sebelumnya: kartu overview User & beberapa kartu admin
    // menampilkan "dari minggu lalu"/label mentah backend walau locale
    // sudah Inggris).
    this.trendLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: DashboardColors.border),
        boxShadow: isDark
            ? null
            : const [
                BoxShadow(
                    color: Color(0x0A0F172A),
                    blurRadius: 18,
                    offset: Offset(0, 5)),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: iconColor.withAlpha(22),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: iconColor, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: DashboardColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: valueColor ?? DashboardColors.textPrimary,
                        ),
                      ),
                      if (unit.isNotEmpty)
                        TextSpan(
                          text: ' $unit',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: DashboardColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 14,
                      color: DashboardColors.textSecondary,
                    ),
                  ),
                ],
                if (trendChangeValue != null) ...[
                  const SizedBox(height: 5),
                  _TrendRow(
                    changeSign: trendChangeValue!,
                    displayText: trendFormatChange?.call(trendChangeValue!) ??
                        trendChangeValue!.toStringAsFixed(1),
                    goodWhenUp: trendGoodWhenUp,
                    label: trendLabel,
                  ),
                ] else if (trendChangePct != null) ...[
                  const SizedBox(height: 5),
                  _TrendRow(
                    changeSign: trendChangePct!,
                    displayText: '${trendChangePct!.abs().toStringAsFixed(1)}%',
                    goodWhenUp: trendGoodWhenUp,
                    label: trendLabel,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Baris indikator tren (panah naik/turun + persen + label) di bawah value
/// kartu - satu-satunya implementasi dipakai [MiniStatCard], supaya logika
/// warnanya (kapan hijau/merah tergantung [goodWhenUp]) konsisten di semua
/// kartu yang memakainya, tidak ada salinan sendiri-sendiri per menu.
class _TrendRow extends StatelessWidget {
  /// Cuma tandanya (positif/negatif/nol) yang dipakai, untuk menentukan
  /// arah panah & warna - teks yang benar-benar ditampilkan datang dari
  /// [displayText] (bisa "12.3%" atau "+2", tergantung pemanggil).
  final num changeSign;
  final String displayText;
  final bool goodWhenUp;
  final String label;

  const _TrendRow({
    required this.changeSign,
    required this.displayText,
    required this.goodWhenUp,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final up = changeSign >= 0;
    final positive = up == goodWhenUp;
    final color = positive ? colorSuccess : colorDanger;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(
            up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
            color: color,
            size: 15,
          ),
        ),
        const SizedBox(width: 2),
        Text(
          '$displayText ',
          style: TextStyle(
              color: color, fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        Expanded(
          child: Text(
            label,
            style:
                TextStyle(color: DashboardColors.textSecondary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

/// Grid kartu statistik: 4 kolom di layar lebar, turun ke 2 lalu 1 kolom di
/// layar sempit. Setiap baris memakai tinggi kartu TERTINGGI di baris itu
/// (IntrinsicHeight), jadi kartu yang teksnya membungkus tidak membuat
/// tetangganya terlihat lebih pendek. Dipakai bersama oleh [MiniStatCardGrid]
/// dan kartu ringkasan Laporan AI supaya perilaku reflow-nya identik.
class StatCardGrid extends StatelessWidget {
  final List<Widget> children;
  final double gap;

  const StatCardGrid({super.key, required this.children, this.gap = 14});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columns) {
          if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < columns; i++) ...[
                    if (i > 0) SizedBox(width: gap),
                    Expanded(
                      child: start + i < children.length
                          ? children[start + i]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

/// Grid kartu [MiniStatCard] - lihat [StatCardGrid].
class MiniStatCardGrid extends StatelessWidget {
  final List<MiniStatCard> cards;

  const MiniStatCardGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) => StatCardGrid(children: cards);
}
