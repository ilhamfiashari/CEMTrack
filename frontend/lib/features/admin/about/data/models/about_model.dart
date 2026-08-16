import 'package:freezed_annotation/freezed_annotation.dart';

part 'about_model.freezed.dart';
part 'about_model.g.dart';

@freezed
abstract class AboutData with _$AboutData {
  const factory AboutData({
    required int id,
    @JsonKey(name: 'app_name') required String appName,
    required String version,
    required String description,
  }) = _AboutData;

  factory AboutData.fromJson(Map<String, dynamic> json) =>
      _$AboutDataFromJson(json);
}

@freezed
abstract class AboutResponse with _$AboutResponse {
  const factory AboutResponse({
    required bool success,
    required String message,
    AboutData? data,
  }) = _AboutResponse;

  factory AboutResponse.fromJson(Map<String, dynamic> json) =>
      _$AboutResponseFromJson(json);
}
