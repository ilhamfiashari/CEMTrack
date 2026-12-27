import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_screen.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/widgets/notification_bell_button.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/widgets/profile_header_button.dart';
import 'package:smart_emission_tracker/core/widgets/header_quick_preferences.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Header satu-satunya (judul+subjudul, lonceng notifikasi, avatar profil)
/// dipakai di SETIAP tab (Beranda, Pengukuran Emisi, Riwayat, Statistik,
/// Kendaraan Saya, Profil, Pengaturan) - baik posisi/ukuran maupun perilaku
/// lonceng & avatarnya cuma didefinisikan SEKALI di sini. Kalau ada yang
/// perlu diperbaiki lagi nanti (dropdown, badge, dst.), cukup ubah widget
/// ini - tidak perlu menyalin perbaikan yang sama ke tiap halaman satu per
/// satu seperti sebelumnya.
///
/// Kotak pencarian di pojok kanan atas sebelumnya ada di sini - dihapus atas
/// permintaan langsung (dianggap tidak diperlukan di semua 7 menu utama).
class AppHeaderBar extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;
  final Object? notificationRefreshToken;

  const AppHeaderBar({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.onVehiclesTap,
    this.notificationRefreshToken,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final titleColumn = AppPageTitle(
          title: title,
          subtitle: subtitle,
          wide: wide,
        );

        final bell = NotificationBellButton(
          onOpenAll: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const NotificationScreen())),
          refreshToken: notificationRefreshToken,
        );

        final profile = ProfileHeaderButton(
          onProfileTap: onProfileTap,
          onHistoryTap: onHistoryTap,
          onVehiclesTap: onVehiclesTap,
          // Tombol trigger avatar diringkas jadi lingkaran polos (tanpa
          // nama+peran) di layar sempit - kombinasi lonceng+avatar+teks nama
          // sebelumnya bisa overflow di HP sempit (mis. 360-375px, ukuran
          // umum banyak Android). Panel dropdown yang terbuka tetap
          // menampilkan nama lengkap seperti biasa.
          compact: !wide,
        );

        if (!wide) {
          return Row(
            children: [
              Expanded(child: titleColumn),
              const SizedBox(width: 10),
              bell,
              const SizedBox(width: 2),
              const HeaderThemeModeButton(compact: true),
              const SizedBox(width: 2),
              const HeaderLanguageButton(compact: true),
              const SizedBox(width: 8),
              profile,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: titleColumn),
            const SizedBox(width: 12),
            bell,
            const SizedBox(width: 4),
            const HeaderThemeModeButton(),
            const SizedBox(width: 4),
            const HeaderLanguageButton(),
            const SizedBox(width: 10),
            profile,
          ],
        );
      },
    );
  }
}
