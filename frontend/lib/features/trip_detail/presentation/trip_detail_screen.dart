import 'dart:async';

import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';

import '../../../imports.dart';
import '../domain/entities/trip_detail_entity.dart';
import 'cubit/trip_detail_cubit.dart';
import 'cubit/trip_detail_state.dart';

/// Layar "Rute Perjalanan" - dibuka dari tap item di "Riwayat Perjalanan"
/// (tab Riwayat). Menampilkan peta dengan jalur GPS yang benar-benar
/// dilalui (bukan garis lurus), marker awal/akhir, dan ringkasan
/// jarak/durasi/kecepatan.
///
/// Catatan V1: warna rute solid (belum gradasi per kecepatan seperti
/// referensi desain) dan tile peta tetap terang di kedua mode (OSM standar
/// tidak punya varian gelap bawaan) - cuma UI di sekitar peta (tombol,
/// panel bawah) yang menyesuaikan tema.
class TripDetailScreen extends StatefulWidget {
  final int tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  MapController? _mapController;
  bool _routeDrawn = false;

  // Plugin peta (flutter_osm_plugin) yang dipakai di sini punya history
  // crash di web (lihat komentar _drawRoute) - kalau onMapIsReady tidak
  // pernah terpanggil dalam waktu wajar, area peta diganti fallback statis
  // supaya info jarak/durasi/kecepatan di panel bawah TETAP kepakai
  // (tidak ikut ngeblank cuma gara-gara petanya gagal), bukan biarkan
  // seluruh layar nyangkut nunggu widget peta yang sudah rusak.
  bool _mapReady = false;
  bool _mapFailed = false;
  bool _mapInitAttempted = false;
  Timer? _mapReadyTimeout;

  @override
  void initState() {
    super.initState();
    context.read<TripDetailCubit>().fetchDetail(widget.tripId);
  }

  @override
  void dispose() {
    _mapReadyTimeout?.cancel();
    _mapController?.dispose();
    super.dispose();
  }

  Future<void> _drawRoute(TripDetailEntity detail) async {
    final controller = _mapController;
    if (controller == null || _routeDrawn || !detail.hasRoute) return;
    _routeDrawn = true;

    final points = detail.routePoints
        .map((p) => GeoPoint(latitude: p.lat, longitude: p.lng))
        .toList();

    await controller.drawRoadManually(
      points,
      const RoadOption(
        roadColor: kPrimaryColor,
        roadWidth: 6,
        zoomInto: true,
      ),
    );

    if (detail.startLat != null && detail.startLng != null) {
      await controller.addMarker(
        GeoPoint(latitude: detail.startLat!, longitude: detail.startLng!),
        markerIcon: const MarkerIcon(
          iconWidget: _RouteEndpointBadge(
            color: Color(0xFF2563EB),
            icon: Icons.play_arrow_rounded,
          ),
        ),
      );
    }

    if (detail.endLat != null && detail.endLng != null) {
      await controller.addMarker(
        GeoPoint(latitude: detail.endLat!, longitude: detail.endLng!),
        markerIcon: const MarkerIcon(
          iconWidget: _RouteEndpointBadge(
            color: colorSuccess,
            icon: Icons.flag_rounded,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final panelColor = isDark ? const Color(0xFF14162A) : Colors.white;

    return Scaffold(
      backgroundColor: isDark ? colorBlackSolid : const Color(0xFFF8FAFC),
      body: BlocConsumer<TripDetailCubit, TripDetailState>(
        listener: (context, state) {
          if (state.detail == null || _mapInitAttempted) return;
          _mapInitAttempted = true;

          // flutter_osm_plugin (lewat flutter_osm_web) pernah kejadian
          // merusak render seluruh halaman di web (bukan cuma area
          // petanya) - lihat komentar _MapFailedFallback. Daripada
          // beresiko itu terjadi lagi, di web MapController sengaja TIDAK
          // dibuat sama sekali, langsung fallback statis. Di Android/iOS
          // (bukan web) peta tetap dicoba seperti biasa.
          if (kIsWeb) {
            setState(() => _mapFailed = true);
            return;
          }

          final detail = state.detail!;
          final initLat = detail.startLat ?? detail.endLat ?? -2.5;
          final initLng = detail.startLng ?? detail.endLng ?? 118.0;

          setState(() {
            _mapController = MapController.withPosition(
              initPosition: GeoPoint(latitude: initLat, longitude: initLng),
            );
          });

          _mapReadyTimeout = Timer(const Duration(seconds: 6), () {
            if (mounted && !_mapReady) {
              setState(() => _mapFailed = true);
            }
          });
        },
        builder: (context, state) {
          if (state.isLoading && state.detail == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.detail == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  state.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: textColor),
                ),
              ),
            );
          }

          final detail = state.detail;
          if (detail == null || (!_mapFailed && _mapController == null)) {
            return const SizedBox.shrink();
          }

          return Stack(
            children: [
              Positioned.fill(
                child: _mapFailed || _mapController == null
                    ? const _MapFailedFallback()
                    : OSMFlutter(
                        controller: _mapController!,
                        osmOption: const OSMOption(
                          zoomOption: ZoomOption(initZoom: 15, minZoomLevel: 4),
                        ),
                        onMapIsReady: (isReady) {
                          if (!isReady) return;
                          _mapReadyTimeout?.cancel();
                          if (mounted && !_mapReady) {
                            setState(() => _mapReady = true);
                          }
                          _drawRoute(detail);
                        },
                      ),
              ),
              if (!_mapFailed && !detail.hasRoute)
                const Positioned(
                  top: 100,
                  left: 24,
                  right: 24,
                  child: _InfoBanner(
                    text: 'Rute perjalanan tidak tersedia untuk trip ini.',
                  ),
                ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _CircleIconButton(
                    icon: Icons.arrow_back,
                    onTap: () => context.pop(),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                  decoration: BoxDecoration(
                    color: panelColor,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .15),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _RouteTimeline(detail: detail),
                      const SizedBox(height: 20),
                      _StatGrid(detail: detail),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RouteEndpointBadge extends StatelessWidget {
  final Color color;
  final IconData icon;

  const _RouteEndpointBadge({required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Icon(icon, color: Colors.white, size: 18),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CircleIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }
}

/// Tampil kalau widget peta (flutter_osm_plugin) tidak selesai inisialisasi
/// dalam waktu wajar - plugin ini punya riwayat crash di web (lihat
/// komentar di _TripDetailScreenState). Info jarak/durasi/kecepatan di
/// panel bawah tetap ditampilkan seperti biasa di luar widget ini.
class _MapFailedFallback extends StatelessWidget {
  const _MapFailedFallback();

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

    return Container(
      color: isDark ? const Color(0xFF14162A) : Colors.grey.shade200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.map_outlined,
                size: 40,
                color: isDark ? Colors.white38 : Colors.grey.shade500),
            const SizedBox(height: 8),
            Text(
              kIsWeb
                  ? 'Peta belum didukung di versi web'
                  : 'Peta gagal dimuat',
              style: TextStyle(
                  color: isDark ? Colors.white60 : Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  final String text;

  const _InfoBanner({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Colors.white, fontSize: 12),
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
              const SizedBox(height: 18),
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
