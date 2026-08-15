import '../../../../../imports.dart';
import '../../domain/repositories/about_repository.dart';
import 'about_event.dart';
import 'about_state.dart';

class AboutBloc extends Bloc<AboutEvent, AboutState> {
  final AboutRepository _repo;

  AboutBloc(this._repo) : super(const AboutState()) {
    on<AboutEvent>((event, emit) async {
      await event.map(
        initial: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));
          final result = await _repo.getAboutData();
          result.fold(
            (l) =>
                emit(state.copyWith(isLoading: false, errorMessage: l.message)),
            (r) => emit(state.copyWith(isLoading: false, data: r)),
          );
        },
        updateData: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));

          final response = await _repo.updateData(
            appName: value.appName,
            version: value.version,
            description: value.description,
          );

          response.fold(
            (l) {
              emit(
                state.copyWith(isLoading: false, errorMessage: l.message),
              );
            },
            (r) {
              emit(
                state.copyWith(
                  isLoading: false,
                  isUpdateSuccess: true,
                  data: r,
                ),
              );
            },
          );
        },
      );
    });
  }
}
