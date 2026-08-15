import 'package:smart_emission_tracker/imports.dart';

import '../../../../../shared/data/model/edit_vehicle_request_model.dart';

part 'edit_vehicle_event.freezed.dart';

@freezed
abstract class EditVehicleEvent with _$EditVehicleEvent {
  const factory EditVehicleEvent.fetchVehicle({required int vehicleId}) =
      FetchVehicle;
  const factory EditVehicleEvent.editVehicle(
      {required EditVehicleRequestModel request}) = EditVehicle;
}
