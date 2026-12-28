import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/repositories/tracking_repository.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/store_tracking_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';

class _Repository implements TrackingRepository {
  HomeTrackingEntity? sent;

  @override
  Future<Either<Failure, int?>> storeTracking(
    HomeTrackingEntity tracking,
  ) async {
    sent = tracking;
    return const Right(42);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _vehicle = VehicleEntity(
  id: 1,
  vehicleName: 'Avanza',
  photo: null,
  fuelType: 'Bensin',
  year: 2020,
  engineCapacity: 1500,
  status: 'active',
  plateNumber: 'BE 1 AA',
);

void main() {
  test(
    'id tersimpan diteruskan, dan tidak terbaca ulang saat memilih lagi',
    () async {
      final bloc = DashboardBloc(
        storeTrackingUseCase: StoreTrackingUseCase(_Repository()),
      );
      addTearDown(bloc.close);

      bloc.add(const DashboardEvent.stopTracking());
      final saved = await bloc.stream.firstWhere(
        (s) => s.successUpdateTrackingData,
      );
      expect(saved.savedTripId, 42);

      bloc.add(const DashboardEvent.setSelectedVehicle(vehicle: _vehicle));
      final next = await bloc.stream.first;
      expect(next.successUpdateTrackingData, isFalse);
    },
  );

  test('rute dan kecepatan tertinggi ikut tersimpan', () async {
    final repository = _Repository();
    final bloc = DashboardBloc(
      storeTrackingUseCase: StoreTrackingUseCase(repository),
    );
    addTearDown(bloc.close);

    const route = [
      {'lat': -5.36, 'lng': 105.31},
      {'lat': -5.37, 'lng': 105.32},
    ];
    bloc
      ..add(const DashboardEvent.setSelectedVehicle(vehicle: _vehicle))
      ..add(const DashboardEvent.startTracking())
      ..add(
        const DashboardEvent.updateTrackingData(
          trackingEntity: HomeTrackingEntity(
            distance: 1.6,
            maxSpeed: 52.5,
            routePoints: route,
          ),
          isStop: true,
        ),
      );
    await bloc.stream.firstWhere((s) => s.successUpdateTrackingData);

    expect(repository.sent?.maxSpeed, 52.5);
    expect(repository.sent?.routePoints, route);

    // Perjalanan berikutnya mulai tanpa rute yang lama.
    bloc.add(const DashboardEvent.startTracking());
    final next = await bloc.stream.first;
    expect(next.trackingEntity.routePoints, isNull);
    expect(next.trackingEntity.maxSpeed, isNull);
  });
}
