import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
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
  final bool showPeriod;

  /// Untuk halaman yang tidak ada di menu bawah, dan halaman di bawahnya.
  final VoidCallback? onBack;

  const AdminPageHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onPeriodChanged,
    this.showPeriod = false,
    this.onBack,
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

        final trailing = AdminHeaderTrailing(
          onPeriodChanged: onPeriodChanged,
          showPeriod: showPeriod,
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
            if (onBack case final onBack?) HeaderBackButton(onPressed: onBack),
            Expanded(child: titleColumn),
            SizedBox(width: wide ? 12 : 8),
            trailing,
          ],
        );
      },
    );
  }
}
