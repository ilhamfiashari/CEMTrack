import 'package:smart_emission_tracker/imports.dart';

part 'vehicle_entity.g.dart';
part 'vehicle_entity.freezed.dart';

@freezed
abstract class VehicleEntity with _$VehicleEntity {
  const factory VehicleEntity(
          {required int id,
          @JsonKey(name: 'vehicle_name') required String vehicleName,
          required String? photo,
          @JsonKey(name: 'fuel_type') required String fuelType,
          required int year,
          @JsonKey(name: 'engine_capacity') required int engineCapacity,
          required String status,
          @JsonKey(name: 'plate_number') required String plateNumber}) =
      _VehicleEntity;

  factory VehicleEntity.fromJson(Map<String, dynamic> json) =>
      _$VehicleEntityFromJson(json);
}
