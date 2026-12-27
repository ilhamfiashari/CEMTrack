import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/fetch_trip_detail_usecase.dart';
import 'trip_detail_state.dart';

class TripDetailCubit extends Cubit<TripDetailState> {
  final FetchTripDetailUsecase fetchTripDetailUsecase;

  TripDetailCubit({required this.fetchTripDetailUsecase})
      : super(const TripDetailState());

  Future<void> fetchDetail(int tripId, {bool asAdmin = false}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await fetchTripDetailUsecase
        .call(FetchTripDetailParam(tripId: tripId, asAdmin: asAdmin));
    // Layarnya bisa sudah ditutup sebelum jawaban datang.
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      )),
      (detail) => emit(state.copyWith(isLoading: false, detail: detail)),
    );
  }
}
