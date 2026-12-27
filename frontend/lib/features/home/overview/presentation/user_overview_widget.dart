import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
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
    return ColoredBox(
      color: AppPalette.of(context).ground,
      child: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          final numbers = _OverviewNumbers.from(state.recap);
          final visibleTrips = state.recap?.recentTrips ?? const [];
          // Without a recap nothing below is known, so the page says so
          // instead of showing "no vehicle yet" and a target at zero.
          final failed =
              state.recap == null &&
              !state.isLoading &&
              state.errorMessage != null;
          return RefreshIndicator(
            onRefresh: () async {
              context.read<HistoryBloc>().add(const HistoryEvent.fetchRecap());
            },
            child: LayoutBuilder(
              builder: (context, constraints) {
                final desktop = constraints.maxWidth >= 1100;
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: AppPanel.pagePadding(context),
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
                        ),
                        const SizedBox(height: 22),
                        if (failed)
                          AppPanel(
                            child: AppLoadFailed(
                              onRetry: () => context.read<HistoryBloc>().add(
                                const HistoryEvent.fetchRecap(),
                              ),
                            ),
                          )
                        else
                          _MetricGrid(
                            stats: state.recap?.weeklyStats,
                            numbers: numbers,
                          ),
                        const SizedBox(height: 18),
                        if (failed) ...[
                          _JourneyMapCard(
                            onStartMeasurement: widget.onStartMeasurement,
                            mapController: _mapController,
                            currentLocation: _currentLocation,
                            onLocate: _locateUser,
                            latestTrip: null,
                            onMapReady: () {
                              final location = _currentLocation;
                              if (location != null) {
                                _mapController.move(location, 14);
                              }
                            },
                          ),
                          const SizedBox(height: 18),
                          const _EcoTipCard(),
                        ] else if (desktop)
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
    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          label: l10n.overviewTripsLabel,
          value: stats == null && numbers.totalTrips == 0
              ? '-'
              : numbers.totalTrips.toInt().toString(),
          unit: l10n.overviewTripsUnit,
          trendChangePct: stats?.totalTrips.changePct,
          trendLabel: l10n.adminTrendVsLastWeek,
        ),
        MiniStatCard(
          label: l10n.overviewDistanceLabel,
          value: stats == null && numbers.totalDistance == 0
              ? '-'
              : numbers.totalDistance.toStringAsFixed(1),
          unit: 'km',
          trendChangePct: stats?.totalDistance.changePct,
          trendLabel: l10n.adminTrendVsLastWeek,
        ),
        MiniStatCard(
          label: l10n.overviewEmissionLabel,
          value: stats == null && numbers.totalEmission == 0
              ? '-'
              : massParts(numbers.totalEmission).value,
          unit: massParts(numbers.totalEmission).unit,
          trendChangePct: stats?.totalEmission.changePct,
          // Emisi itu kebalikan dari metrik lain - TURUN yang baik (lebih
          // sedikit polusi), jadi harus tetap hijau saat turun, bukan merah.
          trendGoodWhenUp: false,
          trendLabel: l10n.adminTrendVsLastWeek,
        ),
        MiniStatCard(
          label: l10n.overviewSpeedLabel,
          value: stats == null && numbers.avgSpeed == 0
              ? '-'
              : numbers.avgSpeed.toStringAsFixed(1),
          unit: l10n.overviewSpeedUnit,
          trendChangePct: stats?.avgSpeed.changePct,
          trendLabel: l10n.adminTrendVsLastWeek,
        ),
      ],
    );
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
    final p = AppPalette.of(context);
    final trip = widget.latestTrip;
    final cubit = _cubit;
    final l10n = AppLocalizations.of(context)!;
    final liveMap = _LiveMap(
      mapController: widget.mapController,
      currentLocation: widget.currentLocation,
      onMapReady: widget.onMapReady,
    );

    final startButton = FilledButton(
      onPressed: widget.onStartMeasurement,
      child: Text(l10n.overviewStartMeasurement),
    );
    final routeButton = trip == null
        ? null
        : OutlinedButton(
            onPressed: () => TripDetailDialog.show(context, tripId: trip.id),
            child: Text(l10n.overviewViewRoute),
          );

    return Container(
      decoration: AppPanel.decoration(p),
      clipBehavior: Clip.antiAlias,
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Di kartu sempit atau dengan huruf besar, tombol turun ke bawah
          // peta dan melebar penuh.
          final narrow =
              constraints.maxWidth < 620 ||
              MediaQuery.textScalerOf(context).scale(1) > 1.15;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: AppPanelHeader(
                  title: l10n.overviewMapTitle,
                  subtitle: trip == null
                      ? l10n.overviewMapSubtitleEmpty
                      : l10n.overviewMapSubtitleTrip,
                  trailing: narrow
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (routeButton != null) ...[
                              routeButton,
                              const SizedBox(width: 8),
                            ],
                            startButton,
                          ],
                        ),
                ),
              ),
              SizedBox(
                height: narrow ? 250 : 340,
                child: Stack(
                  children: [
                    if (cubit != null)
                      BlocProvider<TripDetailCubit>.value(
                        value: cubit,
                        child: BlocBuilder<TripDetailCubit, TripDetailState>(
                          builder: (context, state) {
                            final detail = state.detail;
                            final hasCoords =
                                detail != null &&
                                detail.startLat != null &&
                                detail.startLng != null &&
                                detail.endLat != null &&
                                detail.endLng != null;
                            // Trip lama tanpa lat-lng tersimpan tidak punya
                            // rute untuk digambar - tampilkan peta GPS.
                            return hasCoords
                                ? RoutePreviewMap(detail: detail)
                                : liveMap;
                          },
                        ),
                      )
                    else
                      liveMap,
                    Positioned(
                      left: 12,
                      top: 12,
                      child: AppMapButton(
                        label: widget.currentLocation == null
                            ? l10n.overviewMyLocation
                            : l10n.overviewCurrentLocation,
                        onTap: widget.onLocate,
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppFigures(
                      minCellWidth: 190,
                      items: [
                        (
                          label: l10n.overviewStartLocation,
                          value:
                              trip?.startLocationName ??
                              (trip != null
                                  ? l10n.overviewLocationUnknown
                                  : l10n.overviewNotStarted),
                          color: null,
                        ),
                        (
                          label: l10n.overviewEndLocation,
                          value:
                              trip?.endLocationName ??
                              (trip != null
                                  ? l10n.overviewLocationUnknown
                                  : l10n.overviewNotFinished),
                          color: null,
                        ),
                        (
                          label: l10n.overviewGpsStatus,
                          value: trip != null
                              ? l10n.overviewRouteSaved
                              : l10n.overviewReadyToUse,
                          color: null,
                        ),
                      ],
                    ),
                    if (narrow) ...[
                      const SizedBox(height: 18),
                      startButton,
                      if (routeButton != null) ...[
                        const SizedBox(height: 8),
                        routeButton,
                      ],
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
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
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: colorDanger,
                          size: 42,
                        ),
                      ),
                    ],
            ),
            ExpandableAttributionLayer(
              alignment: Alignment.bottomLeft,
              initialExpansionDuration: Duration.zero,
              expandedBuilder: (context) =>
                  const Text('© OpenStreetMap contributors'),
            ),
          ],
        ),
        Positioned(
          top: 12,
          right: 12,
          child: AppMapZoom(
            onIn: () => _changeZoom(true),
            onOut: () => _changeZoom(false),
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
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    String gram(double value) => stats == null ? '-' : formatMass(value);
    return AppPanel(
      title: l10n.overviewWeeklyEmissionTitle,
      subtitle: l10n.overviewWeeklyEmissionSubtitle,
      child: AppFigures(
        large: true,
        items: [
          (label: 'CO₂', value: gram(numbers.co2), color: p.co2),
          (label: 'CH₄', value: gram(numbers.ch4), color: p.ch4),
          (label: 'N₂O', value: gram(numbers.n2o), color: p.n2o),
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
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vehicle = this.vehicle;
    return AppPanel(
      title: l10n.overviewVehicleCardTitle,
      trailing: vehicle == null
          ? null
          : TextButton(
              onPressed: () => AddVehicleDialog.show(context),
              child: Text(l10n.overviewManage),
            ),
      child: vehicle == null
          ? AppMessage(
              padding: const EdgeInsets.symmetric(vertical: 8),
              text: l10n.overviewNoVehicleText,
              actionLabel: l10n.profileAddVehicle,
              onAction: () => AddVehicleDialog.show(context),
            )
          : Row(
              children: [
                AppThumbnail(
                  imageUrl: vehicle.photo,
                  name: vehicle.vehicleName,
                  size: 64,
                  radius: 10,
                  icon: Icons.directions_car_filled_rounded,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        vehicle.vehicleName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${vehicle.plateNumber ?? '-'} · ${vehicle.fuelType}',
                        style: TextStyle(color: p.inkSoft, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      AppStatus(
                        label: vehicle.isActive
                            ? l10n.overviewActive
                            : l10n.overviewInactive,
                        color: vehicle.isActive ? p.accent : p.inkFaint,
                      ),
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
    final p = AppPalette.of(context);
    final progress = (emissionGram / target).clamp(0.0, 1.0);
    final onTrack = progress <= .75;
    final l10n = AppLocalizations.of(context)!;
    return AppPanel(
      title: l10n.overviewEmissionTargetTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 12,
            runSpacing: 2,
            children: [
              Text(
                l10n.overviewWeeklyTarget,
                style: TextStyle(color: p.inkSoft, fontSize: 13),
              ),
              Text(
                '${(emissionGram / 1000).toStringAsFixed(1)} / 25 kg CO₂e',
                style: TextStyle(
                  color: p.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              color: onTrack ? p.accent : p.warning,
              backgroundColor: p.sunken,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            onTrack
                ? l10n.overviewTargetGoodMessage
                : l10n.overviewTargetAlmostMessage,
            style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.5),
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
    return AppPanel(
      title: AppLocalizations.of(context)!.overviewEcoTipsTitle,
      child: const EcoTipCarousel(),
    );
  }
}

String _routeOf(RecentTripEntity trip) =>
    '${trip.startLocationName ?? '-'} → ${trip.endLocationName ?? '-'}';

/// Perjalanan terakhir di layar sempit; di desktop [_RecentJourneyTable].
class _LatestTripsCard extends StatelessWidget {
  final List<RecentTripEntity> trips;
  final VoidCallback onHistoryTap;

  const _LatestTripsCard({required this.trips, required this.onHistoryTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPanel(
      title: l10n.overviewLatestTripsTitle,
      trailing: trips.isEmpty
          ? null
          : TextButton(
              onPressed: onHistoryTap,
              child: Text(l10n.overviewViewAll),
            ),
      child: trips.isEmpty
          ? AppMessage(text: l10n.overviewNoTripsText)
          : Column(
              children: [
                for (final (i, trip) in trips.take(3).indexed) ...[
                  if (i > 0) const Divider(),
                  _CompactTrip(trip: trip),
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
    final p = AppPalette.of(context);
    return InkWell(
      onTap: () => TripDetailDialog.show(context, tripId: trip.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _routeOf(trip),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      height: 1.4,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    trip.dateLabel,
                    style: TextStyle(color: p.inkFaint, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '${trip.distanceKm.toStringAsFixed(1)} km',
              style: TextStyle(
                color: p.ink,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFeatures: AppPalette.figures,
              ),
            ),
          ],
        ),
      ),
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
    // RecentTripEntity tidak menyimpan kecepatan rata-rata: dihitung dari
    // jarak dan durasi, atau '-' kalau durasinya belum tercatat.
    String speed(RecentTripEntity trip) => trip.durationMinutes > 0
        ? '${(trip.distanceKm / (trip.durationMinutes / 60)).toStringAsFixed(0)}'
              ' ${l10n.overviewSpeedUnit}'
        : '-';
    return AppPanel(
      title: l10n.overviewRecentTripsTitle,
      trailing: trips.isEmpty
          ? null
          : TextButton(
              onPressed: onHistoryTap,
              child: Text(l10n.overviewViewAll),
            ),
      child: trips.isEmpty
          ? AppMessage(text: l10n.overviewNoTripsText)
          : AppTable(
              minWidth: 720,
              columns: [
                AppColumn(l10n.overviewTableRoute, flex: 5),
                AppColumn(l10n.overviewTableDate, flex: 3),
                AppColumn(l10n.overviewTableDistance, numeric: true),
                AppColumn(l10n.overviewTableDuration, numeric: true),
                AppColumn(l10n.overviewTableEmission, numeric: true),
                AppColumn(l10n.overviewTableAvgSpeed, flex: 3, numeric: true),
              ],
              rows: [
                for (final trip in trips.take(4))
                  AppTableRow(
                    [
                      _routeOf(trip),
                      trip.dateLabel,
                      '${trip.distanceKm.toStringAsFixed(1)} km',
                      '${trip.durationMinutes} ${l10n.overviewMinuteUnit}',
                      '${trip.totalEmissionGram.toStringAsFixed(1)} g',
                      speed(trip),
                    ],
                    onTap: () =>
                        TripDetailDialog.show(context, tripId: trip.id),
                  ),
              ],
            ),
    );
  }
}
