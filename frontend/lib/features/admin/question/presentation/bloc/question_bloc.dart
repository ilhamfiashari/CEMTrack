import '../../../../../imports.dart';
import '../../../../../shared/domain/repository/question_repository.dart';
import 'question_event.dart';
import 'question_state.dart';

class QuestionBloc extends Bloc<QuestionEvent, QuestionState> {
  final QuestionRepository _repo;
  QuestionBloc(this._repo) : super(const QuestionState()) {
    on<QuestionEvent>((event, emit) async {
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
        changeOrder: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.changeOrder(ids: value.ids);
          result.fold(
            (l) =>
                emit(state.copyWith(isLoading: false, errorMessage: l.message)),
            (r) => add(const QuestionEvent.started()),
          );
        },
        addQuestion: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.addQuestion(
            title: value.title,
            description: value.description,
          );
          result.fold(
            (l) =>
                emit(state.copyWith(isLoading: false, errorMessage: l.message)),
            (r) => emit(
              state.copyWith(isLoading: false, isQuestionAdded: true),
            ),
          );
        },
        editQuestion: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.editQuestion(
            id: value.id,
            title: value.title,
            description: value.description,
          );
          result.fold(
            (l) =>
                emit(state.copyWith(isLoading: false, errorMessage: l.message)),
            (r) => emit(
              state.copyWith(isLoading: false, isQuestionEdited: true),
            ),
          );
        },
        deleteQuestion: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.deleteQuestion(id: value.id);
          result.fold(
            (l) {
              emit(state.copyWith(isLoading: false, errorMessage: l.message));
              add(const QuestionEvent.started());
            },
            (r) {
              emit(state.copyWith(isLoading: false, isQuestionDeleted: true));
              add(const QuestionEvent.started());
            },
          );
        },
      );
    });
  }
}
