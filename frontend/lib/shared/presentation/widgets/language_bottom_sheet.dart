import '../../../imports.dart';
import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/report_activity_usecase.dart';

/// Bottom sheet pemilih bahasa (Indonesia/Inggris) - pola yang sama persis
/// dengan [ThemeModeBottomSheet], dipakai bersama oleh Pengaturan sisi User
/// maupun Admin.
class LanguageBottomSheet extends StatelessWidget {
  const LanguageBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const LanguageBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, currentLocale) {
        final theme = Theme.of(context);
        final textColor = theme.colorScheme.onSurface;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.languagePickerTitle,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
                _buildOption(
                  context: context,
                  label: l10n.languageIndonesian,
                  locale: const Locale('id'),
                  currentLocale: currentLocale,
                ),
                _buildOption(
                  context: context,
                  label: l10n.languageEnglish,
                  locale: const Locale('en'),
                  currentLocale: currentLocale,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOption({
    required BuildContext context,
    required String label,
    required Locale locale,
    required Locale currentLocale,
  }) {
    final selected = locale.languageCode == currentLocale.languageCode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;
    final unselectedBorder = theme.colorScheme.outlineVariant;
    final unselectedRadio = theme.colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        context.read<LocaleCubit>().changeLocale(locale);
        sl<ReportActivityUseCase>().call(
          type: ActivityLogType.settingsChange,
          description: 'Mengubah bahasa menjadi $label',
        );
        context.pop();
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primary.withAlpha(isDark ? 30 : 15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? theme.colorScheme.primary : unselectedBorder,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off_outlined,
              color: selected ? theme.colorScheme.primary : unselectedRadio,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
