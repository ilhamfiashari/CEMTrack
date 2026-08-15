import '../../../../../imports.dart';
import '../../../../shared/domain/repository/question_repository.dart';
import 'question_event.dart';
import 'question_state.dart';

class FaqBloc extends Bloc<FaqEvent, FaqState> {
  final QuestionRepository _repo;
  FaqBloc(this._repo) : super(const FaqState()) {
    on<FaqEvent>((event, emit) async {
      await event.map(
        started: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.getQuestions();
          result.fold(
            (l) =>
                emit(state.copyWith(isLoading: false, errorMessage: l.message)),
            (r) => emit(state.copyWith(isLoading: false, list: r)),
          );
        },
      );
    });
  }
}
