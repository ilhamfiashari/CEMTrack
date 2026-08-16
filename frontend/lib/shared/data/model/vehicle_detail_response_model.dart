import 'package:smart_emission_tracker/imports.dart';

part 'vehicle_detail_response_model.freezed.dart';
part 'vehicle_detail_response_model.g.dart';

@freezed
abstract class VehicleDetailResponseModel with _$VehicleDetailResponseModel {
  const factory VehicleDetailResponseModel(
      {required bool success,
      required String message,
      required VehicleDetailData? data}) = _VehicleDetailResponseModel;

  factory VehicleDetailResponseModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleDetailResponseModelFromJson(json);
}

@freezed
abstract class VehicleDetailData with _$VehicleDetailData {
  const factory VehicleDetailData({
    required int id,
    @JsonKey(name: 'user_id') required int userId,
    @JsonKey(name: 'vehicle_name') required String vehicleName,
    @JsonKey(name: 'fuel_type') required String fuelType,
    required int year,
    @JsonKey(name: 'engine_capacity') required int engineCapacity,
    required String status,
    @JsonKey(name: 'plate_number') required String plateNumber,
    required String? photo,
  }) = _VehicleDetailData;

  factory VehicleDetailData.fromJson(Map<String, dynamic> json) =>
      _$VehicleDetailDataFromJson(json);
}
