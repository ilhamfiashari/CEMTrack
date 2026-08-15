import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/models/ai_report_model.dart';

part 'ai_report_raw_response.freezed.dart';
part 'ai_report_raw_response.g.dart';

@freezed
abstract class AiReportRawResponse with _$AiReportRawResponse {
  const factory AiReportRawResponse({
    @JsonKey(name: "status") required String status,
    @JsonKey(name: "data_bensin") required List<AiTimestepResponse> dataBensin,
    @JsonKey(name: "data_diesel") required List<AiTimestepResponse> dataDiesel,
    @JsonKey(name: "scalers") required AiReportScalers scalers,
    @JsonKey(name: "recommendations")
    required List<RecommendationModel> recommendations,
    @JsonKey(name: "xai_bensin") required List<XaiFeatureModel> xaiBensin,
    @JsonKey(name: "xai_diesel") required List<XaiFeatureModel> xaiDiesel,
  }) = _AiReportRawResponse;

  factory AiReportRawResponse.fromJson(Map<String, dynamic> json) =>
      _$AiReportRawResponseFromJson(json);
}

@freezed
abstract class AiReportScalers with _$AiReportScalers {
  const factory AiReportScalers({
    @JsonKey(name: "co2_max") required double co2Max,
    @JsonKey(name: "co2_min") required double co2Min,
    @JsonKey(name: "ch4_max") required double ch4Max,
    @JsonKey(name: "ch4_min") required double ch4Min,
    @JsonKey(name: "n2o_max") required double n2oMax,
    @JsonKey(name: "n2o_min") required double n2oMin,
  }) = _AiReportScalers;

  factory AiReportScalers.fromJson(Map<String, dynamic> json) =>
      _$AiReportScalersFromJson(json);
}

@freezed
abstract class AiTimestepResponse with _$AiTimestepResponse {
  const factory AiTimestepResponse({
    @JsonKey(name: "f1") required double f1,
    @JsonKey(name: "f2") required double f2,
    @JsonKey(name: "f3") required double f3,
    @JsonKey(name: "f4") required double f4,
    @JsonKey(name: "f5") required double f5,
    @JsonKey(name: "f6") required double f6,
    @JsonKey(name: "f7") required double f7,
    @JsonKey(name: "f8") required double f8,
    @JsonKey(name: "f9") required double f9,
    @JsonKey(name: "f10") required double f10,
    @JsonKey(name: "f11") required double f11,
    @JsonKey(name: "f12") required double f12,
    @JsonKey(name: "f13") required double f13,
    @JsonKey(name: "f14") required double f14,
    @JsonKey(name: "f15") required double f15,
    @JsonKey(name: "f16") required double f16,
    @JsonKey(name: "f17") required double f17,
    @JsonKey(name: "f18") required double f18,
    @JsonKey(name: "f19") required double f19,
    @JsonKey(name: "f20") required double f20,
    @JsonKey(name: "f21") required double f21,
    @JsonKey(name: "f22") required double f22,
    @JsonKey(name: "f23") required double f23,
  }) = _AiTimestepResponse;

  factory AiTimestepResponse.fromJson(Map<String, dynamic> json) =>
      _$AiTimestepResponseFromJson(json);
}
