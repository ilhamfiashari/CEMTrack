import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_vehicle_response_model.freezed.dart';
part 'admin_vehicle_response_model.g.dart';

@freezed
abstract class AdminVehicleResponseModel with _$AdminVehicleResponseModel {
  const factory AdminVehicleResponseModel({
    @JsonKey(name: "summary") required VehicleSummary summary,
    @JsonKey(name: "data") required List<VehicleData> data,
  }) = _AdminVehicleResponseModel;

  factory AdminVehicleResponseModel.fromJson(Map<String, dynamic> json) =>
      _$AdminVehicleResponseModelFromJson(json);

  factory AdminVehicleResponseModel.empty() => AdminVehicleResponseModel(
        summary: VehicleSummary.empty(),
        data: [],
      );
}

@freezed
abstract class VehicleSummary with _$VehicleSummary {
  const factory VehicleSummary({
    @JsonKey(name: "total_vehicles") required int totalVehicles,
    @JsonKey(name: "active_vehicles") required int activeVehicles,
    @JsonKey(name: "inactive_vehicles") required int inactiveVehicles,
    @JsonKey(name: "total_distance_km") required num totalDistanceKm,
  }) = _VehicleSummary;

  factory VehicleSummary.fromJson(Map<String, dynamic> json) =>
      _$VehicleSummaryFromJson(json);

  factory VehicleSummary.empty() => const VehicleSummary(
        totalVehicles: 0,
        activeVehicles: 0,
        inactiveVehicles: 0,
        totalDistanceKm: 0,
      );
}

@freezed
abstract class VehicleData with _$VehicleData {
  const factory VehicleData({
    @JsonKey(name: "id") required int id,
    @JsonKey(name: "plate_number") required String plateNumber,
    @JsonKey(name: "vehicle_name") required String vehicleName,
    @JsonKey(name: "owner_name") required String ownerName,
    @JsonKey(name: "status") required String status,
    @JsonKey(name: "photo") String? photo,
    @JsonKey(name: "fuel_type") required String fuelType,
    @JsonKey(name: "created_at") DateTime? createdAt,
    @JsonKey(name: "metrics") required VehicleMetrics metrics,
  }) = _VehicleData;

  factory VehicleData.fromJson(Map<String, dynamic> json) =>
      _$VehicleDataFromJson(json);

  factory VehicleData.empty() => VehicleData(
        id: 0,
        plateNumber: "-",
        vehicleName: "Placeholder Vehicle",
        ownerName: "Unknown",
        status: "aktif",
        photo: null,
        fuelType: "Bensin",
        metrics: VehicleMetrics.empty(),
      );
}

@freezed
abstract class VehicleMetrics with _$VehicleMetrics {
  const factory VehicleMetrics({
    @JsonKey(name: "co2_kg") required double co2Kg,
    @JsonKey(name: "ch4_kg") required double ch4Kg,
    @JsonKey(name: "n2o_kg") required double n2oKg,
    @JsonKey(name: "distance_km") required double distanceKm,
    @JsonKey(name: "trip_count") required int tripCount,
    @JsonKey(name: "total_emission_kg")
    required double totalEmissionKg, // <- Data baru
    @JsonKey(name: "avg_co2_kg") required double avgCo2Kg,
  }) = _VehicleMetrics;

  factory VehicleMetrics.fromJson(Map<String, dynamic> json) =>
      _$VehicleMetricsFromJson(json);

  factory VehicleMetrics.empty() => const VehicleMetrics(
      co2Kg: 0.0,
      ch4Kg: 0.0,
      n2oKg: 0.0,
      distanceKm: 0.0,
      tripCount: 0,
      avgCo2Kg: 0,
      totalEmissionKg: 0);
}
