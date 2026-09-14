import 'package:url_launcher/url_launcher.dart';

import '../../../../imports.dart';
import '../../domain/entities/trip_detail_entity.dart';
import 'route_preview_map.dart';

/// Isi lengkap detail satu perjalanan (peta rute + timeline + grid statistik
/// + tombol buka Google Maps) - diekstrak dari [TripDetailDialog] supaya
/// bisa dipakai ulang TANPA harus dibungkus popup, contohnya panel "Detail
/// Rute" yang selalu tampil di sisi Manajemen User/Kendaraan (bukan lewat
/// klik untuk membuka dialog).
///
/// [mapAspectRatio] dibuat bisa diatur (bukan tetap 500/280 seperti di
/// dialog) karena panel sisi ini biasanya lebih sempit/lebih pendek
/// dibanding lebar popup dialog.
class TripDetailPanel extends StatelessWidget {
  final TripDetailEntity detail;
  final double mapAspectRatio;

  const TripDetailPanel({
    super.key,
    required this.detail,
    this.mapAspectRatio = 500 / 280,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AspectRatio(
          aspectRatio: mapAspectRatio,
          child: RoutePreviewMap(detail: detail),
        ),
        const SizedBox(height: 16),
        TripRouteTimeline(detail: detail),
        const SizedBox(height: 16),
        TripStatGrid(detail: detail),
        const SizedBox(height: 16),
        TripOpenInMapsButton(detail: detail),
      ],
    );
  }
}

class TripRouteTimeline extends StatelessWidget {
  final TripDetailEntity detail;

  const TripRouteTimeline({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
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
                  Text(l10n.tripDepartureLabel,
                      style: TextStyle(fontSize: 12, color: greyColor)),
                ],
              ),
              Text(
                detail.startLocationName ?? l10n.tripUnknownLocation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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
                  Text(l10n.tripArrivalLabel,
                      style: TextStyle(fontSize: 12, color: greyColor)),
                ],
              ),
              Text(
                detail.endLocationName ?? l10n.tripUnknownLocation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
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

class TripStatGrid extends StatelessWidget {
  final TripDetailEntity detail;

  const TripStatGrid({super.key, required this.detail});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hours = detail.durationMinutes ~/ 60;
    final minutes = detail.durationMinutes % 60;
    final durationLabel = hours > 0
        ? l10n.historyDurationHoursMinutes(hours, minutes)
        : l10n.tripDurationMinutesOnly(minutes);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TripInfoTile(
                icon: Icons.location_on_outlined,
                label: l10n.overviewTableDistance,
                value: '${detail.distanceKm.toStringAsFixed(2)} km',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TripInfoTile(
                icon: Icons.timer_outlined,
                label: l10n.overviewTableDuration,
                value: durationLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TripInfoTile(
                icon: Icons.speed_rounded,
                label: l10n.overviewTableAvgSpeed,
                value:
                    '${detail.avgSpeedKmh.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TripInfoTile(
                icon: Icons.speed_rounded,
                label: l10n.tripMaxSpeedLabel,
                value:
                    '${detail.maxSpeedKmh.toStringAsFixed(0)} ${l10n.overviewSpeedUnit}',
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TripInfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const TripInfoTile(
      {super.key,
      required this.icon,
      required this.label,
      required this.value});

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

class TripOpenInMapsButton extends StatelessWidget {
  final TripDetailEntity detail;

  const TripOpenInMapsButton({super.key, required this.detail});

  bool get _hasCoordinates =>
      detail.startLat != null &&
      detail.startLng != null &&
      detail.endLat != null &&
      detail.endLng != null;

  Future<void> _openMaps(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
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
        content: l10n.tripMapsOpenError,
        bgColor: colorDanger,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SizedBox(
      width: double.infinity,
      child: WidgetElevatedButton(
        label: l10n.tripOpenInGoogleMapsButton,
        isLoading: false,
        onPressed: _hasCoordinates ? () => _openMaps(context) : () {},
        labelStyle: styleTextWhite(),
      ),
    );
  }
}
