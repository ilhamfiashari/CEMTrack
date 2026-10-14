// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chem_track_request_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ChemTrackRequestModel _$ChemTrackRequestModelFromJson(
        Map<String, dynamic> json) =>
    _ChemTrackRequestModel(
      vehicleId: (json['vehicle_id'] as num).toInt(),
      distance: (json['distance'] as num).toDouble(),
      duration: json['duration'] as String,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      avgSpeed: (json['avg_speed'] as num?)?.toDouble(),
      co2: (json['co2'] as num).toDouble(),
      ch4: (json['ch4'] as num).toDouble(),
      n2o: (json['n2o'] as num).toDouble(),
      trafficCondition: json['traffic_condition'] as String,
      startLat: (json['start_lat'] as num?)?.toDouble(),
      startLng: (json['start_lng'] as num?)?.toDouble(),
      endLat: (json['end_lat'] as num?)?.toDouble(),
      endLng: (json['end_lng'] as num?)?.toDouble(),
      maxSpeed: (json['max_speed'] as num?)?.toDouble(),
      startLocationName: json['start_location_name'] as String?,
      endLocationName: json['end_location_name'] as String?,
      routePoints: (json['route_points'] as List<dynamic>?)
          ?.map((e) => (e as Map<String, dynamic>).map(
                (k, e) => MapEntry(k, (e as num).toDouble()),
              ))
          .toList(),
    );

Map<String, dynamic> _$ChemTrackRequestModelToJson(
        _ChemTrackRequestModel instance) =>
    <String, dynamic>{
      'vehicle_id': instance.vehicleId,
      'distance': instance.distance,
      'duration': instance.duration,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'avg_speed': instance.avgSpeed,
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
      'traffic_condition': instance.trafficCondition,
      'start_lat': instance.startLat,
      'start_lng': instance.startLng,
      'end_lat': instance.endLat,
      'end_lng': instance.endLng,
      'max_speed': instance.maxSpeed,
      'start_location_name': instance.startLocationName,
      'end_location_name': instance.endLocationName,
      'route_points': instance.routePoints,
    };
