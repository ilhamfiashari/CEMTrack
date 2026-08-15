// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vehicle_history_summary_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_VehicleHistorySummaryModel _$VehicleHistorySummaryModelFromJson(
        Map<String, dynamic> json) =>
    _VehicleHistorySummaryModel(
      message: json['message'] as String,
      vehicle:
          VehicleSummaryData.fromJson(json['vehicle'] as Map<String, dynamic>),
      summary: HistorySummary.fromJson(json['summary'] as Map<String, dynamic>),
      trendChart:
          TrendChart.fromJson(json['trend_chart'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$VehicleHistorySummaryModelToJson(
        _VehicleHistorySummaryModel instance) =>
    <String, dynamic>{
      'message': instance.message,
      'vehicle': instance.vehicle,
      'summary': instance.summary,
      'trend_chart': instance.trendChart,
    };

_VehicleSummaryData _$VehicleSummaryDataFromJson(Map<String, dynamic> json) =>
    _VehicleSummaryData(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      plateNumber: json['plate_number'] as String,
      fuelType: json['fuel_type'] as String,
      engineCapacity: (json['engine_capacity'] as num).toInt(),
      year: (json['year'] as num).toInt(),
      photo: json['photo'] as String?,
      status: json['status'] as String? ?? 'aktif',
    );

Map<String, dynamic> _$VehicleSummaryDataToJson(_VehicleSummaryData instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'plate_number': instance.plateNumber,
      'fuel_type': instance.fuelType,
      'engine_capacity': instance.engineCapacity,
      'year': instance.year,
      'photo': instance.photo,
      'status': instance.status,
    };

_HistorySummary _$HistorySummaryFromJson(Map<String, dynamic> json) =>
    _HistorySummary(
      totalDistanceKm: (json['total_distance_km'] as num).toDouble(),
      totalDurationMinutes: (json['total_duration_minutes'] as num).toInt(),
      dominantTraffic: json['dominant_traffic'] as String,
      emissions:
          EmissionSummary.fromJson(json['emissions'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$HistorySummaryToJson(_HistorySummary instance) =>
    <String, dynamic>{
      'total_distance_km': instance.totalDistanceKm,
      'total_duration_minutes': instance.totalDurationMinutes,
      'dominant_traffic': instance.dominantTraffic,
      'emissions': instance.emissions,
    };

_EmissionSummary _$EmissionSummaryFromJson(Map<String, dynamic> json) =>
    _EmissionSummary(
      co2: Co2Detail.fromJson(json['co2'] as Map<String, dynamic>),
      ch4: GasDetail.fromJson(json['ch4'] as Map<String, dynamic>),
      n2o: GasDetail.fromJson(json['n2o'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$EmissionSummaryToJson(_EmissionSummary instance) =>
    <String, dynamic>{
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
    };

_Co2Detail _$Co2DetailFromJson(Map<String, dynamic> json) => _Co2Detail(
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
      status: json['status'] as String,
      statusColor: json['status_color'] as String,
    );

Map<String, dynamic> _$Co2DetailToJson(_Co2Detail instance) =>
    <String, dynamic>{
      'value': instance.value,
      'unit': instance.unit,
      'status': instance.status,
      'status_color': instance.statusColor,
    };

_GasDetail _$GasDetailFromJson(Map<String, dynamic> json) => _GasDetail(
      value: (json['value'] as num).toDouble(),
      unit: json['unit'] as String,
    );

Map<String, dynamic> _$GasDetailToJson(_GasDetail instance) =>
    <String, dynamic>{
      'value': instance.value,
      'unit': instance.unit,
    };

_TrendChart _$TrendChartFromJson(Map<String, dynamic> json) => _TrendChart(
      filteredPeriod: json['filtered_period'] as String,
      data: (json['data'] as List<dynamic>)
          .map((e) => TrendChartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TrendChartToJson(_TrendChart instance) =>
    <String, dynamic>{
      'filtered_period': instance.filteredPeriod,
      'data': instance.data,
    };

_TrendChartItem _$TrendChartItemFromJson(Map<String, dynamic> json) =>
    _TrendChartItem(
      label: json['label'] as String,
      total: (json['total'] as num).toDouble(),
      breakdown: (json['breakdown'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
    );

Map<String, dynamic> _$TrendChartItemToJson(_TrendChartItem instance) =>
    <String, dynamic>{
      'label': instance.label,
      'total': instance.total,
      'breakdown': instance.breakdown,
    };
