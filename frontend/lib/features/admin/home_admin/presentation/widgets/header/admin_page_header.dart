import 'package:smart_emission_tracker/core/widgets/fit_title.dart';
import '../../../../../../imports.dart';
import 'admin_header_controls.dart';

/// Header satu-satunya (judul+subjudul kiri, [AdminHeaderTrailing] kanan)
/// dipakai di SETIAP tab admin (Dashboard, Manajemen User, Kendaraan,
/// Laporan AI) - sebelumnya tiap halaman punya ukuran font judul/subjudul
/// sendiri-sendiri (24px vs 30px vs 32px, dst.) yang beda-beda satu sama
/// lain DAN beda dari sisi User. Ukuran di sini SAMA PERSIS dengan
/// [AppHeaderBar] milik sisi User (judul 28px/22px, subjudul 13px, subjudul
/// cuma tampil di layar lebar) supaya benar-benar konsisten, bukan cuma
/// mirip.
class AdminPageHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onPeriodChanged;

  const AdminPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 760;
        final textColor =
            ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);
        final mutedColor =
            ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);

        final titleColumn = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FitTitle(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: wide ? 28 : 20,
                height: 1.05,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            if (wide) ...[
              const SizedBox(height: 5),
              Text(subtitle, style: TextStyle(color: mutedColor, fontSize: 13)),
            ],
          ],
        );

        final trailing = AdminHeaderTrailing(
          onPeriodChanged: onPeriodChanged,
          compact: !wide,
        );

        // Satu baris SELALU (judul di kiri, kontrol di kanan) - sama persis
        // dengan [AppHeaderBar] milik sisi User, yang tidak pernah menumpuk
        // judul di atas kontrol jadi 2 baris. Sebelumnya di layar sempit
        // widget ini memisahkan jadi Column (judul, lalu kontrol di bawahnya)
        // supaya tidak overflow - itu memang menghindari overflow tapi
        // hasilnya jadi kelihatan beda/tidak proporsional dibanding User.
        // Sekarang overflow-nya dihindari dengan cara yang sama seperti User:
        // meringkas kontrolnya sendiri (lihat `compact` di
        // [AdminHeaderTrailing]/[AdminPeriodDropdown]), bukan memisah baris.
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleColumn),
            SizedBox(width: wide ? 12 : 8),
            trailing,
          ],
        );
      },
    );
  }
}
