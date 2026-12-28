import 'package:smart_emission_tracker/core/widgets/charts/small_charts.dart';
import 'package:smart_emission_tracker/features/emission_insight/presentation/widgets/emission_insight_carousel.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/auto_drive_widgets.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Lembar di atas peta pada layar pengukuran di HP: kecepatan, tombol mulai
/// atau berhenti, lalu rinciannya. Bisa ditarik ke atas menutupi peta.
class TrackingWidget extends StatelessWidget {
  const TrackingWidget({
    super.key,
    required this.state,
    required this.status,
    required this.isReadyToTrack,
    required this.onPrimaryAction,
    this.onDiscard,
    this.controller,
  });

  final DashboardState state;

  /// 'idle', 'tracking', atau 'stopping' selama menyimpan.
  final String status;
  final bool isReadyToTrack;
  final VoidCallback onPrimaryAction;

  /// Membuang perjalanan yang dimulai otomatis; null bila tidak berlaku.
  final VoidCallback? onDiscard;
  final ScrollController? controller;

  static const _fullScaleKmh = 120.0;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final tracking = status == 'tracking';
    final saving = !tracking && status != 'idle';
    final data = state.trackingEntity;
    final speed = tracking ? data.speed ?? 0 : 0.0;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: p.ground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: p.line)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x24000000),
            blurRadius: 24,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: ListView(
          controller: controller,
          padding: EdgeInsets.fromLTRB(
            16,
            10,
            16,
            20 + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: p.lineStrong,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SideFigure(
                    icon: AppIcons.path,
                    label: l10n.adminMetricDistanceLabel,
                    value: (data.distance ?? 0).toStringAsFixed(2),
                    unit: 'km',
                  ),
                ),
                ArcGauge(
                  size: 148,
                  stroke: 10,
                  value: speed / _fullScaleKmh,
                  color: p.accent,
                  child: FittedBox(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          speed.toStringAsFixed(0),
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 42,
                            height: 1.05,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.4,
                            fontFeatures: AppPalette.figures,
                          ),
                        ),
                        Text(
                          l10n.overviewSpeedUnit,
                          style: TextStyle(
                            color: p.inkSoft,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _SideFigure(
                    icon: AppIcons.timer,
                    label: l10n.measurementDurationLabel,
                    value: data.duration ?? '00:00:00',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                if (onDiscard != null && tracking) ...[
                  OutlinedButton.icon(
                    onPressed: onDiscard,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    icon: const Icon(AppIcons.trash, size: 18),
                    label: Text(l10n.autoDriveDiscard),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton.icon(
                    onPressed: saving ? null : onPrimaryAction,
                    style: (tracking ? appDangerButtonStyle(p) : null)
                        .withHeight(52),
                    icon: Icon(
                      saving
                          ? AppIcons.cloudArrowUp
                          : tracking
                          ? AppIcons.stopFill
                          : AppIcons.playFill,
                      size: 18,
                    ),
                    label: Text(
                      saving
                          ? l10n.measurementSavingDataPlain
                          : tracking
                          ? l10n.measurementStopMeasurement
                          : l10n.overviewStartMeasurement,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const AutoDriveCard(),
            _GasRow(co2: data.co2, ch4: data.nmvoc, n2o: data.n2o),
            const SizedBox(height: 14),
            _TripPanel(
              state: state,
              tracking: tracking,
              isReadyToTrack: isReadyToTrack,
            ),
            const SizedBox(height: 14),
            const EmissionInsightCarousel(),
          ],
        ),
      ),
    );
  }
}

extension on ButtonStyle? {
  ButtonStyle withHeight(double height) => (this ?? const ButtonStyle())
      .copyWith(minimumSize: WidgetStatePropertyAll(Size(0, height)));
}

/// Satu angka di samping spidometer.
class _SideFigure extends StatelessWidget {
  const _SideFigure({
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      children: [
        Icon(icon, size: 20, color: p.accent),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              text: value,
              children: [
                if (unit != null)
                  TextSpan(
                    text: ' $unit',
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            style: TextStyle(
              color: p.ink,
              fontSize: 19,
              height: 1.25,
              fontWeight: FontWeight.w700,
              letterSpacing: -.3,
              fontFeatures: AppPalette.figures,
            ),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: p.inkSoft, fontSize: 12.5),
        ),
      ],
    );
  }
}

/// Ketiga gas perjalanan ini, masing-masing dengan warnanya.
class _GasRow extends StatelessWidget {
  const _GasRow({this.co2, this.ch4, this.n2o});

  final double? co2;
  final double? ch4;
  final double? n2o;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    Widget gas(String name, double? grams, Color color) => Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 11, 8, 12),
        decoration: AppPanel.decoration(
          p,
        ).copyWith(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  name,
                  style: TextStyle(
                    color: p.inkSoft,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                '${(grams ?? 0).toStringAsFixed(2)} g',
                maxLines: 1,
                style: TextStyle(
                  color: p.ink,
                  fontSize: 17,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.2,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        gas('CO₂', co2, p.co2),
        const SizedBox(width: 10),
        gas('CH₄', ch4, p.ch4),
        const SizedBox(width: 10),
        gas('N₂O', n2o, p.n2o),
      ],
    );
  }
}

/// Dari mana ke mana, dan keterangan lain tentang perjalanannya.
class _TripPanel extends StatelessWidget {
  const _TripPanel({
    required this.state,
    required this.tracking,
    required this.isReadyToTrack,
  });

  final DashboardState state;
  final bool tracking;
  final bool isReadyToTrack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = state.trackingEntity;
    final vehicle = state.selectedVehicle;
    String time(DateTime? value) =>
        value == null ? '--:--' : DateFormat('HH:mm').format(value);
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
      child: Column(
        children: [
          TripRoute(
            from:
                data.startLocationName ??
                (tracking
                    ? l10n.measurementSearchingLocation
                    : l10n.overviewNotStarted),
            to:
                data.endLocationName ??
                (tracking
                    ? l10n.measurementTracking
                    : l10n.overviewNotFinished),
          ),
          const SizedBox(height: 8),
          AppDetailList(
            items: {
              l10n.measurementStartTime: time(data.startTime),
              l10n.measurementEndTime: time(data.endTime),
              if (tracking)
                l10n.measurementTrafficLabel: _trafficLabel(
                  l10n,
                  data.trafficCondition,
                ),
              l10n.overviewGpsStatus: isReadyToTrack
                  ? l10n.measurementGpsActive
                  : l10n.measurementSearchingGps,
              l10n.measurementConnectedVehicle:
                  vehicle?.vehicleName ?? l10n.measurementSelectAtStart,
            },
          ),
        ],
      ),
    );
  }

  /// Nilai trafficCondition (dari DashboardBloc) tetap Bahasa Indonesia
  /// sebagai penanda internal; yang ditampilkan diterjemahkan di sini.
  String _trafficLabel(AppLocalizations l10n, String? condition) =>
      switch (condition) {
        'Macet Parah' => l10n.measurementTrafficHeavy,
        'Macet Sedang' => l10n.measurementTrafficMedium,
        'Macet Rendah' => l10n.measurementTrafficLow,
        _ => l10n.measurementTrafficNone,
      };
}
