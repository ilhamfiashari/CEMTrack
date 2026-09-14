import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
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
    final isDark = ThemeCubit.isDarkActive;

    return ColoredBox(
      color: DashboardColors.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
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
              polylines: polylines,
              isLocationAcquired: isLocationAcquired,
              isTracking: _isTracking,
              isSaving: _isSaving,
              onLocate: onLocate,
              onShowRoute: onShowRoute,
              onPrimaryAction: onPrimaryAction,
              onMapReady: onMapReady,
            ),
            const SizedBox(height: 14),
            _TrackingInfoRow(
              l10n: l10n,
              startLocation: tracking.startLocationName,
              endLocation: tracking.endLocationName,
              startTime: tracking.startTime,
              endTime: tracking.endTime,
              isTracking: _isTracking,
              vehicleName: state.selectedVehicle?.vehicleName,
              plateNumber: state.selectedVehicle?.plateNumber,
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _EmissionToday(
                    l10n: l10n,
                    co2: tracking.co2 ?? 0,
                    ch4: tracking.nmvoc ?? 0,
                    n2o: tracking.n2o ?? 0,
                    isTracking: _isTracking,
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: _EcoTip(l10n: l10n),
                ),
              ],
            ),
            const SizedBox(height: 18),
            _ActionBar(
              l10n: l10n,
              isTracking: _isTracking,
              isSaving: _isSaving,
              canStart: isMapReady && isLocationAcquired,
              onShowRoute: onShowRoute,
              onPrimaryAction: onPrimaryAction,
            ),
            if (isDark) const SizedBox(height: 2),
          ],
        ),
      ),
    );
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
    return MiniStatCardGrid(cards: [
      MiniStatCard(
          icon: Icons.alt_route_rounded,
          iconColor: const Color(0xFF4F46E5),
          label: l10n.adminMetricDistanceLabel,
          value: distance.toStringAsFixed(2),
          unit: 'km',
          subtitle: l10n.measurementDistanceUpdatedFromGps),
      MiniStatCard(
          icon: Icons.timer_outlined,
          iconColor: const Color(0xFF0EA5E9),
          label: l10n.measurementDurationLabel,
          value: duration,
          subtitle: l10n.measurementSinceStarted),
      MiniStatCard(
          icon: Icons.speed_rounded,
          iconColor: const Color(0xFF2563EB),
          label: l10n.measurementAvgSpeedLabel,
          value: speed.toStringAsFixed(1),
          unit: l10n.overviewSpeedUnit,
          subtitle: l10n.measurementGpsSampleSubtitle),
      MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: colorSuccess,
          label: l10n.measurementTotalEmissionEstimate,
          value: emissionValue,
          unit: emissionUnit,
          subtitle: l10n.measurementEmissionFromVehicle),
    ]);
  }
}

class _MapCard extends StatelessWidget {
  final AppLocalizations l10n;
  final MapController mapController;
  final List<Marker> markers;
  final List<Polyline> polylines;
  final bool isLocationAcquired;
  final bool isTracking;
  final bool isSaving;
  final VoidCallback onLocate;
  final VoidCallback onShowRoute;
  final VoidCallback onPrimaryAction;
  final VoidCallback onMapReady;

