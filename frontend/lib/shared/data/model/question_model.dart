import 'package:freezed_annotation/freezed_annotation.dart';

part 'question_model.freezed.dart';
part 'question_model.g.dart';

@freezed
abstract class QuestionData with _$QuestionData {
  const factory QuestionData({
    required int id,
    required String title,
    required String description,
    required int position,
  }) = _QuestionData;

  factory QuestionData.fromJson(Map<String, dynamic> json) =>
      _$QuestionDataFromJson(json);
}

@freezed
abstract class QuestionResponse with _$QuestionResponse {
  const factory QuestionResponse({
    required bool success,
    required String message,
    required List<QuestionData> data,
  }) = _QuestionResponse;

  factory QuestionResponse.fromJson(Map<String, dynamic> json) =>
      _$QuestionResponseFromJson(json);
}
