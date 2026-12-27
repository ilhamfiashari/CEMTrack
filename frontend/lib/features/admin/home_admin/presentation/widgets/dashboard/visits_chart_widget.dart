import 'package:fl_chart/fl_chart.dart';

import '../../../../../../imports.dart';

enum _VisitsPeriod {
  weekly('weekly'),
  monthly('monthly'),
  yearly('yearly');

  const _VisitsPeriod(this.wire);
  final String wire;
}

/// "Grafik Jumlah Kunjungan User" - total login dan jumlah pengguna unik
/// per hari/bulan, dihitung dari login_logs sungguhan (lihat
/// AdminDashboardVisitsController di backend). Mandiri dari HomeAdminBloc
/// (punya toggle periode sendiri, beda dari periode global dashboard di
/// HeaderSection) - panggil langsung lewat DioClient seperti dialog
/// MFA/TOTP, bukan lewat usecase/repository terpisah, karena cuma satu
/// endpoint baca tanpa mutasi yang dipakai di sini.
class VisitsChartSection extends StatefulWidget {
  const VisitsChartSection({super.key});

  @override
  State<VisitsChartSection> createState() => _VisitsChartSectionState();
}

class _VisitsChartSectionState extends State<VisitsChartSection> {
  _VisitsPeriod _period = _VisitsPeriod.weekly;
  bool _isLoading = true;
  bool _hasError = false;

  List<String> _labels = [];
  List<int> _totalVisits = [];
  List<int> _uniqueUsers = [];
  String? _peakLabel;
  int _peakValue = 0;
  double _average = 0;
  double? _trendPct;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final response = await sl<DioClient>().get(
        endpoint: '/admin/dashboard/visits',
        queryParameters: {'period': _period.wire},
      );
      final data = (response as Map)['data'] as Map;
      final summary = data['summary'] as Map;

      if (!mounted) return;
      setState(() {
        _labels = List<String>.from(data['labels'] as List);
        _totalVisits = List<int>.from(
          (data['total_visits'] as List).map((v) => (v as num).toInt()),
        );
        _uniqueUsers = List<int>.from(
          (data['unique_users'] as List).map((v) => (v as num).toInt()),
        );
        _peakLabel = summary['peak_label'] as String?;
        _peakValue = (summary['peak_value'] as num?)?.toInt() ?? 0;
        _average = (summary['average'] as num?)?.toDouble() ?? 0;
        _trendPct = (summary['trend_pct'] as num?)?.toDouble();
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  void _selectPeriod(_VisitsPeriod period) {
    if (period == _period) return;
    setState(() => _period = period);
    _load();
  }

  bool get _hasAnyData => _totalVisits.any((v) => v > 0);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return AppPanel(
      title: l10n.adminVisitsChartTitle,
      subtitle: l10n.adminVisitsChartSubtitle,
      trailing: AppSegmented<_VisitsPeriod>(
        options: {
          _VisitsPeriod.weekly: l10n.adminVisitsPeriodWeek,
          _VisitsPeriod.monthly: l10n.adminVisitsPeriodMonth,
          _VisitsPeriod.yearly: l10n.adminVisitsPeriodYear,
        },
        selected: _period,
        onChanged: _selectPeriod,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 24,
            runSpacing: 10,
            children: [
              Wrap(
                spacing: 20,
                runSpacing: 6,
                children: [
                  AppLegend(color: p.co2, label: l10n.adminVisitsTotalLabel),
                  AppLegend(color: p.n2o, label: l10n.adminVisitsUniqueLabel),
                ],
              ),
              if (!_isLoading && !_hasError && _hasAnyData)
                Wrap(
                  spacing: 24,
                  runSpacing: 6,
                  children: [
                    _figure(
                      p,
                      l10n.adminVisitsPeak,
                      _peakLabel != null ? '$_peakLabel, $_peakValue' : '-',
                    ),
                    _figure(
                      p,
                      l10n.adminVisitsAverage,
                      '${_average.toStringAsFixed(1)} ${l10n.adminVisitsPerDay}'
                      '${_trendPct != null ? _trendSuffix(_trendPct!) : ''}',
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: isDesktop ? 260 : 220,
            child: _isLoading
                ? const Center(
                    child: SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    ),
                  )
                : _hasError
                ? AppMessage(
                    text: l10n.adminVisitsLoadError,
                    actionLabel: l10n.profileRetryButton,
                    onAction: _load,
                  )
                : !_hasAnyData
                ? AppMessage(text: l10n.adminVisitsEmpty)
                : _buildChart(isDesktop),
          ),
        ],
      ),
    );
  }

  Widget _figure(AppPalette p, String label, String value) => Text.rich(
    TextSpan(
      text: '$label  ',
      style: TextStyle(color: p.inkFaint, fontSize: 13),
      children: [
        TextSpan(
          text: value,
          style: TextStyle(
            color: p.ink,
            fontWeight: FontWeight.w600,
            fontFeatures: AppPalette.figures,
          ),
        ),
      ],
    ),
  );

  Widget _buildChart(bool isDesktop) {
    final p = AppPalette.of(context);
    // Bucket-nya bisa sampai 30 (harian) atau 12 (bulanan); label dibatasi
    // supaya sumbu-X tidak sesak - targetnya kira-kira 6-7 label terlihat.
    final count = _labels.length;
    final targetLabels = isDesktop ? 7 : 5;
    final labelInterval = count <= targetLabels
        ? 1
        : (count / targetLabels).ceil();

    final maxY = [
      if (_totalVisits.isNotEmpty) _totalVisits.reduce((a, b) => a > b ? a : b),
      1,
    ].reduce((a, b) => a > b ? a : b).toDouble();
    final yInterval = _niceInterval(maxY);

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: (maxY / yInterval).ceil() * yInterval,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: p.line, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: yInterval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(color: p.inkFaint, fontSize: 12),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= _labels.length) {
                  return const SizedBox.shrink();
                }
                if ((count - 1 - index) % labelInterval != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _labels[index],
                    style: TextStyle(color: p.inkFaint, fontSize: 12),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => p.surface,
            tooltipBorder: BorderSide(color: p.lineStrong),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) => spots.map((spot) {
              final isTotal = spot.barIndex == 0;
              return LineTooltipItem(
                '${spot.y.toInt()}',
                TextStyle(
                  color: isTotal ? p.co2 : p.n2o,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          _lineSeries(_totalVisits, p.co2),
          _lineSeries(_uniqueUsers, p.n2o),
        ],
      ),
    );
  }

  LineChartBarData _lineSeries(List<int> values, Color color) {
    return LineChartBarData(
      spots: [
        for (final (i, value) in values.indexed)
          FlSpot(i.toDouble(), value.toDouble()),
      ],
      color: color,
      barWidth: 2,
      isStrokeJoinRound: true,
      dotData: FlDotData(
        show: values.length <= 12,
        getDotPainter: (_, _, _, _) =>
            FlDotCirclePainter(radius: 3, color: color, strokeWidth: 0),
      ),
    );
  }

  /// Jarak garis bantu 1, 2, atau 5 x 10^n, kira-kira empat garis.
  double _niceInterval(double maxValue) {
    if (maxValue <= 5) return 1;
    final rough = maxValue / 4;
    var step = 1.0;
    while (step * 10 <= rough) {
      step *= 10;
    }
    for (final factor in const [1, 2, 5]) {
      if (step * factor >= rough) return step * factor;
    }
    return step * 10;
  }

  String _trendSuffix(double pct) {
    if (pct == 0) return '  (0%)';
    return '  (${pct > 0 ? '+' : '-'}${pct.abs().toStringAsFixed(0)}%)';
  }
}
