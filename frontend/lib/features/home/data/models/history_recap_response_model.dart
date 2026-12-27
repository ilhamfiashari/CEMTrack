import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

part 'history_recap_response_model.g.dart';
part 'history_recap_response_model.freezed.dart';

@freezed
abstract class HistoryRecapResponseModel with _$HistoryRecapResponseModel {
  const HistoryRecapResponseModel._();

  const factory HistoryRecapResponseModel({
    required SummaryRecapModel summary,
    @JsonKey(name: 'weekly_stats') WeeklyStatsModel? weeklyStats,
    InsightModel? insight,
    @JsonKey(name: 'recent_trips')
    @Default([])
    List<RecentTripModel> recentTrips,
    required List<VehicleRecapModel> vehicles,
    required TrendRecapModel trend,
  }) = _HistoryRecapResponseModel;

  factory HistoryRecapResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryRecapResponseModelFromJson(json);

  HistoryRecapEntity toEntity() => HistoryRecapEntity(
        summary: summary.toEntity(),
        weeklyStats: weeklyStats?.toEntity(),
        insight: insight?.toEntity(),
        recentTrips: recentTrips.map((e) => e.toEntity()).toList(),
        vehicles: vehicles
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        trend: trend.toEntity(),
      );
}

@freezed
abstract class StatMetricModel with _$StatMetricModel {
  const StatMetricModel._();

  const factory StatMetricModel({
    required double value,
    @JsonKey(name: 'change_pct') required double changePct,
  }) = _StatMetricModel;

  factory StatMetricModel.fromJson(Map<String, dynamic> json) =>
      _$StatMetricModelFromJson(json);

  StatMetricEntity toEntity() =>
      StatMetricEntity(value: value, changePct: changePct);
}

@freezed
abstract class WeeklyStatsModel with _$WeeklyStatsModel {
  const WeeklyStatsModel._();

  const factory WeeklyStatsModel({
    @JsonKey(name: 'total_emission')
    required TotalEmissionMetricModel totalEmission,
    @JsonKey(name: 'total_trips') required StatMetricModel totalTrips,
    @JsonKey(name: 'total_distance') required StatMetricModel totalDistance,
    @JsonKey(name: 'avg_emission_per_km')
    required StatMetricModel avgEmissionPerKm,
    // Default (bukan required) - field ini baru ditambah belakangan, jadi
    // kalau backend yang diakses belum di-deploy dengan perubahan ini,
    // response-nya belum punya key ini sama sekali.
    @JsonKey(name: 'avg_speed')
    @Default(StatMetricModel(value: 0, changePct: 0))
    StatMetricModel avgSpeed,
    @JsonKey(name: 'efficiency_score')
    @Default(StatMetricModel(value: 0, changePct: 0))
    StatMetricModel efficiencyScore,
    // Kosong bila backend belum mengirim rincian per hari.
    @Default([]) List<DayStatsModel> daily,
  }) = _WeeklyStatsModel;

  factory WeeklyStatsModel.fromJson(Map<String, dynamic> json) =>
      _$WeeklyStatsModelFromJson(json);

  WeeklyStatsEntity toEntity() => WeeklyStatsEntity(
        totalEmission: totalEmission.toMetricEntity(),
        totalEmissionCo2Gram: totalEmission.co2,
        totalEmissionCh4Gram: totalEmission.ch4,
        totalEmissionN2oGram: totalEmission.n2o,
        totalTrips: totalTrips.toEntity(),
        totalDistance: totalDistance.toEntity(),
        avgEmissionPerKm: avgEmissionPerKm.toEntity(),
        avgSpeed: avgSpeed.toEntity(),
        efficiencyScore: efficiencyScore.toEntity(),
        daily: [for (final day in daily) day.toEntity()],
      );
}

@freezed
abstract class DayStatsModel with _$DayStatsModel {
  const DayStatsModel._();

  const factory DayStatsModel({
    required DateTime date,
    @Default(0) double trips,
    @Default(0) double distance,
    @JsonKey(name: 'avg_speed') @Default(0) double avgSpeed,
    @Default(0) double emission,
    @Default(0) double co2,
    @Default(0) double ch4,
    @Default(0) double n2o,
  }) = _DayStatsModel;

  factory DayStatsModel.fromJson(Map<String, dynamic> json) =>
      _$DayStatsModelFromJson(json);

  DayStatsEntity toEntity() => DayStatsEntity(
        date: date,
        trips: trips,
        distanceKm: distance,
        avgSpeed: avgSpeed,
        emissionGram: emission,
        co2Gram: co2,
        ch4Gram: ch4,
        n2oGram: n2o,
      );
}

