import 'dart:math' as math;

import '../../../../../imports.dart';

/// Grafik batang per periode dengan satu warna per kendaraan, dipakai
/// berulang di statistik supaya bentuk & interaksinya konsisten.
///
/// Bawaannya bertumpuk, cocok untuk nilai yang boleh dijumlahkan (jarak,
/// emisi). Untuk rata-rata dan skor pakai [stacked] false: batangnya
/// berdampingan, karena menumpuk km/jam dua kendaraan tidak berarti apa-apa.
class StackedVehicleBarChart extends StatefulWidget {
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
    Color(0xFF2B7FA6),
    Color(0xFFE09A2B),
    Color(0xFFB4527A),
    Color(0xFF66756C),
  ];
  static const _dark = [
    Color(0xFF4DB878),
    Color(0xFF62AFD2),
    Color(0xFFE5AC4F),
    Color(0xFFDB86A8),
    Color(0xFF9AA8A0),
  ];

  /// Warna kendaraan ke-[index]; yang kelima dan seterusnya abu-abu.
  static Color seriesColor(BuildContext context, int index) {
    final palette = Theme.of(context).brightness == Brightness.dark
        ? _dark
        : _light;
    return palette[math.min(index, palette.length - 1)];
  }

  @override
  State<StackedVehicleBarChart> createState() => _StackedVehicleBarChartState();
}

class _StackedVehicleBarChartState extends State<StackedVehicleBarChart> {
  static const _height = 160.0;
  static const _axisWidth = 46.0;

  int? _selected;

  static double _number(Object? value) =>
      double.tryParse(value.toString()) ?? 0;

  /// Menampilkan lebih banyak angka desimal untuk nilai yang sangat kecil
  /// (emisi CH₄/N₂O bisa di skala 0,00x gram), supaya tidak semuanya
  /// terbulatkan menjadi nol.
  static String _format(double value) {
    if (value == 0) return '0';
    if (value >= 100) return value.toStringAsFixed(0);
    if (value >= 1) return value.toStringAsFixed(1);
    if (value >= 0.1) return value.toStringAsFixed(2);
    if (value >= 0.01) return value.toStringAsFixed(3);
    return value.toStringAsFixed(4);
  }

  String _withUnit(double value) =>
      widget.unit.isEmpty ? _format(value) : '${_format(value)} ${widget.unit}';

  /// Jarak antar garis yang enak dibaca: 1, 2, 2,5 atau 5 kali 10ⁿ.
  static double _step(double max) {
    final raw = max / 3;
    final base = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
    for (final factor in const [1.0, 2.0, 2.5, 5.0]) {
      if (base * factor >= raw) return base * factor;
    }
    return base * 10;
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final periods = [
      for (final week in widget.weeksData)
        [
          for (final value in week.take(math.max(0, week.length - 1)))
            _number(value),
        ],
    ];
    final tops = [
      for (final values in periods)
        if (values.isEmpty)
          0.0
        else if (widget.stacked)
          values.reduce((a, b) => a + b)
        else
          values.reduce(math.max),
    ];
    final highest = tops.isEmpty ? 0.0 : tops.reduce(math.max);
    if (highest <= 0) {
      return AppMessage(text: widget.emptyMessage ?? l10n.statisticsNoData);
    }

    final step = _step(highest);
    final lines = (highest / step).ceil();
    final max = step * lines;
    final axisStyle = TextStyle(
      color: p.inkFaint,
      fontSize: 12,
      height: 1.2,
      fontFeatures: AppPalette.figures,
    );
    final selected = _selected;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          // Ruang di atas untuk angka total batang tertinggi.
          height: _height + 24,
          child: Stack(
            // Angka 0 berdiri di garis dasar, separuhnya di bawah batas.
            clipBehavior: Clip.none,
            children: [
              for (var i = 0; i <= lines; i++)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: _height * i / lines - 7,
                  height: 14,
                  child: Row(
                    children: [
                      SizedBox(
                        width: _axisWidth,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _format(step * i).replaceFirst(RegExp(r'\.0$'), ''),
                            style: axisStyle,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(color: i == 0 ? p.lineStrong : p.line),
                      ),
                    ],
                  ),
                ),
              Positioned.fill(
                left: _axisWidth,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < periods.length; i++)
                      Expanded(
                        child: _Period(
                          key: ValueKey('${widget.chartId}-$i'),
                          values: periods[i],
                          // Angka di atas batang: total bila bertumpuk; pada
                          // batang berdampingan nilainya ada di rincian.
                          total: widget.stacked
                              ? _format(_number(widget.weeksData[i].last))
                              : null,
                          stacked: widget.stacked,
                          scale: _height / max,
                          faded: selected != null && selected != i,
                          semanticLabel: [
                            if (i < widget.label.length) widget.label[i],
                            for (final (v, value) in periods[i].indexed)
                              '${_name(l10n, v)} ${_withUnit(value)}',
                          ].join(', '),
                          onTap: () => setState(
                            () => _selected = selected == i ? null : i,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.only(left: _axisWidth),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final text in widget.label)
                Expanded(
                  child: Text(
                    text,
                    textAlign: TextAlign.center,
                    style: axisStyle,
                  ),
                ),
            ],
          ),
        ),
        if (selected != null && selected < periods.length) ...[
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 12),
          if (selected < widget.label.length)
            Text(
              widget.label[selected],
              style: TextStyle(
                color: p.ink,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          for (final (i, value) in periods[selected].indexed)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: AppLegend(
                        color: StackedVehicleBarChart.seriesColor(context, i),
                        label: _name(l10n, i),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _withUnit(value),
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }

  String _name(AppLocalizations l10n, int index) =>
      index < widget.vehicleNames.length
      ? widget.vehicleNames[index]
      : l10n.statisticsVehicleFallback(index + 1);
}

/// Batang satu periode; seluruh kolomnya bisa disentuh.
class _Period extends StatelessWidget {
  final List<double> values;
  final String? total;
  final bool stacked;
  final double scale;
  final bool faded;
  final String semanticLabel;
  final VoidCallback onTap;

  const _Period({
    super.key,
    required this.values,
    required this.total,
    required this.stacked,
    required this.scale,
    required this.faded,
    required this.semanticLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final shown = [
      for (final (i, value) in values.indexed)
        if (value > 0) (index: i, height: math.max(2.0, value * scale)),
    ];

    Widget bar(({int index, double height}) item, {bool rounded = true}) {
      final color = StackedVehicleBarChart.seriesColor(context, item.index);
      return Container(
        height: item.height,
        decoration: BoxDecoration(
          color: faded ? color.withAlpha(90) : color,
          borderRadius: rounded
              ? const BorderRadius.vertical(top: Radius.circular(4))
              : null,
        ),
      );
    }

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = (constraints.maxWidth * .6).clamp(
              4.0,
              stacked ? 36.0 : 26.0 * math.max(1, shown.length),
            );
            return Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (total != null) ...[
                  Text(
                    total!,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: TextStyle(
                      color: faded ? p.inkFaint : p.ink,
                      fontSize: 12,
                      height: 1.2,
                      fontWeight: FontWeight.w600,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                SizedBox(
                  width: width,
                  child: stacked
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (final (i, item) in shown.reversed.indexed)
                              bar(item, rounded: i == 0),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final (i, item) in shown.indexed) ...[
                              if (i > 0) const SizedBox(width: 2),
                              Expanded(child: bar(item)),
                            ],
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
