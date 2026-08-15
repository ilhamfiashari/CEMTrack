import 'package:bloc/bloc.dart';

import '../../domain/usecases/get_user_login_logs_usecase.dart';
import 'user_login_logs_event.dart';
import 'user_login_logs_state.dart';

class UserLoginLogsBloc extends Bloc<UserLoginLogsEvent, UserLoginLogsState> {
  final GetUserLoginLogsUseCase getUserLoginLogsUseCase;

  UserLoginLogsBloc({required this.getUserLoginLogsUseCase})
      : super(UserLoginLogsState.initial()) {
    on<UserLoginLogsEvent>(
      (event, emit) async {
        emit(state.copyWith(isLoading: true, errorMessage: null));

        final result = await getUserLoginLogsUseCase(
          id: event.userId,
          page: event.page,
        );

        result.fold(
          (failure) => emit(state.copyWith(
            isLoading: false,
            errorMessage: failure.message,
          )),
          (page) => emit(state.copyWith(isLoading: false, page: page)),
        );
      },
    );
  }
}
