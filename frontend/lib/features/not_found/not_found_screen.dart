import 'package:smart_emission_tracker/imports.dart';

import 'utils/go_back_history.dart';

/// Halaman fallback saat rute yang diminta tidak dikenali.
///
/// Sengaja tidak menampilkan detail teknis (mis. GoException) ke pengguna -
/// pesan error mentah hanya berguna untuk developer, bukan end user.
class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    return Scaffold(
      backgroundColor: p.ground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '404',
                    style: TextStyle(
                      color: p.accent,
                      fontSize: 72,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -2.5,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    l10n.notFoundTitle,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 24,
                      height: 1.25,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.notFoundText,
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    // Kembali ke halaman terakhir yang berhasil terbuka lewat
                    // riwayat browser. Tanpa riwayat (link 404 dibuka
                    // langsung), ke halaman utama sesuai role.
                    onPressed: () =>
                        goBackInHistory(() => context.go(Routes.splash)),
                    child: Text(l10n.notFoundBack),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
