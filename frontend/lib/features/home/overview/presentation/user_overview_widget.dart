import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/eco_tips/presentation/widgets/eco_tip_carousel.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_cubit.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/cubit/trip_detail_state.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/trip_detail_dialog.dart';
import 'package:smart_emission_tracker/features/trip_detail/presentation/widgets/route_preview_map.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Beranda ringkas pengguna untuk web/desktop dan mobile.
///
/// Data angka, kendaraan, dan perjalanan diambil dari endpoint rekap yang
/// sama dengan halaman Riwayat. Peta di beranda bersifat ringkasan; tombol
/// "Mulai Pengukuran" memindahkan pengguna ke halaman tracking GPS penuh.
class UserOverviewWidget extends StatefulWidget {
  final VoidCallback onStartMeasurement;
  final VoidCallback onHistoryTap;
  final VoidCallback onProfileTap;
  final VoidCallback onVehiclesTap;

  const UserOverviewWidget({
    super.key,
    required this.onStartMeasurement,
    required this.onHistoryTap,
    required this.onProfileTap,
    required this.onVehiclesTap,
  });

  @override
  State<UserOverviewWidget> createState() => _UserOverviewWidgetState();
}

class _UserOverviewWidgetState extends State<UserOverviewWidget> {
  static const _jakartaCenter = LatLng(-6.2088, 106.8456);
  final MapController _mapController = MapController();
  LatLng? _currentLocation;

