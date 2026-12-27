import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Formulir kendaraan sebagai halaman penuh, dibuka dari pemilih kendaraan.
class AddVehicleScreen extends StatelessWidget {
  const AddVehicleScreen({super.key, this.vehicleId});

  final int? vehicleId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppPalette.of(context).surface,
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: AddVehicleForm(vehicleId: vehicleId),
        ),
      ),
    ),
  );
}
