import 'package:url_launcher/url_launcher.dart';

import '../../../imports.dart';
import '../domain/entities/trip_detail_entity.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';
import 'widgets/route_preview_map.dart';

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
                          'Rute Perjalanan',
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
                          else if (state.detail != null) ...[
                            AspectRatio(
                              aspectRatio: 500 / 280,
                              child: RoutePreviewMap(detail: state.detail!),
                            ),
                            const SizedBox(height: 16),
                            _RouteTimeline(detail: state.detail!),
                            const SizedBox(height: 16),
                            _StatGrid(detail: state.detail!),
                            const SizedBox(height: 16),
                            _OpenInMapsButton(detail: state.detail!),
                          ],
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

class _RouteTimeline extends StatelessWidget {
  final TripDetailEntity detail;

  const _RouteTimeline({required this.detail});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final lineColor = isDark ? Colors.white24 : Colors.grey.shade300;
    final timeFormat = DateFormat('HH.mm');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            children: [
              const Icon(Icons.play_circle_fill,
                  color: Color(0xFF2563EB), size: 20),
              Container(width: 2, height: 28, color: lineColor),
              const Icon(Icons.flag_circle_rounded,
                  color: colorSuccess, size: 20),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    detail.startTime != null
                        ? timeFormat.format(detail.startTime!.toLocal())
                        : '-',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: textColor),
                  ),
                  const SizedBox(width: 8),
                  Text('Keberangkatan',
                      style: TextStyle(fontSize: 12, color: greyColor)),
                ],
              ),
              Text(
                detail.startLocationName ?? 'Lokasi tidak diketahui',
                style: const TextStyle(
                    color: Color(0xFF2563EB), fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Text(
                    detail.endTime != null
                        ? timeFormat.format(detail.endTime!.toLocal())
                        : '-',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: textColor),
                  ),
                  const SizedBox(width: 8),
                  Text('Tiba',
                      style: TextStyle(fontSize: 12, color: greyColor)),
                ],
              ),
              Text(
                detail.endLocationName ?? 'Lokasi tidak diketahui',
                style: const TextStyle(
                    color: colorSuccess, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  final TripDetailEntity detail;

  const _StatGrid({required this.detail});

  @override
  Widget build(BuildContext context) {
    final hours = detail.durationMinutes ~/ 60;
    final minutes = detail.durationMinutes % 60;
    final durationLabel = hours > 0 ? '${hours}j ${minutes}m' : '${minutes}m';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.location_on_outlined,
                label: 'Jarak',
                value: '${detail.distanceKm.toStringAsFixed(2)} km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.timer_outlined,
                label: 'Durasi',
                value: durationLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.speed_rounded,
                label: 'Kecepatan Rata-rata',
                value: '${detail.avgSpeedKmh.toStringAsFixed(0)} km/jam',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatTile(
                icon: Icons.speed_rounded,
                label: 'Kecepatan Maks',
                value: '${detail.maxSpeedKmh.toStringAsFixed(0)} km/jam',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: kPrimaryColor.withAlpha(20),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: kPrimaryColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: textColor)),
                Text(label, style: TextStyle(fontSize: 10, color: greyColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OpenInMapsButton extends StatelessWidget {
  final TripDetailEntity detail;

  const _OpenInMapsButton({required this.detail});

  bool get _hasCoordinates =>
      detail.startLat != null &&
      detail.startLng != null &&
      detail.endLat != null &&
      detail.endLng != null;

  Future<void> _openMaps(BuildContext context) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&origin=${detail.startLat},${detail.startLng}'
      '&destination=${detail.endLat},${detail.endLng}'
      '&travelmode=driving',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!launched && context.mounted) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Tidak bisa membuka Google Maps.',
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: WidgetElevatedButton(
        label: 'Buka di Google Maps',
        isLoading: false,
        onPressed: _hasCoordinates ? () => _openMaps(context) : () {},
        labelStyle: styleTextWhite(),
      ),
    );
  }
}
