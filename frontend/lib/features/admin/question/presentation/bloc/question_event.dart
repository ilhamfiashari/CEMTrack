import 'package:freezed_annotation/freezed_annotation.dart';
part 'question_event.freezed.dart';

@freezed
class QuestionEvent with _$QuestionEvent {
  const factory QuestionEvent.started() = _Started;

  const factory QuestionEvent.changeOrder({required List<int> ids}) =
      _ChangeOrder;

  const factory QuestionEvent.addQuestion({
    required String title,
    required String description,
  }) = _AddQuestion;

  const factory QuestionEvent.editQuestion({
    required int id,
    required String title,
    required String description,
  }) = _EditQuestion;

  const factory QuestionEvent.deleteQuestion({required int id}) =
      _DeleteQuestion;
}
