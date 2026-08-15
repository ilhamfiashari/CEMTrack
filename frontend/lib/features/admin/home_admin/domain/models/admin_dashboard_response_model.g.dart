// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_dashboard_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AdminDashboardResponse _$AdminDashboardResponseFromJson(
        Map<String, dynamic> json) =>
    _AdminDashboardResponse(
      summaryCards: (json['summary_cards'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, (e as num).toDouble()),
      ),
      summaryTrends: (json['summary_trends'] as Map<String, dynamic>?)?.map(
            (k, e) =>
                MapEntry(k, SummaryTrend.fromJson(e as Map<String, dynamic>)),
          ) ??
          const {},
      totalEmissionsKg:
          (json['total_emissions_kg'] as Map<String, dynamic>).map(
        (k, e) =>
            MapEntry(k, TotalEmissionsKg.fromJson(e as Map<String, dynamic>)),
      ),
      distributionPerGasKg:
          Map<String, num>.from(json['distribution_per_gas_kg'] as Map),
      emissionsChart: EmissionsChart.fromJson(
          json['emissions_chart'] as Map<String, dynamic>),
      topVehicles: (json['top_vehicles'] as List<dynamic>)
          .map((e) => TopVehicle.fromJson(e as Map<String, dynamic>))
          .toList(),
      topUsers: (json['top_users'] as List<dynamic>?)
              ?.map((e) => TopUser.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$AdminDashboardResponseToJson(
        _AdminDashboardResponse instance) =>
    <String, dynamic>{
      'summary_cards': instance.summaryCards,
      'summary_trends': instance.summaryTrends,
      'total_emissions_kg': instance.totalEmissionsKg,
      'distribution_per_gas_kg': instance.distributionPerGasKg,
      'emissions_chart': instance.emissionsChart,
      'top_vehicles': instance.topVehicles,
      'top_users': instance.topUsers,
    };

_SummaryTrend _$SummaryTrendFromJson(Map<String, dynamic> json) =>
    _SummaryTrend(
      change: json['change'] as num,
      label: json['label'] as String,
      isDirectDiff: json['is_direct_diff'] as bool? ?? false,
    );

Map<String, dynamic> _$SummaryTrendToJson(_SummaryTrend instance) =>
    <String, dynamic>{
      'change': instance.change,
      'label': instance.label,
      'is_direct_diff': instance.isDirectDiff,
    };

_EmissionsChart _$EmissionsChartFromJson(Map<String, dynamic> json) =>
    _EmissionsChart(
      labels:
          (json['labels'] as List<dynamic>).map((e) => e as String).toList(),
      datasets: (json['datasets'] as Map<String, dynamic>).map(
        (k, e) => MapEntry(k, Dataset.fromJson(e as Map<String, dynamic>)),
      ),
    );

Map<String, dynamic> _$EmissionsChartToJson(_EmissionsChart instance) =>
    <String, dynamic>{
      'labels': instance.labels,
      'datasets': instance.datasets,
    };

_Dataset _$DatasetFromJson(Map<String, dynamic> json) => _Dataset(
      diesel: (json['diesel'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      bensin: (json['bensin'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
    );

Map<String, dynamic> _$DatasetToJson(_Dataset instance) => <String, dynamic>{
      'diesel': instance.diesel,
      'bensin': instance.bensin,
    };

_TopVehicle _$TopVehicleFromJson(Map<String, dynamic> json) => _TopVehicle(
      name: json['name'] as String,
      totalEmissionKg: json['total_emission_kg'] as num,
      co2EAvgKg: json['co2e_avg_kg'] as num,
      photo: json['photo'] as String?,
      co2Kg: json['co2_kg'] as num? ?? 0,
      ch4Kg: json['ch4_kg'] as num? ?? 0,
      n2oKg: json['n2o_kg'] as num? ?? 0,
    );

Map<String, dynamic> _$TopVehicleToJson(_TopVehicle instance) =>
    <String, dynamic>{
      'name': instance.name,
      'total_emission_kg': instance.totalEmissionKg,
      'co2e_avg_kg': instance.co2EAvgKg,
      'photo': instance.photo,
      'co2_kg': instance.co2Kg,
      'ch4_kg': instance.ch4Kg,
      'n2o_kg': instance.n2oKg,
    };

_TopUser _$TopUserFromJson(Map<String, dynamic> json) => _TopUser(
      name: json['name'] as String,
      totalEmissionKg: json['total_emission_kg'] as num,
      photo: json['photo'] as String?,
      co2Kg: json['co2_kg'] as num? ?? 0,
      ch4Kg: json['ch4_kg'] as num? ?? 0,
      n2oKg: json['n2o_kg'] as num? ?? 0,
    );

Map<String, dynamic> _$TopUserToJson(_TopUser instance) => <String, dynamic>{
      'name': instance.name,
      'total_emission_kg': instance.totalEmissionKg,
      'photo': instance.photo,
      'co2_kg': instance.co2Kg,
      'ch4_kg': instance.ch4Kg,
      'n2o_kg': instance.n2oKg,
    };

_TotalEmissionsKg _$TotalEmissionsKgFromJson(Map<String, dynamic> json) =>
    _TotalEmissionsKg(
      total: json['total'] as num,
      diesel: json['diesel'] as num,
      bensin: json['bensin'] as num,
    );

Map<String, dynamic> _$TotalEmissionsKgToJson(_TotalEmissionsKg instance) =>
    <String, dynamic>{
      'total': instance.total,
      'diesel': instance.diesel,
      'bensin': instance.bensin,
    };
