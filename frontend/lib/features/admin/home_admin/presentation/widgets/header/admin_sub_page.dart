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

  /// Tombol kembali, hanya di layar tanpa sidebar.
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final showBack = onBack != null && MediaQuery.sizeOf(context).width < 1024;
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            AppPanel.pagePadding(context) +
            EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (showBack) ...[
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).backButtonTooltip,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  const SizedBox(width: 4),
                ],
                Expanded(
                  child: AdminPageHeader(title: title, subtitle: subtitle),
                ),
              ],
            ),
            const SizedBox(height: 22),
            ...children,
          ],
        ),
      ),
    );
  }
}
