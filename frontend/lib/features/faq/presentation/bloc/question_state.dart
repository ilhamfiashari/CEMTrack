import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../../shared/data/model/question_model.dart';
part 'question_state.freezed.dart';

@freezed
abstract class FaqState with _$FaqState {
  const factory FaqState({
    @Default(false) bool isLoading,
    @Default([]) List<QuestionData> list,
    String? errorMessage,
  }) = _FaqState;
}
