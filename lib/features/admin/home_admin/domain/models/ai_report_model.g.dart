// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ai_report_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AiReportModel _$AiReportModelFromJson(Map<String, dynamic> json) =>
    _AiReportModel(
      totalPrediction: (json['total_prediction'] as num).toDouble(),
      co2Prediction: (json['co2_prediction'] as num).toDouble(),
      ch4Prediction: (json['ch4_prediction'] as num).toDouble(),
      n2oPrediction: (json['n2o_prediction'] as num).toDouble(),
      dieselPrediction: (json['diesel_prediction'] as num).toDouble(),
      bensinPrediction: (json['bensin_prediction'] as num).toDouble(),
      bensinCo2Prediction: (json['bensin_co2_prediction'] as num).toDouble(),
      bensinCh4Prediction: (json['bensin_ch4_prediction'] as num).toDouble(),
      bensinN2oPrediction: (json['bensin_n2o_prediction'] as num).toDouble(),
      dieselCo2Prediction: (json['diesel_co2_prediction'] as num).toDouble(),
      dieselCh4Prediction: (json['diesel_ch4_prediction'] as num).toDouble(),
      dieselN2oPrediction: (json['diesel_n2o_prediction'] as num).toDouble(),
      bensinDaily: (json['bensin_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      dieselDaily: (json['diesel_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      co2Daily: (json['co2_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      ch4Daily: (json['ch4_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      n2oDaily: (json['n2o_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      actualCo2Daily: (json['actual_co2_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      actualCh4Daily: (json['actual_ch4_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
      actualN2oDaily: (json['actual_n2o_daily'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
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

Map<String, dynamic> _$AiReportModelToJson(_AiReportModel instance) =>
    <String, dynamic>{
      'total_prediction': instance.totalPrediction,
      'co2_prediction': instance.co2Prediction,
      'ch4_prediction': instance.ch4Prediction,
      'n2o_prediction': instance.n2oPrediction,
      'diesel_prediction': instance.dieselPrediction,
      'bensin_prediction': instance.bensinPrediction,
      'bensin_co2_prediction': instance.bensinCo2Prediction,
      'bensin_ch4_prediction': instance.bensinCh4Prediction,
      'bensin_n2o_prediction': instance.bensinN2oPrediction,
      'diesel_co2_prediction': instance.dieselCo2Prediction,
      'diesel_ch4_prediction': instance.dieselCh4Prediction,
      'diesel_n2o_prediction': instance.dieselN2oPrediction,
      'bensin_daily': instance.bensinDaily,
      'diesel_daily': instance.dieselDaily,
      'co2_daily': instance.co2Daily,
      'ch4_daily': instance.ch4Daily,
      'n2o_daily': instance.n2oDaily,
      'actual_co2_daily': instance.actualCo2Daily,
      'actual_ch4_daily': instance.actualCh4Daily,
      'actual_n2o_daily': instance.actualN2oDaily,
      'recommendations': instance.recommendations,
      'xai_bensin': instance.xaiBensin,
      'xai_diesel': instance.xaiDiesel,
    };

_RecommendationModel _$RecommendationModelFromJson(Map<String, dynamic> json) =>
    _RecommendationModel(
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
    );

Map<String, dynamic> _$RecommendationModelToJson(
        _RecommendationModel instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'priority': instance.priority,
    };

_XaiFeatureModel _$XaiFeatureModelFromJson(Map<String, dynamic> json) =>
    _XaiFeatureModel(
      feature: json['feature'] as String,
      impact: (json['impact'] as num).toDouble(),
    );

Map<String, dynamic> _$XaiFeatureModelToJson(_XaiFeatureModel instance) =>
    <String, dynamic>{
      'feature': instance.feature,
      'impact': instance.impact,
    };
