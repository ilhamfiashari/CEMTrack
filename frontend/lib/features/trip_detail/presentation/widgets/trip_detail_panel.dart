import 'package:url_launcher/url_launcher.dart';

import '../../../../imports.dart';
import '../../domain/entities/trip_detail_entity.dart';
import 'route_preview_map.dart';

/// Isi detail satu perjalanan: peta rute, waktu, angka, dan tautan ke Google
/// Maps. Dipakai di popup dan di panel samping admin.
class TripDetailPanel extends StatelessWidget {
  const TripDetailPanel({
    super.key,
    required this.detail,
    this.mapAspectRatio = 500 / 280,
  });

  final TripDetailEntity detail;
  final double mapAspectRatio;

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
        content: AppLocalizations.of(context)!.tripMapsOpenError,
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hours = detail.durationMinutes ~/ 60;
    final minutes = detail.durationMinutes % 60;
    String speed(double value) =>
        '${value.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          child: AspectRatio(
            aspectRatio: mapAspectRatio,
            child: RoutePreviewMap(detail: detail),
          ),
        ),
        const SizedBox(height: 18),
        _RouteEnds(detail: detail),
        const SizedBox(height: 18),
        AppFigures(
          items: [
            (
              label: l10n.overviewTableDistance,
              value: '${detail.distanceKm.toStringAsFixed(2)} km',
              color: null,
            ),
            (
              label: l10n.overviewTableDuration,
              value: hours > 0
                  ? l10n.historyDurationHoursMinutes(hours, minutes)
                  : l10n.tripDurationMinutesOnly(minutes),
              color: null,
            ),
            (
              label: l10n.overviewTableAvgSpeed,
              value: speed(detail.avgSpeedKmh),
              color: null,
            ),
            (
              label: l10n.tripMaxSpeedLabel,
              value: speed(detail.maxSpeedKmh),
              color: null,
            ),
          ],
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: _hasCoordinates ? () => _openMaps(context) : null,
          icon: const Icon(Icons.open_in_new_rounded, size: 16),
          label: Text(l10n.tripOpenInGoogleMapsButton),
        ),
      ],
    );
  }
}

/// Titik berangkat dan tiba, dihubungkan garis.
class _RouteEnds extends StatelessWidget {
  const _RouteEnds({required this.detail});

  final TripDetailEntity detail;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);

    Widget end(
      String label,
      DateTime? time,
      String? place,
      bool isLast,
    ) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Column(
            children: [
              const SizedBox(height: 5),
              Container(
                width: 11,
                height: 11,
                decoration: BoxDecoration(
                  color: isLast ? p.accent : p.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: p.accent, width: 2.5),
                ),
              ),
              if (!isLast)
                Expanded(child: Container(width: 2, color: p.lineStrong)),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$label, ${time == null ? '-' : DateFormat('HH.mm').format(time.toLocal())}',
                    style: TextStyle(
                      color: p.inkSoft,
                      fontSize: 13,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                  Text(
                    place ?? l10n.tripUnknownLocation,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    return Column(
      children: [
        end(
          l10n.tripDepartureLabel,
          detail.startTime,
          detail.startLocationName,
          false,
        ),
        end(
          l10n.tripArrivalLabel,
          detail.endTime,
          detail.endLocationName,
          true,
        ),
      ],
    );
  }
}
