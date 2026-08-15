// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehicleEntity _$VehicleEntityFromJson(Map<String, dynamic> json) =>
    _VehicleEntity(
      id: (json['id'] as num).toInt(),
      vehicleName: json['vehicle_name'] as String,
      photo: json['photo'] as String?,
      fuelType: json['fuel_type'] as String,
      year: (json['year'] as num).toInt(),
      engineCapacity: (json['engine_capacity'] as num).toInt(),
      status: json['status'] as String,
      plateNumber: json['plate_number'] as String,
    );

Map<String, dynamic> _$VehicleEntityToJson(_VehicleEntity instance) =>
    <String, dynamic>{
      'id': instance.id,
      'vehicle_name': instance.vehicleName,
      'photo': instance.photo,
      'fuel_type': instance.fuelType,
      'year': instance.year,
      'engine_capacity': instance.engineCapacity,
      'status': instance.status,
      'plate_number': instance.plateNumber,
    };
