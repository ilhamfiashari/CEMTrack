import '../../../imports.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';
import 'widgets/trip_detail_panel.dart';

/// Popup "Rute Perjalanan" - dibuka dari tap item di "Riwayat Perjalanan"
/// (tab Riwayat). Menampilkan ringkasan satu trip (alamat, jarak, durasi,
/// kecepatan), preview rute INTERAKTIF (bisa di-pinch-zoom/geser) pakai
/// flutter_map, plus tombol buka rute di app Google Maps eksternal.
///
/// Sebelumnya preview ini gambar PNG statis dari Geoapify Static Maps API -
/// diganti karena percobaan peta interaktif jaman flutter_osm_plugin dulu
/// (baik versi layar penuh maupun popup ini) berujung blank/crash di web
/// maupun APK Android. flutter_map dirender sebagai widget Flutter murni
/// (bukan platform-view/iframe seperti flutter_osm_plugin), dan sudah
/// terbukti stabil di dashboard (lihat DashboardWidget) untuk kasus yang
/// sama persis - jadi risiko itu seharusnya tidak berulang di sini.
///
/// Geoapify Routing API TETAP dipakai (lihat [_fetchRoutedPath]) untuk
/// trip dengan jejak GPS jarang/kosong - itu urusan mendapatkan GEOMETRI
/// rute yang mengikuti jalan asli, terpisah dari cara merender-nya.
class TripDetailDialog extends StatefulWidget {
  final int tripId;

  const TripDetailDialog({super.key, required this.tripId});

  /// [asAdmin] dipakai saat dialog ini dibuka dari Manajemen User/Kendaraan
  /// (admin melihat perjalanan milik user lain) - lewat endpoint
  /// `/admin/chem-track/{id}` alih-alih endpoint self-service biasa yang
  /// discope ke akun yang sedang login sendiri.
  static Future<void> show(
    BuildContext context, {
    required int tripId,
    bool asAdmin = false,
  }) {
    return showDialog(
      context: context,
      builder: (_) => BlocProvider(
        create: (context) =>
            sl<TripDetailCubit>()..fetchDetail(tripId, asAdmin: asAdmin),
        child: TripDetailDialog(tripId: tripId),
      ),
    );
  }

  @override
  State<TripDetailDialog> createState() => _TripDetailDialogState();
}

class _TripDetailDialogState extends State<TripDetailDialog> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Dialog(
      backgroundColor: isDark ? const Color(0xFF14162A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      // Konten popup ini (gambar preview rute + timeline + stat grid +
      // tombol) bisa lebih tinggi dari layar di HP yang lebih pendek -
      // batasi tinggi popup ke sebagian layar, dan biarkan bagian body-nya
      // (bukan header) yang scroll kalau kepanjangan, daripada overflow ke
      // luar layar. maxWidth sebelumnya tidak ada sama sekali - popup ini
      // jadi melebar hampir sepanjang layar di desktop lebar, jauh lebih
      // lebar dari popup lain (Ubah Password/Tentang Aplikasi/dst).
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 640,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: BlocBuilder<TripDetailCubit, TripDetailState>(
            builder: (context, state) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.tripRouteDialogTitle,
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: textColor),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: greyColor, size: 20),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state.isLoading && state.detail == null)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          else if (state.errorMessage != null &&
                              state.detail == null)
                            Text(
                              state.errorMessage!,
                              style: TextStyle(color: greyColor),
                            )
                          else if (state.detail != null)
                            TripDetailPanel(detail: state.detail!),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
