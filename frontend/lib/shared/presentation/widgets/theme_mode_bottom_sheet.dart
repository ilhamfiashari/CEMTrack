import '../../../imports.dart';
import '../../domain/entities/activity_log_entity.dart';
import '../../domain/usecases/report_activity_usecase.dart';

/// Bottom sheet pemilih mode tampilan (Terang / Gelap / Ikuti Sistem),
/// dipakai bersama oleh Profile user maupun Profile admin.
class ThemeModeBottomSheet extends StatelessWidget {
  const ThemeModeBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ThemeModeBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: sl<ThemeCubit>(),
      builder: (context, currentMode) {
        final theme = Theme.of(context);
        final textColor = theme.colorScheme.onSurface;
        final greyColor = theme.colorScheme.onSurfaceVariant;

        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsDisplayMode,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l10n.themeModeSheetSubtitle,
                  style: TextStyle(fontSize: 12, color: greyColor),
                ),
                const SizedBox(height: 16),
                _buildOption(
                  context: context,
                  icon: Icons.light_mode_outlined,
                  label: l10n.themeModeLightLabel,
                  description: l10n.themeModeLightDesc,
                  mode: ThemeMode.light,
                  currentMode: currentMode,
                ),
                _buildOption(
                  context: context,
                  icon: Icons.dark_mode_outlined,
                  label: l10n.themeModeDarkLabel,
                  description: l10n.themeModeDarkDesc,
                  mode: ThemeMode.dark,
                  currentMode: currentMode,
                ),
                _buildOption(
                  context: context,
                  icon: Icons.brightness_auto_outlined,
                  label: l10n.themeModeSystemLabel,
                  description: l10n.themeModeSystemDesc,
                  mode: ThemeMode.system,
                  currentMode: currentMode,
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
    required IconData icon,
    required String label,
    required String description,
    required ThemeMode mode,
    required ThemeMode currentMode,
  }) {
    final selected = mode == currentMode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = theme.colorScheme.onSurface;
    final greyColor = theme.colorScheme.onSurfaceVariant;
    final unselectedBorder = theme.colorScheme.outlineVariant;
    final unselectedIcon = theme.colorScheme.onSurfaceVariant;
    final unselectedRadio = theme.colorScheme.onSurfaceVariant;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        sl<ThemeCubit>().changeTheme(mode);
        sl<ReportActivityUseCase>().call(
          type: ActivityLogType.settingsChange,
          description: 'Mengubah mode tampilan menjadi $label',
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
            Icon(
              icon,
              color: selected ? theme.colorScheme.primary : unselectedIcon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(fontSize: 12, color: greyColor),
                  ),
                ],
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
