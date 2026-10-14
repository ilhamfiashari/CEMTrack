import '../../../core/settings/unit_prefs_cubit.dart';
import '../../../imports.dart';
import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/report_activity_usecase.dart';

/// Pemilih satuan yang dipakai bersama oleh Pengaturan user dan admin.
class MeasurementUnitBottomSheet extends StatelessWidget {
  const MeasurementUnitBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const MeasurementUnitBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<UnitPrefsCubit, MeasurementUnit>(
      bloc: sl<UnitPrefsCubit>(),
      builder: (context, currentUnit) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.settingsUnit,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(l10n.settingsUnitSheetSubtitle,
                  style: styleTextGrey(fontSize: 12)),
              const SizedBox(height: 16),
              _UnitOption(
                icon: Icons.straighten_rounded,
                title: l10n.settingsUnitMetricLabel,
                subtitle: l10n.settingsUnitMetricDesc,
                unit: MeasurementUnit.metric,
                currentUnit: currentUnit,
              ),
              _UnitOption(
                icon: Icons.public_rounded,
                title: l10n.settingsUnitImperialLabel,
                subtitle: l10n.settingsUnitImperialDesc,
                unit: MeasurementUnit.imperial,
                currentUnit: currentUnit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UnitOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final MeasurementUnit unit;
  final MeasurementUnit currentUnit;

  const _UnitOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.unit,
    required this.currentUnit,
  });

  @override
  Widget build(BuildContext context) {
    final selected = unit == currentUnit;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        sl<UnitPrefsCubit>().change(unit);
        sl<ReportActivityUseCase>().call(
          type: ActivityLogType.settingsChange,
          description: 'Mengubah satuan menjadi $title',
        );
        context.pop();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? kPrimaryColor.withAlpha(15) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? kPrimaryColor : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? kPrimaryColor : Colors.grey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: styleTextGrey(fontSize: 12)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? kPrimaryColor : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }
}
