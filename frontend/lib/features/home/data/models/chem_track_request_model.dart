import 'package:freezed_annotation/freezed_annotation.dart';

import '../../dashboard/domain/home_tracking_entity.dart';

part 'chem_track_request_model.freezed.dart';
part 'chem_track_request_model.g.dart';

@freezed
abstract class ChemTrackRequestModel with _$ChemTrackRequestModel {
  const factory ChemTrackRequestModel({
    @JsonKey(name: 'vehicle_id') required int vehicleId,
    required double distance,
    required String duration,
    @JsonKey(name: 'start_time') String? startTime,
    @JsonKey(name: 'end_time') String? endTime,
    @JsonKey(name: 'avg_speed') double? avgSpeed,
    required double co2,
    required double ch4,
    required double n2o,
    @JsonKey(name: 'traffic_condition') required String trafficCondition,
    @JsonKey(name: 'start_lat') double? startLat,
    @JsonKey(name: 'start_lng') double? startLng,
    @JsonKey(name: 'end_lat') double? endLat,
    @JsonKey(name: 'end_lng') double? endLng,
    @JsonKey(name: 'max_speed') double? maxSpeed,
    // Nama lokasi hasil geocoder bawaan perangkat. Backend tetap
    // me-resolve-nya sendiri dari lat/lng, tapi nama ini dipakai sebagai
    // cadangan kalau geocoding di server gagal - tanpa ini, perjalanan bisa
    // tersimpan tanpa nama lokasi sama sekali padahal aplikasi sudah tahu.
    @JsonKey(name: 'start_location_name') String? startLocationName,
    @JsonKey(name: 'end_location_name') String? endLocationName,
    @JsonKey(name: 'route_points') List<Map<String, double>>? routePoints,
  }) = _ChemTrackRequestModel;

  factory ChemTrackRequestModel.fromJson(Map<String, dynamic> json) =>
      _$ChemTrackRequestModelFromJson(json);

  factory ChemTrackRequestModel.fromEntity(HomeTrackingEntity entity) =>
      ChemTrackRequestModel(
        vehicleId: entity.vehicleId ?? 1,
        distance: entity.distance ?? 0.0,
        duration: entity.duration ?? '00:00:00',
        startTime: entity.startTime?.toIso8601String(),
        endTime: entity.endTime?.toIso8601String(),
        avgSpeed: entity.speed,
        co2: entity.co2 ?? 0.0,
        ch4: entity.nmvoc ?? 0.0, // Mapping nmvoc to ch4
        n2o: entity.n2o ?? 0.0,
        trafficCondition: entity.trafficCondition ?? 'Tidak Macet',
        startLat: entity.startLat,
        startLng: entity.startLng,
        endLat: entity.endLat,
        endLng: entity.endLng,
        maxSpeed: entity.maxSpeed,
        startLocationName: entity.startLocationName,
        endLocationName: entity.endLocationName,
        routePoints: entity.routePoints,
      );
}
