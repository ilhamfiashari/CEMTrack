import 'package:smart_emission_tracker/imports.dart';

import '../../../../shared/data/model/edit_vehicle_request_model.dart';
import '../../data/models/add_vehicle_request_model.dart';

part 'add_vehicle_event.freezed.dart';

@freezed
abstract class AddVehicleEvent with _$AddVehicleEvent {
  const factory AddVehicleEvent.fetchVehicles() = FetchVehicles;
  const factory AddVehicleEvent.addVehicle(
      {required AddVehicleRequestModel request}) = AddVehicle;
  const factory AddVehicleEvent.fetchVehicle({required int vehicleId}) =
      FetchVehicle;
  const factory AddVehicleEvent.editVehicle(
      {required EditVehicleRequestModel request}) = EditVehicle;
}
