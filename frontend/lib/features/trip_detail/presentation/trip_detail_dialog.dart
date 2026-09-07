import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../imports.dart';
import '../domain/entities/trip_detail_entity.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';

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
                            _RoutePreviewMap(detail: state.detail!),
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

/// Preview rute INTERAKTIF pakai flutter_map (tile OpenStreetMap gratis,
/// tanpa API key). Menggambar polyline dari route_points asli - tidak perlu
/// di-downsample seperti dulu (batas 2083 karakter itu cuma berlaku untuk
/// URL gambar statis Geoapify, tidak relevan lagi untuk polyline vektor
/// lokal).
///
/// Kalau jejak GPS yang tersimpan TIDAK ADA atau cuma segelintir titik
/// (< [_sparseRouteThreshold] - trip lama sebelum kolom route_points ada,
/// data demo/seed, atau GPS gagal sempat merekam banyak titik), titik yang
/// ada (atau garis lurus start-end kalau kosong sama sekali) dikirim
/// sebagai waypoints ke Geoapify Routing API supaya rute yang digambar
/// tetap mengikuti jalan asli, bukan garis lurus/nyaris-lurus. Trip dengan
/// jejak GPS padat (hasil rekaman normal, biasanya ratusan titik) tidak
/// perlu ini - titik GPS aslinya sendiri sudah mengikuti jalan. Garis lurus
/// cuma dipakai sebagai fallback paling akhir kalau panggilan routing itu
/// sendiri gagal (mis. tidak ada koneksi).
///
/// Tombol "Buka di Google Maps" di bawah tetap jalan normal terlepas dari
/// berhasil-tidaknya preview ini.
class _RoutePreviewMap extends StatefulWidget {
  final TripDetailEntity detail;

  const _RoutePreviewMap({required this.detail});

  @override
  State<_RoutePreviewMap> createState() => _RoutePreviewMapState();
}

class _RoutePreviewMapState extends State<_RoutePreviewMap> {
  /// Di bawah jumlah titik ini, jejak route_points dianggap terlalu jarang
  /// untuk divisualisasikan apa adanya (celah antar titik terlalu lebar,
  /// jadi kelihatan seperti garis lurus/patah-patah kasar) - dibantu
  /// Routing API alih-alih digambar mentah-mentah.
  static const _sparseRouteThreshold = 5;

  Future<List<RoutePointEntity>>? _routedPathFuture;

  @override
  void initState() {
    super.initState();

    final detail = widget.detail;
    final hasCoords = detail.startLat != null &&
        detail.startLng != null &&
        detail.endLat != null &&
        detail.endLng != null;

    if (hasCoords && detail.routePoints.length < _sparseRouteThreshold) {
      final waypoints = detail.routePoints.length >= 2
          ? detail.routePoints
          : [
              RoutePointEntity(lat: detail.startLat!, lng: detail.startLng!),
              RoutePointEntity(lat: detail.endLat!, lng: detail.endLng!),
            ];
      _routedPathFuture = _fetchRoutedPath(waypoints);
    }
  }

  /// Minta rute yang mengikuti jaringan jalan asli dari Geoapify Routing
  /// API, melewati seluruh [waypoints] secara berurutan (titik GPS asli
  /// kalau ada meski jarang, atau cuma start+end kalau tidak ada sama
  /// sekali) - lihat penjelasan [_sparseRouteThreshold] di atas untuk
  /// kapan ini dipanggil.
  ///
  /// Pakai Dio polos (bukan DioClient) karena ini panggilan ke API pihak
  /// ketiga, bukan endpoint backend sendiri - tidak butuh base URL atau
  /// token bearer punya app.
  Future<List<RoutePointEntity>> _fetchRoutedPath(
    List<RoutePointEntity> waypoints,
  ) async {
    final waypointsParam =
        waypoints.map((p) => '${p.lat},${p.lng}').join('|');

    final response = await Dio().get<Map<String, dynamic>>(
      'https://api.geoapify.com/v1/routing',
      queryParameters: {
        'waypoints': waypointsParam,
        'mode': 'drive',
        'apiKey': CommonConstants.geoapifyApiKey,
      },
    );

    final features = response.data?['features'] as List?;
    final geometry = features?.first['geometry'] as Map<String, dynamic>?;
    final coordinates = geometry?['coordinates'] as List?;
    if (coordinates == null || coordinates.isEmpty) {
      throw Exception('Rute kosong dari Geoapify');
    }

    // Geometry rute dari Geoapify berupa MultiLineString (tiap leg jadi
    // satu segmen list-of-[lng,lat] terpisah) kalau ada beberapa leg, atau
    // LineString (satu list-of-[lng,lat] langsung) kalau cuma satu leg -
    // ratakan keduanya jadi satu urutan titik.
    final isMultiLine =
        coordinates.first is List && (coordinates.first as List).first is List;
    final segments = isMultiLine ? coordinates : [coordinates];

    final points = <RoutePointEntity>[
      for (final segment in segments)
        for (final coord in segment as List)
          RoutePointEntity(
            lat: (coord[1] as num).toDouble(),
            lng: (coord[0] as num).toDouble(),
          ),
    ];

    if (points.length < 2) throw Exception('Rute tidak valid dari Geoapify');
    return points;
  }

