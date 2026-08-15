import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_list_item.dart';
import 'package:smart_emission_tracker/imports.dart';

class VehiclePickerBottomSheet extends StatefulWidget {
  final void Function(VehicleEntity vehicle) onVehicleSelected;

  const VehiclePickerBottomSheet({
    super.key,
    required this.onVehicleSelected,
  });

  @override
  State<VehiclePickerBottomSheet> createState() =>
      _VehiclePickerBottomSheetState();
}

class _VehiclePickerBottomSheetState extends State<VehiclePickerBottomSheet> {
  VehicleEntity? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AddVehicleBloc>().add(
            const AddVehicleEvent.fetchVehicles(),
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AddVehicleBloc, AddVehicleState>(
      builder: (context, state) {
        return DraggableScrollableSheet(
          initialChildSize: state.vehicles.length > 4 ? 0.65 : 0.35,
          minChildSize: 0.25,
          maxChildSize: 0.9,
          expand: false,
          builder: (scrollContext, scrollController) {
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Pilih Kendaraan',
                    style: styleTextBlack(
                      fontSize: 18,
                      weight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pilih kendaraan yang akan digunakan untuk penghitungan emisi',
                    style: styleTextGrey(fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  if (state.isLoading)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.errorMessage != null)
                    Expanded(
                      child: Center(
                        child: Text(
                          state.errorMessage!,
                          style: styleTextRed(),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ListView.separated(
                        controller: scrollController,
                        itemCount:
                            state.vehicles.isEmpty ? 1 : state.vehicles.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, index) {
                          if (state.vehicles.isEmpty) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 24),
                                child: Text(
                                  'Belum ada kendaraan yang tersedia.',
                                  style: styleTextGrey(fontSize: 14),
                                ),
                              ),
                            );
                          }

                          final vehicle = state.vehicles[index];
                          return VehicleListItem(
                            selectedVehicleId: _selectedVehicle?.id ?? 0,
                            vehicle: vehicle,
                            onVehicleChanged: () {
                              setState(() {
                                _selectedVehicle = vehicle;
                              });
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 12),
                  WidgetOutlinedButton(
                    label: 'Tambah Kendaraan Baru',
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    onPressed: () {
                      context.push(Routes.addVehicle).then(
                        (value) {
                          value as bool?;

                          if (value != null && value) {
                            if (context.mounted) {
                              context.read<AddVehicleBloc>().add(
                                    const AddVehicleEvent.fetchVehicles(),
                                  );
                            }
                          }
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Visibility(
                    visible: _selectedVehicle?.id != null,
                    child: WidgetElevatedButton(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      label: 'Pilih Kendaraan',
                      labelStyle: styleTextWhite(),
                      onPressed: () {
                        widget.onVehicleSelected(_selectedVehicle!);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
