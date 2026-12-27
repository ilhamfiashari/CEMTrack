import '../../../core/settings/unit_prefs_cubit.dart';
import '../../../imports.dart';
import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/report_activity_usecase.dart';

/// Pemilih bahasa, dipakai di halaman masuk, header, dan Pengaturan.
class LanguageDialog extends StatelessWidget {
  const LanguageDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const LanguageDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _ChoiceDialog<String>(
      title: l10n.languagePickerTitle,
      options: [
        (value: 'id', label: l10n.languageIndonesian, description: null),
        (value: 'en', label: l10n.languageEnglish, description: null),
      ],
      selected: context.watch<LocaleCubit>().state.languageCode,
      logPrefix: 'Mengubah bahasa menjadi',
      onSelected: (code) =>
          context.read<LocaleCubit>().changeLocale(Locale(code)),
    );
  }
}

/// Pemilih mode tampilan: Terang, Gelap, atau Ikuti Sistem.
class ThemeModeDialog extends StatelessWidget {
  const ThemeModeDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const ThemeModeDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: sl<ThemeCubit>(),
      builder: (context, mode) => _ChoiceDialog<ThemeMode>(
        title: l10n.settingsDisplayMode,
        options: [
          (
            value: ThemeMode.light,
            label: l10n.themeModeLightLabel,
            description: l10n.themeModeLightDesc,
          ),
          (
            value: ThemeMode.dark,
            label: l10n.themeModeDarkLabel,
            description: l10n.themeModeDarkDesc,
          ),
          (
            value: ThemeMode.system,
            label: l10n.themeModeSystemLabel,
            description: l10n.themeModeSystemDesc,
          ),
        ],
        selected: mode,
        logPrefix: 'Mengubah mode tampilan menjadi',
        onSelected: sl<ThemeCubit>().changeTheme,
      ),
    );
  }
}

/// Pemilih satuan jarak dan emisi.
class MeasurementUnitDialog extends StatelessWidget {
  const MeasurementUnitDialog({super.key});

  static Future<void> show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => const MeasurementUnitDialog(),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<UnitPrefsCubit, MeasurementUnit>(
      bloc: sl<UnitPrefsCubit>(),
      builder: (context, unit) => _ChoiceDialog<MeasurementUnit>(
        title: l10n.settingsUnit,
        subtitle: l10n.settingsUnitSheetSubtitle,
        options: [
          (
            value: MeasurementUnit.metric,
            label: l10n.settingsUnitMetricLabel,
            description: l10n.settingsUnitMetricDesc,
          ),
          (
            value: MeasurementUnit.imperial,
            label: l10n.settingsUnitImperialLabel,
            description: l10n.settingsUnitImperialDesc,
          ),
        ],
        selected: unit,
        logPrefix: 'Mengubah satuan menjadi',
        onSelected: sl<UnitPrefsCubit>().change,
      ),
    );
  }
}

/// Satu pilihan dari beberapa; langsung berlaku dan menutup saat dipilih.
class _ChoiceDialog<T> extends StatelessWidget {
  const _ChoiceDialog({
    required this.title,
    this.subtitle,
    required this.options,
    required this.selected,
    required this.logPrefix,
    required this.onSelected,
  });

  final String title;
  final String? subtitle;
  final List<({T value, String label, String? description})> options;
  final T selected;

  /// Awal kalimat di riwayat aktivitas akun, disambung nama pilihannya.
  final String logPrefix;
  final ValueChanged<T> onSelected;

  void _choose(BuildContext context, T value) {
    if (value != selected) {
      onSelected(value);
      final label = options.firstWhere((o) => o.value == value).label;
      sl<ReportActivityUseCase>().call(
        type: ActivityLogType.settingsChange,
        description: '$logPrefix $label',
      );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return AppDialog(
      title: title,
      subtitle: subtitle,
      maxWidth: 400,
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          side: BorderSide(color: p.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: RadioGroup<T>(
          groupValue: selected,
          onChanged: (value) {
            if (value != null) _choose(context, value);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, option) in options.indexed) ...[
                if (i > 0) const Divider(),
                RadioListTile<T>(
                  value: option.value,
                  contentPadding: const EdgeInsets.fromLTRB(8, 2, 16, 2),
                  title: Text(
                    option.label,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: option.description == null
                      ? null
                      : Text(
                          option.description!,
                          style: TextStyle(
                            color: p.inkSoft,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
