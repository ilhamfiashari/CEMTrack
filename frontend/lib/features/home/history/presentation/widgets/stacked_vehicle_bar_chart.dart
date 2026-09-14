import '../../../../../imports.dart';

/// Grafik batang bertumpuk (stacked bar) di mana tiap segmen mewakili satu
/// kendaraan - dipakai berulang di beberapa section riwayat (Tren Emisi,
/// Statistik Perjalanan) supaya bentuk & interaksi grafiknya konsisten satu
/// sama lain di seluruh app, bukan cuma soal DRY kode.
class StackedVehicleBarChart extends StatefulWidget {
  /// Identitas unik chart ini dalam layar yang sama - dipakai sebagai key
  /// widget supaya state tap-nya tidak ketuker kalau beberapa instance
  /// chart ini dirender berdampingan.
  final String chartId;
  final List<String> vehicleNames;

  /// Satu elemen per periode (mis. per minggu). Tiap elemen adalah list
  /// [nilai kendaraan 1, nilai kendaraan 2, ..., label total periode itu] -
  /// elemen terakhir SELALU label String, bukan angka mentah.
  final List<List<dynamic>> weeksData;
  final List<String> label;
  final String unit;

  /// Null berarti pakai teks default terjemahan (l10n.statisticsNoData) -
  /// dibiarkan bisa di-override eksplisit untuk pemakaian di luar konteks
  /// ini yang butuh pesan lain.
  final String? emptyMessage;

  const StackedVehicleBarChart({
    super.key,
    required this.chartId,
    required this.vehicleNames,
    required this.weeksData,
    required this.label,
    this.unit = 'g',
    this.emptyMessage,
  });

  static const List<Color> defaultPalette = [
    Color(0xFF43A047), // Kendaraan 1 (Paling bawah) - Colors.green.shade600
    Color(0xFF1E88E5), // Kendaraan 2 (Tengah) - Colors.blue.shade600
    Color(0xFF1A237E), // Kendaraan 3 (Atas) - Colors.indigo.shade900
    Color(0xFFFFA000), // Kendaraan 4 - Colors.amber.shade700
    Color(0xFF8E24AA), // Kendaraan 5 - Colors.purple.shade600
  ];

  @override
  State<StackedVehicleBarChart> createState() => _StackedVehicleBarChartState();
}

class _StackedVehicleBarChartState extends State<StackedVehicleBarChart> {
  int? _touchedIndex;

  /// Menampilkan lebih banyak angka desimal untuk nilai yang sangat kecil
  /// (emisi biasanya dalam skala 0,0x-0,0xxx gram), supaya tidak semuanya
  /// terbulatkan menjadi "0.0" seperti sebelumnya.
  String _formatValue(double value) {
    if (value == 0) return '0.0';
    if (value >= 100) return value.toStringAsFixed(0);
    if (value >= 1) return value.toStringAsFixed(1);
    if (value >= 0.1) return value.toStringAsFixed(2);
    if (value >= 0.01) return value.toStringAsFixed(3);
    return value.toStringAsFixed(4);
  }

  @override
  Widget build(BuildContext context) {
    const double chartHeight =
        150.0; // Hanya digunakan sebagai acuan tinggi maksimum batang

    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade300;

    // 1. PENGAMAN JIKA DATA KOSONG
    if (widget.weeksData.isEmpty) {
      return SizedBox(
        height: chartHeight,
        child: Center(
          child: Text(
            widget.emptyMessage ?? l10n.statisticsNoData,
            style: TextStyle(fontSize: 15, color: greyColor),
          ),
        ),
      );
    }

    // 2. HITUNG MAX Y SECARA OTOMATIS DARI DATA
    double highestTotal = 0.0;
    for (var week in widget.weeksData) {
      if (week.length > 1) {
        // Ambil semua elemen angka emisi (kecuali elemen terakhir yang merupakan String totalLabel)
        final List<dynamic> emissions = week.take(week.length - 1).toList();
        final double totalWeek = emissions.fold(0.0, (sum, item) {
          final double val = double.tryParse(item.toString()) ?? 0.0;
          return sum + val;
        });
        if (totalWeek > highestTotal) {
          highestTotal = totalWeek;
        }
      }
    }

    // Jika semua data 0, set default ke 1.0 agar tidak division by zero
    if (highestTotal == 0) highestTotal = 1.0;

    // Bulatkan maxY dengan ruang aman 15% di atasnya agar label total tidak menempel ke atas plafon chart
    final double maxY = highestTotal * 1.15;
    final double factor = chartHeight / maxY;

    // 3. GENERATE LABEL INTERVAL SUMBU Y SEGERA SECARA OTOMATIS
    final List<double> numericIntervals = [maxY, maxY * 0.66, maxY * 0.33, 0.0];
    final List<String> intervals = numericIntervals.map(_formatValue).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sumbu Y (Label Skala Angka Kiri) - Diberi padding atas agar sejajar dengan tinggi bar asli
        Padding(
          padding: const EdgeInsets.only(top: 14.0),
          child: SizedBox(
            height: chartHeight,
            // Diperlebar dari 40 - fontSize label sumbu Y dinaikkan, 40
            // sudah terlalu pas-pasan untuk angka ribuan.
            width: 46,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: intervals
                  .map((val) => Text(
                        val,
                        style: TextStyle(fontSize: 11, color: greyColor),
                      ))
                  .toList(),
            ),
          ),
        ),

