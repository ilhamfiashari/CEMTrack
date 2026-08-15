import 'package:smart_emission_tracker/imports.dart';

part 'vehicle_history_summary_entity.freezed.dart';

@freezed
abstract class VehicleHistorySummaryEntity with _$VehicleHistorySummaryEntity {
  const factory VehicleHistorySummaryEntity({
    required String message,
    required VehicleSummaryDataEntity vehicle,
    required HistorySummaryEntity summary,
    required TrendChartEntity trendChart,
  }) = _VehicleHistorySummaryEntity;

  // Function empty() sebagai placeholder / initial state data
  factory VehicleHistorySummaryEntity.empty() => VehicleHistorySummaryEntity(
        message: '',
        vehicle: VehicleSummaryDataEntity.empty(),
        summary: HistorySummaryEntity.empty(),
        trendChart: TrendChartEntity.empty(),
      );
}

@freezed
abstract class VehicleSummaryDataEntity with _$VehicleSummaryDataEntity {
  const factory VehicleSummaryDataEntity({
    required int id,
    required String name,
    required String plateNumber,
    required String fuelType,
    required int engineCapacity,
    required int year,
    String? photo,
    @Default('aktif') String status,
  }) = _VehicleSummaryDataEntity;

  factory VehicleSummaryDataEntity.empty() => const VehicleSummaryDataEntity(
        id: 0,
        name: '-',
        plateNumber: '-',
        fuelType: '-',
        engineCapacity: 0,
        year: 0,
      );
}

@freezed
abstract class HistorySummaryEntity with _$HistorySummaryEntity {
  const factory HistorySummaryEntity({
    required double totalDistanceKm,
    required int totalDurationMinutes,
    required String dominantTraffic,
    required EmissionSummaryEntity emissions,
  }) = _HistorySummaryEntity;

  factory HistorySummaryEntity.empty() => HistorySummaryEntity(
        totalDistanceKm: 0.0,
        totalDurationMinutes: 0,
        dominantTraffic: '-',
        emissions: EmissionSummaryEntity.empty(),
      );
}

@freezed
abstract class EmissionSummaryEntity with _$EmissionSummaryEntity {
  const factory EmissionSummaryEntity({
    required Co2DetailEntity co2,
    required GasDetailEntity ch4,
    required GasDetailEntity n2o,
  }) = _EmissionSummaryEntity;

  factory EmissionSummaryEntity.empty() => EmissionSummaryEntity(
        co2: Co2DetailEntity.empty(),
        ch4: GasDetailEntity.empty(),
        n2o: GasDetailEntity.empty(),
      );
}

@freezed
abstract class Co2DetailEntity with _$Co2DetailEntity {
  const factory Co2DetailEntity({
    required double value,
    required String unit,
    required String status,
    required String statusColor,
  }) = _Co2DetailEntity;

  factory Co2DetailEntity.empty() => const Co2DetailEntity(
        value: 0.0,
        unit: 'g',
        status: '-',
        statusColor: '#Grey',
      );
}

@freezed
abstract class GasDetailEntity with _$GasDetailEntity {
  const factory GasDetailEntity({
    required double value,
    required String unit,
  }) = _GasDetailEntity;

  factory GasDetailEntity.empty() => const GasDetailEntity(
        value: 0.0,
        unit: 'g',
      );
}

@freezed
abstract class TrendChartEntity with _$TrendChartEntity {
  const factory TrendChartEntity({
    required String filteredPeriod,
    required List<TrendChartItemEntity> data,
  }) = _TrendChartEntity;

  factory TrendChartEntity.empty() => const TrendChartEntity(
        filteredPeriod: '',
        data: [],
      );
}

@freezed
abstract class TrendChartItemEntity with _$TrendChartItemEntity {
  const factory TrendChartItemEntity({
    required String label,
    required double total,
    required List<double> breakdown,
  }) = _TrendChartItemEntity;
}
