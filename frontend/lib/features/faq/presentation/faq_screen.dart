import 'package:smart_emission_tracker/imports.dart';

import 'faq_view.dart';

/// Halaman "Bantuan & FAQ" untuk tautan langsung.
class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPage(
      title: l10n.settingsFaq,
      navigation: AppBottomBar(
        destinations: userDestinations(l10n, short: true),
        selectedIndex: 5,
        onSelected: (index) =>
            index == 5 ? context.pop() : context.go(Routes.home, extra: index),
      ),
      child: const FaqView(),
    );
  }
}
