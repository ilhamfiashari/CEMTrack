// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'add_vehicle_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AddVehicleRequestModel _$AddVehicleRequestModelFromJson(
        Map<String, dynamic> json) =>
    _AddVehicleRequestModel(
      vehicleName: json['vehicle_name'] as String,
      fueType: json['fuel_type'] as String,
      year: json['year'] as String,
      engineCapacity: json['engine_capacity'] as String,
      status: json['status'] as String,
      plateNumber: json['plate_number'] as String,
    );

Map<String, dynamic> _$AddVehicleRequestModelToJson(
        _AddVehicleRequestModel instance) =>
    <String, dynamic>{
      'vehicle_name': instance.vehicleName,
      'fuel_type': instance.fueType,
      'year': instance.year,
      'engine_capacity': instance.engineCapacity,
      'status': instance.status,
      'plate_number': instance.plateNumber,
    };
