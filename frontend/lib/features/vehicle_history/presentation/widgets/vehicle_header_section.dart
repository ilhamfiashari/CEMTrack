// ignore_for_file: deprecated_member_use

import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/vehicle_history_summary_entity.dart';

class VehicleHeaderSection extends StatelessWidget {
  final VehicleSummaryDataEntity vehicle;
  final VoidCallback onPressedChange;

  const VehicleHeaderSection({
    super.key,
    required this.vehicle,
    required this.onPressedChange,
  });

  String _fuelTypeLabel(AppLocalizations l10n, String value) => switch (value) {
        'Bensin' => l10n.adminFuelGasoline,
        'Solar' => l10n.vehicleFuelSolarLabel,
        _ => value,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF6B7280);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadiusGeometry.circular(8),
            child: WidgetNetworkImage(
              width: 70,
              height: 50,
              imageUrl: vehicle.photo,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      vehicle.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 4, horizontal: 8),
                      decoration: BoxDecoration(
                        color: kPrimaryColor.withAlpha(25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _fuelTypeLabel(l10n, vehicle.fuelType),
                        style: styleTextPrimary(fontSize: 10),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${vehicle.year} · ' '${vehicle.engineCapacity}cc',
                  style: TextStyle(
                    fontSize: 10,
                    color: greyColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              OutlinedButton.icon(
                onPressed: onPressedChange,
                icon: const Icon(
                  Icons.swap_horiz_rounded,
                  size: 18,
                ),
                label: Text(
                  l10n.vehicleChangeButton,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF2336D6),
                  side: const BorderSide(
                    color: Color(0xFF2336D6),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: vehicle.status == 'aktif'
                      ? colorSuccess.withAlpha(30)
                      : colorDanger.withAlpha(30),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  vehicle.status == 'aktif'
                      ? l10n.adminStatusActive
                      : l10n.adminStatusInactive,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color:
                        vehicle.status == 'aktif' ? colorSuccess : colorDanger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
