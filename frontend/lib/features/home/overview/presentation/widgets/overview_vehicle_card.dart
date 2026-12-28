import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

/// The vehicle in use: its picture, its plate and what it emits.
class OverviewVehicleCard extends StatelessWidget {
  const OverviewVehicleCard({super.key, this.vehicle, this.tall = false});

  final VehicleRecapEntity? vehicle;

  /// The picture across the card, for a column beside a tall panel.
  final bool tall;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vehicle = this.vehicle;
    if (vehicle == null) {
      return AppPanel(
        icon: AppDuotone.steeringWheel,
        title: l10n.overviewVehicleCardTitle,
        child: AppMessage(
          padding: const EdgeInsets.symmetric(vertical: 8),
          text: l10n.overviewNoVehicleText,
          actionLabel: l10n.profileAddVehicle,
          onAction: () => AddVehicleDialog.show(context),
        ),
      );
    }
    final consumption = vehicle.fuelConsumptionKmPerLiter;
    final per100 = vehicle.emissionPer100kmGram;
    final facts = [
      (l10n.overviewVehicleDaily, formatMass(vehicle.rataRataHarian)),
      if (per100 != null) (l10n.overviewVehiclePer100, formatMass(per100)),
      if (consumption != null && consumption > 0)
        (
          l10n.overviewVehicleConsumption,
          '${consumption.toStringAsFixed(1)} km/L',
        ),
    ];
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          vehicle.vehicleName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: p.ink,
            fontSize: 16,
            height: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (vehicle.plateNumber case final plate?
                when plate.trim().isNotEmpty)
              _Plate(plate),
            Text(
              vehicle.fuelType,
              style: TextStyle(color: p.inkSoft, fontSize: 13),
            ),
          ],
        ),
      ],
    );
    return AppPanel(
      icon: AppDuotone.steeringWheel,
      title: l10n.overviewVehicleCardTitle,
      trailing: TextButton(
        onPressed: () => AddVehicleDialog.show(context),
        child: Text(l10n.overviewManage),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (tall) ...[
            _Picture(vehicle: vehicle),
            const SizedBox(height: 14),
            title,
          ] else
            Row(
              children: [
                AppThumbnail(
                  imageUrl: vehicle.photo,
                  name: vehicle.vehicleName,
                  size: 76,
                  radius: 14,
                  icon: vehicleIconOf(vehicle.vehicleName),
                ),
                const SizedBox(width: 14),
                Expanded(child: title),
              ],
            ),
          const SizedBox(height: 12),
          AppStatus(
            label: vehicle.isActive
                ? l10n.overviewActive
                : l10n.overviewInactive,
            color: vehicle.isActive ? p.accent : p.inkFaint,
          ),
          const SizedBox(height: 8),
          for (final (label, value) in facts) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(color: p.inkSoft, fontSize: 13.5),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    value,
                    style: TextStyle(
                      color: p.ink,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      fontFeatures: AppPalette.figures,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The photograph of the vehicle, or its sign on a quiet field.
class _Picture extends StatelessWidget {
  const _Picture({required this.vehicle});

  final VehicleRecapEntity vehicle;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    const height = 104.0;
    final hasPhoto = NetworkConsts.resolveStorageUrl(vehicle.photo) != null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: height,
        child: hasPhoto
            ? LayoutBuilder(
                builder: (context, constraints) => WidgetNetworkImage(
                  imageUrl: vehicle.photo,
                  width: constraints.maxWidth,
                  height: height,
                ),
              )
            : ColoredBox(
                color: p.accentTint,
                child: Icon(
                  vehicleIconOf(vehicle.vehicleName),
                  size: 52,
                  color: p.accent,
                ),
              ),
      ),
    );
  }
}

/// A number plate as it is on the car: black on white, in both themes.
class _Plate extends StatelessWidget {
  const _Plate(this.number);

  final String number;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(5),
      border: Border.all(color: const Color(0xFF13211A), width: 1.5),
    ),
    child: Text(
      number.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF13211A),
        fontSize: 12.5,
        height: 1.4,
        fontWeight: FontWeight.w800,
        letterSpacing: .8,
      ),
    ),
  );
}
