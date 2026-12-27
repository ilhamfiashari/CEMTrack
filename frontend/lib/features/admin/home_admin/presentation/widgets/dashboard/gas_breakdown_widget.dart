import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';

/// Total emisi per gas, dibagi menurut bahan bakar.
///
/// Satu tabel menggantikan donut "distribusi" dan kartu "total" yang dulu
/// menampilkan angka yang sama dua kali. Batang di atasnya menunjukkan porsi
/// tiap gas; CO₂ hampir selalu dominan, jadi porsi kecil dibaca di tabel.
class GasBreakdownSection extends StatelessWidget {
  final AdminDashboardResponse data;

  const GasBreakdownSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final gases = [
      ('CO₂', p.co2, data.totalEmissionsKg['co2']),
      ('CH₄', p.ch4, data.totalEmissionsKg['ch4']),
      ('N₂O', p.n2o, data.totalEmissionsKg['n2o']),
    ];
    final sum = gases.fold<double>(0, (s, g) => s + (g.$3?.total ?? 0));

    final headStyle = TextStyle(
      color: p.inkFaint,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
    );
    Widget number(num? value, {bool strong = false}) => Text(
      (value ?? 0).toStringAsFixed(2),
      textAlign: TextAlign.right,
      style: TextStyle(
        color: strong ? p.ink : p.inkSoft,
        fontSize: 14,
        fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
        fontFeatures: AppPalette.figures,
      ),
    );
    TableRow row(List<Widget> cells, {bool last = false, bool head = false}) =>
        TableRow(
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: p.line)),
          ),
          children: [
            for (final (i, cell) in cells.indexed)
              Padding(
                padding: EdgeInsets.only(
                  left: i == 0 ? 0 : 8,
                  top: head ? 0 : 13,
                  bottom: head ? 9 : 13,
                ),
                child: cell,
              ),
          ],
        );

    return AppPanel(
      title: l10n.adminTotalEmissionPerGas,
      subtitle: l10n.adminGasTableSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 10,
              child: sum <= 0
                  ? ColoredBox(color: p.sunken)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (index, gas) in gases.indexed)
                          if ((gas.$3?.total ?? 0) > 0) ...[
                            if (index > 0) const SizedBox(width: 2),
                            Expanded(
                              flex: ((gas.$3!.total / sum) * 1000).ceil().clamp(
                                1,
                                1000,
                              ),
                              child: ColoredBox(color: gas.$2),
                            ),
                          ],
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 20),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(1.25),
              1: FlexColumnWidth(),
              2: FlexColumnWidth(),
              3: FlexColumnWidth(),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              row(head: true, [
                Text(l10n.adminGasColumn, style: headStyle),
                Text('Diesel', textAlign: TextAlign.right, style: headStyle),
                Text(
                  l10n.adminFuelGasoline,
                  textAlign: TextAlign.right,
                  style: headStyle,
                ),
                Text(
                  l10n.statisticsTotalRowLabel,
                  textAlign: TextAlign.right,
                  style: headStyle,
                ),
              ]),
              for (final (index, gas) in gases.indexed)
                row(last: index == gases.length - 1, [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      AppLegend(color: gas.$2, label: gas.$1),
                      Text(
                        sum > 0
                            ? '${((gas.$3?.total ?? 0) / sum * 100).toStringAsFixed(1)}%'
                            : '0%',
                        style: TextStyle(
                          color: p.inkFaint,
                          fontSize: 12.5,
                          fontFeatures: AppPalette.figures,
                        ),
                      ),
                    ],
                  ),
                  number(gas.$3?.diesel),
                  number(gas.$3?.bensin),
                  number(gas.$3?.total, strong: true),
                ]),
            ],
          ),
        ],
      ),
    );
  }
}