  const _MapCard(
      {required this.l10n,
      required this.mapController,
      required this.markers,
      required this.polylines,
      required this.isLocationAcquired,
      required this.isTracking,
      required this.isSaving,
      required this.onLocate,
      required this.onShowRoute,
      required this.onPrimaryAction,
      required this.onMapReady});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: _cardDecoration(),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
            child: Row(
              children: [
                const _IconCircle(
                    icon: Icons.location_on_rounded, color: Color(0xFF4F46E5)),
                const SizedBox(width: 10),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(l10n.measurementMapTitle,
                          style: _sectionTitleStyle()),
                      Text(l10n.measurementMapSubtitle, style: _mutedStyle(14))
                    ])),
                OutlinedButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.calendar_today_outlined, size: 15),
                    label: Text(DateFormat('d MMM y').format(DateTime.now()))),
              ],
            ),
          ),
          SizedBox(
            height: 330,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                      initialCenter: const LatLng(-2.5489, 118.0149),
                      initialZoom: 4,
                      // Sama seperti versi mobile - matikan gestur sentuh/
                      // scroll supaya peta tidak ikut bergeser tak sengaja;
                      // zoom tetap lewat tombol +/- di bawah.
                      interactionOptions: const InteractionOptions(
                        flags: InteractiveFlag.none,
                      ),
                      onMapReady: onMapReady),
                  children: [
                    TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName:
                            'com.example.smart_emission_tracker'),
                    PolylineLayer(polylines: polylines),
                    MarkerLayer(markers: markers),
                    const RichAttributionWidget(
                        alignment: AttributionAlignment.bottomLeft,
                        showFlutterMapAttribution: false,
                        attributions: [
                          TextSourceAttribution('OpenStreetMap contributors')
                        ]),
                  ],
                ),
                if (!isLocationAcquired)
                  Positioned.fill(
                      child: IgnorePointer(
                          child: ColoredBox(
                              color: Colors.white.withAlpha(165),
                              child: Center(
                                  child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                    const Icon(Icons.gps_off_rounded,
                                        color: kPrimaryColor, size: 36),
                                    const SizedBox(height: 8),
                                    Text(l10n.measurementUseLocationHint,
                                        style: _titleStyle(13))
                                  ]))))),
                Positioned(
                    left: 16,
                    top: 16,
                    child: _ZoomControls(mapController: mapController)),
                Positioned(
                    left: 16,
                    bottom: 16,
                    child: _MapButton(
                        icon: Icons.gps_fixed_rounded,
                        label: l10n.overviewMyLocation,
                        onTap: onLocate)),
                Positioned(
                    right: 16,
                    bottom: 16,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _MapButton(
                          icon: Icons.alt_route_rounded,
                          label: l10n.overviewViewRoute,
                          onTap: onShowRoute),
                      const SizedBox(width: 10),
                      FilledButton.icon(
                          onPressed: isSaving ? null : onPrimaryAction,
                          style: FilledButton.styleFrom(
                              backgroundColor:
                                  isTracking ? colorDanger : kPrimaryColor,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18, vertical: 14)),
                          icon: Icon(isTracking
                              ? Icons.stop_rounded
                              : Icons.play_arrow_rounded),
                          label: Text(isSaving
                              ? l10n.measurementSavingEllipsis
                              : isTracking
                                  ? l10n.measurementEndTrip
                                  : l10n.overviewStartMeasurement)),
                    ])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoomControls extends StatelessWidget {
  final MapController mapController;
  const _ZoomControls({required this.mapController});
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(9),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        IconButton(
            onPressed: () {
              final c = mapController.camera;
              mapController.move(c.center, c.zoom + 1);
            },
            icon: const Icon(Icons.add)),
        const SizedBox(width: 26, child: Divider(height: 1)),
        IconButton(
            onPressed: () {
              final c = mapController.camera;
              mapController.move(c.center, c.zoom - 1);
            },
            icon: const Icon(Icons.remove))
      ]));
}

class _MapButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MapButton(
      {required this.icon, required this.label, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
      color: Colors.white,
      elevation: 2,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(icon, color: kPrimaryColor, size: 17),
                const SizedBox(width: 7),
                Text(label,
                    style: const TextStyle(
                        color: kPrimaryColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w700))
              ]))));
}

class _TrackingInfoRow extends StatelessWidget {
  final AppLocalizations l10n;
  final String? startLocation;
  final String? endLocation;
  final DateTime? startTime;
  final DateTime? endTime;
  final bool isTracking;
  final String? vehicleName;
  final String? plateNumber;
  const _TrackingInfoRow(
      {required this.l10n,
      required this.startLocation,
      required this.endLocation,
      required this.startTime,
      required this.endTime,
      required this.isTracking,
      required this.vehicleName,
      required this.plateNumber});
  @override
  Widget build(BuildContext context) {
    final items = [
      _Info(
          icon: Icons.trip_origin_rounded,
          color: colorSuccess,
          label: l10n.overviewStartLocation,
          value: startLocation ?? l10n.overviewNotStarted),
      _Info(
          icon: Icons.location_on_rounded,
          color: colorDanger,
          label: l10n.overviewEndLocation,
          value: endLocation ??
              (isTracking
                  ? l10n.measurementTracking
                  : l10n.overviewNotFinished)),
      _Info(
          icon: Icons.play_circle_outline_rounded,
          color: kPrimaryColor,
          label: l10n.measurementStartTime,
          value: startTime == null
              ? '--:--'
              : DateFormat('d MMM y\nHH:mm').format(startTime!)),
      _Info(
          icon: Icons.stop_circle_outlined,
          color: const Color(0xFF64748B),
          label: l10n.measurementEndTime,
          value: endTime == null
              ? '--:--'
              : DateFormat('d MMM y\nHH:mm').format(endTime!)),
      _Info(
          icon: Icons.sensors_rounded,
          color: isTracking ? colorSuccess : const Color(0xFF64748B),
          label: l10n.overviewGpsStatus,
          value: isTracking
              ? l10n.measurementGpsConnectedRecording
              : l10n.overviewReadyToUse),
      _Info(
          icon: Icons.directions_car_filled_rounded,
          color: kPrimaryColor,
          label: l10n.measurementConnectedVehicle,
          value: vehicleName == null
              ? l10n.measurementSelectAtStart
              : '$vehicleName\n${plateNumber ?? ''}'),
    ];
    return Container(
        decoration: _cardDecoration(),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(children: [
          for (var i = 0; i < items.length; i++) ...[
            Expanded(child: items[i]),
            if (i < items.length - 1)
              Container(width: 1, height: 54, color: _borderColor())
          ]
        ]));
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _Info(
      {required this.icon,
      required this.color,
      required this.label,
      required this.value});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _IconCircle(icon: icon, color: color),
        const SizedBox(width: 8),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          const SizedBox(height: 3),
          Text(value,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  color: _textColor(),
                  fontSize: 13,
                  height: 1.25,
                  fontWeight: FontWeight.w700))
        ]))
      ]));
}

