import '../../imports.dart';

/// Satu angka ringkasan: label, nilai [+ satuan] [+ catatan] [+ tren].
///
/// Selalu berada di dalam [MiniStatCardGrid], yang menggabungkan semua angka
/// menjadi satu panel yang dibagi garis tipis. [icon] berdiri di depan label
/// dengan warna aksen; warna lain hanya dipakai untuk status.
///
/// Semua teks BOLEH membungkus ke baris berikutnya - tidak pernah dipotong
/// dengan "..." karena teks Indonesia/Inggris yang panjang (mis. "Diperbarui
/// Otomatis", "Total Emission Estimate") tidak boleh menjadi tidak terbaca
/// di kolom sempit.
class MiniStatCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final DuotoneIconData? icon;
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
  /// bukan persen. Kalau diisi, MENGGANTIKAN [trendChangePct] sepenuhnya;
  /// [trendFormatChange] menentukan bagaimana angkanya dituliskan
  /// (default: dibulatkan 1 desimal apa adanya, tanpa "%").
  final num? trendChangeValue;
  final String Function(num change)? trendFormatChange;

  /// Apakah kenaikan angka ini artinya "baik" (hijau). Contoh: naik itu
  /// baik untuk "Total Perjalanan" (true), tapi TURUN yang baik untuk
  /// "Total Emisi" (false). Tanpa perubahan (0) selalu netral.
  final bool trendGoodWhenUp;

  /// WAJIB dikirim dari AppLocalizations oleh pemanggil yang mengisi tren.
  final String trendLabel;

  const MiniStatCard({
    super.key,
    required this.label,
    required this.value,
    this.unit = '',
    this.icon,
    this.valueColor,
    this.subtitle,
    this.trendChangePct,
    this.trendChangeValue,
    this.trendFormatChange,
    this.trendGoodWhenUp = true,
    this.trendLabel = '',
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final change = trendChangeValue ?? trendChangePct;
    final narrow = _StatCell.isNarrow(context);
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 14 : 20,
        vertical: narrow ? 14 : 18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon case final icon?) ...[
            AppDuoIcon(icon, size: narrow ? 22 : 24, color: p.accent),
            const SizedBox(height: 9),
          ],
          Text(
            label,
            style: TextStyle(
              color: p.inkSoft,
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    color: valueColor ?? p.ink,
                    fontSize: narrow ? 20 : 24,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -.4,
                    fontFeatures: AppPalette.figures,
                  ),
                ),
                if (unit.isNotEmpty)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      color: p.inkFaint,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle!,
              style: TextStyle(color: p.inkFaint, fontSize: 13, height: 1.4),
            ),
          ],
          if (change != null) ...[
            const SizedBox(height: 6),
            TrendNote(
              change: change,
              text: trendChangeValue != null
                  ? trendFormatChange?.call(change) ?? change.toStringAsFixed(1)
                  : '${change.abs().toStringAsFixed(1)}%',
              goodWhenUp: trendGoodWhenUp,
              label: trendLabel,
            ),
          ],
        ],
      ),
    );
  }
}

/// Lebar satu sel, dihitung sekali oleh [StatCardGrid]; sel sendiri tidak
/// bisa mengukurnya karena berada di dalam IntrinsicHeight.
class _StatCell extends InheritedWidget {
  final bool narrow;

  const _StatCell({required this.narrow, required super.child});

  static bool isNarrow(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_StatCell>()?.narrow ?? false;

  @override
  bool updateShouldNotify(_StatCell oldWidget) => narrow != oldWidget.narrow;
}

/// Arah perubahan + angkanya + pembandingnya, di bawah nilai.
class TrendNote extends StatelessWidget {
  final num change;
  final String text;
  final bool goodWhenUp;
  final String label;

  const TrendNote({
    super.key,
    required this.change,
    required this.text,
    required this.goodWhenUp,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final color = change == 0
        ? p.inkFaint
        : (change > 0) == goodWhenUp
        ? p.accent
        : p.danger;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (change != 0)
          Padding(
            padding: const EdgeInsets.only(top: 1.5, right: 2),
            child: Icon(
              change > 0
                  ? AppIcons.arrowUp
                  : AppIcons.arrowDown,
              color: color,
              size: 14,
            ),
          ),
        Text(
          '$text ',
          style: TextStyle(
            color: color,
            fontSize: 12.5,
            height: 1.4,
            fontWeight: FontWeight.w600,
            fontFeatures: AppPalette.figures,
          ),
        ),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: p.inkFaint, fontSize: 12.5, height: 1.4),
          ),
        ),
      ],
    );
  }
}

/// The change of [note] alone, as a small mark for the corner of a tile. The
/// tile itself says what it is compared with.
class TrendChip extends StatelessWidget {
  const TrendChip(this.note, {super.key});

  final TrendNote note;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final change = note.change;
    final good = (change > 0) == note.goodWhenUp;
    final (color, field) = change == 0
        ? (p.inkSoft, p.sunken)
        : good
        ? (p.accent, p.accentTint)
        : (p.danger, p.dangerTint);
    return Container(
      padding: const EdgeInsets.fromLTRB(7, 3.5, 8, 3.5),
      decoration: BoxDecoration(
        color: field,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (change != 0) ...[
            Icon(
              change > 0 ? AppIcons.arrowUpRight : AppIcons.arrowDownRight,
              size: 13,
              color: color,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            note.text,
            style: TextStyle(
              color: color,
              fontSize: 12,
              height: 1.3,
              fontWeight: FontWeight.w700,
              fontFeatures: AppPalette.figures,
            ),
          ),
        ],
      ),
    );
  }
}

/// Satu panel berisi beberapa angka, dibagi garis 1px: 4 kolom di layar
/// lebar, 2 di layar sempit, 1 kalau benar-benar tidak muat. Setiap baris
/// setinggi isi tertingginya (IntrinsicHeight).
class StatCardGrid extends StatelessWidget {
  final List<Widget> children;

  const StatCardGrid({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final count = children.length;
        final columns = width >= 820
            ? count.clamp(1, 4)
            : count == 3 && width >= 560
            ? 3
            : width >= 320
            ? 2
            : 1;
        final line = BorderSide(color: p.line);
        return Container(
          decoration: AppPanel.decoration(p),
          child: _StatCell(
            narrow: width / columns < 200,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var row = 0; row < children.length; row += columns)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: row > 0 ? Border(top: line) : null,
                    ),
                    child: _MeasuredRow(
                      children: [
                        // Di dua kolom, sisa satu angka mengisi barisnya.
                        for (
                          var i = row;
                          i < (columns == 2 ? count : row + columns) &&
                              i < row + columns;
                          i++
                        )
                          DecoratedBox(
                            decoration: BoxDecoration(
                              border: i > row ? Border(left: line) : null,
                            ),
                            child: i < children.length
                                ? children[i]
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Children of equal width, all as tall as the tallest.
class _MeasuredRow extends StatelessWidget {
  final List<Widget> children;

  const _MeasuredRow({required this.children});

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final child in children) Expanded(child: child)],
    ),
  );
}

/// Panel ringkasan dari beberapa [MiniStatCard] - lihat [StatCardGrid].
class MiniStatCardGrid extends StatelessWidget {
  final List<MiniStatCard> cards;

  const MiniStatCardGrid({super.key, required this.cards});

  @override
  Widget build(BuildContext context) => StatCardGrid(children: cards);
}
