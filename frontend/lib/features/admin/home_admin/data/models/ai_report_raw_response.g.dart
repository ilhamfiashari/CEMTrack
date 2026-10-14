// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_report_raw_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiReportRawResponse _$AiReportRawResponseFromJson(Map<String, dynamic> json) =>
    _AiReportRawResponse(
      status: json['status'] as String,
      dataBensin: (json['data_bensin'] as List<dynamic>)
          .map((e) => AiTimestepResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      dataDiesel: (json['data_diesel'] as List<dynamic>)
          .map((e) => AiTimestepResponse.fromJson(e as Map<String, dynamic>))
          .toList(),
      scalers:
          AiReportScalers.fromJson(json['scalers'] as Map<String, dynamic>),
      recommendations: (json['recommendations'] as List<dynamic>)
          .map((e) => RecommendationModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      xaiBensin: (json['xai_bensin'] as List<dynamic>)
          .map((e) => XaiFeatureModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      xaiDiesel: (json['xai_diesel'] as List<dynamic>)
          .map((e) => XaiFeatureModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$AiReportRawResponseToJson(
        _AiReportRawResponse instance) =>
    <String, dynamic>{
      'status': instance.status,
      'data_bensin': instance.dataBensin,
      'data_diesel': instance.dataDiesel,
      'scalers': instance.scalers,
      'recommendations': instance.recommendations,
      'xai_bensin': instance.xaiBensin,
      'xai_diesel': instance.xaiDiesel,
    };

_AiReportScalers _$AiReportScalersFromJson(Map<String, dynamic> json) =>
    _AiReportScalers(
      co2Max: (json['co2_max'] as num).toDouble(),
      co2Min: (json['co2_min'] as num).toDouble(),
      ch4Max: (json['ch4_max'] as num).toDouble(),
      ch4Min: (json['ch4_min'] as num).toDouble(),
      n2oMax: (json['n2o_max'] as num).toDouble(),
      n2oMin: (json['n2o_min'] as num).toDouble(),
    );

Map<String, dynamic> _$AiReportScalersToJson(_AiReportScalers instance) =>
    <String, dynamic>{
      'co2_max': instance.co2Max,
      'co2_min': instance.co2Min,
      'ch4_max': instance.ch4Max,
      'ch4_min': instance.ch4Min,
      'n2o_max': instance.n2oMax,
      'n2o_min': instance.n2oMin,
    };

_AiTimestepResponse _$AiTimestepResponseFromJson(Map<String, dynamic> json) =>
    _AiTimestepResponse(
      f1: (json['f1'] as num).toDouble(),
      f2: (json['f2'] as num).toDouble(),
      f3: (json['f3'] as num).toDouble(),
      f4: (json['f4'] as num).toDouble(),
      f5: (json['f5'] as num).toDouble(),
      f6: (json['f6'] as num).toDouble(),
      f7: (json['f7'] as num).toDouble(),
      f8: (json['f8'] as num).toDouble(),
      f9: (json['f9'] as num).toDouble(),
      f10: (json['f10'] as num).toDouble(),
      f11: (json['f11'] as num).toDouble(),
      f12: (json['f12'] as num).toDouble(),
      f13: (json['f13'] as num).toDouble(),
      f14: (json['f14'] as num).toDouble(),
      f15: (json['f15'] as num).toDouble(),
      f16: (json['f16'] as num).toDouble(),
      f17: (json['f17'] as num).toDouble(),
      f18: (json['f18'] as num).toDouble(),
      f19: (json['f19'] as num).toDouble(),
      f20: (json['f20'] as num).toDouble(),
      f21: (json['f21'] as num).toDouble(),
      f22: (json['f22'] as num).toDouble(),
      f23: (json['f23'] as num).toDouble(),
    );

Map<String, dynamic> _$AiTimestepResponseToJson(_AiTimestepResponse instance) =>
    <String, dynamic>{
      'f1': instance.f1,
      'f2': instance.f2,
      'f3': instance.f3,
      'f4': instance.f4,
      'f5': instance.f5,
      'f6': instance.f6,
      'f7': instance.f7,
      'f8': instance.f8,
      'f9': instance.f9,
      'f10': instance.f10,
      'f11': instance.f11,
      'f12': instance.f12,
      'f13': instance.f13,
      'f14': instance.f14,
      'f15': instance.f15,
      'f16': instance.f16,
      'f17': instance.f17,
      'f18': instance.f18,
      'f19': instance.f19,
      'f20': instance.f20,
      'f21': instance.f21,
      'f22': instance.f22,
      'f23': instance.f23,
    };
