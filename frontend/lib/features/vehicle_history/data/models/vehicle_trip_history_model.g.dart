// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_trip_history_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehicleTripModel _$VehicleTripModelFromJson(Map<String, dynamic> json) =>
    _VehicleTripModel(
      id: (json['id'] as num).toInt(),
      date: json['date'] as String,
      dateLabel: json['date_label'] as String,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      recordedTime: json['recorded_time'] as String,
      distanceKm: (json['distance_km'] as num).toDouble(),
      avgSpeedKmh: (json['avg_speed'] as num?)?.toDouble() ?? 0.0,
      trafficCondition:
          json['traffic_condition'] as String? ?? 'Tidak ada data',
      co2: (json['co2'] as num).toDouble(),
      ch4: (json['ch4'] as num).toDouble(),
      n2o: (json['n2o'] as num).toDouble(),
      totalEmission: (json['total_emission'] as num).toDouble(),
      startLocationName: json['start_location_name'] as String?,
      endLocationName: json['end_location_name'] as String?,
    );

Map<String, dynamic> _$VehicleTripModelToJson(_VehicleTripModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'date': instance.date,
      'date_label': instance.dateLabel,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'recorded_time': instance.recordedTime,
      'distance_km': instance.distanceKm,
      'avg_speed': instance.avgSpeedKmh,
      'traffic_condition': instance.trafficCondition,
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
      'total_emission': instance.totalEmission,
      'start_location_name': instance.startLocationName,
      'end_location_name': instance.endLocationName,
    };

_VehicleTripPaginationModel _$VehicleTripPaginationModelFromJson(
        Map<String, dynamic> json) =>
    _VehicleTripPaginationModel(
      currentPage: (json['current_page'] as num).toInt(),
      perPage: (json['per_page'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      lastPage: (json['last_page'] as num).toInt(),
    );

Map<String, dynamic> _$VehicleTripPaginationModelToJson(
        _VehicleTripPaginationModel instance) =>
    <String, dynamic>{
      'current_page': instance.currentPage,
      'per_page': instance.perPage,
      'total': instance.total,
      'last_page': instance.lastPage,
    };

_VehicleTripHistoryPageModel _$VehicleTripHistoryPageModelFromJson(
        Map<String, dynamic> json) =>
    _VehicleTripHistoryPageModel(
      data: (json['data'] as List<dynamic>)
          .map((e) => VehicleTripModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      pagination: VehicleTripPaginationModel.fromJson(
          json['pagination'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VehicleTripHistoryPageModelToJson(
        _VehicleTripHistoryPageModel instance) =>
    <String, dynamic>{
      'data': instance.data,
      'pagination': instance.pagination,
    };
