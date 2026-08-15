import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

class VehicleListItem extends StatefulWidget {
  final int selectedVehicleId;
  final VehicleEntity vehicle;
  final Function() onVehicleChanged;

  const VehicleListItem({
    super.key,
    required this.selectedVehicleId,
    required this.vehicle,
    required this.onVehicleChanged,
  });

  @override
  State<VehicleListItem> createState() => _VehicleListItemState();
}

class _VehicleListItemState extends State<VehicleListItem> {
  @override
  Widget build(BuildContext context) {
    final vehicle = widget.vehicle;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
      ),
      child: RadioGroup(
        groupValue: widget.selectedVehicleId,
        onChanged: (value) {
          if (value != null) widget.onVehicleChanged();
        },
        child: RadioListTile<int>(
          value: widget.vehicle.id,
          dense: true,
          contentPadding: EdgeInsets.zero,
          visualDensity: VisualDensity.compact,
          title: Row(
            children: [
              Visibility(
                visible: vehicle.photo != null,
                child: ClipRRect(
                  borderRadius: BorderRadiusGeometry.circular(12),
                  child: WidgetNetworkImage(
                      width: 64,
                      imageUrl: '${NetworkConsts.baseUrlStorage}'
                          '${widget.vehicle.photo}'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      children: [
                        Text(
                          vehicle.plateNumber,
                          maxLines: 1,
                          style: styleTextBlack(weight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kPrimaryColor.withAlpha(30),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            vehicle.fuelType,
                            style: styleTextPrimary(fontSize: 12),
                          ),
                        )
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        vehicle.vehicleName,
                        maxLines: 1,
                        style: styleTextGrey(fontSize: 12),
                      ),
                    ),
                    Text(
                      'Tahun ' '${vehicle.year}',
                      style: styleTextGrey(fontSize: 12),
                      maxLines: 1,
                    ),
                  ],
                ),
              ),
              Container(
                width: 1,
                height: 68,
                color: Colors.grey.shade300,
                margin: const EdgeInsets.symmetric(horizontal: 16),
              ),
              Column(
                children: [
                  Text(
                    'CC',
                    style: styleTextBlack(),
                  ),
                  Text(
                    vehicle.engineCapacity.toString(),
                    style: styleTextBlack(weight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: vehicle.status == 'aktif'
                          ? colorSuccess.withAlpha(30)
                          : colorDanger.withAlpha(30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${vehicle.status.substring(0, 1).toUpperCase()}'
                      '${vehicle.status.substring(1)}',
                      style: vehicle.status == 'aktif'
                          ? styleTextGreen(fontSize: 12)
                          : styleTextRed(fontSize: 12),
                    ),
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
