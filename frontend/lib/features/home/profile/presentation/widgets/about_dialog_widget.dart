import '../../../../../imports.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

/// Popup "Tentang Aplikasi"; isinya diatur admin.
class AboutDialogWidget extends StatefulWidget {
  const AboutDialogWidget({super.key});

  static void show(BuildContext context) => showDialog<void>(
    context: context,
    builder: (_) => BlocProvider<ProfileBloc>(
      create: (_) => sl(),
      child: const AboutDialogWidget(),
    ),
  );

  @override
  State<AboutDialogWidget> createState() => _AboutDialogWidgetState();
}

class _AboutDialogWidgetState extends State<AboutDialogWidget> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() =>
      context.read<ProfileBloc>().add(const ProfileEvent.getAbout());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final body = TextStyle(color: p.inkSoft, fontSize: 14, height: 1.55);

    return AppDialog(
      title: l10n.settingsAbout,
      maxWidth: 460,
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          final about = state.aboutApp;
          return AppListBody(
            isLoading: state.isLoading,
            hasError: about == null,
            isEmpty: false,
            onRetry: _load,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CemTrackEmblem(size: 56),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CemTrackWordmark(fontSize: 22),
                          const SizedBox(height: 6),
                          Text(
                            '${l10n.profileVersionPrefix}${about?.version}',
                            style: TextStyle(color: p.inkSoft, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text('${about?.description}', style: body),
                const SizedBox(height: 18),
                for (final (title, description) in [
                  (
                    l10n.profileFeaturePantauEmisiTitle,
                    l10n.profileFeaturePantauEmisiDesc,
                  ),
                  (l10n.profileFeatureFuelTitle, l10n.profileFeatureFuelDesc),
                  (
                    l10n.profileFeatureHistoryTitle,
                    l10n.profileFeatureHistoryDesc,
                  ),
                  (l10n.profileFeatureDataTitle, l10n.profileFeatureDataDesc),
                ]) ...[
                  const Divider(),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(description, style: body.copyWith(fontSize: 13.5)),
                  const SizedBox(height: 12),
                ],
                const Divider(),
                const SizedBox(height: 14),
                Text(
                  '© ${DateTime.now().year} ${about?.appName}'
                  '${l10n.profileCopyrightSuffix}',
                  style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
