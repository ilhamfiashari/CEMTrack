import 'dart:math' as math;

import '../../../../../core/widgets/charts/chart_parts.dart';
import '../../../../../core/widgets/charts/column_chart.dart';
import '../../../../../imports.dart';

/// Grafik batang per periode dengan satu warna per kendaraan, dipakai
/// berulang di statistik supaya bentuk & interaksinya konsisten.
///
/// Bawaannya bertumpuk, cocok untuk nilai yang boleh dijumlahkan (jarak,
/// emisi). Untuk rata-rata dan skor pakai [stacked] false: batangnya
/// berdampingan, karena menumpuk km/jam dua kendaraan tidak berarti apa-apa.
class StackedVehicleBarChart extends StatelessWidget {
  /// Identitas unik chart ini dalam layar yang sama - dipakai sebagai key
  /// widget supaya state tap-nya tidak ketuker kalau beberapa instance
  /// chart ini dirender berdampingan.
  final String chartId;
  final List<String> vehicleNames;

  /// Satu elemen per periode (mis. per minggu). Tiap elemen adalah list
  /// [nilai kendaraan 1, nilai kendaraan 2, ..., total periode itu] - elemen
  /// terakhir SELALU total (angka atau teks angka), bukan kendaraan.
  final List<List<dynamic>> weeksData;
  final List<String> label;
  final String unit;
  final bool stacked;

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
    this.stacked = true,
    this.emptyMessage,
  });

  static const _light = [
    Color(0xFF1C8A4B),
    Color(0xFF1A78AE),
    Color(0xFFE09A2B),
    Color(0xFFB4527A),
    Color(0xFF66756C),
  ];
  static const _dark = [
    Color(0xFF2F9E62),
    Color(0xFF3A8CC0),
    Color(0xFFC98A2B),
    Color(0xFFC2658C),
    Color(0xFF9AA8A0),
  ];

  /// Warna kendaraan ke-[index]; yang kelima dan seterusnya abu-abu.
  static Color seriesColor(BuildContext context, int index) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? _dark
        : _light;
    return palette[math.min(index, palette.length - 1)];
  }

  static double _number(Object? value) =>
      double.tryParse(value.toString()) ?? 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final vehicles = weeksData.fold<int>(
      0,
      (most, week) => math.max(most, week.length - 1),
    );
    double at(int period, int vehicle) =>
        vehicle < weeksData[period].length - 1
        ? _number(weeksData[period][vehicle])
        : 0;
    final series = [
      for (var v = 0; v < vehicles; v++)
        ChartSeries(
          label: v < vehicleNames.length
              ? vehicleNames[v]
              : l10n.statisticsVehicleFallback(v + 1),
          color: seriesColor(context, v),
          values: [for (var i = 0; i < weeksData.length; i++) at(i, v)],
        ),
    ];
    if (!series.any((s) => s.values.any((v) => (v ?? 0) > 0))) {
      return AppMessage(text: emptyMessage ?? l10n.statisticsNoData);
    }
    return ColumnChart(
      id: chartId,
      labels: [
        for (var i = 0; i < weeksData.length; i++)
          i < label.length ? label[i] : '',
      ],
      series: series,
      // Angka di atas batang: total bila bertumpuk; pada batang berdampingan
      // nilainya ada di rincian.
      totals: [for (final week in weeksData) chartNumber(_number(week.last))],
      stacked: stacked,
      averageLabel: stacked ? l10n.chartAverage : null,
      format: (value) =>
          unit.isEmpty ? chartNumber(value) : '${chartNumber(value)} $unit',
    );
  }
}
