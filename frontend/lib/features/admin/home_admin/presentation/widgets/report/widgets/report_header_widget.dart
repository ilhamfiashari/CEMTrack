import '../../../../../../../imports.dart';
import '../../header/admin_page_header.dart';

class ReportHeaderWidget extends StatelessWidget {
  const ReportHeaderWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Tanpa padding sendiri - margin luarnya sudah ditangani SEKALI oleh
    // AdminReportWidget (sama seperti Dashboard/Manajemen User/Kendaraan),
    // supaya tidak dobel dengan padding luar itu.
    return AdminPageHeader(
      title: l10n.adminReportHeaderTitle,
      subtitle: l10n.adminReportHeaderSubtitle,
    );
  }
}
