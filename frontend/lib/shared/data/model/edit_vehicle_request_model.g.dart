// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'edit_vehicle_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EditVehicleRequestModel _$EditVehicleRequestModelFromJson(
        Map<String, dynamic> json) =>
    _EditVehicleRequestModel(
      id: (json['id'] as num).toInt(),
      vehicleName: json['vehicle_name'] as String,
      fueType: json['fuel_type'] as String,
      year: json['year'] as String,
      engineCapacity: json['engine_capacity'] as String,
      status: json['status'] as String,
      plateNumber: json['plate_number'] as String,
    );

Map<String, dynamic> _$EditVehicleRequestModelToJson(
        _EditVehicleRequestModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'vehicle_name': instance.vehicleName,
      'fuel_type': instance.fueType,
      'year': instance.year,
      'engine_capacity': instance.engineCapacity,
      'status': instance.status,
      'plate_number': instance.plateNumber,
    };
