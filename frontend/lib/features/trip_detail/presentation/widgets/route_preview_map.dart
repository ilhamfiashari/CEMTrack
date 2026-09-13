import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../imports.dart';
import '../../domain/entities/trip_detail_entity.dart';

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
/// Dipakai bersama oleh [TripDetailDialog] dan kartu "Peta Perjalanan
/// Terakhir" di beranda, supaya keduanya menggambar rute dengan cara yang
/// identik.
class RoutePreviewMap extends StatefulWidget {
  final TripDetailEntity detail;

  const RoutePreviewMap({super.key, required this.detail});

  @override
  State<RoutePreviewMap> createState() => _RoutePreviewMapState();
}

class _RoutePreviewMapState extends State<RoutePreviewMap> {
  /// Di bawah jumlah titik ini, jejak route_points dianggap terlalu jarang
  /// untuk divisualisasikan apa adanya (celah antar titik terlalu lebar,
  /// jadi kelihatan seperti garis lurus/patah-patah kasar) - dibantu
  /// Routing API alih-alih digambar mentah-mentah.
  static const _sparseRouteThreshold = 5;

  Future<List<RoutePointEntity>>? _routedPathFuture;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(covariant RoutePreviewMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.detail.id != widget.detail.id) _prepare();
  }

  void _prepare() {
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
    } else {
      _routedPathFuture = null;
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
    return ClipRRect(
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
    );
  }
}

/// Warna garis & marker dipertahankan sama persis dengan versi gambar
/// statis Geoapify sebelumnya (biru untuk garis rute, merah untuk titik
/// awal, hijau untuk titik akhir), supaya tidak ada perubahan visual selain
/// interaktivitasnya.
class _RouteMapView extends StatefulWidget {
  final List<LatLng> points;
  final LatLng start;
  final LatLng end;

  const _RouteMapView({
    required this.points,
    required this.start,
    required this.end,
  });

  @override
  State<_RouteMapView> createState() => _RouteMapViewState();
}

class _RouteMapViewState extends State<_RouteMapView> {
  final _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  /// Trip dengan jarak nyaris nol (start & end di titik yang sama, atau
  /// gagal merekam pergerakan sama sekali) membuat `CameraFit.coordinates`
  /// menerima bounding box seluas nol - flutter_map lalu diam-diam jatuh
  /// balik ke initialCenter BAWAAN PAKET-nya (di suatu tempat dekat Kyiv,
  /// bukan lokasi trip sama sekali) alih-alih benar-benar memusatkan ke
  /// titik yang diberikan. Deteksi kasus ini dan pusatkan manual ke titik
  /// itu dengan zoom tetap, alih-alih memaksakan CameraFit yang gagal.
  bool get _isDegenerate {
    final points = widget.points;
    if (points.length < 2) return true;
    const epsilon = 0.0001; // ~11 meter
    final first = points.first;
    return points.every((p) =>
        (p.latitude - first.latitude).abs() < epsilon &&
        (p.longitude - first.longitude).abs() < epsilon);
  }

  void _changeZoom(bool zoomIn) {
    final camera = _mapController.camera;
    _mapController.move(camera.center, camera.zoom + (zoomIn ? 1 : -1));
  }

  @override
  Widget build(BuildContext context) {
    final points = widget.points;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            // Gestur sentuh/scroll dimatikan di semua peta app ini - lihat
            // catatan yang sama di dashboard_widget.dart. Zoom lewat tombol
            // +/- di pojok kiri atas saja.
            options: _isDegenerate
                ? MapOptions(
                    initialCenter: points.first,
                    initialZoom: 15,
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                  )
                : MapOptions(
                    initialCameraFit: CameraFit.coordinates(
                      coordinates: points,
                      padding: const EdgeInsets.all(28),
                    ),
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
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
                    point: widget.start,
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
                    point: widget.end,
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
          Positioned(
            top: 8,
            left: 8,
            child: Material(
              color: Colors.white,
              elevation: 2,
              borderRadius: BorderRadius.circular(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Perbesar peta',
                      onPressed: () => _changeZoom(true),
                      icon: const Icon(Icons.add, size: 16),
                    ),
                  ),
                  const SizedBox(width: 22, child: Divider(height: 1)),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      tooltip: 'Perkecil peta',
                      onPressed: () => _changeZoom(false),
                      icon: const Icon(Icons.remove, size: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
