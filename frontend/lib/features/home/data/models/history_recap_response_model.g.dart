// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_recap_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_HistoryRecapResponseModel _$HistoryRecapResponseModelFromJson(
  Map<String, dynamic> json,
) => _HistoryRecapResponseModel(
  summary: SummaryRecapModel.fromJson(json['summary'] as Map<String, dynamic>),
  weeklyStats: json['weekly_stats'] == null
      ? null
      : WeeklyStatsModel.fromJson(json['weekly_stats'] as Map<String, dynamic>),
  insight: json['insight'] == null
      ? null
      : InsightModel.fromJson(json['insight'] as Map<String, dynamic>),
  recentTrips:
      (json['recent_trips'] as List<dynamic>?)
          ?.map((e) => RecentTripModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  vehicles: (json['vehicles'] as List<dynamic>)
      .map((e) => VehicleRecapModel.fromJson(e as Map<String, dynamic>))
      .toList(),
  trend: TrendRecapModel.fromJson(json['trend'] as Map<String, dynamic>),
);

Map<String, dynamic> _$HistoryRecapResponseModelToJson(
  _HistoryRecapResponseModel instance,
) => <String, dynamic>{
  'summary': instance.summary,
  'weekly_stats': instance.weeklyStats,
  'insight': instance.insight,
  'recent_trips': instance.recentTrips,
  'vehicles': instance.vehicles,
  'trend': instance.trend,
};

_StatMetricModel _$StatMetricModelFromJson(Map<String, dynamic> json) =>
    _StatMetricModel(
      value: (json['value'] as num).toDouble(),
      changePct: (json['change_pct'] as num).toDouble(),
    );

Map<String, dynamic> _$StatMetricModelToJson(_StatMetricModel instance) =>
    <String, dynamic>{
      'value': instance.value,
      'change_pct': instance.changePct,
    };

_WeeklyStatsModel _$WeeklyStatsModelFromJson(Map<String, dynamic> json) =>
    _WeeklyStatsModel(
      totalEmission: TotalEmissionMetricModel.fromJson(
        json['total_emission'] as Map<String, dynamic>,
      ),
      totalTrips: StatMetricModel.fromJson(
        json['total_trips'] as Map<String, dynamic>,
      ),
      totalDistance: StatMetricModel.fromJson(
        json['total_distance'] as Map<String, dynamic>,
      ),
      avgEmissionPerKm: StatMetricModel.fromJson(
        json['avg_emission_per_km'] as Map<String, dynamic>,
      ),
      avgSpeed: json['avg_speed'] == null
          ? const StatMetricModel(value: 0, changePct: 0)
          : StatMetricModel.fromJson(json['avg_speed'] as Map<String, dynamic>),
      efficiencyScore: json['efficiency_score'] == null
          ? const StatMetricModel(value: 0, changePct: 0)
          : StatMetricModel.fromJson(
              json['efficiency_score'] as Map<String, dynamic>,
            ),
      daily:
          (json['daily'] as List<dynamic>?)
              ?.map((e) => DayStatsModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$WeeklyStatsModelToJson(_WeeklyStatsModel instance) =>
    <String, dynamic>{
      'total_emission': instance.totalEmission,
      'total_trips': instance.totalTrips,
      'total_distance': instance.totalDistance,
      'avg_emission_per_km': instance.avgEmissionPerKm,
      'avg_speed': instance.avgSpeed,
      'efficiency_score': instance.efficiencyScore,
      'daily': instance.daily,
    };

_DayStatsModel _$DayStatsModelFromJson(Map<String, dynamic> json) =>
    _DayStatsModel(
      date: DateTime.parse(json['date'] as String),
      trips: (json['trips'] as num?)?.toDouble() ?? 0,
      distance: (json['distance'] as num?)?.toDouble() ?? 0,
      avgSpeed: (json['avg_speed'] as num?)?.toDouble() ?? 0,
      emission: (json['emission'] as num?)?.toDouble() ?? 0,
      co2: (json['co2'] as num?)?.toDouble() ?? 0,
      ch4: (json['ch4'] as num?)?.toDouble() ?? 0,
      n2o: (json['n2o'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$DayStatsModelToJson(_DayStatsModel instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'trips': instance.trips,
      'distance': instance.distance,
      'avg_speed': instance.avgSpeed,
      'emission': instance.emission,
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
    };

_TotalEmissionMetricModel _$TotalEmissionMetricModelFromJson(
  Map<String, dynamic> json,
) => _TotalEmissionMetricModel(
  value: (json['value'] as num).toDouble(),
  changePct: (json['change_pct'] as num).toDouble(),
  co2: (json['co2'] as num?)?.toDouble() ?? 0,
  ch4: (json['ch4'] as num?)?.toDouble() ?? 0,
  n2o: (json['n2o'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$TotalEmissionMetricModelToJson(
  _TotalEmissionMetricModel instance,
) => <String, dynamic>{
  'value': instance.value,
  'change_pct': instance.changePct,
  'co2': instance.co2,
  'ch4': instance.ch4,
  'n2o': instance.n2o,
};

_PeakTripModel _$PeakTripModelFromJson(Map<String, dynamic> json) =>
    _PeakTripModel(
      dayName: json['day_name'] as String,
      timeOfDay: json['time_of_day'] as String,
      time: json['time'] as String,
    );

Map<String, dynamic> _$PeakTripModelToJson(_PeakTripModel instance) =>
    <String, dynamic>{
      'day_name': instance.dayName,
      'time_of_day': instance.timeOfDay,
      'time': instance.time,
    };

_InsightModel _$InsightModelFromJson(Map<String, dynamic> json) =>
    _InsightModel(
      co2ChangePct: (json['co2_change_pct'] as num).toDouble(),
      peakTrip: json['peak_trip'] == null
          ? null
          : PeakTripModel.fromJson(json['peak_trip'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$InsightModelToJson(_InsightModel instance) =>
    <String, dynamic>{
      'co2_change_pct': instance.co2ChangePct,
      'peak_trip': instance.peakTrip,
    };

_SummaryRecapModel _$SummaryRecapModelFromJson(Map<String, dynamic> json) =>
    _SummaryRecapModel(
      bensin: FuelSummaryModel.fromJson(json['bensin'] as Map<String, dynamic>),
      diesel: FuelSummaryModel.fromJson(json['diesel'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$SummaryRecapModelToJson(_SummaryRecapModel instance) =>
    <String, dynamic>{'bensin': instance.bensin, 'diesel': instance.diesel};

_FuelSummaryModel _$FuelSummaryModelFromJson(Map<String, dynamic> json) =>
    _FuelSummaryModel(
      fuelName: json['fuel_name'] as String,
      rataRataHarian: (json['rata_rata_harian'] as num).toDouble(),
      co2: (json['co2'] as num).toDouble(),
      ch4: (json['ch4'] as num).toDouble(),
      n2o: (json['n2o'] as num).toDouble(),
    );

Map<String, dynamic> _$FuelSummaryModelToJson(_FuelSummaryModel instance) =>
    <String, dynamic>{
      'fuel_name': instance.fuelName,
      'rata_rata_harian': instance.rataRataHarian,
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
    };

_RecentTripModel _$RecentTripModelFromJson(Map<String, dynamic> json) =>
    _RecentTripModel(
      id: (json['id'] as num).toInt(),
      startLocationName: json['start_location_name'] as String?,
      endLocationName: json['end_location_name'] as String?,
      distanceKm: (json['distance_km'] as num).toDouble(),
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      dateLabel: json['date_label'] as String,
      totalEmissionGram: (json['total_emission_gram'] as num).toDouble(),
      co2Gram: (json['co2_gram'] as num?)?.toDouble() ?? 0,
      ch4Gram: (json['ch4_gram'] as num?)?.toDouble() ?? 0,
      n2oGram: (json['n2o_gram'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$RecentTripModelToJson(_RecentTripModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'start_location_name': instance.startLocationName,
      'end_location_name': instance.endLocationName,
      'distance_km': instance.distanceKm,
      'duration_minutes': instance.durationMinutes,
      'date_label': instance.dateLabel,
      'total_emission_gram': instance.totalEmissionGram,
      'co2_gram': instance.co2Gram,
      'ch4_gram': instance.ch4Gram,
      'n2o_gram': instance.n2oGram,
    };

_VehicleRecapModel _$VehicleRecapModelFromJson(Map<String, dynamic> json) =>
    _VehicleRecapModel(
      id: (json['id'] as num).toInt(),
      vehicleName: json['vehicle_name'] as String,
      photo: json['photo'] as String?,
      fuelType: json['fuel_type'] as String,
      plateNumber: json['plate_number'] as String?,
      status: json['status'] as String? ?? 'aktif',
      rataRataHarian: (json['rata_rata_harian'] as num).toDouble(),
      co2Harian: (json['co2_harian'] as num).toDouble(),
      ch4Harian: (json['ch4_harian'] as num).toDouble(),
      n2oHarian: (json['n2o_harian'] as num).toDouble(),
      year: (json['year'] as num?)?.toInt(),
      fuelConsumption: (json['fuel_consumption'] as num?)?.toDouble(),
      emissionPer100km: (json['emission_per_100km'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$VehicleRecapModelToJson(_VehicleRecapModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'vehicle_name': instance.vehicleName,
      'photo': instance.photo,
      'fuel_type': instance.fuelType,
      'plate_number': instance.plateNumber,
      'status': instance.status,
      'rata_rata_harian': instance.rataRataHarian,
      'co2_harian': instance.co2Harian,
      'ch4_harian': instance.ch4Harian,
      'n2o_harian': instance.n2oHarian,
      'year': instance.year,
      'fuel_consumption': instance.fuelConsumption,
      'emission_per_100km': instance.emissionPer100km,
    };

_TrendRecapModel _$TrendRecapModelFromJson(Map<String, dynamic> json) =>
    _TrendRecapModel(
      period: json['period'] as String,
      vehicleFilter: json['vehicle_filter'] as String,
      co2: (json['co2'] as List<dynamic>)
          .map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      ch4: (json['ch4'] as List<dynamic>)
          .map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      n2o: (json['n2o'] as List<dynamic>)
          .map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      distance:
          (json['distance'] as List<dynamic>?)
              ?.map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TrendItemModel>[],
      avgSpeed:
          (json['avg_speed'] as List<dynamic>?)
              ?.map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TrendItemModel>[],
      efficiencyScore:
          (json['efficiency_score'] as List<dynamic>?)
              ?.map((e) => TrendItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <TrendItemModel>[],
    );

Map<String, dynamic> _$TrendRecapModelToJson(_TrendRecapModel instance) =>
    <String, dynamic>{
      'period': instance.period,
      'vehicle_filter': instance.vehicleFilter,
      'co2': instance.co2,
      'ch4': instance.ch4,
      'n2o': instance.n2o,
      'distance': instance.distance,
      'avg_speed': instance.avgSpeed,
      'efficiency_score': instance.efficiencyScore,
    };

_TrendItemModel _$TrendItemModelFromJson(Map<String, dynamic> json) =>
    _TrendItemModel(
      label: json['label'] as String,
      total: (json['total'] as num).toDouble(),
      breakdown: (json['breakdown'] as List<dynamic>)
          .map((e) => TrendBreakdownModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$TrendItemModelToJson(_TrendItemModel instance) =>
    <String, dynamic>{
      'label': instance.label,
      'total': instance.total,
      'breakdown': instance.breakdown,
    };

_TrendBreakdownModel _$TrendBreakdownModelFromJson(Map<String, dynamic> json) =>
    _TrendBreakdownModel(
      vehicleName: json['vehicle_name'] as String,
      fuelType: json['fuel_type'] as String,
      value: (json['value'] as num).toDouble(),
    );

Map<String, dynamic> _$TrendBreakdownModelToJson(
  _TrendBreakdownModel instance,
) => <String, dynamic>{
  'vehicle_name': instance.vehicleName,
  'fuel_type': instance.fuelType,
  'value': instance.value,
};
