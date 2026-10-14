import 'package:fl_chart/fl_chart.dart';

import '../../../../../../imports.dart';
import '../../dashboard_colors.dart';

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
            (data['total_visits'] as List).map((v) => (v as num).toInt()));
        _uniqueUsers = List<int>.from(
            (data['unique_users'] as List).map((v) => (v as num).toInt()));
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
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: DashboardColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(l10n, isDesktop),
          const SizedBox(height: 4),
          Text(
            l10n.adminVisitsChartSubtitle,
            style: TextStyle(fontSize: 12.5, color: DashboardColors.textSecondary),
          ),
          const SizedBox(height: 20),
          _buildLegend(l10n),
          const SizedBox(height: 8),
          SizedBox(
            height: isDesktop ? 300 : 220,
            child: Skeletonizer(
              enabled: _isLoading,
              // Chart sungguhan baru dirender setelah data datang - selama
              // loading, placeholder kosong saja (ditutupi shimmer
              // Skeletonizer di atasnya), supaya LineChartBarData tidak
              // pernah menerima spots kosong.
              child: _isLoading
                  ? const SizedBox.shrink()
                  : _hasError
                      ? _buildMessage(l10n.adminVisitsLoadError, Icons.error_outline)
                      : !_hasAnyData
                          ? _buildMessage(l10n.adminVisitsEmpty, Icons.insights_outlined)
                          : _buildChart(isDesktop),
            ),
          ),
          if (!_isLoading && !_hasError && _hasAnyData) ...[
            const SizedBox(height: 16),
            _buildFooterStats(l10n, isDesktop),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(AppLocalizations l10n, bool isDesktop) {
    final periodToggle = _buildPeriodToggle();
    if (isDesktop) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              l10n.adminVisitsChartTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          periodToggle,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.adminVisitsChartTitle,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        periodToggle,
      ],
    );
  }

  Widget _buildPeriodToggle() {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: DashboardColors.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: DashboardColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _periodChip(l10n.adminVisitsPeriodWeek, _VisitsPeriod.weekly),
          _periodChip(l10n.adminVisitsPeriodMonth, _VisitsPeriod.monthly),
          _periodChip(l10n.adminVisitsPeriodYear, _VisitsPeriod.yearly),
        ],
      ),
    );
  }

  Widget _periodChip(String label, _VisitsPeriod period) {
    final selected = _period == period;
    return GestureDetector(
      onTap: () => _selectPeriod(period),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : DashboardColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(AppLocalizations l10n) {
    return Wrap(
      spacing: 20,
      runSpacing: 6,
      children: [
        _legendDot(kPrimaryColor, l10n.adminVisitsTotalLabel),
        _legendDot(DashboardColors.ch4Blue, l10n.adminVisitsUniqueLabel),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(fontSize: 12.5, color: DashboardColors.textSecondary)),
      ],
    );
  }

  Widget _buildMessage(String message, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 32, color: DashboardColors.textSecondary),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: DashboardColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(bool isDesktop) {
    // Bucket-nya bisa sampai 30 (harian) atau 12 (bulanan); label dibatasi
    // supaya sumbu-X tidak sesak - targetnya kira-kira 6-7 label terlihat.
    final count = _labels.length;
    final targetLabels = isDesktop ? 7 : 5;
    final labelInterval = count <= targetLabels ? 1 : (count / targetLabels).ceil();

    final maxY = [
      if (_totalVisits.isNotEmpty) _totalVisits.reduce((a, b) => a > b ? a : b),
      1,
    ].reduce((a, b) => a > b ? a : b).toDouble();
    final yInterval = _niceInterval(maxY);

    return LineChart(
      LineChartData(
        minY: 0,
        maxY: maxY * 1.2,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: yInterval,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: DashboardColors.gridLine, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: yInterval,
              getTitlesWidget: (value, meta) => Text(
                value.toInt().toString(),
                style: TextStyle(
                    color: DashboardColors.textSecondary, fontSize: 11),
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
                if (index % labelInterval != 0 && index != _labels.length - 1) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _labels[index],
                    style: TextStyle(
                        color: DashboardColors.textSecondary, fontSize: 10),
                  ),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => DashboardColors.cardBackground,
            tooltipBorder: BorderSide(color: DashboardColors.border),
            getTooltipItems: (spots) => spots.map((spot) {
              final isTotal = spot.barIndex == 0;
              return LineTooltipItem(
                '${spot.y.toInt()}',
                TextStyle(
                  color: isTotal ? kPrimaryColor : DashboardColors.ch4Blue,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          _lineSeries(_totalVisits, kPrimaryColor, withArea: true),
          _lineSeries(_uniqueUsers, DashboardColors.ch4Blue, withArea: false),
        ],
      ),
    );
  }

  LineChartBarData _lineSeries(List<int> values, Color color, {required bool withArea}) {
    return LineChartBarData(
      spots: [
        for (var i = 0; i < values.length; i++) FlSpot(i.toDouble(), values[i].toDouble()),
      ],
      isCurved: true,
      curveSmoothness: 0.25,
      color: color,
      barWidth: withArea ? 3 : 2,
      dotData: const FlDotData(show: false),
      belowBarData: withArea
          ? BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [color.withAlpha(60), color.withAlpha(0)],
              ),
            )
          : BarAreaData(show: false),
    );
  }

  double _niceInterval(double maxValue) {
    if (maxValue <= 5) return 1;
    final rough = maxValue / 4;
    final magnitude = 1 << (rough.toInt().bitLength - 1);
    return magnitude < 1 ? 1 : magnitude.toDouble();
  }

  Widget _buildFooterStats(AppLocalizations l10n, bool isDesktop) {
    final children = [
      _statTile(
        icon: Icons.emoji_events_outlined,
        iconColor: DashboardColors.iconOrange,
        label: l10n.adminVisitsPeak,
        value: _peakLabel != null ? '$_peakLabel, $_peakValue' : '-',
      ),
      _statTile(
        icon: Icons.bar_chart_outlined,
        iconColor: DashboardColors.iconBlue,
        label: l10n.adminVisitsAverage,
        value: '${_average.toStringAsFixed(1)} ${l10n.adminVisitsPerDay}'
            '${_trendPct != null ? _trendSuffix(_trendPct!) : ''}',
      ),
    ];

    if (isDesktop) {
      return Row(
        children: [
          Expanded(child: children[0]),
          const SizedBox(width: 16),
          Expanded(child: children[1]),
        ],
      );
    }
    return Column(
      children: [
        children[0],
        const SizedBox(height: 10),
        children[1],
      ],
    );
  }

  String _trendSuffix(double pct) {
    final arrow = pct >= 0 ? '↑' : '↓';
    return '  $arrow ${pct.abs().toStringAsFixed(0)}%';
  }

  Widget _statTile({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: DashboardColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withAlpha(30),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                Text(label,
                    style: TextStyle(fontSize: 11.5, color: DashboardColors.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
