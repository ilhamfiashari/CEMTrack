import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Kartu statistik kecil (ikon + label + angka [+ satuan] [+ catatan])
/// dipakai SATU-SATUNYA implementasi untuk seluruh grid "4 kartu ringkasan
/// di atas" - sebelumnya Riwayat, Kendaraan Saya, Statistik, Pengukuran
/// Emisi, Profil, dan Pengaturan masing-masing punya salinan sendiri (nyaris
/// identik tapi ukuran ikon/font/padding-nya sedikit beda-beda), yang bikin
/// tampilannya kelihatan tidak seragam padahal maksudnya sama.
///
/// Tanpa `maxLines`/`overflow: ellipsis` di mana pun - teks yang kepanjangan
/// (label kartu, satuan custom, dsb.) melebar ke baris berikutnya, bukan
/// terpotong "...".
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
    this.trendGoodWhenUp = true,
    this.trendLabel = 'dari minggu lalu',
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
                if (trendChangePct != null) ...[
                  const SizedBox(height: 5),
                  _TrendRow(
                    changePct: trendChangePct!,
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
  final double changePct;
  final bool goodWhenUp;
  final String label;

  const _TrendRow({
    required this.changePct,
    required this.goodWhenUp,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final up = changePct >= 0;
    final positive = up == goodWhenUp;
    final color = positive ? colorSuccess : colorDanger;

    return Row(
      children: [
        Icon(
          up ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
          color: color,
          size: 15,
        ),
        const SizedBox(width: 2),
        Text(
          '${changePct.abs().toStringAsFixed(1)}% ',
          style: TextStyle(
              color: color, fontSize: 12.5, fontWeight: FontWeight.w700),
        ),
        Expanded(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
                color: DashboardColors.textSecondary, fontSize: 11.5),
          ),
        ),
      ],
    );
  }
}

/// Susunan Wrap+LayoutBuilder yang sama untuk grid kartu [MiniStatCard] -
/// 4 kolom di layar lebar, turun ke 2 lalu 1 kolom di layar sempit, dipakai
/// bersama supaya perilaku reflow-nya identik di semua menu (sebelumnya ada
/// yang pakai Row+Expanded kaku tanpa reflow sama sekali).
class MiniStatCardGrid extends StatelessWidget {
  final List<MiniStatCard> cards;

  const MiniStatCardGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 4
            : constraints.maxWidth >= 560
                ? 2
                : 1;
        const gap = 14.0;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final card in cards) SizedBox(width: itemWidth, child: card),
          ],
        );
      },
    );
  }
}
