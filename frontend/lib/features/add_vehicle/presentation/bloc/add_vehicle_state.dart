import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../shared/data/model/vehicle_detail_response_model.dart';

part 'add_vehicle_state.freezed.dart';

@freezed
abstract class AddVehicleState with _$AddVehicleState {
  const factory AddVehicleState({
    @Default(false) bool isLoading,
    @Default(false) bool isAddSuccess,
    @Default(false) bool isEditSuccess,
    @Default([]) List<VehicleEntity> vehicles,
    VehicleDetailData? vehicle,
    String? errorMessage,
  }) = _AddVehicleState;

  factory AddVehicleState.initial() => const AddVehicleState();
}
