import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/eco_tips/presentation/widgets/eco_tip_carousel.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Versi desktop dari layar pengukuran. Semua nilai berasal dari
/// [DashboardState.trackingEntity], yang diperbarui oleh stream GPS di
/// DashboardWidget; tidak ada angka contoh di kartu ini.
class DesktopMeasurementDashboard extends StatelessWidget {
  final DashboardState state;
  final MapController mapController;
  final List<Marker> markers;
  final List<CircleMarker> accuracy;
  final List<Polyline> polylines;
  final bool isMapReady;
  final bool isLocationAcquired;
  final String status;
  final VoidCallback onLocate;
  final VoidCallback onShowRoute;
  final VoidCallback onPrimaryAction;
  final VoidCallback onMapReady;
  final Object? notificationRefreshToken;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  final VoidCallback onVehiclesTap;

  const DesktopMeasurementDashboard({
    super.key,
    required this.state,
    required this.mapController,
    required this.markers,
    this.accuracy = const [],
    required this.polylines,
    required this.isMapReady,
    required this.isLocationAcquired,
    required this.status,
    required this.onLocate,
    required this.onShowRoute,
    required this.onPrimaryAction,
    required this.onMapReady,
    this.notificationRefreshToken,
    required this.onProfileTap,
    required this.onHistoryTap,
    required this.onVehiclesTap,
  });

  bool get _isTracking => status == 'tracking';
  bool get _isSaving => status == 'stopping';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tracking = state.trackingEntity;
    final p = AppPalette.of(context);

