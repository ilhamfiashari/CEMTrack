import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/trip_detail_entity.dart';

part 'trip_detail_model.freezed.dart';
part 'trip_detail_model.g.dart';

@freezed
abstract class TripDetailModel with _$TripDetailModel {
  const TripDetailModel._();

  const factory TripDetailModel({
    required int id,
    @JsonKey(name: 'start_location_name') String? startLocationName,
    @JsonKey(name: 'end_location_name') String? endLocationName,
    @JsonKey(name: 'start_time') String? startTime,
    @JsonKey(name: 'end_time') String? endTime,
    @JsonKey(name: 'start_lat') double? startLat,
    @JsonKey(name: 'start_lng') double? startLng,
    @JsonKey(name: 'end_lat') double? endLat,
    @JsonKey(name: 'end_lng') double? endLng,
    @JsonKey(name: 'distance_km') required double distanceKm,
    @JsonKey(name: 'duration_minutes') required int durationMinutes,
    @JsonKey(name: 'avg_speed_kmh') required double avgSpeedKmh,
    @JsonKey(name: 'max_speed_kmh') required double maxSpeedKmh,
    @JsonKey(name: 'route_points')
    @Default(<RoutePointModel>[])
    List<RoutePointModel> routePoints,
  }) = _TripDetailModel;

  factory TripDetailModel.fromJson(Map<String, dynamic> json) =>
      _$TripDetailModelFromJson(json);

  TripDetailEntity toEntity() => TripDetailEntity(
        id: id,
        startLocationName: startLocationName,
        endLocationName: endLocationName,
        startTime: startTime == null ? null : DateTime.tryParse(startTime!),
        endTime: endTime == null ? null : DateTime.tryParse(endTime!),
        startLat: startLat,
        startLng: startLng,
        endLat: endLat,
        endLng: endLng,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        avgSpeedKmh: avgSpeedKmh,
        maxSpeedKmh: maxSpeedKmh,
        routePoints: routePoints.map((e) => e.toEntity()).toList(),
      );
}

@freezed
abstract class RoutePointModel with _$RoutePointModel {
  const RoutePointModel._();

  const factory RoutePointModel({
    required double lat,
    required double lng,
  }) = _RoutePointModel;

  factory RoutePointModel.fromJson(Map<String, dynamic> json) =>
      _$RoutePointModelFromJson(json);

  RoutePointEntity toEntity() => RoutePointEntity(lat: lat, lng: lng);
}
