import 'package:smart_emission_tracker/imports.dart';

import '../../domain/entities/vehicle_history_summary_entity.dart';

part 'vehicle_history_summary_model.freezed.dart';
part 'vehicle_history_summary_model.g.dart';

@freezed
abstract class VehicleHistorySummaryModel with _$VehicleHistorySummaryModel {
  const VehicleHistorySummaryModel._(); // Dibutuhkan agar bisa menambah custom method

  const factory VehicleHistorySummaryModel({
    required String message,
    required VehicleSummaryData vehicle,
    required HistorySummary summary,
    @JsonKey(name: 'trend_chart') required TrendChart trendChart,
  }) = _VehicleHistorySummaryModel;

  factory VehicleHistorySummaryModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleHistorySummaryModelFromJson(json);

  VehicleHistorySummaryEntity toEntity() => VehicleHistorySummaryEntity(
        message: message,
        vehicle: vehicle.toEntity(),
        summary: summary.toEntity(),
        trendChart: trendChart.toEntity(),
      );
}

@freezed
abstract class VehicleSummaryData with _$VehicleSummaryData {
  const VehicleSummaryData._();

  const factory VehicleSummaryData({
    required int id,
    required String name,
    @JsonKey(name: 'plate_number') required String plateNumber,
    @JsonKey(name: 'fuel_type') required String fuelType,
    @JsonKey(name: 'engine_capacity') required int engineCapacity,
    required int year,
    String? photo,
    @Default('aktif') String status,
  }) = _VehicleSummaryData;

  factory VehicleSummaryData.fromJson(Map<String, dynamic> json) =>
      _$VehicleSummaryDataFromJson(json);

  VehicleSummaryDataEntity toEntity() => VehicleSummaryDataEntity(
        id: id,
        name: name,
        plateNumber: plateNumber,
        fuelType: fuelType,
        engineCapacity: engineCapacity,
        year: year,
        photo: photo,
        status: status,
      );
}

@freezed
abstract class HistorySummary with _$HistorySummary {
  const HistorySummary._();

  const factory HistorySummary({
    @JsonKey(name: 'total_distance_km') required double totalDistanceKm,
    @JsonKey(name: 'total_duration_minutes') required int totalDurationMinutes,
    @JsonKey(name: 'dominant_traffic') required String dominantTraffic,
    required EmissionSummary emissions,
  }) = _HistorySummary;

  factory HistorySummary.fromJson(Map<String, dynamic> json) =>
      _$HistorySummaryFromJson(json);

  HistorySummaryEntity toEntity() => HistorySummaryEntity(
        totalDistanceKm: totalDistanceKm,
        totalDurationMinutes: totalDurationMinutes,
        dominantTraffic: dominantTraffic,
        emissions: emissions.toEntity(),
      );
}

@freezed
abstract class EmissionSummary with _$EmissionSummary {
  const EmissionSummary._();

  const factory EmissionSummary({
    required Co2Detail co2,
    required GasDetail ch4,
    required GasDetail n2o,
  }) = _EmissionSummary;

  factory EmissionSummary.fromJson(Map<String, dynamic> json) =>
      _$EmissionSummaryFromJson(json);

  EmissionSummaryEntity toEntity() => EmissionSummaryEntity(
        co2: co2.toEntity(),
        ch4: ch4.toEntity(),
        n2o: n2o.toEntity(),
      );
}

@freezed
abstract class Co2Detail with _$Co2Detail {
  const Co2Detail._();

  const factory Co2Detail({
    required double value,
    required String unit,
    required String status,
    @JsonKey(name: 'status_color') required String statusColor,
  }) = _Co2Detail;

  factory Co2Detail.fromJson(Map<String, dynamic> json) =>
      _$Co2DetailFromJson(json);

  Co2DetailEntity toEntity() => Co2DetailEntity(
        value: value,
        unit: this.unit,
        status: status,
        statusColor: statusColor,
      );
}

@freezed
abstract class GasDetail with _$GasDetail {
  const GasDetail._();

  const factory GasDetail({
    required double value,
    required String unit,
  }) = _GasDetail;

  factory GasDetail.fromJson(Map<String, dynamic> json) =>
      _$GasDetailFromJson(json);

  GasDetailEntity toEntity() => GasDetailEntity(
        value: value,
        unit: this.unit,
      );
}

@freezed
abstract class TrendChart with _$TrendChart {
  const TrendChart._();

  const factory TrendChart({
    @JsonKey(name: 'filtered_period') required String filteredPeriod,
    required List<TrendChartItem> data,
  }) = _TrendChart;

  factory TrendChart.fromJson(Map<String, dynamic> json) =>
      _$TrendChartFromJson(json);

  TrendChartEntity toEntity() => TrendChartEntity(
        filteredPeriod: filteredPeriod,
        data: data.map((item) => item.toEntity()).toList(),
      );
}

@freezed
abstract class TrendChartItem with _$TrendChartItem {
  const TrendChartItem._();

  const factory TrendChartItem({
    required String label,
    required double total,
    required List<double> breakdown,
  }) = _TrendChartItem;

  factory TrendChartItem.fromJson(Map<String, dynamic> json) =>
      _$TrendChartItemFromJson(json);

  TrendChartItemEntity toEntity() => TrendChartItemEntity(
        label: label,
        total: total,
        breakdown: breakdown,
      );
}
