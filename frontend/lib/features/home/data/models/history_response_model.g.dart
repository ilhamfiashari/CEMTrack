// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HistoryResponseModel _$HistoryResponseModelFromJson(
        Map<String, dynamic> json) =>
    _HistoryResponseModel(
      period: json['period'] as String,
      date: json['date'] as String?,
      totals: json['totals'] == null
          ? null
          : HistoryTotalsModel.fromJson(json['totals'] as Map<String, dynamic>),
      historyList: (json['history_list'] as List<dynamic>?)
          ?.map((e) => HistoryItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalCo2: (json['total_co2'] as num?)?.toDouble(),
      avgCo2PerDay: (json['avg_co2_per_day'] as num?)?.toDouble(),
      activeVehicles: (json['active_vehicles'] as num?)?.toInt(),
      trendEmisiCo2: (json['trend_emisi_co2'] as List<dynamic>?)
          ?.map((e) => TrendDataModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      emisiPerKendaraan: (json['emisi_per_kendaraan'] as List<dynamic>?)
          ?.map((e) => VehicleEmissionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$HistoryResponseModelToJson(
        _HistoryResponseModel instance) =>
    <String, dynamic>{
      'period': instance.period,
      'date': instance.date,
      'totals': instance.totals,
      'history_list': instance.historyList,
      'total_co2': instance.totalCo2,
      'avg_co2_per_day': instance.avgCo2PerDay,
      'active_vehicles': instance.activeVehicles,
      'trend_emisi_co2': instance.trendEmisiCo2,
      'emisi_per_kendaraan': instance.emisiPerKendaraan,
    };

_HistoryTotalsModel _$HistoryTotalsModelFromJson(Map<String, dynamic> json) =>
    _HistoryTotalsModel(
      totalDistance: (json['total_distance'] as num).toDouble(),
      totalTime: json['total_time'] as String,
      totalCo2Bensin: (json['total_co2_bensin'] as num).toDouble(),
      totalCo2Diesel: (json['total_co2_diesel'] as num).toDouble(),
      totalCh4Bensin: (json['total_ch4_bensin'] as num).toDouble(),
      totalCh4Diesel: (json['total_ch4_diesel'] as num).toDouble(),
      totalN2oBensin: (json['total_n2o_bensin'] as num).toDouble(),
      totalN2oDiesel: (json['total_n2o_diesel'] as num).toDouble(),
    );

Map<String, dynamic> _$HistoryTotalsModelToJson(_HistoryTotalsModel instance) =>
    <String, dynamic>{
      'total_distance': instance.totalDistance,
      'total_time': instance.totalTime,
      'total_co2_bensin': instance.totalCo2Bensin,
      'total_co2_diesel': instance.totalCo2Diesel,
      'total_ch4_bensin': instance.totalCh4Bensin,
      'total_ch4_diesel': instance.totalCh4Diesel,
      'total_n2o_bensin': instance.totalN2oBensin,
      'total_n2o_diesel': instance.totalN2oDiesel,
    };

_HistoryItemModel _$HistoryItemModelFromJson(Map<String, dynamic> json) =>
    _HistoryItemModel(
      waktuMulai: json['waktu_mulai'] as String,
      waktuBerakhir: json['waktu_berakhir'] as String,
      duration: json['duration'] as String,
      trafficCondition: json['traffic_condition'] as String,
      distance: (json['distance'] as num).toDouble(),
      totalCo2: (json['total_co2'] as num).toDouble(),
    );

Map<String, dynamic> _$HistoryItemModelToJson(_HistoryItemModel instance) =>
    <String, dynamic>{
      'waktu_mulai': instance.waktuMulai,
      'waktu_berakhir': instance.waktuBerakhir,
      'duration': instance.duration,
      'traffic_condition': instance.trafficCondition,
      'distance': instance.distance,
      'total_co2': instance.totalCo2,
    };

_TrendDataModel _$TrendDataModelFromJson(Map<String, dynamic> json) =>
    _TrendDataModel(
      label: json['label'] as String,
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$TrendDataModelToJson(_TrendDataModel instance) =>
    <String, dynamic>{
      'label': instance.label,
      'value': instance.value,
    };

_VehicleEmissionModel _$VehicleEmissionModelFromJson(
        Map<String, dynamic> json) =>
    _VehicleEmissionModel(
      namaKendaraan: json['nama_kendaraan'] as String,
      jarak: (json['jarak'] as num).toDouble(),
      totalPerjalanan: (json['total_perjalanan'] as num).toInt(),
      totalCo2: (json['total_co2'] as num).toDouble(),
      persentase: json['persentase'] as String,
    );

Map<String, dynamic> _$VehicleEmissionModelToJson(
        _VehicleEmissionModel instance) =>
    <String, dynamic>{
      'nama_kendaraan': instance.namaKendaraan,
      'jarak': instance.jarak,
      'total_perjalanan': instance.totalPerjalanan,
      'total_co2': instance.totalCo2,
      'persentase': instance.persentase,
    };