  /// [routedOverride] diisi kalau rute jalan asli sudah berhasil didapat
  /// dari [_fetchRoutedPath] (trip tanpa jejak, atau jejaknya jarang) -
  /// menang atas titik lain manapun karena ini yang paling "mengikuti
  /// jalan". Kalau null (belum selesai, gagal, atau memang tidak perlu
  /// dipanggil karena jejaknya sudah padat), jatuh balik ke route_points
  /// asli kalau ada, atau garis lurus start-end sebagai fallback terakhir.
  List<LatLng>? _resolvePoints(List<RoutePointEntity>? routedOverride) {
    final detail = widget.detail;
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

    final routePoints = routedOverride ??
        (detail.hasRoute
            ? detail.routePoints
            : [
                RoutePointEntity(lat: startLat, lng: startLng),
                RoutePointEntity(lat: endLat, lng: endLng),
              ]);
    return [for (final p in routePoints) LatLng(p.lat, p.lng)];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final detail = widget.detail;
    final hasCoords = detail.startLat != null &&
        detail.startLng != null &&
        detail.endLat != null &&
        detail.endLng != null;

    if (!hasCoords) return const SizedBox.shrink();

    final start = LatLng(detail.startLat!, detail.startLng!);
    final end = LatLng(detail.endLat!, detail.endLng!);

    if (_routedPathFuture == null) {
      return _RouteMapView(
        points: _resolvePoints(null)!,
        start: start,
        end: end,
      );
    }

    // Sambil menunggu Geoapify Routing API, tampilkan placeholder loading
    // dulu daripada langsung nampilkan garis lurus lalu "meloncat" ke rute
    // asli begitu respons datang.
    return FutureBuilder<List<RoutePointEntity>>(
      future: _routedPathFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _MapLoadingPlaceholder(isDark: isDark);
        }

        // snapshot.data null di sini berarti panggilan routing gagal
        // (snapshot.error) - _resolvePoints otomatis jatuh balik ke garis
        // lurus start-end, popup tetap tampil normal.
        return _RouteMapView(
          points: _resolvePoints(snapshot.data)!,
          start: start,
          end: end,
        );
      },
    );
  }
}

class _MapLoadingPlaceholder extends StatelessWidget {
  final bool isDark;

  const _MapLoadingPlaceholder({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 500 / 280,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
          child: const Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Warna garis & marker dipertahankan sama persis dengan versi gambar
/// statis Geoapify sebelumnya (biru untuk garis rute, merah untuk titik
/// awal, hijau untuk titik akhir), supaya tidak ada perubahan visual selain
/// interaktivitasnya.
class _RouteMapView extends StatelessWidget {
  final List<LatLng> points;
  final LatLng start;
  final LatLng end;

  const _RouteMapView({
    required this.points,
    required this.start,
    required this.end,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: AspectRatio(
        aspectRatio: 500 / 280,
        child: FlutterMap(
          options: MapOptions(
            initialCameraFit: CameraFit.coordinates(
              coordinates: points,
              padding: const EdgeInsets.all(28),
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.smart_emission_tracker',
            ),
            PolylineLayer(
              polylines: [
                Polyline(
                  points: points,
                  color: const Color(0xFF2563EB),
                  strokeWidth: 4,
                ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: start,
                  width: 32,
                  height: 32,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFFDC2626),
                    size: 32,
                  ),
                ),
                Marker(
                  point: end,
                  width: 32,
                  height: 32,
                  alignment: Alignment.topCenter,
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFF16A34A),
                    size: 32,
                  ),
                ),
              ],
            ),
            // RichAttributionWidget (bukan SimpleAttributionWidget) - yang
            // terakhir SELALU menampilkan teks "flutter_map | © ..." penuh
            // dan permanen menutupi sudut peta. RichAttributionWidget
            // default-nya cuma ikon kecil yang baru menampilkan teks
            // atribusi saat disentuh - tetap memenuhi syarat wajib atribusi
            // OpenStreetMap tanpa mengganggu tampilan peta.
            const RichAttributionWidget(
              alignment: AttributionAlignment.bottomRight,
              showFlutterMapAttribution: false,
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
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
