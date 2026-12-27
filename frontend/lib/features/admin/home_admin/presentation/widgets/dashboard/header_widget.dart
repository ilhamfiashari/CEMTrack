import '../../../../../../imports.dart';
import '../header/admin_page_header.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AdminPageHeader(
      showPeriod: true,
      title: l10n.adminDashboardTitle,
      subtitle: l10n.adminDashboardSubtitle,
    );
  }
}