@freezed
abstract class TotalEmissionMetricModel with _$TotalEmissionMetricModel {
  const TotalEmissionMetricModel._();

  const factory TotalEmissionMetricModel({
    required double value,
    @JsonKey(name: 'change_pct') required double changePct,
    @Default(0) double co2,
    @Default(0) double ch4,
    @Default(0) double n2o,
  }) = _TotalEmissionMetricModel;

  factory TotalEmissionMetricModel.fromJson(Map<String, dynamic> json) =>
      _$TotalEmissionMetricModelFromJson(json);

  StatMetricEntity toMetricEntity() =>
      StatMetricEntity(value: value, changePct: changePct);
}

@freezed
abstract class PeakTripModel with _$PeakTripModel {
  const PeakTripModel._();

  const factory PeakTripModel({
    @JsonKey(name: 'day_name') required String dayName,
    @JsonKey(name: 'time_of_day') required String timeOfDay,
    required String time,
  }) = _PeakTripModel;

  factory PeakTripModel.fromJson(Map<String, dynamic> json) =>
      _$PeakTripModelFromJson(json);

  PeakTripEntity toEntity() =>
      PeakTripEntity(dayName: dayName, timeOfDay: timeOfDay, time: time);
}

@freezed
abstract class InsightModel with _$InsightModel {
  const InsightModel._();

  const factory InsightModel({
    @JsonKey(name: 'co2_change_pct') required double co2ChangePct,
    @JsonKey(name: 'peak_trip') PeakTripModel? peakTrip,
  }) = _InsightModel;

  factory InsightModel.fromJson(Map<String, dynamic> json) =>
      _$InsightModelFromJson(json);

  InsightEntity toEntity() => InsightEntity(
        co2ChangePct: co2ChangePct,
        peakTrip: peakTrip?.toEntity(),
      );
}

@freezed
abstract class SummaryRecapModel with _$SummaryRecapModel {
  const SummaryRecapModel._();

  const factory SummaryRecapModel({
    required FuelSummaryModel bensin,
    required FuelSummaryModel diesel,
  }) = _SummaryRecapModel;

  factory SummaryRecapModel.fromJson(Map<String, dynamic> json) =>
      _$SummaryRecapModelFromJson(json);

  SummaryRecapEntity toEntity() => SummaryRecapEntity(
        bensin: bensin.toEntity(),
        diesel: diesel.toEntity(),
      );
}

@freezed
abstract class FuelSummaryModel with _$FuelSummaryModel {
  const FuelSummaryModel._();

  const factory FuelSummaryModel({
    @JsonKey(name: 'fuel_name') required String fuelName,
    @JsonKey(name: 'rata_rata_harian') required double rataRataHarian,
    required double co2,
    required double ch4,
    required double n2o,
  }) = _FuelSummaryModel;

  factory FuelSummaryModel.fromJson(Map<String, dynamic> json) =>
      _$FuelSummaryModelFromJson(json);

  FuelSummaryEntity toEntity() => FuelSummaryEntity(
        fuelName: fuelName,
        rataRataHarian: rataRataHarian,
        co2: co2,
        ch4: ch4,
        n2o: n2o,
      );
}

@freezed
abstract class RecentTripModel with _$RecentTripModel {
  const RecentTripModel._();

  const factory RecentTripModel({
    required int id,
    @JsonKey(name: 'start_location_name') String? startLocationName,
    @JsonKey(name: 'end_location_name') String? endLocationName,
    @JsonKey(name: 'distance_km') required double distanceKm,
    @JsonKey(name: 'duration_minutes') required int durationMinutes,
    @JsonKey(name: 'date_label') required String dateLabel,
    @JsonKey(name: 'total_emission_gram') required double totalEmissionGram,
    @JsonKey(name: 'co2_gram') @Default(0) double co2Gram,
    @JsonKey(name: 'ch4_gram') @Default(0) double ch4Gram,
    @JsonKey(name: 'n2o_gram') @Default(0) double n2oGram,
  }) = _RecentTripModel;

  factory RecentTripModel.fromJson(Map<String, dynamic> json) =>
      _$RecentTripModelFromJson(json);

  RecentTripEntity toEntity() => RecentTripEntity(
        id: id,
        startLocationName: startLocationName,
        endLocationName: endLocationName,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
        dateLabel: dateLabel,
        totalEmissionGram: totalEmissionGram,
        co2Gram: co2Gram,
        ch4Gram: ch4Gram,
        n2oGram: n2oGram,
      );
}

