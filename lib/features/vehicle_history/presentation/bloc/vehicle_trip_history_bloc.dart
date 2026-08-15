import 'package:bloc/bloc.dart';
import 'package:intl/intl.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/usecases/fetch_vehicle_history_detail.dart';

import 'vehicle_trip_history_event.dart';
import 'vehicle_trip_history_state.dart';

class VehicleTripHistoryBloc
    extends Bloc<VehicleTripHistoryEvent, VehicleTripHistoryState> {
  final FetchVehicleHistoryDetailUsecase fetchVehicleHistoryDetailUsecase;

  VehicleTripHistoryBloc({required this.fetchVehicleHistoryDetailUsecase})
      : super(VehicleTripHistoryState.initial()) {
    on<VehicleTripHistoryEvent>(
      (event, emit) async {
        await event.map(
          fetch: (value) => _fetchPage(
            emit,
            vehicleId: value.vehicleId,
            page: value.page,
          ),
          search: (value) async {
            emit(state.copyWith(search: value.query));
            await _fetchPage(emit, vehicleId: value.vehicleId, page: 1);
          },
          filterDate: (value) async {
            emit(state.copyWith(
              startDate: value.startDate,
              endDate: value.endDate,
            ));
            await _fetchPage(emit, vehicleId: value.vehicleId, page: 1);
          },
          clearFilters: (value) async {
            emit(state.copyWith(search: '', startDate: null, endDate: null));
            await _fetchPage(emit, vehicleId: value.vehicleId, page: 1);
          },
        );
      },
    );
  }

  Future<void> _fetchPage(
    Emitter<VehicleTripHistoryState> emit, {
    required String vehicleId,
    required int page,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await fetchVehicleHistoryDetailUsecase.call(
      FetchVehicleHistoryDetailParam(
        vehicleId: vehicleId,
        page: page,
        search: state.search.isEmpty ? null : state.search,
        startDate: state.startDate != null
            ? DateFormat('yyyy-MM-dd').format(state.startDate!)
            : null,
        endDate: state.endDate != null
            ? DateFormat('yyyy-MM-dd').format(state.endDate!)
            : null,
      ),
    );

    result.fold(
      (l) => emit(state.copyWith(isLoading: false, errorMessage: l.message)),
      (r) => emit(state.copyWith(isLoading: false, page: r)),
    );
  }
}
