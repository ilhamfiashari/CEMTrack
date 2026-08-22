import 'dart:math' as math;

import 'package:url_launcher/url_launcher.dart';

import '../../../imports.dart';
import '../domain/entities/trip_detail_entity.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';

/// Popup "Rute Perjalanan" - dibuka dari tap item di "Riwayat Perjalanan"
/// (tab Riwayat). Menampilkan ringkasan satu trip (alamat, jarak, durasi,
/// kecepatan), preview rute berupa GAMBAR STATIS, plus tombol buka rute
/// interaktif di app Google Maps eksternal.
///
/// Sengaja TIDAK menanam widget peta INTERAKTIF (flutter_osm_plugin) di
/// sini - percobaan sebelumnya (baik versi layar penuh maupun ini) berujung
/// blank/crash, baik di build web maupun APK Android asli. Preview-nya
/// dirender sebagai gambar PNG statis (lewat staticmap.openstreetmap.de,
/// layanan OSM gratis tanpa API key) - jauh lebih andal karena cuma
/// Image.network biasa, bukan platform-view peta yang rewel.
class TripDetailDialog extends StatefulWidget {
  final int tripId;

  const TripDetailDialog({super.key, required this.tripId});

  static Future<void> show(BuildContext context, {required int tripId}) {
    return showDialog(
      context: context,
      builder: (_) => BlocProvider(
        create: (context) => sl<TripDetailCubit>()..fetchDetail(tripId),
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
      // luar layar.
      child: ConstrainedBox(
        constraints: BoxConstraints(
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
                            _RoutePreviewImage(detail: state.detail!),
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

/// Preview rute berupa gambar PNG statis dari Geoapify Static Maps API
/// (free tier, 3.000 credit/hari - lihat CommonConstants.geoapifyApiKey).
/// Menggambar polyline asli dari route_points (di-downsample kalau
/// kepanjangan supaya URL-nya tidak melebihi batas 2083 karakter per
/// overlay dari Geoapify), dengan fallback ke garis lurus start-end kalau
/// trip lama belum punya route_points tersimpan.
///
/// Catatan: kalau API key habis kuota/API berubah, errorBuilder di bawah
/// cuma nampilkan placeholder, tidak pernah crash popup-nya. Tombol "Buka
/// di Google Maps" di bawah tetap jalan normal terlepas dari
/// berhasil-tidaknya preview ini.
class _RoutePreviewImage extends StatelessWidget {
  final TripDetailEntity detail;

  const _RoutePreviewImage({required this.detail});

  /// [pixelRatio] = MediaQuery.devicePixelRatio layar - gambar diminta
  /// dalam resolusi fisik layar (bukan cuma ukuran logis 500x280), supaya
  /// tidak buram waktu di-stretch ke lebar dialog di layar HDPI/retina.
  /// zoom dihitung dari targetPx yang SUDAH dikali pixelRatio ini, jadi
  /// area geografis yang tampil tetap sama - cuma detail visualnya lebih
  /// tajam, bukan zoom-in ke area yang lebih sempit.
  String? _staticMapUrl(double pixelRatio) {
    final startLat = detail.startLat;
    final startLng = detail.startLng;
    final endLat = detail.endLat;
    final endLng = detail.endLng;

    if (startLat == null ||
        startLng == null ||
        endLat == null ||
        endLng == null) {
      return null;
    }

    const baseWidth = 500.0;
    const baseHeight = 280.0;
    final width = baseWidth * pixelRatio;
    final height = baseHeight * pixelRatio;

    final routePoints = detail.hasRoute
        ? _downsample(detail.routePoints, 40)
        : [
            RoutePointEntity(lat: startLat, lng: startLng),
            RoutePointEntity(lat: endLat, lng: endLng),
          ];
    final pathCoords =
        routePoints.map((p) => '${p.lng},${p.lat}').join(',');

    final bounds = _boundsOf(routePoints);
    final centerLat = (bounds.minLat + bounds.maxLat) / 2;
    final centerLng = (bounds.minLng + bounds.maxLng) / 2;
    final zoom = _zoomToFit(bounds, width: width, height: height);

    // '#' pada warna hex wajib di-encode manual (bukan bagian yang aman
    // dibiarkan mentah di query string), separator lain (';', ':', ',',
    // '|') sengaja dibiarkan sesuai contoh resmi dokumentasi Geoapify.
    final lineColor = Uri.encodeComponent('#2563eb');
    final startColor = Uri.encodeComponent('#dc2626');
    final endColor = Uri.encodeComponent('#16a34a');

    // linewidth & marker size juga dalam pixel FISIK gambar yang diminta -
    // ikut dikali pixelRatio, supaya ukuran visualnya di layar (setelah
    // di-downscale balik ke ukuran logis 500x280) tetap konsisten,
    // bukan malah jadi setengah lebih kecil di layar HDPI.
    final lineWidth = (4 * pixelRatio).round();
    final markerSize = (32 * pixelRatio).round();

    return 'https://maps.geoapify.com/v1/staticmap'
        '?style=osm-bright'
        '&width=${width.round()}&height=${height.round()}'
        '&center=lonlat:$centerLng,$centerLat'
        '&zoom=$zoom'
        '&geometry=polyline:$pathCoords;linecolor:$lineColor;linewidth:$lineWidth'
        '&marker=lonlat:$startLng,$startLat;color:$startColor;size:$markerSize'
        '|lonlat:$endLng,$endLat;color:$endColor;size:$markerSize'
        '&apiKey=${CommonConstants.geoapifyApiKey}';
  }

  List<RoutePointEntity> _downsample(
      List<RoutePointEntity> points, int maxCount) {
    if (points.length <= maxCount) return points;

    final step = (points.length / maxCount).ceil();
    return [
      for (var i = 0; i < points.length; i += step) points[i],
      points.last,
    ];
  }

  _Bounds _boundsOf(List<RoutePointEntity> points) {
    var minLat = points.first.lat, maxLat = points.first.lat;
    var minLng = points.first.lng, maxLng = points.first.lng;
    for (final p in points) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lng < minLng) minLng = p.lng;
      if (p.lng > maxLng) maxLng = p.lng;
    }
    return _Bounds(minLat: minLat, maxLat: maxLat, minLng: minLng, maxLng: maxLng);
  }

  /// Hitung level zoom terbesar (paling "dekat") yang tetap memuat seluruh
  /// bounding box rute dalam frame gambar - pakai proyeksi Web Mercator
  /// standar (sama seperti dipakai OSM/Google Maps/Mapbox), bukan sekadar
  /// nebak dari jarak lurus. Tanpa ini, rute yang membentang jauh gampang
  /// keluar frame (titik awal/akhir jadi tidak kelihatan sama sekali).
  int _zoomToFit(_Bounds b, {required double width, required double height}) {
    // Faktor keamanan supaya titik awal/akhir tidak nempel/kepotong di
    // pinggir gambar - marker sendiri (bukan cuma titik lat/lng-nya) punya
    // ukuran visual (32px), jadi butuh margin lebih longgar dari sekadar
    // bounding box titiknya.
    const padding = 1.6;

    double latRad(double lat) => lat * math.pi / 180;
    double latFraction(double lat) {
      final sinLat = math.sin(latRad(lat));
      return 0.5 - math.log((1 + sinLat) / (1 - sinLat)) / (4 * math.pi);
    }

    final latFractionDiff =
        (latFraction(b.minLat) - latFraction(b.maxLat)).abs();
    final lngFractionDiff = ((b.maxLng - b.minLng) / 360).abs();

    double zoomForFraction(double fraction, double targetPx) {
      if (fraction <= 0) return 20;
      // Geoapify pakai asumsi ukuran tile 512px per level zoom (bukan 256px
      // standar OSM/Leaflet) - dikonfirmasi lewat percobaan langsung
      // (zoom hasil hitung dari basis 256px selalu 1 level kelewat dekat,
      // markernya kepotong di pinggir frame).
      return math.log(targetPx / 512 / fraction) / math.ln2;
    }

    final latZoom = zoomForFraction(latFractionDiff, height / padding);
    final lngZoom = zoomForFraction(lngFractionDiff, width / padding);

    return math.min(latZoom, lngZoom).floor().clamp(1, 18);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    // Clamp ke 3x - lewat itu ukuran gambar makin besar tanpa tambahan
    // ketajaman yang kelihatan bedanya, cuma bikin request lebih berat.
    final pixelRatio = MediaQuery.of(context).devicePixelRatio.clamp(1.0, 3.0);
    final url = _staticMapUrl(pixelRatio);

    if (url == null) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 500 / 280,
        child: Image.network(
          url,
          fit: BoxFit.cover,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          },
          errorBuilder: (context, error, stackTrace) => Container(
            color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.map_outlined,
                      color: isDark ? Colors.white38 : Colors.grey.shade400),
                  const SizedBox(height: 4),
                  Text(
                    'Preview peta tidak tersedia',
                    style: TextStyle(
                        fontSize: 11,
                        color:
                            isDark ? Colors.white38 : Colors.grey.shade500),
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
                Text(label,
                    style: TextStyle(fontSize: 10, color: greyColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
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

class _Bounds {
  final double minLat;
  final double maxLat;
  final double minLng;
  final double maxLng;

  const _Bounds({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.maxLng,
  });
}
