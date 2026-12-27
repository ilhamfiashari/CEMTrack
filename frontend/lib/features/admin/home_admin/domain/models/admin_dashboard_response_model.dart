import 'package:freezed_annotation/freezed_annotation.dart';

part 'admin_dashboard_response_model.freezed.dart';
part 'admin_dashboard_response_model.g.dart';

@freezed
abstract class AdminDashboardResponse with _$AdminDashboardResponse {
  const factory AdminDashboardResponse({
    @JsonKey(name: "summary_cards") required Map<String, double> summaryCards,
    @JsonKey(name: "summary_trends")
    @Default({})
    Map<String, SummaryTrend> summaryTrends,
    /// Values per day (per month in the yearly view) behind the summary cards;
    /// null on days without a trip where an average has nothing to average.
    @JsonKey(name: "summary_series")
    @Default({})
    Map<String, List<double?>> summarySeries,
    @JsonKey(name: "total_emissions_kg")
    required Map<String, TotalEmissionsKg> totalEmissionsKg,
    @JsonKey(name: "distribution_per_gas_kg")
    required Map<String, num> distributionPerGasKg,
    @JsonKey(name: "emissions_chart") required EmissionsChart emissionsChart,
    @JsonKey(name: "top_vehicles") required List<TopVehicle> topVehicles,
    @JsonKey(name: "top_users") @Default([]) List<TopUser> topUsers,
  }) = _AdminDashboardResponse;

  factory AdminDashboardResponse.fromJson(Map<String, dynamic> json) =>
      _$AdminDashboardResponseFromJson(json);

  // Factory empty untuk AdminDashboardResponse
  factory AdminDashboardResponse.empty() => AdminDashboardResponse(
        summaryCards: {"total_users": 0.0, "active_vehicles": 0.0},
        totalEmissionsKg: {"default": TotalEmissionsKg.empty()},
        distributionPerGasKg: {"diesel": 0, "bensin": 0},
        emissionsChart: EmissionsChart.empty(),
        topVehicles: [],
        topUsers: [],
      );
}

@freezed
abstract class SummaryTrend with _$SummaryTrend {
  const factory SummaryTrend({
    @JsonKey(name: "change") required num change,
    @JsonKey(name: "label") required String label,
    @JsonKey(name: "is_direct_diff") @Default(false) bool isDirectDiff,
  }) = _SummaryTrend;

  factory SummaryTrend.fromJson(Map<String, dynamic> json) =>
      _$SummaryTrendFromJson(json);

  factory SummaryTrend.empty() => const SummaryTrend(change: 0, label: "");
}

@freezed
abstract class EmissionsChart with _$EmissionsChart {
  const factory EmissionsChart({
    @JsonKey(name: "labels") required List<String> labels,
    @JsonKey(name: "datasets") required Map<String, Dataset> datasets,
  }) = _EmissionsChart;

  factory EmissionsChart.fromJson(Map<String, dynamic> json) =>
      _$EmissionsChartFromJson(json);

  // Factory empty untuk EmissionsChart
  factory EmissionsChart.empty() => const EmissionsChart(
        labels: ["Jan", "Feb", "Mar"],
        datasets: {},
      );
}

@freezed
abstract class Dataset with _$Dataset {
  const factory Dataset({
    @JsonKey(name: "diesel") required List<double> diesel,
    @JsonKey(name: "bensin") required List<double> bensin,
  }) = _Dataset;

  factory Dataset.fromJson(Map<String, dynamic> json) =>
      _$DatasetFromJson(json);

  // Factory empty untuk Dataset
  factory Dataset.empty() => const Dataset(
        diesel: [0.0, 0.0, 0.0],
        bensin: [0.0, 0.0, 0.0],
      );
}

@freezed
abstract class TopVehicle with _$TopVehicle {
  const factory TopVehicle({
    @JsonKey(name: "name") required String name,
    @JsonKey(name: "total_emission_kg") required num totalEmissionKg,
    @JsonKey(name: "co2e_avg_kg") required num co2EAvgKg,
    @JsonKey(name: "photo") String? photo,
    // Default 0 supaya tetap aman dibaca dari backend lama yang belum
    // mengirim field ini.
    @JsonKey(name: "co2_kg") @Default(0) num co2Kg,
    @JsonKey(name: "ch4_kg") @Default(0) num ch4Kg,
    @JsonKey(name: "n2o_kg") @Default(0) num n2oKg,
  }) = _TopVehicle;

  factory TopVehicle.fromJson(Map<String, dynamic> json) =>
      _$TopVehicleFromJson(json);

  factory TopVehicle.empty() => const TopVehicle(
        name: "Dummy Vehicle",
        photo: "https://example.com/placeholder.png",
        totalEmissionKg: 0,
        co2EAvgKg: 0,
      );
}

@freezed
abstract class TopUser with _$TopUser {
  const factory TopUser({
    @JsonKey(name: "name") required String name,
    @JsonKey(name: "total_emission_kg") required num totalEmissionKg,
    @JsonKey(name: "photo") String? photo,
    @JsonKey(name: "co2_kg") @Default(0) num co2Kg,
    @JsonKey(name: "ch4_kg") @Default(0) num ch4Kg,
    @JsonKey(name: "n2o_kg") @Default(0) num n2oKg,
  }) = _TopUser;

  factory TopUser.fromJson(Map<String, dynamic> json) =>
      _$TopUserFromJson(json);

  factory TopUser.empty() => const TopUser(
        name: "Dummy User",
        photo: "https://example.com/placeholder.png",
        totalEmissionKg: 0,
      );
}

@freezed
abstract class TotalEmissionsKg with _$TotalEmissionsKg {
  const factory TotalEmissionsKg({
    @JsonKey(name: "total") required num total,
    @JsonKey(name: "diesel") required num diesel,
    @JsonKey(name: "bensin") required num bensin,
  }) = _TotalEmissionsKg;

  factory TotalEmissionsKg.fromJson(Map<String, dynamic> json) =>
      _$TotalEmissionsKgFromJson(json);

  factory TotalEmissionsKg.empty() => const TotalEmissionsKg(
        total: 0,
        diesel: 0,
        bensin: 0,
      );
}