@freezed
abstract class VehicleRecapModel with _$VehicleRecapModel {
  const VehicleRecapModel._();

  const factory VehicleRecapModel({
    required int id,
    @JsonKey(name: 'vehicle_name') required String vehicleName,
    String? photo,
    @JsonKey(name: 'fuel_type') required String fuelType,
    @JsonKey(name: 'plate_number') String? plateNumber,
    @JsonKey(name: 'status') @Default('aktif') String status,
    @JsonKey(name: 'rata_rata_harian') required double rataRataHarian,
    @JsonKey(name: 'co2_harian') required double co2Harian,
    @JsonKey(name: 'ch4_harian') required double ch4Harian,
    @JsonKey(name: 'n2o_harian') required double n2oHarian,
    int? year,
    @JsonKey(name: 'fuel_consumption') double? fuelConsumption,
    @JsonKey(name: 'emission_per_100km') double? emissionPer100km,
  }) = _VehicleRecapModel;

  factory VehicleRecapModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleRecapModelFromJson(json);

  VehicleRecapEntity toEntity() => VehicleRecapEntity(
        id: id,
        vehicleName: vehicleName,
        photo: photo,
        plateNumber: plateNumber,
        fuelType: fuelType,
        status: status,
        rataRataHarian: rataRataHarian,
        co2Harian: co2Harian,
        ch4Harian: ch4Harian,
        n2oHarian: n2oHarian,
        year: year,
        fuelConsumptionKmPerLiter: fuelConsumption,
        emissionPer100kmGram: emissionPer100km,
      );
}

@freezed
abstract class TrendRecapModel with _$TrendRecapModel {
  const factory TrendRecapModel({
    required String period,
    @JsonKey(name: 'vehicle_filter') required String vehicleFilter,
    required List<TrendItemModel> co2,
    required List<TrendItemModel> ch4,
    required List<TrendItemModel> n2o,
    // Default ke list kosong (bukan required) - field ini baru ditambah
    // belakangan, jadi kalau backend yang diakses belum di-deploy dengan
    // perubahan ini, response-nya belum punya key ini sama sekali. Tanpa
    // default, parsing JSON bakal crash total (termasuk co2/ch4/n2o yang
    // sudah lama ada) gara-gara satu field baru yang belum sinkron.
    @Default(<TrendItemModel>[]) List<TrendItemModel> distance,
    @Default(<TrendItemModel>[])
    @JsonKey(name: 'avg_speed')
    List<TrendItemModel> avgSpeed,
    @Default(<TrendItemModel>[])
    @JsonKey(name: 'efficiency_score')
    List<TrendItemModel> efficiencyScore,
  }) = _TrendRecapModel;

  const TrendRecapModel._();

  factory TrendRecapModel.fromJson(Map<String, dynamic> json) =>
      _$TrendRecapModelFromJson(json);

  TrendRecapEntity toEntity() => TrendRecapEntity(
        period: period,
        vehicleFilter: vehicleFilter,
        co2: co2
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        ch4: ch4
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        n2o: n2o
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        distance: distance
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        avgSpeed: avgSpeed
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
        efficiencyScore: efficiencyScore
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
      );
}

@freezed
abstract class TrendItemModel with _$TrendItemModel {
  const TrendItemModel._();

  const factory TrendItemModel({
    required String label,
    required double total,
    required List<TrendBreakdownModel> breakdown,
  }) = _TrendItemModel;

  factory TrendItemModel.fromJson(Map<String, dynamic> json) =>
      _$TrendItemModelFromJson(json);

  TrendItemEntity toEntity() => TrendItemEntity(
        label: label,
        total: total,
        breakdown: breakdown
            .map(
              (e) => e.toEntity(),
            )
            .toList(),
      );
}

@freezed
abstract class TrendBreakdownModel with _$TrendBreakdownModel {
  const factory TrendBreakdownModel({
    @JsonKey(name: 'vehicle_name') required String vehicleName,
    @JsonKey(name: 'fuel_type') required String fuelType,
    required double value,
  }) = _TrendBreakdownModel;

  const TrendBreakdownModel._();

  factory TrendBreakdownModel.fromJson(Map<String, dynamic> json) =>
      _$TrendBreakdownModelFromJson(json);

  TrendBreakdownEntity toEntity() => TrendBreakdownEntity(
        vehicleName: vehicleName,
        fuelType: fuelType,
        value: value,
      );
}