class _EmissionToday extends StatelessWidget {
  final AppLocalizations l10n;
  final double co2;
  final double ch4;
  final double n2o;
  final bool isTracking;
  const _EmissionToday(
      {required this.l10n,
      required this.co2,
      required this.ch4,
      required this.n2o,
      required this.isTracking});
  @override
  Widget build(BuildContext context) => _Panel(
      title: l10n.measurementCurrentEmissionTitle,
      subtitle: isTracking
          ? l10n.measurementEmissionSubtitleTracking
          : l10n.measurementEmissionSubtitleIdle,
      icon: Icons.eco_rounded,
      child: Row(children: [
        Expanded(child: _Gas('CO₂', co2, colorSuccess)),
        const SizedBox(width: 12),
        Expanded(child: _Gas('CH₄', ch4, const Color(0xFF6D28D9))),
        const SizedBox(width: 12),
        Expanded(child: _Gas('N₂O', n2o, const Color(0xFF2563EB)))
      ]));
}

class _Gas extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _Gas(this.label, this.value, this.color);
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: color.withAlpha(10),
          border: Border.all(color: color.withAlpha(24)),
          borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        Icon(Icons.bubble_chart_rounded, color: color, size: 28),
        const SizedBox(width: 10),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.w800)),
          Text(_formatMass(value), style: _gasValueStyle())
        ]))
      ]));
}

class _EcoTip extends StatelessWidget {
  final AppLocalizations l10n;
  const _EcoTip({required this.l10n});
  @override
  Widget build(BuildContext context) => _Panel(
      title: l10n.measurementEcoTipsTitle,
      icon: Icons.lightbulb_rounded,
      child: const EcoTipCarousel());
}

class _ActionBar extends StatelessWidget {
  final AppLocalizations l10n;
  final bool isTracking;
  final bool isSaving;
  final bool canStart;
  final VoidCallback onShowRoute;
  final VoidCallback onPrimaryAction;
  const _ActionBar(
      {required this.l10n,
      required this.isTracking,
      required this.isSaving,
      required this.canStart,
      required this.onShowRoute,
      required this.onPrimaryAction});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(),
      child: Row(children: [
        Expanded(
            child: OutlinedButton.icon(
                onPressed: onShowRoute,
                icon: const Icon(Icons.alt_route_rounded),
                label: Text(l10n.overviewViewRoute),
                style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16)))),
        const SizedBox(width: 14),
        Expanded(
            child: FilledButton.icon(
                onPressed: isSaving || (!isTracking && !canStart)
                    ? null
                    : onPrimaryAction,
                icon: Icon(
                    isTracking ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(isSaving
                    ? l10n.measurementSavingDataEllipsis
                    : isTracking
                        ? l10n.measurementEndTrip
                        : l10n.overviewStartMeasurement),
                style: FilledButton.styleFrom(
                    backgroundColor: isTracking ? colorDanger : kPrimaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 16))))
      ]));
}

class _Panel extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget child;
  const _Panel(
      {required this.title,
      this.subtitle,
      required this.icon,
      required this.child});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          _IconCircle(icon: icon, color: colorSuccess),
          const SizedBox(width: 9),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(title, style: _sectionTitleStyle()),
                if (subtitle != null) Text(subtitle!, style: _mutedStyle(13))
              ]))
        ]),
        const SizedBox(height: 14),
        child
      ]));
}

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconCircle({required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
      width: 34,
      height: 34,
      decoration:
          BoxDecoration(color: color.withAlpha(18), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 18));
}

BoxDecoration _cardDecoration({double radius = 14}) => BoxDecoration(
    color: DashboardColors.cardBackground,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: _borderColor()),
    boxShadow: ThemeCubit.isDarkActive
        ? null
        : const [
            BoxShadow(
                color: Color(0x0A0F172A), blurRadius: 18, offset: Offset(0, 5))
          ]);
Color _textColor() => DashboardColors.textPrimary;
Color _mutedColor() => DashboardColors.textSecondary;
Color _borderColor() => DashboardColors.border;
TextStyle _titleStyle(double size) => TextStyle(
    color: _textColor(),
    fontSize: size,
    fontWeight: FontWeight.w800,
    letterSpacing: size > 20 ? -0.5 : 0);
TextStyle _mutedStyle(double size) =>
    TextStyle(color: _mutedColor(), fontSize: size);
TextStyle _gasValueStyle() =>
    TextStyle(color: _textColor(), fontSize: 18, fontWeight: FontWeight.w800);
TextStyle _sectionTitleStyle() =>
    TextStyle(color: _textColor(), fontSize: 16, fontWeight: FontWeight.w800);
String _formatMass(double grams) => grams >= 1000
    ? '${(grams / 1000).toStringAsFixed(2)} kg'
    : '${grams.toStringAsFixed(2)} g';
