import 'package:smart_emission_tracker/features/home/history/domain/usecases/delete_vehicle_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_history_usecase.dart';
import 'package:smart_emission_tracker/features/home/history/domain/usecases/get_recap_usecase.dart';

import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/vehicle_refresh_controller.dart';

class HistoryBloc extends Bloc<HistoryEvent, HistoryState> {
  final GetHistoryUseCase getHistoryUseCase;
  final GetRecapUseCase getRecapUseCase;
  final DeleteVehicleUseCase deleteVehicleUseCase;
  final VehicleRefreshController? vehicleRefreshController;

  HistoryBloc({
    required this.getHistoryUseCase,
    required this.getRecapUseCase,
    required this.deleteVehicleUseCase,
    this.vehicleRefreshController,
  }) : super(HistoryState.initial()) {
    on<HistoryEvent>(
      (event, emit) async {
        await event.map(
          filterTrend: (value) async {
            emit(
              state.copyWith(
                  isLoadingFilter: true,
                  errorMessage: null,
                  isDeleteSuccess: false),
            );

            final result = await getRecapUseCase.call(
              GetRecapParams(
                period: value.period,
                vehicleId: value.vehicleId,
                startDate: value.startDate,
                endDate: value.endDate,
              ),
            );

            result.fold(
              (l) {
                emit(state.copyWith(
                  isLoadingFilter: false,
                  errorMessage: l.message,
                  // The old trends belong to the previous filter.
                  trends: null,
                ));
              },
              (r) {
                emit(
                  state.copyWith(
                      isLoadingFilter: false,
                      trends: r.trend,
                      vehicles: r.vehicles),
                );
              },
            );
          },
          getHistory: (value) async {
            emit(
              state.copyWith(
                  isLoading: true, errorMessage: null, isDeleteSuccess: false),
            );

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
          fetchRecap: (value) async {
            emit(
              state.copyWith(
                  isLoading: true, errorMessage: null, isDeleteSuccess: false),
            );

            final result = await getRecapUseCase.call(
              GetRecapParams(period: 'weekly', vehicleId: 'all'),
            );

            result.fold(
              (failure) => emit(state.copyWith(
                isLoading: false,
                errorMessage: failure.message,
              )),
              (recap) => emit(state.copyWith(
                  isLoading: false,
                  recap: recap,
                  vehicles: recap.vehicles,
                  trends: recap.trend)),
            );
          },
          deleteVehicle: (value) async {
            emit(
              state.copyWith(
                  isLoading: true, errorMessage: null, isDeleteSuccess: false),
            );

            final result = await deleteVehicleUseCase.call(value.vehicleId);

            result.fold(
              (l) {
                emit(state.copyWith(
                  isLoading: false,
                  errorMessage: l.message,
                ));
              },
              (r) {
                emit(
                  state.copyWith(
                    isLoadingFilter: false,
                    isDeleteSuccess: true,
                  ),
                );
              },
            );
          },
        );
      },
    );
    vehicleRefreshController?.addListener(_refreshVehicles);
  }

  void _refreshVehicles() {
    if (!isClosed) add(const HistoryEvent.fetchRecap());
  }

  @override
  Future<void> close() {
    vehicleRefreshController?.removeListener(_refreshVehicles);
    return super.close();
  }
}
