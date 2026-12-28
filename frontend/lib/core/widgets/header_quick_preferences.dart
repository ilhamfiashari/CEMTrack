import '../../imports.dart';
import '../../shared/presentation/widgets/preference_dialogs.dart';

/// The small actions of a header, held together in one capsule.
class HeaderActions extends StatelessWidget {
  const HeaderActions({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: p.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Row(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
  }
}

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
          ThemeMode.light => AppIcons.sun,
          ThemeMode.dark => AppIcons.moon,
          ThemeMode.system => AppIcons.circleHalf,
        };
        return Tooltip(
          message: AppLocalizations.of(context)!.settingsDisplayMode,
          child: IconButton(
            onPressed: () => ThemeModeDialog.show(context),
            icon: Icon(icon),
            color: AppPalette.of(context).inkSoft,
            iconSize: compact ? 20 : 21,
            constraints: BoxConstraints.tightFor(
              width: compact ? 34 : 40,
              height: compact ? 40 : 42,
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
        icon: const Icon(AppIcons.globeHemisphereEast),
        color: AppPalette.of(context).inkSoft,
        iconSize: compact ? 20 : 21,
        constraints: BoxConstraints.tightFor(
          width: compact ? 34 : 40,
          height: compact ? 40 : 42,
        ),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
