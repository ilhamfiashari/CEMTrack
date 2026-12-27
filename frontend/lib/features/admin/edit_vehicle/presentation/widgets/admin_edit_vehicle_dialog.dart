import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/data/model/edit_vehicle_request_model.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/vehicle_form.dart';

import '../bloc/edit_vehicle_bloc.dart';
import '../bloc/edit_vehicle_event.dart';
import '../bloc/edit_vehicle_state.dart';

/// Popup "Ubah Kendaraan" untuk admin (Manajemen Kendaraan), dengan formulir
/// yang sama dengan sisi User.
///
/// TETAP pakai [EditVehicleBloc]/endpoint `/admin/vehicles/{id}` (admin
/// bisa mengubah kendaraan siapa saja) - BUKAN AddVehicleBloc/
/// `/vehicles/{id}` yang hanya untuk kendaraan milik akun yang sedang
/// login sendiri.
class AdminEditVehicleDialog {
  static Future<bool?> show(BuildContext context, {required int vehicleId}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider<EditVehicleBloc>(
        create: (context) => sl<EditVehicleBloc>()
          ..add(EditVehicleEvent.fetchVehicle(vehicleId: vehicleId)),
        child: AppDialogSurface(
          maxWidth: 840,
          child: _AdminVehicleForm(vehicleId: vehicleId),
        ),
      ),
    );
  }
}

class _AdminVehicleForm extends StatelessWidget {
  const _AdminVehicleForm({required this.vehicleId});

  final int vehicleId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<EditVehicleBloc, EditVehicleState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
        }
        if (state.isEditSuccess) {
          CommonUtils.showSnackbar(
            context: context,
            content: l10n.vehicleEditSuccessMessage,
          );
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final vehicle = state.vehicls;
        return VehicleForm(
          isEdit: true,
          initial: vehicle == null
              ? null
              : (
                  name: vehicle.vehicleName,
                  fuelType: vehicle.fuelType,
                  year: '${vehicle.year}',
                  engineCapacity: '${vehicle.engineCapacity}',
                  status: vehicle.status,
                  plateNumber: vehicle.plateNumber,
                ),
          photoUrl: vehicle?.photo,
          isLoading: state.isLoading,
          onSubmit: (data, photo) => context.read<EditVehicleBloc>().add(
            EditVehicleEvent.editVehicle(
              request: EditVehicleRequestModel(
                id: vehicleId,
                vehicleName: data.name,
                fueType: data.fuelType,
                year: data.year,
                engineCapacity: data.engineCapacity,
                status: data.status,
                plateNumber: data.plateNumber,
                photo: photo,
              ),
            ),
          ),
        );
      },
    );
  }
}
