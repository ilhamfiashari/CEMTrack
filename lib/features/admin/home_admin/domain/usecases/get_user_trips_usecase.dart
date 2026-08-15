import 'package:fpdart/fpdart.dart';

import '../../../../../core/error/failures.dart';
import '../models/user_trip_entity.dart';
import '../repositories/admin_repository.dart';

class GetUserTripsUseCase {
  final AdminRepository _repository;

  GetUserTripsUseCase(this._repository);

  Future<Either<Failure, List<UserTripEntity>>> call({required int id}) {
    return _repository.getUserTrips(id: id);
  }
}
