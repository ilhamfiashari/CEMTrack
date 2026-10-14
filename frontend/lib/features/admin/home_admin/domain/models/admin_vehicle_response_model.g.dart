// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_vehicle_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminVehicleResponseModel _$AdminVehicleResponseModelFromJson(
        Map<String, dynamic> json) =>
    _AdminVehicleResponseModel(
      summary: VehicleSummary.fromJson(json['summary'] as Map<String, dynamic>),
      data: (json['data'] as List<dynamic>)
          .map((e) => VehicleData.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AdminVehicleResponseModelToJson(
        _AdminVehicleResponseModel instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'data': instance.data,
    };

_VehicleSummary _$VehicleSummaryFromJson(Map<String, dynamic> json) =>
    _VehicleSummary(
      totalVehicles: (json['total_vehicles'] as num).toInt(),
      activeVehicles: (json['active_vehicles'] as num).toInt(),
      inactiveVehicles: (json['inactive_vehicles'] as num).toInt(),
      totalDistanceKm: json['total_distance_km'] as num,
    );

Map<String, dynamic> _$VehicleSummaryToJson(_VehicleSummary instance) =>
    <String, dynamic>{
      'total_vehicles': instance.totalVehicles,
      'active_vehicles': instance.activeVehicles,
      'inactive_vehicles': instance.inactiveVehicles,
      'total_distance_km': instance.totalDistanceKm,
    };

_VehicleData _$VehicleDataFromJson(Map<String, dynamic> json) => _VehicleData(
      id: (json['id'] as num).toInt(),
      plateNumber: json['plate_number'] as String,
      vehicleName: json['vehicle_name'] as String,
      ownerName: json['owner_name'] as String,
      status: json['status'] as String,
      photo: json['photo'] as String?,
      fuelType: json['fuel_type'] as String,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
      metrics: VehicleMetrics.fromJson(json['metrics'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VehicleDataToJson(_VehicleData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'plate_number': instance.plateNumber,
      'vehicle_name': instance.vehicleName,
      'owner_name': instance.ownerName,
      'status': instance.status,
      'photo': instance.photo,
      'fuel_type': instance.fuelType,
      'created_at': instance.createdAt?.toIso8601String(),
      'metrics': instance.metrics,
    };

_VehicleMetrics _$VehicleMetricsFromJson(Map<String, dynamic> json) =>
    _VehicleMetrics(
      co2Kg: (json['co2_kg'] as num).toDouble(),
      ch4Kg: (json['ch4_kg'] as num).toDouble(),
      n2oKg: (json['n2o_kg'] as num).toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      tripCount: (json['trip_count'] as num).toInt(),
      totalEmissionKg: (json['total_emission_kg'] as num).toDouble(),
      avgCo2Kg: (json['avg_co2_kg'] as num).toDouble(),
    );

Map<String, dynamic> _$VehicleMetricsToJson(_VehicleMetrics instance) =>
    <String, dynamic>{
      'co2_kg': instance.co2Kg,
      'ch4_kg': instance.ch4Kg,
      'n2o_kg': instance.n2oKg,
      'distance_km': instance.distanceKm,
      'trip_count': instance.tripCount,
      'total_emission_kg': instance.totalEmissionKg,
      'avg_co2_kg': instance.avgCo2Kg,
    };
