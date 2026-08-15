import 'package:freezed_annotation/freezed_annotation.dart';
import '../../history/domain/entities/history_entity.dart';

part 'history_response_model.freezed.dart';
part 'history_response_model.g.dart';

@freezed
abstract class HistoryResponseModel with _$HistoryResponseModel {
  const HistoryResponseModel._();

  const factory HistoryResponseModel({
    required String period,
    String? date,
    HistoryTotalsModel? totals,
    @JsonKey(name: 'history_list') List<HistoryItemModel>? historyList,
    @JsonKey(name: 'total_co2') double? totalCo2,
    @JsonKey(name: 'avg_co2_per_day') double? avgCo2PerDay,
    @JsonKey(name: 'active_vehicles') int? activeVehicles,
    @JsonKey(name: 'trend_emisi_co2') List<TrendDataModel>? trendEmisiCo2,
    @JsonKey(name: 'emisi_per_kendaraan')
    List<VehicleEmissionModel>? emisiPerKendaraan,
  }) = _HistoryResponseModel;

  factory HistoryResponseModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryResponseModelFromJson(json);

  HistoryEntity toEntity() => HistoryEntity(
        period: period,
        date: date,
        totals: totals?.toEntity(),
        historyList: historyList?.map((e) => e.toEntity()).toList(),
        totalCo2: totalCo2,
        avgCo2PerDay: avgCo2PerDay,
        activeVehicles: activeVehicles,
        trendEmisiCo2: trendEmisiCo2?.map((e) => e.toEntity()).toList(),
        emisiPerKendaraan: emisiPerKendaraan?.map((e) => e.toEntity()).toList(),
      );
}

@freezed
abstract class HistoryTotalsModel with _$HistoryTotalsModel {
  const HistoryTotalsModel._();

  const factory HistoryTotalsModel({
    @JsonKey(name: 'total_distance') required double totalDistance,
    @JsonKey(name: 'total_time') required String totalTime,
    @JsonKey(name: 'total_co2_bensin') required double totalCo2Bensin,
    @JsonKey(name: 'total_co2_diesel') required double totalCo2Diesel,
    @JsonKey(name: 'total_ch4_bensin') required double totalCh4Bensin,
    @JsonKey(name: 'total_ch4_diesel') required double totalCh4Diesel,
    @JsonKey(name: 'total_n2o_bensin') required double totalN2oBensin,
    @JsonKey(name: 'total_n2o_diesel') required double totalN2oDiesel,
  }) = _HistoryTotalsModel;

  factory HistoryTotalsModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryTotalsModelFromJson(json);

  HistoryTotalsEntity toEntity() => HistoryTotalsEntity(
        totalDistance: totalDistance,
        totalTime: totalTime,
        totalCo2Bensin: totalCo2Bensin,
        totalCo2Diesel: totalCo2Diesel,
        totalCh4Bensin: totalCh4Bensin,
        totalCh4Diesel: totalCh4Diesel,
        totalN2oBensin: totalN2oBensin,
        totalN2oDiesel: totalN2oDiesel,
      );
}

@freezed
abstract class HistoryItemModel with _$HistoryItemModel {
  const HistoryItemModel._();

  const factory HistoryItemModel({
    @JsonKey(name: 'waktu_mulai') required String waktuMulai,
    @JsonKey(name: 'waktu_berakhir') required String waktuBerakhir,
    required String duration,
    @JsonKey(name: 'traffic_condition') required String trafficCondition,
    required double distance,
    @JsonKey(name: 'total_co2') required double totalCo2,
  }) = _HistoryItemModel;

  factory HistoryItemModel.fromJson(Map<String, dynamic> json) =>
      _$HistoryItemModelFromJson(json);

  HistoryItemEntity toEntity() => HistoryItemEntity(
        waktuMulai: waktuMulai,
        waktuBerakhir: waktuBerakhir,
        duration: duration,
        trafficCondition: trafficCondition,
        distance: distance,
        totalCo2: totalCo2,
      );
}

@freezed
abstract class TrendDataModel with _$TrendDataModel {
  const TrendDataModel._();

  const factory TrendDataModel({
    required String label,
    required double value,
  }) = _TrendDataModel;

  factory TrendDataModel.fromJson(Map<String, dynamic> json) =>
      _$TrendDataModelFromJson(json);

  TrendDataEntity toEntity() => TrendDataEntity(
        label: label,
        value: value,
      );
}

@freezed
abstract class VehicleEmissionModel with _$VehicleEmissionModel {
  const VehicleEmissionModel._();

  const factory VehicleEmissionModel({
    @JsonKey(name: 'nama_kendaraan') required String namaKendaraan,
    required double jarak,
    @JsonKey(name: 'total_perjalanan') required int totalPerjalanan,
    @JsonKey(name: 'total_co2') required double totalCo2,
    required String persentase,
  }) = _VehicleEmissionModel;

  factory VehicleEmissionModel.fromJson(Map<String, dynamic> json) =>
      _$VehicleEmissionModelFromJson(json);

  VehicleEmissionEntity toEntity() => VehicleEmissionEntity(
        namaKendaraan: namaKendaraan,
        jarak: jarak,
        totalPerjalanan: totalPerjalanan,
        totalCo2: totalCo2,
        persentase: persentase,
      );
}
