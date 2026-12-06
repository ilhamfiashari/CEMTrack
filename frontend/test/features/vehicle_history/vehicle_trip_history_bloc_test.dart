import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/entities/vehicle_trip_history_entity.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/repositories/vehicle_history_repository.dart';
import 'package:smart_emission_tracker/features/vehicle_history/domain/usecases/fetch_vehicle_history_detail.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/bloc/vehicle_trip_history_bloc.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/bloc/vehicle_trip_history_event.dart';

class _Repository extends Mock implements VehicleHistoryRepository {}

void main() {
  late _Repository repository;
  late VehicleTripHistoryBloc bloc;
  const vehicleId = 'vehicle-17';
  final page = VehicleTripHistoryPageEntity.empty();

  setUp(() {
    repository = _Repository();
    bloc = VehicleTripHistoryBloc(
      fetchVehicleHistoryDetailUsecase: FetchVehicleHistoryDetailUsecase(
        repository: repository,
      ),
    );
  });
  tearDown(() => bloc.close());

  Future<void> dispatch(VehicleTripHistoryEvent event) async {
    final finished = bloc.stream
        .skipWhile((state) => !state.isLoading)
        .firstWhere((state) => !state.isLoading);
    bloc.add(event);
    await finished;
  }

  test(
    'search and date changes reset pagination and clear all filters',
    () async {
      when(
        () => repository.fetchVehicleHistoryDetail(
          vehicleId: vehicleId,
          page: any(named: 'page'),
          search: any(named: 'search'),
          startDate: any(named: 'startDate'),
          endDate: any(named: 'endDate'),
        ),
      ).thenAnswer((_) async => Right(page));

      await dispatch(
        const VehicleTripHistoryEvent.fetch(vehicleId: vehicleId, page: 3),
      );
      await dispatch(
        const VehicleTripHistoryEvent.search(
          vehicleId: vehicleId,
          query: 'pasar',
        ),
      );
      await dispatch(
        VehicleTripHistoryEvent.filterDate(
          vehicleId: vehicleId,
          startDate: DateTime(2026, 12, 1),
          endDate: DateTime(2026, 12, 5),
        ),
      );
      await dispatch(
        const VehicleTripHistoryEvent.clearFilters(vehicleId: vehicleId),
      );

      verifyInOrder([
        () =>
            repository.fetchVehicleHistoryDetail(vehicleId: vehicleId, page: 3),
        () => repository.fetchVehicleHistoryDetail(
          vehicleId: vehicleId,
          page: 1,
          search: 'pasar',
        ),
        () => repository.fetchVehicleHistoryDetail(
          vehicleId: vehicleId,
          page: 1,
          search: 'pasar',
          startDate: '2026-12-01',
          endDate: '2026-12-05',
        ),
        () =>
            repository.fetchVehicleHistoryDetail(vehicleId: vehicleId, page: 1),
      ]);
      expect(bloc.state.search, isEmpty);
      expect(bloc.state.startDate, isNull);
      expect(bloc.state.endDate, isNull);
      expect(bloc.state.page, same(page));
    },
  );

  test(
    'a failed load clears loading and a successful retry clears the error',
    () async {
      var attempts = 0;
      when(
        () =>
            repository.fetchVehicleHistoryDetail(vehicleId: vehicleId, page: 1),
      ).thenAnswer((_) async {
        attempts++;
        return attempts == 1
            ? Left(ServerFailure('Riwayat tidak tersedia'))
            : Right(page);
      });
      const event = VehicleTripHistoryEvent.fetch(vehicleId: vehicleId);

      await dispatch(event);
      expect(bloc.state.isLoading, isFalse);
      expect(bloc.state.errorMessage, 'Riwayat tidak tersedia');

      await dispatch(event);
      expect(bloc.state.isLoading, isFalse);
      expect(bloc.state.errorMessage, isNull);
      expect(bloc.state.page, same(page));
    },
  );
}
