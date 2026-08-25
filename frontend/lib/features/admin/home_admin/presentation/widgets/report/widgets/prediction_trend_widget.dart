import 'package:fl_chart/fl_chart.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';

class PredictionTrendWidget extends StatefulWidget {
  final AiReportModel data;
  const PredictionTrendWidget({super.key, required this.data});

  @override
  State<PredictionTrendWidget> createState() => _PredictionTrendWidgetState();
}

class _PredictionTrendWidgetState extends State<PredictionTrendWidget> {
  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    final cardBorder = isDark ? Colors.white12 : const Color(0xFFE2E8F0);
    final textPrimary = isDark ? Colors.white : const Color(0xFF1E2661);
    final textSecondary =
        isDark ? Colors.grey.shade400 : const Color(0xFF94A3B8);
    final chipBg = isDark ? Colors.white10 : const Color(0xFFF1F5F9);
    final gridLine = isDark ? Colors.white12 : const Color(0xFFF1F5F9);
    final legendLabel = isDark ? Colors.grey.shade400 : const Color(0xFF5A607F);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 1024;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 20),
          padding: EdgeInsets.all(isDesktop ? 28 : 20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cardBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Tren Prediksi Emisi (${_getPeriodTitle(context.read<HomeAdminBloc>().state.selectedPeriod)})",
                    style: TextStyle(
                      color: textPrimary,
                      fontSize: isDesktop ? 18 : 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.info_outline,
                      size: isDesktop ? 19 : 16, color: textSecondary),
                ],
              ),
              SizedBox(height: isDesktop ? 20 : 16),
              // Model Selector Toggle
              SizedBox(
                width: isDesktop ? 420 : double.infinity,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: chipBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      _buildModelTab("LSTM", textSecondary, isDesktop),
                      _buildModelTab("N-BEATS", textSecondary, isDesktop),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _buildLegends(legendLabel, isDesktop),
              const SizedBox(height: 24),
              Stack(
                children: [
                  Positioned(
                    top: 0,
                    left: 0,
                    child: Text(
                      "(Kg)",
                      style: TextStyle(
                        color: legendLabel,
                        fontSize: isDesktop ? 12 : 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    height: isDesktop ? 340 : 220,
                    padding: const EdgeInsets.only(top: 20),
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: gridLine,
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) => Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  color: textSecondary,
                                  fontSize: isDesktop ? 12 : 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final state =
                                    context.read<HomeAdminBloc>().state;
                                final now = DateTime.now();
                                final int index = value.toInt();

                                String label = "";
                                if (state.selectedPeriod == 'weekly') {
                                  if (index < 0 || index > 4) {
                                    return const SizedBox.shrink();
                                  }
                                  int daysOffset = index; // index 0 is today
                                  final date =
                                      now.add(Duration(days: daysOffset));
                                  label = "${date.day}/${date.month}";
                                } else if (state.selectedPeriod == 'yearly') {
                                  if (index < 0 || index > 4) {
                                    return const SizedBox.shrink();
                                  }
                                  int yearOffset =
                                      index; // index 0 is this year
                                  label = "${now.year + yearOffset}";
                                } else {
                                  if (index < 0 || index > 4) {
                                    return const SizedBox.shrink();
                                  }
                                  int monthOffset =
                                      index; // index 0 is this month
                                  int m = now.month + monthOffset;
                                  while (m > 12) {
                                    m -= 12;
                                  }
                                  const months = [
                                    "Jan",
                                    "Feb",
                                    "Mar",
                                    "Apr",
                                    "Mei",
                                    "Jun",
                                    "Jul",
                                    "Ags",
                                    "Sep",
                                    "Okt",
                                    "Nov",
                                    "Des"
                                  ];
                                  label = months[m - 1];
                                }

                                return Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      color: textPrimary,
                                      fontSize: isDesktop ? 12 : 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          _buildLine(widget.data.actualCo2Daily,
                              const Color(0xFF10B981),
                              isDashed: false),
                          _buildLine(widget.data.actualCh4Daily,
                              const Color(0xFF3B82F6),
                              isDashed: false),
                          _buildLine(widget.data.actualN2oDaily,
                              const Color(0xFF6366F1),
                              isDashed: false),
                          _buildLine(
                              widget.data.actualCo2Daily.isNotEmpty
                                  ? [
                                      widget.data.actualCo2Daily.last,
                                      ...widget.data.co2Daily
                                    ]
                                  : widget.data.co2Daily,
                              const Color(0xFF10B981),
                              isDashed: true,
                              startX: widget.data.actualCo2Daily.isNotEmpty
                                  ? widget.data.actualCo2Daily.length - 1.0
                                  : 0.0),
                          _buildLine(
                              widget.data.actualCh4Daily.isNotEmpty
                                  ? [
                                      widget.data.actualCh4Daily.last,
                                      ...widget.data.ch4Daily
                                    ]
                                  : widget.data.ch4Daily,
                              const Color(0xFF3B82F6),
                              isDashed: true,
                              startX: widget.data.actualCh4Daily.isNotEmpty
                                  ? widget.data.actualCh4Daily.length - 1.0
                                  : 0.0),
                          _buildLine(
                              widget.data.actualN2oDaily.isNotEmpty
                                  ? [
                                      widget.data.actualN2oDaily.last,
                                      ...widget.data.n2oDaily
                                    ]
                                  : widget.data.n2oDaily,
                              const Color(0xFF6366F1),
                              isDashed: true,
                              startX: widget.data.actualN2oDaily.isNotEmpty
                                  ? widget.data.actualN2oDaily.length - 1.0
                                  : 0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  LineChartBarData _buildLine(List<double> points, Color color,
      {required bool isDashed, double startX = 0}) {
    return LineChartBarData(
      spots: points
          .asMap()
          .entries
          .map((e) => FlSpot(startX + e.key.toDouble(), e.value))
          .toList(),
      isCurved: true,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      dashArray: isDashed ? [5, 5] : null,
    );
  }

  Widget _buildModelTab(String title, Color inactiveColor, bool isDesktop) {
    final state = context.watch<HomeAdminBloc>().state;
    bool isSelected = state.selectedModelType == title;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          context
              .read<HomeAdminBloc>()
              .add(HomeAdminEvent.fetchAiReport(modelType: title));
        },
        child: Container(
          padding: EdgeInsets.symmetric(vertical: isDesktop ? 12 : 10),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : inactiveColor,
              fontWeight: FontWeight.bold,
              fontSize: isDesktop ? 14 : 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegends(Color labelColor, bool isDesktop) {
    final state = context.read<HomeAdminBloc>().state;
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: [
        _legendItem("Aktual", const Color(0xFF1E2661), labelColor, isDesktop,
            isDashed: false),
        _legendItem("Prediksi ${state.selectedModelType}",
            const Color(0xFF1E2661), labelColor, isDesktop,
            isDashed: true),
        _legendItem("CO₂", const Color(0xFF10B981), labelColor, isDesktop,
            isDashed: false),
        _legendItem("CH₄", const Color(0xFF3B82F6), labelColor, isDesktop,
            isDashed: false),
        _legendItem("N₂O", const Color(0xFF6366F1), labelColor, isDesktop,
            isDashed: false),
      ],
    );
  }

  Widget _legendItem(
      String label, Color color, Color labelColor, bool isDesktop,
      {required bool isDashed}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isDashed)
          Row(
            children: List.generate(
              2,
              (index) => Container(
                width: 6,
                height: 2,
                margin: const EdgeInsets.only(right: 2),
                color: color,
              ),
            ),
          )
        else
          Container(
            width: 14,
            height: 2,
            color: color,
          ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: isDesktop ? 12 : 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _getPeriodTitle(String period) {
    switch (period) {
      case 'weekly':
        return "4 Hari Kedepan";
      case 'yearly':
        return "4 Tahun Kedepan";
      case 'monthly':
      default:
        return "4 Bulan Kedepan";
    }
  }
}
