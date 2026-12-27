import 'package:smart_emission_tracker/features/add_vehicle/data/models/add_vehicle_request_model.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_event.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/data/model/edit_vehicle_request_model.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/vehicle_form.dart';

/// Popup "Tambah/Ubah Kendaraan" milik pengguna sendiri.
class AddVehicleDialog {
  static Future<bool?> show(BuildContext context, {int? vehicleId}) {
    return showDialog<bool>(
      context: context,
      builder: (_) => BlocProvider<AddVehicleBloc>(
        create: (context) => sl(),
        child: AppDialogSurface(
          maxWidth: 840,
          child: AddVehicleForm(vehicleId: vehicleId),
        ),
      ),
    );
  }
}

/// [VehicleForm] yang menyimpan lewat [AddVehicleBloc]; dipakai popup di atas
/// dan halaman penuh [AddVehicleScreen]. Menutup dengan `true` bila tersimpan.
class AddVehicleForm extends StatefulWidget {
  const AddVehicleForm({super.key, this.vehicleId});

  /// Null untuk kendaraan baru.
  final int? vehicleId;

  @override
  State<AddVehicleForm> createState() => _AddVehicleFormState();
}

class _AddVehicleFormState extends State<AddVehicleForm> {
  @override
  void initState() {
    super.initState();
    final bloc = context.read<AddVehicleBloc>()
      ..add(const AddVehicleEvent.fetchVehicles());
    if (widget.vehicleId != null) {
      bloc.add(AddVehicleEvent.fetchVehicle(vehicleId: widget.vehicleId!));
    }
  }

  void _submit(VehicleFormData data, XFile? photo) {
    final id = widget.vehicleId;
    context.read<AddVehicleBloc>().add(
      id == null
          ? AddVehicleEvent.addVehicle(
              request: AddVehicleRequestModel(
                vehicleName: data.name,
                fueType: data.fuelType,
                year: data.year,
                engineCapacity: data.engineCapacity,
                status: data.status,
                plateNumber: data.plateNumber,
                photo: photo,
              ),
            )
          : AddVehicleEvent.editVehicle(
              request: EditVehicleRequestModel(
                id: id,
                vehicleName: data.name,
                fueType: data.fuelType,
                year: data.year,
                engineCapacity: data.engineCapacity,
                status: data.status,
                plateNumber: data.plateNumber,
                photo: photo,
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<AddVehicleBloc, AddVehicleState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
        }
        if (state.isAddSuccess || state.isEditSuccess) {
          CommonUtils.showSnackbar(
            context: context,
            content: state.isAddSuccess
                ? l10n.vehicleAddSuccessMessage
                : l10n.vehicleEditSuccessMessage,
          );
          Navigator.of(context).pop(true);
        }
      },
      builder: (context, state) {
        final vehicle = widget.vehicleId == null ? null : state.vehicle;
        return VehicleForm(
          isEdit: widget.vehicleId != null,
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
          takenPlates: {
            for (final other in state.vehicles)
              if (other.id != widget.vehicleId)
                VehicleForm.normalizePlate(other.plateNumber),
          },
          isLoading: state.isLoading,
          onSubmit: _submit,
        );
      },
    );
  }
}
