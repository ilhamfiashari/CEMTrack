import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../home_tracking_entity.dart';
import '../repositories/tracking_repository.dart';

class StoreTrackingUseCase implements UseCase<Unit, HomeTrackingEntity> {
  final TrackingRepository repository;

  StoreTrackingUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(HomeTrackingEntity params) async {
    return await repository.storeTracking(params);
  }
}
