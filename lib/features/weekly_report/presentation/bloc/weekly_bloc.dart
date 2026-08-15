import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_history_usecase.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_event.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_state.dart';
import 'package:smart_emission_tracker/imports.dart';

class WeeklyBloc extends Bloc<WeeklyEvent, WeeklyState> {
  final GetHistoryUseCase getHistoryUseCase;

  WeeklyBloc({required this.getHistoryUseCase}) : super(WeeklyState.initial()) {
    on<WeeklyEvent>(
      (event, emit) async {
        await event.map(
          getReport: (value) async {
            emit(state.copyWith(isLoading: true, errorMessage: null));
            final result = await getHistoryUseCase(
              GetHistoryParams(period: value.period, date: value.date),
            );
            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (history) => emit(state.copyWith(
                isLoading: false,
                history: history,
              )),
            );
          },
        );
      },
    );
  }
}
