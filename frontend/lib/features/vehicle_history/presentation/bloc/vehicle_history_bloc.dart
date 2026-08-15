import 'package:bloc/bloc.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/usecases/fetch_vehicle_history.dart';
import 'vehicle_history_event.dart';
import 'vehicle_history_state.dart';

class VehicleHistoryBloc
    extends Bloc<VehicleHistoryEvent, VehicleHistoryState> {
  final FetchVehicleHistoryUsecase fetchVehicleHistoryUsecase;

  VehicleHistoryBloc({
    required this.fetchVehicleHistoryUsecase,
  }) : super(VehicleHistoryState.initial()) {
    on<VehicleHistoryEvent>(
      (event, emit) async {
        await event.map(
          getVehicleHistory: (value) async {
            emit(
              state.copyWith(
                isLoading: true,
                errorMessage: null,
              ),
            );

            final response = await fetchVehicleHistoryUsecase.call(
              FetchVehicleHistoryParam(
                vehicleId: value.vehicleId,
                period: state.selectedPeriod,
              ),
            );

            response.fold(
              (l) {
                emit(
                  state.copyWith(errorMessage: l.message, isLoading: false),
                );
              },
              (r) {
                emit(state.copyWith(isLoading: false, summaryData: r));
              },
            );
          },
          filterPeriod: (value) async {
            emit(
              state.copyWith(
                isLoading: true,
                errorMessage: null,
              ),
            );

            final response = await fetchVehicleHistoryUsecase.call(
              FetchVehicleHistoryParam(
                vehicleId: value.vehicleId,
                period: state.selectedPeriod,
                startDate: state.startDate,
                endDate: state.endDate,
              ),
            );

            response.fold(
              (l) {
                emit(
                  state.copyWith(errorMessage: l.toString(), isLoading: false),
                );
              },
              (r) {
                emit(state.copyWith(isLoading: false, summaryData: r));
              },
            );
          },
          setFilter: (value) {
            emit(
              state.copyWith(
                endDate: value.endDate,
                selectedPeriod: value.period,
                startDate: value.startDate,
              ),
            );
          },
        );
      },
    );
  }
}