        // Area Utama Grafik Batang
        Expanded(
          child: Column(
            children: [
              // Container ini dilepas height-nya agar text total di atas bebas mengembang
              Container(
                padding: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: borderColor, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(widget.weeksData.length, (index) {
                    final data = widget.weeksData[index];
                    final List<dynamic> emissionValues =
                        data.take(data.length - 1).toList();
                    final String totalLabel = data.last.toString();
                    final isTouched = _touchedIndex == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _touchedIndex = isTouched ? null : index;
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Nilai Total di Atas Batang
                          Text(
                            totalLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Batang Bertumpuk (Stacked Core) - height dikunci di sini agar kalkulasi factor presisi
                          Container(
                            width: 42,
                            height: chartHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              border: isTouched
                                  ? Border.all(
                                      color: const Color(0xFF3B14B7),
                                      width: 2,
                                    )
                                  : null,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(emissionValues.length,
                                  (vIndex) {
                                final double element = double.tryParse(
                                        emissionValues[vIndex].toString()) ??
                                    0.0;

                                final double segmentHeight = element * factor;

                                final Color segmentColor = vIndex <
                                        StackedVehicleBarChart
                                            .defaultPalette.length
                                    ? StackedVehicleBarChart
                                        .defaultPalette[vIndex]
                                    : Colors.grey;

                                return _buildSegment(
                                  segmentHeight,
                                  widget.unit.isEmpty
                                      ? _formatValue(element)
                                      : '${_formatValue(element)} ${widget.unit}',
                                  segmentColor,
                                );
                              }).reversed.toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: widget.label
                    .map(
                      (e) => SizedBox(
                        width: 50,
                        child: Text(
                          e,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11, color: greyColor),
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (_touchedIndex != null &&
                  _touchedIndex! < widget.weeksData.length) ...[
                const SizedBox(height: 12),
                _buildTouchedDetail(
                  periodLabel: widget.label[_touchedIndex!],
                  values: widget.weeksData[_touchedIndex!]
                      .take(widget.weeksData[_touchedIndex!].length - 1)
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTouchedDetail({
    required String periodLabel,
    required List<dynamic> values,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : Colors.black87;
    final greyColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: const Color(0xFF3B14B7).withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            periodLabel,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(values.length, (index) {
            final double value =
                double.tryParse(values[index].toString()) ?? 0.0;
            final label = index < widget.vehicleNames.length
                ? widget.vehicleNames[index]
                : AppLocalizations.of(context)!
                    .statisticsVehicleFallback(index + 1);
            final color = index < StackedVehicleBarChart.defaultPalette.length
                ? StackedVehicleBarChart.defaultPalette[index]
                : Colors.grey;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 14, color: greyColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    widget.unit.isEmpty
                        ? _formatValue(value)
                        : '${_formatValue(value)} ${widget.unit}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // Builder Item Potongan Batang dengan Angka di Dalamnya
  Widget _buildSegment(double height, String label, Color color) {
    // Jika tinggi bar terlalu kecil (misal di bawah 12 unit), sembunyikan teks agar tidak meluber keluar box
    bool showText = height > 14;

    return Container(
      height: height,
      width: double.infinity,
      color: color,
      child: Center(
        child: showText
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                // Label + unit (mis. "10.8 km/jam") sering lebih lebar dari
                // batang (42px) pada fontSize 8 - tanpa FittedBox, Text akan
                // wrap jadi 2 baris yang lebih tinggi dari segmennya sendiri
                // sehingga terlihat menempel ke atas/terpotong, bukan
                // benar-benar di tengah. FittedBox mengecilkan teks agar
                // tetap satu baris dan benar-benar center di segmennya.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
