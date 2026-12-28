import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Satu kendaraan di daftar pilihan.
class VehicleListItem extends StatelessWidget {
  const VehicleListItem({
    super.key,
    required this.vehicle,
    required this.selected,
    required this.onTap,
  });

  final VehicleEntity vehicle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final isActive = vehicle.status == 'aktif';
    return Semantics(
      container: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: Material(
        color: selected ? p.accentTint : p.surface,
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AppThumbnail(
                  imageUrl: vehicle.photo,
                  name: vehicle.vehicleName,
                  size: 44,
                  radius: AppPalette.controlRadius,
                  icon: vehicleIconOf(
                    vehicle.vehicleName,
                    engineCapacity: vehicle.engineCapacity,
                  ),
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
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        [
                          vehicle.plateNumber,
                          switch (vehicle.fuelType) {
                            'Bensin' => l10n.adminFuelGasoline,
                            'Solar' => l10n.vehicleFuelSolarLabel,
                            final other => other,
                          },
                          '${vehicle.year}',
                          '${vehicle.engineCapacity} cc',
                        ].join(' · '),
                        style: TextStyle(color: p.inkSoft, fontSize: 13),
                      ),
                      if (!isActive)
                        AppStatus(
                          label: l10n.adminStatusInactive,
                          color: p.inkFaint,
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  selected
                      ? AppIcons.radioButtonFill
                      : AppIcons.circle,
                  size: 20,
                  color: selected ? p.accent : p.lineStrong,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
