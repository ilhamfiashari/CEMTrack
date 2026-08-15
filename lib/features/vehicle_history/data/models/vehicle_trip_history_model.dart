import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/vehicle_trip_history_entity.dart';

part 'vehicle_trip_history_model.freezed.dart';
part 'vehicle_trip_history_model.g.dart';

@freezed
abstract class VehicleTripModel with _$VehicleTripModel {
  const VehicleTripModel._();

  const factory VehicleTripModel({
    required int id,
    required String date,
    @JsonKey(name: 'date_label') required String dateLabel,
    @JsonKey(name: 'start_time') String? startTime,
    @JsonKey(name: 'end_time') String? endTime,
    @JsonKey(name: 'recorded_time') required String recordedTime,
    @JsonKey(name: 'distance_km') required double distanceKm,
    @JsonKey(name: 'avg_speed') @Default(0.0) double avgSpeedKmh,
    @JsonKey(name: 'traffic_condition')
    @Default('Tidak ada data')
    String trafficCondition,
    required double co2,
    required double ch4,
    required double n2o,
    @JsonKey(name: 'total_emission') required double totalEmission,
    @JsonKey(name: 'start_location_name') String? startLocationName,
    @JsonKey(name: 'end_location_name') String? endLocationName,
  }) = _VehicleTripModel;

  factory VehicleTripModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripModelFromJson(json);

  VehicleTripEntity toEntity() => VehicleTripEntity(
        id: id,
        date: date,
        dateLabel: dateLabel,
        startTime: startTime,
        endTime: endTime,
        recordedTime: recordedTime,
        distanceKm: distanceKm,
        avgSpeedKmh: avgSpeedKmh,
        trafficCondition: trafficCondition,
        co2: co2,
        ch4: ch4,
        n2o: n2o,
        totalEmission: totalEmission,
        startLocationName: startLocationName,
        endLocationName: endLocationName,
      );
}

@freezed
abstract class VehicleTripPaginationModel with _$VehicleTripPaginationModel {
  const factory VehicleTripPaginationModel({
    @JsonKey(name: 'current_page') required int currentPage,
    @JsonKey(name: 'per_page') required int perPage,
    required int total,
    @JsonKey(name: 'last_page') required int lastPage,
  }) = _VehicleTripPaginationModel;

  factory VehicleTripPaginationModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripPaginationModelFromJson(json);
}

@freezed
abstract class VehicleTripHistoryPageModel with _$VehicleTripHistoryPageModel {
  const VehicleTripHistoryPageModel._();

  const factory VehicleTripHistoryPageModel({
    required List<VehicleTripModel> data,
    required VehicleTripPaginationModel pagination,
  }) = _VehicleTripHistoryPageModel;

  factory VehicleTripHistoryPageModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleTripHistoryPageModelFromJson(json);

  VehicleTripHistoryPageEntity toEntity() => VehicleTripHistoryPageEntity(
        items: data.map((e) => e.toEntity()).toList(),
        currentPage: pagination.currentPage,
        perPage: pagination.perPage,
        total: pagination.total,
        lastPage: pagination.lastPage,
      );
}
