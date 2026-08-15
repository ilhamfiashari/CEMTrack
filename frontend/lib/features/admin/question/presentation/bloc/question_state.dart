import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../../shared/data/model/question_model.dart';
part 'question_state.freezed.dart';

@freezed
abstract class QuestionState with _$QuestionState {
  const factory QuestionState({
    @Default(false) bool isLoading,
    @Default(false) bool isOrderChanged,
    @Default(false) bool isQuestionAdded,
    @Default(false) bool isQuestionEdited,
    @Default(false) bool isQuestionDeleted,
    @Default([]) List<QuestionData> list,
    String? errorMessage,
  }) = _QuestionState;
}
