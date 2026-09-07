import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/imports.dart';

class FetchTripDetailUsecase
    implements UseCase<TripDetailEntity, FetchTripDetailParam> {
  final TripDetailRepository repository;

  const FetchTripDetailUsecase({required this.repository});

  @override
  Future<Either<Failure, TripDetailEntity>> call(
      FetchTripDetailParam params) {
    return repository.fetchTripDetail(
      tripId: params.tripId,
      asAdmin: params.asAdmin,
    );
  }
}

class FetchTripDetailParam {
  final int tripId;
  final bool asAdmin;

  const FetchTripDetailParam({required this.tripId, this.asAdmin = false});
}
