// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_detail_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehicleDetailResponseModel _$VehicleDetailResponseModelFromJson(
        Map<String, dynamic> json) =>
    _VehicleDetailResponseModel(
      success: json['success'] as bool,
      message: json['message'] as String,
      data: json['data'] == null
          ? null
          : VehicleDetailData.fromJson(json['data'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VehicleDetailResponseModelToJson(
        _VehicleDetailResponseModel instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'data': instance.data,
    };

_VehicleDetailData _$VehicleDetailDataFromJson(Map<String, dynamic> json) =>
    _VehicleDetailData(
      id: (json['id'] as num).toInt(),
      userId: (json['user_id'] as num).toInt(),
      vehicleName: json['vehicle_name'] as String,
      fuelType: json['fuel_type'] as String,
      year: (json['year'] as num).toInt(),
      engineCapacity: (json['engine_capacity'] as num).toInt(),
      status: json['status'] as String,
      plateNumber: json['plate_number'] as String,
      photo: json['photo'] as String?,
    );

Map<String, dynamic> _$VehicleDetailDataToJson(_VehicleDetailData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'vehicle_name': instance.vehicleName,
      'fuel_type': instance.fuelType,
      'year': instance.year,
      'engine_capacity': instance.engineCapacity,
      'status': instance.status,
      'plate_number': instance.plateNumber,
      'photo': instance.photo,
    };
