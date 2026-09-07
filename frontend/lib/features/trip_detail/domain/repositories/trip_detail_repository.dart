import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

abstract class TripDetailRepository {
  Future<Either<Failure, TripDetailEntity>> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  });
}
