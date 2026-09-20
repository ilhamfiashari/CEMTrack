import 'package:smart_emission_tracker/imports.dart';

part 'vehicle_entity.g.dart';
part 'vehicle_entity.freezed.dart';

/// Angka dari server kadang datang sebagai teks ("2016") - mis. respons
/// setelah menyimpan form multipart. Terima keduanya agar tidak gagal dengan
/// "type 'String' is not a subtype of type 'num'".
int _intFromJson(Object? value) {
  if (value is num) return value.toInt();
  return int.parse(value.toString().trim());
}

@freezed
abstract class VehicleEntity with _$VehicleEntity {
  const factory VehicleEntity(
          {required int id,
          @JsonKey(name: 'vehicle_name') required String vehicleName,
          required String? photo,
          @JsonKey(name: 'fuel_type') required String fuelType,
          @JsonKey(fromJson: _intFromJson) required int year,
          @JsonKey(name: 'engine_capacity', fromJson: _intFromJson)
          required int engineCapacity,
          required String status,
          @JsonKey(name: 'plate_number') required String plateNumber}) =
      _VehicleEntity;

  factory VehicleEntity.fromJson(Map<String, dynamic> json) =>
      _$VehicleEntityFromJson(json);
}
