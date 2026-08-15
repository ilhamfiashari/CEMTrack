import 'package:smart_emission_tracker/imports.dart';

import '../../../../../shared/data/model/vehicle_detail_response_model.dart';

part 'edit_vehicle_state.freezed.dart';

@freezed
abstract class EditVehicleState with _$EditVehicleState {
  const factory EditVehicleState({
    @Default(false) bool isLoading,
    @Default(false) bool isEditSuccess,
    VehicleDetailData? vehicls,
    String? errorMessage,
  }) = _EditVehicleState;

  factory EditVehicleState.initial() => const EditVehicleState();
}
