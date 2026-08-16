import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_list_item.dart';
import 'package:smart_emission_tracker/imports.dart';

class VehiclePickerBottomSheet extends StatefulWidget {
  final void Function(VehicleEntity vehicle) onVehicleSelected;

  /// Saat true, kendaraan nonaktif ikut ditampilkan (dipakai saat mengganti
  /// kendaraan untuk melihat riwayat). Saat false (default), hanya kendaraan
  /// aktif yang bisa dipilih - dipakai saat memulai pengukuran emisi baru,
  /// karena kendaraan nonaktif tidak boleh dipakai untuk tracking baru.
  final bool showInactiveVehicles;

  const VehiclePickerBottomSheet({
    super.key,
    required this.onVehicleSelected,
    this.showInactiveVehicles = false,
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
        final displayVehicles = widget.showInactiveVehicles
            ? state.vehicles
            : state.vehicles.where((v) => v.status == 'aktif').toList();

        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.3,
          maxChildSize: 0.9,
          expand: false,
          builder: (scrollContext, scrollController) {
            final isDark = ThemeCubit.isDarkActive;
            final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

            return SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF14162A) : Colors.white,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white24 : Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Pilih Kendaraan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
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
                          itemCount: displayVehicles.isEmpty
                              ? 1
                              : displayVehicles.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            if (displayVehicles.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 24),
                                  child: Text(
                                    widget.showInactiveVehicles
                                        ? 'Belum ada kendaraan yang tersedia.'
                                        : 'Belum ada kendaraan aktif yang tersedia.',
                                    style: styleTextGrey(fontSize: 14),
                                  ),
                                ),
                              );
                            }

                            final vehicle = displayVehicles[index];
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
              ),
            );
          },
        );
      },
    );
  }
}
