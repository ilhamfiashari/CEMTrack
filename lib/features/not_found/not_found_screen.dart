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
    return Scaffold(
      backgroundColor: colorWhite,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withAlpha(20),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.signpost_outlined,
                      size: 56,
                      color: kPrimaryColor,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    '404',
                    style: styleTextBlack(
                      weight: FontWeight.w800,
                      fontSize: 48,
                    ).copyWith(color: kPrimaryColor, height: 1),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Halaman Tidak Ditemukan',
                    textAlign: TextAlign.center,
                    style:
                        styleTextBlack(weight: FontWeight.w700, fontSize: 20),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Halaman yang kamu cari tidak tersedia atau sudah dipindahkan.',
                    textAlign: TextAlign.center,
                    style: styleTextGrey(fontSize: 14),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      // Kembali ke halaman terakhir yang berhasil terbuka
                      // sebelum rute ini (lewat riwayat browser) - berlaku
                      // sama untuk semua role (user/admin/superadmin) karena
                      // tidak bergantung pada satu tujuan tetap. Kalau tidak
                      // ada riwayat untuk ditelusuri (mis. link 404 dibuka
                      // langsung), baru jatuh ke halaman utama sesuai role.
                      onPressed: () => goBackInHistory(
                        () => context.go(Routes.splash),
                      ),
                      icon: const Icon(Icons.arrow_back, color: colorWhite),
                      label: const Text('Kembali'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        foregroundColor: colorWhite,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        textStyle: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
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
