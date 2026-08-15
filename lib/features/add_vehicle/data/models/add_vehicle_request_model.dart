import '../../../../imports.dart';

part 'add_vehicle_request_model.g.dart';
part 'add_vehicle_request_model.freezed.dart';

@freezed
abstract class AddVehicleRequestModel with _$AddVehicleRequestModel {
  const factory AddVehicleRequestModel({
    @JsonKey(name: 'vehicle_name') required String vehicleName,
    @JsonKey(name: 'fuel_type') required String fueType,
    required String year,
    @JsonKey(name: 'engine_capacity') required String engineCapacity,
    required String status,
    @JsonKey(name: 'plate_number') required String plateNumber,
    @JsonKey(includeFromJson: false) XFile? photo,
  }) = _AddVehicleRequestModel;

  factory AddVehicleRequestModel.fromJson(Map<String, dynamic> json) =>
      throw UnimplementedError(
          'Model ini hanya digunakan untuk Request (toJson)');
}
