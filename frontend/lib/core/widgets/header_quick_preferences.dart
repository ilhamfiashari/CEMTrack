import '../../imports.dart';
import '../../shared/presentation/widgets/preference_dialogs.dart';

/// Aksi preferensi yang selalu terlihat di header. Dipakai oleh area User dan
/// Admin agar penggantian tampilan/bahasa tidak tersembunyi di dropdown profil.
class HeaderThemeModeButton extends StatelessWidget {
  const HeaderThemeModeButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      bloc: sl<ThemeCubit>(),
      builder: (context, mode) {
        final icon = switch (mode) {
          ThemeMode.light => Icons.light_mode_outlined,
          ThemeMode.dark => Icons.dark_mode_outlined,
          ThemeMode.system => Icons.brightness_auto_outlined,
        };
        return Tooltip(
          message: AppLocalizations.of(context)!.settingsDisplayMode,
          child: IconButton(
            onPressed: () => ThemeModeDialog.show(context),
            icon: Icon(icon),
            color: AppPalette.of(context).inkSoft,
            iconSize: compact ? 21 : 22,
            constraints: BoxConstraints.tightFor(
              width: compact ? 38 : 42,
              height: compact ? 38 : 42,
            ),
            padding: EdgeInsets.zero,
          ),
        );
      },
    );
  }
}

class HeaderLanguageButton extends StatelessWidget {
  const HeaderLanguageButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: AppLocalizations.of(context)!.settingsLanguage,
      child: IconButton(
        onPressed: () => LanguageDialog.show(context),
        icon: const Icon(Icons.language_rounded),
        color: AppPalette.of(context).inkSoft,
        iconSize: compact ? 21 : 22,
        constraints: BoxConstraints.tightFor(
          width: compact ? 38 : 42,
          height: compact ? 38 : 42,
        ),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
