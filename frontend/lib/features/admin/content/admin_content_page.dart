import 'package:smart_emission_tracker/imports.dart';

/// Kerangka layar "Kelola Konten Aplikasi".
class AdminContentPage extends StatelessWidget {
  const AdminContentPage({
    super.key,
    required this.title,
    required this.embedded,
    this.action,
    this.footer = const [],
    required this.child,
  });

  final String title;

  /// Dibuka sebagai popup lewat AdminContentPopup: tanpa bilah navigasi.
  final bool embedded;
  final Widget? action;
  final List<Widget> footer;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppPage(
    title: title,
    actions: action == null ? null : [action!],
    footer: footer,
    navigation: embedded
        ? null
        : AppBottomBar(
            destinations: adminDestinations(
              AppLocalizations.of(context)!,
              short: true,
            ),
            // Dibuka dari Pengaturan, yang tidak ada di menu bawah.
            selectedIndex: -1,
            onSelected: (index) => context.go(Routes.adminHome, extra: index),
          ),
    child: child,
  );
}

/// Formulir di layar konten: penjelasan singkat, lalu kolom isiannya.
class AdminContentForm extends StatelessWidget {
  const AdminContentForm({
    super.key,
    required this.formKey,
    required this.intro,
    required this.children,
  });

  final GlobalKey<FormState> formKey;
  final String intro;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Form(
      key: formKey,
      child: AppPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AdminContentIntro(intro),
            for (final child in children) ...[
              const SizedBox(height: 18),
              child,
            ],
          ],
        ),
      ),
    ),
  );
}

class AdminContentIntro extends StatelessWidget {
  const AdminContentIntro(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    // Sebagian teksnya dipenggal untuk tata letak lama.
    text.replaceAll('\n', ' '),
    style: TextStyle(
      color: AppPalette.of(context).inkSoft,
      fontSize: 14,
      height: 1.5,
    ),
  );
}