  @override
  void initState() {
    super.initState();
    context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());
    // Di web browser lokasi bisa diminta otomatis lewat prompt. Di mobile,
    // minta lokasi setelah pengguna menekan tombol agar tidak memunculkan
    // prompt izin saat halaman hanya sedang dibuka.
    if (kIsWeb) _locateUser();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _locateUser() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted) return;
      final location = LatLng(position.latitude, position.longitude);
      setState(() => _currentLocation = location);
      try {
        _mapController.move(location, 14);
      } catch (_) {
        // Peta belum siap; onMapReady akan memusatkan kamera nanti.
      }
    } catch (_) {
      // Izin lokasi opsional di beranda; tracking akan meminta ulang nanti.
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final background = isDark ? colorBlackSolid : DashboardColors.background;

    return ColoredBox(
      color: background,
      child: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          final numbers = _OverviewNumbers.from(state.recap);
          final visibleTrips = state.recap?.recentTrips ?? const [];
          return RefreshIndicator(
            onRefresh: () async {
              context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final desktop = constraints.maxWidth >= 1100;
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  // Disamakan dengan dashboard lain (Riwayat/Statistik/
                  // Kendaraan Saya/Profil/Pengaturan) - sebelumnya beda di
                  // mobile (16/16/16/32).
                  padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
                  child: Skeletonizer(
                    enabled: state.isLoading && state.recap == null,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppHeaderBar(
                          title: AppLocalizations.of(context)!.homeTitle,
                          subtitle: AppLocalizations.of(context)!.homeSubtitle,
                          onProfileTap: widget.onProfileTap,
                          onHistoryTap: widget.onHistoryTap,
                          onVehiclesTap: widget.onVehiclesTap,
                          totalTrips: numbers.totalTrips.toInt(),
                          vehicleCount: state.recap?.vehicles.length ?? 0,
                        ),
                        const SizedBox(height: 22),
                        _MetricGrid(
                          stats: state.recap?.weeklyStats,
                          numbers: numbers,
                        ),
                        const SizedBox(height: 18),
                        if (desktop)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 7,
                                child: Column(
                                  children: [
                                    _JourneyMapCard(
                                      onStartMeasurement:
                                          widget.onStartMeasurement,
                                      mapController: _mapController,
                                      currentLocation: _currentLocation,
                                      onLocate: _locateUser,
                                      latestTrip:
                                          state.recap?.recentTrips.firstOrNull,
                                      onMapReady: () {
                                        final location = _currentLocation;
                                        if (location != null) {
                                          _mapController.move(location, 14);
                                        }
                                      },
                                    ),
                                    const SizedBox(height: 18),
                                    _TodayEmissionCard(
                                      stats: state.recap?.weeklyStats,
                                      numbers: numbers,
                                    ),
                                    const SizedBox(height: 18),
                                    _RecentJourneyTable(
                                      trips: visibleTrips,
                                      onHistoryTap: widget.onHistoryTap,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                flex: 3,
                                child: Column(
                                  children: [
                                    _VehicleCard(
                                      vehicle: _activeVehicle(state.recap),
                                    ),
                                    const SizedBox(height: 18),
                                    _EmissionTargetCard(
                                      emissionGram: numbers.totalEmission,
                                    ),
                                    const SizedBox(height: 18),
                                    const _EcoTipCard(),
                                    const SizedBox(height: 18),
                                    _LatestTripsCard(
                                      trips: visibleTrips,
                                      onHistoryTap: widget.onHistoryTap,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          )
                        else
                          Column(
                            children: [
                              _JourneyMapCard(
                                onStartMeasurement: widget.onStartMeasurement,
                                mapController: _mapController,
                                currentLocation: _currentLocation,
                                onLocate: _locateUser,
                                latestTrip:
                                    state.recap?.recentTrips.firstOrNull,
                                onMapReady: () {
                                  final location = _currentLocation;
                                  if (location != null) {
                                    _mapController.move(location, 14);
                                  }
                                },
                              ),
                              const SizedBox(height: 14),
                              _VehicleCard(
                                vehicle: _activeVehicle(state.recap),
                              ),
                              const SizedBox(height: 14),
                              _EmissionTargetCard(
                                emissionGram: numbers.totalEmission,
                              ),
                              const SizedBox(height: 14),
                              _TodayEmissionCard(
                                stats: state.recap?.weeklyStats,
                                numbers: numbers,
                              ),
                              const SizedBox(height: 14),
                              const _EcoTipCard(),
                              const SizedBox(height: 14),
                              _LatestTripsCard(
                                trips: visibleTrips,
                                onHistoryTap: widget.onHistoryTap,
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  VehicleRecapEntity? _activeVehicle(HistoryRecapEntity? recap) {
    if (recap == null || recap.vehicles.isEmpty) return null;
    return recap.vehicles.firstWhere(
      (vehicle) => vehicle.isActive,
      orElse: () => recap.vehicles.first,
    );
  }
}

class _OverviewNumbers {
  final double totalTrips;
  final double totalDistance;
  final double totalEmission;
  final double co2;
  final double ch4;
  final double n2o;
  final double avgSpeed;

  const _OverviewNumbers({
    required this.totalTrips,
    required this.totalDistance,
    required this.totalEmission,
    required this.co2,
    required this.ch4,
    required this.n2o,
    required this.avgSpeed,
  });

  factory _OverviewNumbers.from(HistoryRecapEntity? recap) {
    final stats = recap?.weeklyStats;
    final trips = recap?.recentTrips ?? const <RecentTripEntity>[];
    final tripDistance = trips.fold<double>(
      0,
      (sum, trip) => sum + trip.distanceKm,
    );
    final tripEmission = trips.fold<double>(
      0,
      (sum, trip) => sum + trip.totalEmissionGram,
    );
    final tripCo2 = trips.fold<double>(0, (sum, trip) => sum + trip.co2Gram);
    final tripCh4 = trips.fold<double>(0, (sum, trip) => sum + trip.ch4Gram);
    final tripN2o = trips.fold<double>(0, (sum, trip) => sum + trip.n2oGram);
    final speedValues = trips
        .where((trip) => trip.durationMinutes > 0)
        .map((trip) => trip.distanceKm / trip.durationMinutes * 60)
        .toList();
    final tripSpeed = speedValues.isEmpty
        ? 0.0
        : speedValues.reduce((a, b) => a + b) / speedValues.length;

    double fallback(double? value, double alternative) =>
        value == null || value <= 0 ? alternative : value;

    return _OverviewNumbers(
      totalTrips: stats?.totalTrips.value ?? trips.length.toDouble(),
      totalDistance: fallback(stats?.totalDistance.value, tripDistance),
      totalEmission: fallback(stats?.totalEmission.value, tripEmission),
      co2: fallback(stats?.totalEmissionCo2Gram, tripCo2),
      ch4: fallback(stats?.totalEmissionCh4Gram, tripCh4),
      n2o: fallback(stats?.totalEmissionN2oGram, tripN2o),
      avgSpeed: fallback(stats?.avgSpeed.value, tripSpeed),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  final WeeklyStatsEntity? stats;
  final _OverviewNumbers numbers;

  const _MetricGrid({this.stats, required this.numbers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MiniStatCardGrid(cards: [
      MiniStatCard(
        icon: Icons.alt_route_rounded,
        iconColor: const Color(0xFF4F46E5),
        label: l10n.overviewTripsLabel,
        value: stats == null && numbers.totalTrips == 0
            ? '-'
            : numbers.totalTrips.toInt().toString(),
        unit: l10n.overviewTripsUnit,
        trendChangePct: stats?.totalTrips.changePct,
        trendLabel: l10n.adminTrendVsLastWeek,
      ),
      MiniStatCard(
        icon: Icons.route_rounded,
        iconColor: const Color(0xFF64748B),
        label: l10n.overviewDistanceLabel,
        value: stats == null && numbers.totalDistance == 0
            ? '-'
            : numbers.totalDistance.toStringAsFixed(1),
        unit: 'km',
        trendChangePct: stats?.totalDistance.changePct,
        trendLabel: l10n.adminTrendVsLastWeek,
      ),
      MiniStatCard(
        icon: Icons.eco_rounded,
        iconColor: colorSuccess,
        label: l10n.overviewEmissionLabel,
        value: stats == null && numbers.totalEmission == 0
            ? '-'
            : numbers.totalEmission.toStringAsFixed(1),
        unit: l10n.overviewGramUnit,
        trendChangePct: stats?.totalEmission.changePct,
        // Emisi itu kebalikan dari metrik lain - TURUN yang baik (lebih
        // sedikit polusi), jadi harus tetap hijau saat turun, bukan merah.
        trendGoodWhenUp: false,
        trendLabel: l10n.adminTrendVsLastWeek,
      ),
      MiniStatCard(
        icon: Icons.speed_rounded,
        iconColor: const Color(0xFF2563EB),
        label: l10n.overviewSpeedLabel,
        value: stats == null && numbers.avgSpeed == 0
            ? '-'
            : numbers.avgSpeed.toStringAsFixed(1),
        unit: l10n.overviewSpeedUnit,
        trendChangePct: stats?.avgSpeed.changePct,
        trendLabel: l10n.adminTrendVsLastWeek,
      ),
    ]);
  }
}

class _JourneyMapCard extends StatefulWidget {
  final VoidCallback onStartMeasurement;
  final MapController mapController;
  final LatLng? currentLocation;
  final VoidCallback onLocate;
  final VoidCallback onMapReady;
  final RecentTripEntity? latestTrip;

  const _JourneyMapCard({
    required this.onStartMeasurement,
    required this.mapController,
    required this.currentLocation,
    required this.onLocate,
    required this.onMapReady,
    required this.latestTrip,
  });

  @override
  State<_JourneyMapCard> createState() => _JourneyMapCardState();
}

class _JourneyMapCardState extends State<_JourneyMapCard> {
  TripDetailCubit? _cubit;

  @override
  void initState() {
    super.initState();
    _syncTrip();
  }

  @override
  void didUpdateWidget(covariant _JourneyMapCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latestTrip?.id != widget.latestTrip?.id) _syncTrip();
  }

  @override
  void dispose() {
    _cubit?.close();
    super.dispose();
  }

  void _syncTrip() {
    final tripId = widget.latestTrip?.id;
    if (tripId == null) return;
    _cubit ??= sl<TripDetailCubit>();
    _cubit!.fetchDetail(tripId);
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.latestTrip;
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;

    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                const _SectionIcon(
                    icon: Icons.my_location_rounded, color: Color(0xFF4F46E5)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.overviewMapTitle, style: _sectionTitleStyle()),
                      Text(
                        trip == null
                            ? l10n.overviewMapSubtitleEmpty
                            : l10n.overviewMapSubtitleTrip,
                        style: TextStyle(color: _mutedColor(), fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (MediaQuery.sizeOf(context).width >= 650)
                  OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.calendar_today_outlined, size: 15),
                    label:
                        Text(DateFormat('d MMM yyyy').format(DateTime.now())),
                  ),
              ],
            ),
          ),
          LayoutBuilder(builder: (context, cardConstraints) {
            // "Lihat Rute" + "Mulai Pengukuran" (dan "Lokasi Saya" di sudut
            // seberang) dulu SAMA-SAMA di-Positioned pada sudut kiri/kanan
            // bawah peta, tanpa saling tahu lebar satu sama lain - di kartu
            // sempit (mobile) kombinasi ketiganya lebih lebar dari kartu
            // itu sendiri, jadi saling tumpang tindih. Di bawah breakpoint
            // ini, tombol aksi (Lihat Rute/Mulai Pengukuran) dipindah jadi
            // baris biasa DI BAWAH peta (melebar penuh, lewat Expanded)
            // alih-alih dilapiskan di atas peta.
            // Pada lebar sekitar tablet kecil, tiga informasi lokasi dan
            // tombol aksi masih tidak punya ruang yang cukup bila dipaksa
            // tampil seperti desktop. Perhitungkan pula text scaling sistem.
            final narrow = cardConstraints.maxWidth < 760 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.15;

            final actionButtons = Row(
              mainAxisSize: narrow ? MainAxisSize.max : MainAxisSize.min,
              children: [
                if (trip != null) ...[
                  narrow
                      ? Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                TripDetailDialog.show(context, tripId: trip.id),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: ThemeCubit.isDarkActive
                                  ? const Color(0xFF15172A)
                                  : Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 14),
                            ),
                            icon: const Icon(Icons.alt_route_rounded, size: 18),
                            label: Text(l10n.overviewViewRoute),
                          ),
                        )
                      : OutlinedButton.icon(
                          onPressed: () =>
                              TripDetailDialog.show(context, tripId: trip.id),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: ThemeCubit.isDarkActive
                                ? const Color(0xFF15172A)
                                : Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 14),
                          ),
                          icon: const Icon(Icons.alt_route_rounded, size: 18),
                          label: Text(l10n.overviewViewRoute),
                        ),
                  const SizedBox(width: 10),
                ],
                narrow
                    ? Expanded(
                        child: FilledButton.icon(
                          onPressed: widget.onStartMeasurement,
                          style: FilledButton.styleFrom(
                            backgroundColor: kPrimaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 14),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: Text(l10n.overviewStartMeasurement),
                        ),
                      )
                    : FilledButton.icon(
                        onPressed: widget.onStartMeasurement,
                        style: FilledButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                        ),
                        icon: const Icon(Icons.play_arrow_rounded, size: 20),
                        label: Text(l10n.overviewStartMeasurement),
                      ),
              ],
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: MediaQuery.sizeOf(context).width >= 1100 ? 330 : 255,
                  child: Stack(
                    children: [
                      if (cubit != null)
                        BlocProvider<TripDetailCubit>.value(
                          value: cubit,
                          child: BlocBuilder<TripDetailCubit, TripDetailState>(
                            builder: (context, state) {
                              final detail = state.detail;
                              final hasCoords = detail != null &&
                                  detail.startLat != null &&
                                  detail.startLng != null &&
                                  detail.endLat != null &&
                                  detail.endLng != null;
                              // Trip lama/hasil seed tanpa lat-lng tersimpan tidak
                              // punya apa pun untuk digambar - jatuh balik ke peta
                              // GPS langsung daripada RoutePreviewMap yang akan
                              // merender kosong (SizedBox.shrink) untuk kasus ini.
                              if (hasCoords) {
                                return RoutePreviewMap(detail: detail);
                              }
                              return _LiveMap(
                                mapController: widget.mapController,
                                currentLocation: widget.currentLocation,
                                onMapReady: widget.onMapReady,
                              );
                            },
                          ),
                        )
                      else
                        _LiveMap(
                          mapController: widget.mapController,
                          currentLocation: widget.currentLocation,
                          onMapReady: widget.onMapReady,
                        ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withAlpha(8),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 16,
                        bottom: 16,
                        child: InkWell(
                          onTap: widget.onLocate,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: ThemeCubit.isDarkActive
                                  ? const Color(0xFF15172A)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              boxShadow: const [
                                BoxShadow(
                                    color: Colors.black12, blurRadius: 10),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.gps_fixed_rounded,
                                    color: kPrimaryColor, size: 17),
                                const SizedBox(width: 7),
                                Text(
                                  widget.currentLocation == null
                                      ? l10n.overviewMyLocation
                                      : l10n.overviewCurrentLocation,
                                  style: TextStyle(
                                      color: _textColor(),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Di kartu sempit, tombol aksi dipindah ke baris terpisah
                      // di bawah peta (lihat actionButtons setelah Stack ini) -
                      // tidak dilapiskan di sini lagi supaya tidak tumpang tindih
                      // dengan tombol "Lokasi Saya" di sudut seberang.
                      if (!narrow)
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: actionButtons,
                        ),
                    ],
                  ),
                ),
                if (narrow)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(15, 12, 15, 0),
                    child: actionButtons,
                  ),
              ],
            );
          }),
          LayoutBuilder(
            builder: (context, infoConstraints) {
              final compactInfo = infoConstraints.maxWidth < 760 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.15;
              final infos = [
                _MapInfo(
                  icon: Icons.trip_origin_rounded,
                  color: colorSuccess,
                  label: l10n.overviewStartLocation,
                  value: trip?.startLocationName ??
                      (trip != null
                          ? l10n.overviewLocationUnknown
                          : l10n.overviewNotStarted),
                ),
                _MapInfo(
                  icon: Icons.location_on_rounded,
                  color: colorDanger,
                  label: l10n.overviewEndLocation,
                  value: trip?.endLocationName ??
                      (trip != null
                          ? l10n.overviewLocationUnknown
                          : l10n.overviewNotFinished),
                ),
                _MapInfo(
                  icon: Icons.sensors_rounded,
                  color: colorSuccess,
                  label: l10n.overviewGpsStatus,
                  value: trip != null
                      ? l10n.overviewRouteSaved
                      : l10n.overviewReadyToUse,
                ),
              ];

              return Padding(
                padding: const EdgeInsets.all(15),
                child: compactInfo
                    ? Column(
                        children: [
                          for (var i = 0; i < infos.length; i++) ...[
                            infos[i],
                            if (i < infos.length - 1)
                              Divider(height: 24, color: _borderColor()),
                          ],
                        ],
                      )
                    : Row(
                        children: [
                          for (var i = 0; i < infos.length; i++) ...[
                            Expanded(child: infos[i]),
                            if (i < infos.length - 1) _verticalDivider(),
                          ],
                        ],
                      ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _verticalDivider() => Container(
        width: 1,
        height: 42,
        color: _borderColor(),
        margin: const EdgeInsets.symmetric(horizontal: 8),
      );
}

/// Peta GPS langsung (posisi pengguna saat ini) - ditampilkan selama belum
/// ada rute trip untuk dimuat, atau sebagai fallback kalau trip terakhir
/// belum punya detail (masih memuat/gagal).
class _LiveMap extends StatelessWidget {
  final MapController mapController;
  final LatLng? currentLocation;
  final VoidCallback onMapReady;

  const _LiveMap({
    required this.mapController,
    required this.currentLocation,
    required this.onMapReady,
  });

  void _changeZoom(bool zoomIn) {
    final camera = mapController.camera;
    mapController.move(camera.center, camera.zoom + (zoomIn ? 1 : -1));
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCenter: _UserOverviewWidgetState._jakartaCenter,
            initialZoom: 12,
            // Gestur sentuh/scroll dimatikan - lihat catatan yang sama di
            // dashboard_widget.dart. Zoom lewat tombol +/- di pojok saja.
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
            onMapReady: onMapReady,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.smart_emission_tracker',
            ),
            MarkerLayer(
              markers: currentLocation == null
                  ? const []
                  : [
                      Marker(
                        point: currentLocation!,
                        width: 46,
                        height: 46,
                        child: const Icon(Icons.location_on_rounded,
                            color: colorDanger, size: 42),
                      ),
                    ],
            ),
            const RichAttributionWidget(
              alignment: AttributionAlignment.bottomLeft,
              showFlutterMapAttribution: false,
              attributions: [
                TextSourceAttribution('OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        Positioned(
          top: 8,
          right: 8,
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
                    tooltip: AppLocalizations.of(context)!.overviewZoomIn,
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
                    tooltip: AppLocalizations.of(context)!.overviewZoomOut,
                    onPressed: () => _changeZoom(false),
                    icon: const Icon(Icons.remove, size: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapInfo extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MapInfo({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration:
              BoxDecoration(color: color.withAlpha(20), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 17),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(color: _mutedColor(), fontSize: 11)),
              Text(value,
                  style: TextStyle(
                      color: _textColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayEmissionCard extends StatelessWidget {
  final WeeklyStatsEntity? stats;
  final _OverviewNumbers numbers;

  const _TodayEmissionCard({this.stats, required this.numbers});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _SectionCard(
      title: l10n.overviewWeeklyEmissionTitle,
      subtitle: l10n.overviewWeeklyEmissionSubtitle,
      icon: Icons.eco_rounded,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final items = [
            _GasCard('CO₂', stats == null ? null : numbers.co2, colorSuccess,
                l10n.overviewGramUnit),
            _GasCard('CH₄', stats == null ? null : numbers.ch4,
                const Color(0xFF6D28D9), l10n.overviewGramUnit),
            _GasCard('N₂O', stats == null ? null : numbers.n2o,
                const Color(0xFF2563EB), l10n.overviewGramUnit),
          ];
          return Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: items[i]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GasCard extends StatelessWidget {
  final String label;
  final double? value;
  final Color color;
  final String unit;

  const _GasCard(this.label, this.value, this.color, this.unit);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withAlpha(24)),
      ),
      // Ikon, nama gas, dan nilai dibuat vertikal agar tidak menyisakan
      // kolom teks yang sangat sempit saat tiga kartu tampil berdampingan.
      // FittedBox menjaga nilai dan satuan selalu utuh dalam satu baris.
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(Icons.bubble_chart_rounded, color: color, size: 18),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value == null ? '-' : '${value!.toStringAsFixed(2)} $unit',
              maxLines: 1,
              style: TextStyle(
                color: _textColor(),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VehicleCard extends StatelessWidget {
  final VehicleRecapEntity? vehicle;

  const _VehicleCard({this.vehicle});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _SectionCard(
      title: l10n.overviewVehicleCardTitle,
      icon: Icons.directions_car_filled_rounded,
      action: TextButton(
        onPressed: () => AddVehicleDialog.show(context),
        child: Text(l10n.overviewManage),
      ),
      child: vehicle == null
          ? _EmptyPanel(
              icon: Icons.add_road_rounded,
              text: l10n.overviewNoVehicleText,
              onTap: () => AddVehicleDialog.show(context),
            )
          : Row(
              children: [
                Container(
                  width: 78,
                  height: 66,
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withAlpha(12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: vehicle!.photo != null && vehicle!.photo!.isNotEmpty
                      ? WidgetNetworkImage(
                          imageUrl: vehicle!.photo,
                          width: 78,
                          height: 66,
                        )
                      : const Icon(Icons.directions_car_filled_rounded,
                          color: kPrimaryColor, size: 38),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(vehicle!.vehicleName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: _sectionTitleStyle()),
                      const SizedBox(height: 5),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _Pill(text: vehicle!.plateNumber ?? '-'),
                          _Pill(
                            text: vehicle!.isActive
                                ? l10n.overviewActive
                                : l10n.overviewInactive,
                            color:
                                vehicle!.isActive ? colorSuccess : colorDanger,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(vehicle!.fuelType,
                          style: TextStyle(color: _mutedColor(), fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EmissionTargetCard extends StatelessWidget {
  final double emissionGram;

  const _EmissionTargetCard({required this.emissionGram});

  @override
  Widget build(BuildContext context) {
    const target = 25000.0;
    final progress = (emissionGram / target).clamp(0.0, 1.0);
    final l10n = AppLocalizations.of(context)!;
    return _SectionCard(
      title: l10n.overviewEmissionTargetTitle,
      icon: Icons.eco_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.overviewWeeklyTarget,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: _mutedColor(), fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${(emissionGram / 1000).toStringAsFixed(1)} / 25 kg CO₂e',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                      color: _textColor(),
                      fontSize: 14,
                      fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              minHeight: 10,
              value: progress,
              color: colorSuccess,
              backgroundColor: colorSuccess.withAlpha(18),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorSuccess.withAlpha(12),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Row(
              children: [
                const Icon(Icons.spa_rounded, color: colorSuccess, size: 24),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    progress <= .75
                        ? l10n.overviewTargetGoodMessage
                        : l10n.overviewTargetAlmostMessage,
                    style: TextStyle(color: _textColor(), fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EcoTipCard extends StatelessWidget {
  const _EcoTipCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: AppLocalizations.of(context)!.overviewEcoTipsTitle,
      icon: Icons.lightbulb_rounded,
      child: const EcoTipCarousel(),
    );
  }
}

class _LatestTripsCard extends StatelessWidget {
  final List<RecentTripEntity> trips;
  final VoidCallback onHistoryTap;

  const _LatestTripsCard({required this.trips, required this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _SectionCard(
      title: l10n.overviewLatestTripsTitle,
      icon: Icons.history_rounded,
      action: TextButton(
          onPressed: onHistoryTap, child: Text(l10n.overviewViewAll)),
      child: trips.isEmpty
          ? _EmptyPanel(
              icon: Icons.route_outlined,
              text: l10n.overviewNoTripsText,
            )
          : Column(
              children: [
                for (var i = 0; i < trips.take(3).length; i++) ...[
                  if (i > 0) Divider(color: _borderColor(), height: 17),
                  _CompactTrip(trip: trips[i]),
                ],
              ],
            ),
    );
  }
}

class _CompactTrip extends StatelessWidget {
  final RecentTripEntity trip;

  const _CompactTrip({required this.trip});

  @override
  Widget build(BuildContext context) {
    final route =
        '${trip.startLocationName ?? '-'} → ${trip.endLocationName ?? '-'}';
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: kPrimaryColor.withAlpha(12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.alt_route_rounded,
              color: kPrimaryColor, size: 18),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(route,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      color: _textColor(),
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              Text(trip.dateLabel,
                  style: TextStyle(color: _mutedColor(), fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text('${trip.distanceKm.toStringAsFixed(1)} km',
            style: TextStyle(
                color: _textColor(),
                fontSize: 12,
                fontWeight: FontWeight.w700)),
      ],
    );
  }
}

class _RecentJourneyTable extends StatelessWidget {
  final List<RecentTripEntity> trips;
  final VoidCallback onHistoryTap;

  const _RecentJourneyTable({required this.trips, required this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _SectionCard(
      title: l10n.overviewRecentTripsTitle,
      icon: Icons.route_rounded,
      action: TextButton(
          onPressed: onHistoryTap, child: Text(l10n.overviewViewAll)),
      child: trips.isEmpty
          ? _EmptyPanel(
              icon: Icons.route_outlined,
              text: l10n.overviewNoTripsText,
            )
          : Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withAlpha(8),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      SizedBox(width: 34, child: Text(l10n.overviewTableNo)),
                      Expanded(flex: 4, child: Text(l10n.overviewTableRoute)),
                      Expanded(flex: 2, child: Text(l10n.overviewTableDate)),
                      Expanded(child: Text(l10n.overviewTableDistance)),
                      Expanded(child: Text(l10n.overviewTableDuration)),
                      Expanded(child: Text(l10n.overviewTableEmission)),
                      Expanded(child: Text(l10n.overviewTableAvgSpeed)),
                      SizedBox(
                          width: 40, child: Text(l10n.overviewTableAction)),
                    ],
                  ),
                ),
                for (var i = 0; i < trips.take(4).length; i++)
                  _TableRow(index: i + 1, trip: trips[i]),
              ],
            ),
    );
  }
}

class _TableRow extends StatelessWidget {
  final int index;
  final RecentTripEntity trip;

  const _TableRow({required this.index, required this.trip});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = TextStyle(color: _textColor(), fontSize: 12);
    // RecentTripEntity tidak menyimpan kecepatan rata-rata secara langsung -
    // dihitung dari jarak & durasi (sama seperti dipakai di tempat lain di
    // app), bukan 0 kalau durasinya belum tercatat.
    final avgSpeedKmh = trip.durationMinutes > 0
        ? trip.distanceKm / (trip.durationMinutes / 60.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: _borderColor())),
      ),
      child: Row(
        children: [
          SizedBox(width: 34, child: Text('$index', style: style)),
          Expanded(
            flex: 4,
            child: Text(
              '${trip.startLocationName ?? '-'} → ${trip.endLocationName ?? '-'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
          Expanded(flex: 2, child: Text(trip.dateLabel, style: style)),
          Expanded(
              child: Text('${trip.distanceKm.toStringAsFixed(1)} km',
                  style: style)),
          Expanded(
              child: Text('${trip.durationMinutes} ${l10n.overviewMinuteUnit}',
                  style: style)),
          Expanded(
              child: Text('${trip.totalEmissionGram.toStringAsFixed(1)} g',
                  style: style)),
          Expanded(
              child: Text(
                  '${avgSpeedKmh.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}',
                  style: style)),
          SizedBox(
            width: 40,
            child: IconButton(
              tooltip: l10n.overviewViewTripDetail,
              onPressed: () => TripDetailDialog.show(context, tripId: trip.id),
              icon: const Icon(Icons.visibility_outlined,
                  size: 18, color: kPrimaryColor),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget child;
  final Widget? action;

  const _SectionCard({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.child,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SectionIcon(icon: icon),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: _sectionTitleStyle()),
                    if (subtitle != null)
                      Text(subtitle!,
                          style: TextStyle(color: _mutedColor(), fontSize: 12)),
                  ],
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _SectionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _SectionIcon({required this.icon, this.color = colorSuccess});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration:
          BoxDecoration(color: color.withAlpha(18), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 18),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color? color;

  const _Pill({required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    final effective = color ?? _mutedColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: effective.withAlpha(12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(text,
          style: TextStyle(
              color: effective, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  const _EmptyPanel({required this.icon, required this.text, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: kPrimaryColor, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(text,
                  style: TextStyle(color: _mutedColor(), fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration({double radius = 14}) => BoxDecoration(
      color: ThemeCubit.isDarkActive
          ? const Color(0xFF14162A)
          : DashboardColors.cardBackground,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor()),
      boxShadow: ThemeCubit.isDarkActive
          ? null
          : const [
              BoxShadow(
                color: Color(0x0A0F172A),
                blurRadius: 18,
                offset: Offset(0, 5),
              ),
            ],
    );

Color _textColor() =>
    ThemeCubit.isDarkActive ? Colors.white : const Color(0xFF102044);

Color _mutedColor() =>
    ThemeCubit.isDarkActive ? Colors.white60 : const Color(0xFF71809D);

Color _borderColor() =>
    ThemeCubit.isDarkActive ? Colors.white12 : const Color(0xFFE4EAF3);

TextStyle _sectionTitleStyle() => TextStyle(
      color: _textColor(),
      fontSize: 16,
      fontWeight: FontWeight.w800,
    );
