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
    return Container(
      width: double.infinity,
      // Sejajar dengan tepi halaman tab lain.
      padding: AppPanel.pagePadding(context).copyWith(bottom: 14),
      color: AppPalette.of(context).ground,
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
