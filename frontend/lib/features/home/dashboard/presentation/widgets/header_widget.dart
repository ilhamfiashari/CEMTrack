import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Header mobile layar Pengukuran Emisi - cuma pembungkus warna/padding di
/// atas [AppHeaderBar], header bersama yang sama persis dipakai Beranda,
/// Riwayat, Statistik, dan Kendaraan Saya, supaya lonceng dan avatar selalu
/// berperilaku identik di semua tab.
class HeaderWidget extends StatelessWidget {
  final Object? notificationRefreshToken;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;

  const HeaderWidget({
    super.key,
    this.notificationRefreshToken,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.onVehiclesTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      width: double.infinity,
      // Disamakan dengan jarak tepi menu lain (Riwayat/Statistik/Kendaraan
      // Saya/Profil/Pengaturan, semua 28 kiri-kanan/22 atas) - sebelumnya 16
      // rata di sini, beda sendiri dari yang lain.
      padding: const EdgeInsets.fromLTRB(28, 22, 28, 18),
      color: isDark ? colorBlackSolid : colorWhite,
      child: AppHeaderBar(
        title: AppLocalizations.of(context)!.measurementTitle,
        subtitle: AppLocalizations.of(context)!.measurementSubtitleMobile,
        notificationRefreshToken: notificationRefreshToken,
        onProfileTap: onProfileTap,
        onHistoryTap: onHistoryTap,
        onVehiclesTap: onVehiclesTap,
      ),
    );
  }
}
