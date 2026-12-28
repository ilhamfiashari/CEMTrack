import '../../../../../../../imports.dart';
import '../../../../domain/models/ai_report_model.dart';

/// Pengaruh tiap faktor pada model, bensin dan diesel berdampingan.
///
/// Nilainya berasal dari analisis SHAP saat model dilatih dan tidak berubah
/// mengikuti periode; itu yang dikatakan subjudulnya.
class XaiFactorsWidget extends StatelessWidget {
  final AiReportModel data;
  const XaiFactorsWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final groups = [
      _FactorGroup(title: l10n.adminFuelTypeBensin, factors: data.xaiBensin),
      _FactorGroup(title: l10n.adminFuelTypeDiesel, factors: data.xaiDiesel),
    ];
    return AppPanel(
      icon: AppDuotone.brain,
      title: l10n.adminXaiFactorsTitle,
      subtitle: l10n.adminXaiFactorsSource,
      child: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 720
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: groups[0]),
                  const SizedBox(width: 40),
                  Expanded(child: groups[1]),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [groups[0], const SizedBox(height: 24), groups[1]],
              ),
      ),
    );
  }
}

class _FactorGroup extends StatelessWidget {
  const _FactorGroup({required this.title, required this.factors});

  final String title;
  final List<XaiFeatureModel> factors;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final sorted = [...factors]..sort((a, b) => b.impact.compareTo(a.impact));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: TextStyle(
            color: p.ink,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        for (final factor in sorted) ...[
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  factor.feature,
                  style: TextStyle(color: p.inkSoft, fontSize: 13.5),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${(factor.impact * 100).round()}%',
                style: TextStyle(
                  color: p.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: factor.impact.clamp(0, 1),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: p.sunken,
            color: p.co2,
          ),
        ],
      ],
    );
  }
}
