import '../../../../../../core/widgets/charts/small_charts.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';
import 'emission_chart_widget.dart' show fuelColors;

/// Total emisi satu gas: cincin menurut bahan bakar, dengan angka ketiga gas
/// di bawahnya. CO₂ hampir selalu dominan, jadi porsi antar gas tidak
/// digambar; memilih baris mengganti gas di cincinnya.
class GasBreakdownSection extends StatefulWidget {
  final AdminDashboardResponse data;

  const GasBreakdownSection({super.key, required this.data});

  @override
  State<GasBreakdownSection> createState() => _GasBreakdownSectionState();
}

class _GasBreakdownSectionState extends State<GasBreakdownSection> {
  String _gas = 'co2';

  static const _names = {'co2': 'CO₂', 'ch4': 'CH₄', 'n2o': 'N₂O'};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final colors = fuelColors(p);
    final data = widget.data;
    final gas = data.totalEmissionsKg[_gas];
    final total = (gas?.total ?? 0).toDouble();
    final diesel = (gas?.diesel ?? 0).toDouble();
    final gasoline = (gas?.bensin ?? 0).toDouble();
    final sum = diesel + gasoline;

    Widget fuel(String name, Color color, double value) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLegend(color: color, label: name),
        const SizedBox(height: 2),
        Text(
          sum > 0 ? '${(value / sum * 100).toStringAsFixed(0)}%' : '0%',
          style: TextStyle(
            color: p.ink,
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w800,
            letterSpacing: -.5,
            fontFeatures: AppPalette.figures,
          ),
        ),
        Text(
          '${value.toStringAsFixed(2)} kg',
          style: TextStyle(
            color: p.inkFaint,
            fontSize: 13,
            fontFeatures: AppPalette.figures,
          ),
        ),
      ],
    );

    final ring = RingChart(
      parts: [
        (color: colors.gasoline, value: gasoline),
        (color: colors.diesel, value: diesel),
      ],
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              total.toStringAsFixed(total >= 1000 ? 0 : 2),
              style: TextStyle(
                color: p.ink,
                fontSize: 26,
                height: 1.15,
                fontWeight: FontWeight.w800,
                letterSpacing: -.8,
                fontFeatures: AppPalette.figures,
              ),
            ),
            Text(
              'kg ${_names[_gas]}',
              style: TextStyle(color: p.inkSoft, fontSize: 13),
            ),
          ],
        ),
      ),
    );

    return AppPanel(
      icon: AppDuotone.atom,
      title: l10n.adminTotalEmissionPerGas,
      subtitle: l10n.adminGasTableSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 32,
            runSpacing: 16,
            children: [
              ring,
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  fuel(l10n.adminFuelGasoline, colors.gasoline, gasoline),
                  const SizedBox(height: 16),
                  fuel('Diesel', colors.diesel, diesel),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: Text(l10n.adminGasColumn, style: _head(p))),
              Expanded(
                child: Text(
                  l10n.statisticsTotalRowLabel,
                  textAlign: TextAlign.right,
                  style: _head(p),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  l10n.adminAvgPerTrip,
                  textAlign: TextAlign.right,
                  style: _head(p),
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
          const SizedBox(height: 6),
          for (final key in _names.keys)
            _GasRow(
              name: _names[key]!,
              total: data.totalEmissionsKg[key]?.total ?? 0,
              average: data.summaryCards['avg_${key}_kg'] ?? 0,
              selected: key == _gas,
              onTap: () => setState(() => _gas = key),
            ),
        ],
      ),
    );
  }

  static TextStyle _head(AppPalette p) =>
      TextStyle(color: p.inkFaint, fontSize: 12.5, fontWeight: FontWeight.w500);
}

class _GasRow extends StatelessWidget {
  const _GasRow({
    required this.name,
    required this.total,
    required this.average,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final num total;
  final num average;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    TextStyle figure({bool strong = false}) => TextStyle(
      color: strong ? p.ink : p.inkSoft,
      fontSize: 14,
      fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
      fontFeatures: AppPalette.figures,
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
            decoration: BoxDecoration(
              color: selected ? p.sunken : p.sunken.withValues(alpha: 0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(name, style: figure(strong: selected)),
                ),
                Expanded(
                  child: Text(
                    total.toStringAsFixed(2),
                    textAlign: TextAlign.right,
                    style: figure(strong: true),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    average.toStringAsFixed(2),
                    textAlign: TextAlign.right,
                    style: figure(),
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
