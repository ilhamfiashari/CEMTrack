import '../../../../../../core/widgets/charts/chart_parts.dart';
import '../../../../../../core/widgets/charts/trend_chart.dart';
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
    final height = MediaQuery.sizeOf(context).width >= 900 ? 280.0 : 230.0;

    return AppPanel(
      icon: AppDuotone.pulse,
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
            height: height,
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
                : _buildChart(height),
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

  Widget _buildChart(double height) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    List<double?> doubles(List<int> values) => [
      for (final value in values) value.toDouble(),
    ];
    return TrendChart(
      height: height,
      labels: _labels,
      wholeNumbers: true,
      format: (value) => value.toStringAsFixed(value % 1 == 0 ? 0 : 1),
      average: _average,
      averageLabel: l10n.chartAverage,
      series: [
        ChartSeries(
          label: l10n.adminVisitsTotalLabel,
          color: p.co2,
          values: doubles(_totalVisits),
        ),
        ChartSeries(
          label: l10n.adminVisitsUniqueLabel,
          color: p.n2o,
          values: doubles(_uniqueUsers),
        ),
      ],
    );
  }

  String _trendSuffix(double pct) {
    if (pct == 0) return '  (0%)';
    return '  (${pct > 0 ? '+' : '-'}${pct.abs().toStringAsFixed(0)}%)';
  }
}
