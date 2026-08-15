import 'package:freezed_annotation/freezed_annotation.dart';

part 'about_app_model_response.freezed.dart';
part 'about_app_model_response.g.dart';

@freezed
abstract class AboutAppModelResponse with _$AboutAppModelResponse {
  const factory AboutAppModelResponse({
    required bool success,
    required String message,
    required AboutAppData data,
  }) = _AboutAppModelResponse;

  factory AboutAppModelResponse.fromJson(Map<String, dynamic> json) =>
      _$AboutAppModelResponseFromJson(json);
}

@freezed
abstract class AboutAppData with _$AboutAppData {
  const factory AboutAppData({
    required int id,
    @JsonKey(name: 'app_name') required String appName,
    required String version,
    required String description,
    @JsonKey(name: 'created_at') required String createdAt,
    @JsonKey(name: 'updated_at') required String updatedAt,
  }) = _AboutAppData;

  factory AboutAppData.fromJson(Map<String, dynamic> json) =>
      _$AboutAppDataFromJson(json);
}