    return ColoredBox(
      color: p.ground,
      child: SingleChildScrollView(
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: AppLocalizations.of(context)!.measurementTitle,
              subtitle: AppLocalizations.of(context)!.measurementSubtitle,
              notificationRefreshToken: notificationRefreshToken,
              onProfileTap: onProfileTap,
              onHistoryTap: onHistoryTap,
              onVehiclesTap: onVehiclesTap,
            ),
            const SizedBox(height: 22),
            _MeasurementMetrics(
              l10n: l10n,
              distance: tracking.distance ?? 0,
              duration: tracking.duration ?? '00:00:00',
              speed: tracking.speed ?? 0,
              emission: tracking.eTotal ?? 0,
            ),
            const SizedBox(height: 18),
            _MapCard(
              l10n: l10n,
              mapController: mapController,
              markers: markers,
              accuracy: accuracy,
              polylines: polylines,
              isLocationAcquired: isLocationAcquired,
              isTracking: _isTracking,
              isSaving: _isSaving,
              onLocate: onLocate,
              onShowRoute: onShowRoute,
              onPrimaryAction: onPrimaryAction,
              onMapReady: onMapReady,
              details: _details(l10n),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: AppPanel(
                    icon: AppDuotone.cloud,
                    title: l10n.measurementCurrentEmissionTitle,
                    subtitle: _isTracking
                        ? l10n.measurementEmissionSubtitleTracking
                        : l10n.measurementEmissionSubtitleIdle,
                    child: AppFigures(
                      large: true,
                      items: [
                        (
                          label: 'CO₂',
                          value: formatMass(tracking.co2 ?? 0),
                          color: p.co2,
                        ),
                        (
                          label: 'CH₄',
                          value: formatMass(tracking.nmvoc ?? 0),
                          color: p.ch4,
                        ),
                        (
                          label: 'N₂O',
                          value: formatMass(tracking.n2o ?? 0),
                          color: p.n2o,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: AppPanel(
                    icon: AppDuotone.leaf,
                    title: l10n.measurementEcoTipsTitle,
                    child: const EcoTipCarousel(),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<AppFigure> _details(AppLocalizations l10n) {
    final tracking = state.trackingEntity;
    final vehicle = state.selectedVehicle;
    String time(DateTime? value) =>
        value == null ? '--:--' : DateFormat('d MMM y, HH:mm').format(value);
    return [
      (
        label: l10n.overviewStartLocation,
        value: tracking.startLocationName ?? l10n.overviewNotStarted,
        color: null,
      ),
      (
        label: l10n.overviewEndLocation,
        value:
            tracking.endLocationName ??
            (_isTracking ? l10n.measurementTracking : l10n.overviewNotFinished),
        color: null,
      ),
      (
        label: l10n.measurementStartTime,
        value: time(tracking.startTime),
        color: null,
      ),
      (
        label: l10n.measurementEndTime,
        value: time(tracking.endTime),
        color: null,
      ),
      (
        label: l10n.overviewGpsStatus,
        value: _isTracking
            ? l10n.measurementGpsConnectedRecording
            : l10n.overviewReadyToUse,
        color: null,
      ),
      (
        label: l10n.measurementConnectedVehicle,
        value: vehicle == null
            ? l10n.measurementSelectAtStart
            : [vehicle.vehicleName, vehicle.plateNumber].nonNulls.join('\n'),
        color: null,
      ),
    ];
  }
}

class _MeasurementMetrics extends StatelessWidget {
  final AppLocalizations l10n;
  final double distance;
  final String duration;
  final double speed;
  final double emission;

  const _MeasurementMetrics({
    required this.l10n,
    required this.distance,
    required this.duration,
    required this.speed,
    required this.emission,
  });

  @override
  Widget build(BuildContext context) {
    final emissionValue = emission >= 1000
        ? (emission / 1000).toStringAsFixed(2)
        : emission.toStringAsFixed(2);
    final emissionUnit = emission >= 1000 ? 'kg' : 'g';
    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.roadHorizon,
          label: l10n.adminMetricDistanceLabel,
          value: distance.toStringAsFixed(2),
          unit: 'km',
          subtitle: l10n.measurementDistanceUpdatedFromGps,
        ),
        MiniStatCard(
          icon: AppDuotone.clock,
          label: l10n.measurementDurationLabel,
          value: duration,
          subtitle: l10n.measurementSinceStarted,
        ),
        MiniStatCard(
          icon: AppDuotone.speedometer,
          label: l10n.measurementAvgSpeedLabel,
          value: speed.toStringAsFixed(1),
          unit: l10n.overviewSpeedUnit,
          subtitle: l10n.measurementGpsSampleSubtitle,
        ),
        MiniStatCard(
          icon: AppDuotone.cloud,
          label: l10n.measurementTotalEmissionEstimate,
          value: emissionValue,
          unit: emissionUnit,
          subtitle: l10n.measurementEmissionFromVehicle,
        ),
      ],
    );
  }
}

class _MapCard extends StatelessWidget {
  final AppLocalizations l10n;
  final MapController mapController;
  final List<Marker> markers;
  final List<CircleMarker> accuracy;
  final List<Polyline> polylines;
  final bool isLocationAcquired;
  final bool isTracking;
  final bool isSaving;
  final VoidCallback onLocate;
  final VoidCallback onShowRoute;
  final VoidCallback onPrimaryAction;
  final VoidCallback onMapReady;
  final List<AppFigure> details;

  const _MapCard({
    required this.l10n,
    required this.mapController,
    required this.markers,
    required this.accuracy,
    required this.polylines,
    required this.isLocationAcquired,
    required this.isTracking,
    required this.isSaving,
    required this.onLocate,
    required this.onShowRoute,
    required this.onPrimaryAction,
    required this.onMapReady,
    required this.details,
  });

  void _zoom(double delta) {
    final camera = mapController.camera;
    mapController.move(camera.center, camera.zoom + delta);
  }

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Container(
      decoration: AppPanel.decoration(p),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: AppPanelHeader(
              icon: AppDuotone.mapTrifold,
              title: l10n.measurementMapTitle,
              subtitle: l10n.measurementMapSubtitle,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    onPressed: onShowRoute,
                    child: Text(l10n.overviewViewRoute),
                  ),
                  const SizedBox(width: 8),
                  // Tetap aktif saat GPS belum siap: penanganannya memberi
                  // tahu apa yang ditunggu.
                  FilledButton(
                    onPressed: isSaving ? null : onPrimaryAction,
                    style: isTracking ? appDangerButtonStyle(p) : null,
                    child: Text(
                      isSaving
                          ? l10n.measurementSavingEllipsis
                          : isTracking
                          ? l10n.measurementEndTrip
                          : l10n.overviewStartMeasurement,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 380,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    initialCenter: const LatLng(-2.5489, 118.0149),
                    initialZoom: 4,
                    // Gestur dimatikan supaya peta tidak bergeser tak
                    // sengaja; zoom lewat tombol.
                    interactionOptions: const InteractionOptions(
                      flags: InteractiveFlag.none,
                    ),
                    onMapReady: onMapReady,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName:
                          'com.example.smart_emission_tracker',
                    ),
                    CircleLayer(circles: accuracy),
                    PolylineLayer(polylines: polylines),
                    MarkerLayer(markers: markers),
                    ExpandableAttributionLayer(
                      alignment: Alignment.bottomLeft,
                      initialExpansionDuration: Duration.zero,
                      expandedBuilder: (context) =>
                          const Text('© OpenStreetMap contributors'),
                    ),
                  ],
                ),
                if (!isLocationAcquired)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: ColoredBox(
                        color: p.surface.withAlpha(190),
                        child: AppMessage(
                          text: l10n.measurementUseLocationHint,
                        ),
                      ),
                    ),
                  ),
                Positioned(
                  left: 12,
                  top: 12,
                  child: AppMapButton(
                    label: l10n.overviewMyLocation,
                    onTap: onLocate,
                  ),
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: AppMapZoom(
                    onIn: () => _zoom(1),
                    onOut: () => _zoom(-1),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
            child: AppFigures(items: details, minCellWidth: 150),
          ),
        ],
      ),
    );
  }
}
