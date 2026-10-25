import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Kartu section berlabel (mis. "Akun & Keamanan", "Preferensi") dipakai di
/// Profil dan Pengaturan - SATU gaya yang sama di mobile maupun desktop
/// (DashboardColors, sama seperti kartu section di Riwayat/Statistik/
/// Kendaraan Saya) supaya ukuran/warna/jarak antar kartu tidak lagi beda-
/// beda tergantung menu atau lebar layar.
class ProfileCardWidget extends StatelessWidget {
  final String label;
  final Widget child;

  const ProfileCardWidget({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    // Sengaja TIDAK ada jarak "leading" bawaan di sini lagi - kartu ini
    // dipakai berdampingan dua kolom di Profil desktop (lihat _SidebarColumn
    // di DesktopProfileDashboard), dan jarak leading 20px yang dulu ada di
    // sini bikin kartu pertama kolom kanan mulai lebih rendah dari kartu
    // banner di kolom kiri sebelahnya (padahal keduanya harus rata atas).
    // Jarak ANTAR kartu yang ditumpuk sekarang jadi tanggung jawab pemanggil
    // (SizedBox eksplisit di antara ProfileCardWidget, bukan bawaan widget
    // ini) - lihat semua pemakaiannya (ProfileWidget mobile,
    // DesktopProfileDashboard, SettingsWidget).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: DashboardColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: DashboardColors.cardBackground,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: DashboardColors.border),
            boxShadow: isDark
                ? null
                : const [
                    BoxShadow(
                        color: Color(0x0A0F172A),
                        blurRadius: 18,
                        offset: Offset(0, 5)),
                  ],
          ),
          clipBehavior: Clip.antiAlias,
          // Material transparan di antara kartu berwarna dan ListTile di dalamnya:
          // tanpa ini ripple/efek tekan ListTile dilukis di Material ANCESTOR
          // yang tertutup warna kartu (tidak terlihat), dan Flutter 3.47 menolaknya
          // dengan assertion.
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ],
    );
  }
}
