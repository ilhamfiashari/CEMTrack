// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_detail_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripDetailModel _$TripDetailModelFromJson(Map<String, dynamic> json) =>
    _TripDetailModel(
      id: (json['id'] as num).toInt(),
      startLocationName: json['start_location_name'] as String?,
      endLocationName: json['end_location_name'] as String?,
      startTime: json['start_time'] as String?,
      endTime: json['end_time'] as String?,
      startLat: (json['start_lat'] as num?)?.toDouble(),
      startLng: (json['start_lng'] as num?)?.toDouble(),
      endLat: (json['end_lat'] as num?)?.toDouble(),
      endLng: (json['end_lng'] as num?)?.toDouble(),
      distanceKm: (json['distance_km'] as num).toDouble(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      avgSpeedKmh: (json['avg_speed_kmh'] as num).toDouble(),
      maxSpeedKmh: (json['max_speed_kmh'] as num).toDouble(),
      routePoints: (json['route_points'] as List<dynamic>?)
              ?.map((e) => RoutePointModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <RoutePointModel>[],
    );

Map<String, dynamic> _$TripDetailModelToJson(_TripDetailModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'start_location_name': instance.startLocationName,
      'end_location_name': instance.endLocationName,
      'start_time': instance.startTime,
      'end_time': instance.endTime,
      'start_lat': instance.startLat,
      'start_lng': instance.startLng,
      'end_lat': instance.endLat,
      'end_lng': instance.endLng,
      'distance_km': instance.distanceKm,
      'duration_minutes': instance.durationMinutes,
      'avg_speed_kmh': instance.avgSpeedKmh,
      'max_speed_kmh': instance.maxSpeedKmh,
      'route_points': instance.routePoints,
    };

_RoutePointModel _$RoutePointModelFromJson(Map<String, dynamic> json) =>
    _RoutePointModel(
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );

Map<String, dynamic> _$RoutePointModelToJson(_RoutePointModel instance) =>
    <String, dynamic>{
      'lat': instance.lat,
      'lng': instance.lng,
    };
