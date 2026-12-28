import 'package:smart_emission_tracker/core/widgets/charts/chart_parts.dart';
import 'package:smart_emission_tracker/core/widgets/charts/trend_chart.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

enum _Gas { co2, ch4, n2o }

/// This week's emission per gas, day by day. A gas is chosen by its figure.
///
/// Servers that do not send days yet give the weeks of this month instead.
class OverviewEmissionCard extends StatefulWidget {
  const OverviewEmissionCard({
    super.key,
    required this.recap,
    required this.weekGram,
  });

  final HistoryRecapEntity? recap;

  /// CO₂, CH₄ and N₂O of this week, in grams; null when not known.
  final List<double>? weekGram;

  @override
  State<OverviewEmissionCard> createState() => _OverviewEmissionCardState();
}

class _OverviewEmissionCardState extends State<OverviewEmissionCard> {
  _Gas _gas = _Gas.co2;

  static double _ofDay(DayStatsEntity day, _Gas gas) => switch (gas) {
    _Gas.co2 => day.co2Gram,
    _Gas.ch4 => day.ch4Gram,
    _Gas.n2o => day.n2oGram,
  };

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final names = {
      _Gas.co2: ('CO₂', p.co2),
      _Gas.ch4: ('CH₄', p.ch4),
      _Gas.n2o: ('N₂O', p.n2o),
    };
    final days = widget.recap?.weeklyStats?.daily ?? const <DayStatsEntity>[];
    final daily = days.isNotEmpty;
    final weeks = switch (_gas) {
      _Gas.co2 => widget.recap?.trend.co2,
      _Gas.ch4 => widget.recap?.trend.ch4,
      _Gas.n2o => widget.recap?.trend.n2o,
    };
    final today = DateUtils.dateOnly(DateTime.now());
    final values = daily
        ? [
            for (final day in days)
              // What has not happened yet is unknown, not zero.
              day.date.isAfter(today) ? null : _ofDay(day, _gas),
          ]
        : [for (final week in weeks ?? const <TrendItemEntity>[]) week.total];
    final known = values.nonNulls.toList();
    final sum = known.fold<double>(0, (a, b) => a + b);
    final inKg = known.any((value) => value >= 1000);

    // The figures belong to the week; beside the weeks of a month they are
    // the sums of what is drawn.
    double? figure(_Gas gas) => daily
        ? days.fold<double>(0, (s, day) => s + _ofDay(day, gas))
        : widget.weekGram?[gas.index];

    return AppPanel(
      icon: AppDuotone.chartLineUp,
      title: daily
          ? l10n.overviewWeeklyEmissionTitle
          : l10n.overviewWeeksChartTitle,
      subtitle: daily
          ? l10n.overviewDailyChartSubtitle
          : l10n.overviewWeeksChartSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (final gas in _Gas.values) ...[
                if (gas.index > 0) const SizedBox(width: 10),
                Expanded(
                  child: _GasFigure(
                    name: names[gas]!.$1,
                    color: names[gas]!.$2,
                    value: switch (figure(gas)) {
                      final double v => formatMass(v),
                      null => '-',
                    },
                    selected: gas == _gas,
                    onTap: () => setState(() => _gas = gas),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          if (sum <= 0)
            SizedBox(
              height: 200,
              child: Center(
                child: AppMessage(text: l10n.overviewEmissionChartEmpty),
              ),
            )
          else
            TrendChart(
              height: 250,
              labels: daily
                  ? [
                      for (final day in days)
                        DateFormat.E(locale).format(day.date),
                    ]
                  : [for (final week in weeks!) week.label],
              titles: daily
                  ? [
                      for (final day in days)
                        DateFormat('EEEE, d MMMM', locale).format(day.date),
                    ]
                  : null,
              series: [
                ChartSeries(
                  label: names[_gas]!.$1,
                  color: names[_gas]!.$2,
                  values: values,
                ),
              ],
              format: formatMass,
              axisUnit: inKg ? 'kg' : 'g',
              axisFactor: inKg ? 1000 : 1,
              average: known.length > 2 ? sum / known.length : null,
              averageLabel: l10n.chartAverage,
            ),
        ],
      ),
    );
  }
}

/// Figure of one gas, and the switch to its line.
class _GasFigure extends StatelessWidget {
  const _GasFigure({
    required this.name,
    required this.color,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final String value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            padding: const EdgeInsets.fromLTRB(14, 11, 12, 11),
            decoration: BoxDecoration(
              color: selected ? color.withValues(alpha: .1) : null,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? color : p.line,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppLegend(color: color, label: name),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 20,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.4,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
