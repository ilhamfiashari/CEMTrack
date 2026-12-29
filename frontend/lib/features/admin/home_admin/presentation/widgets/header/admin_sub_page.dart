import '../../../../../../imports.dart';
import 'admin_page_header.dart';

/// Halaman di bawah Pengaturan admin: judul, lalu panel-panelnya.
class AdminSubPage extends StatelessWidget {
  const AdminSubPage({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    required this.children,
  });

  final String title;
  final String subtitle;

  /// Kembali ke Pengaturan, juga di layar bersidebar: sidebar tidak punya
  /// baris untuk halaman ini.
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminPageHeader(title: title, subtitle: subtitle, onBack: onBack),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}
