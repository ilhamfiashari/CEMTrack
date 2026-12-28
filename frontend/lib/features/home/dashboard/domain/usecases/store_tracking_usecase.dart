import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../home_tracking_entity.dart';
import '../repositories/tracking_repository.dart';

class StoreTrackingUseCase implements UseCase<int?, HomeTrackingEntity> {
  final TrackingRepository repository;

  StoreTrackingUseCase(this.repository);

  @override
  Future<Either<Failure, int?>> call(HomeTrackingEntity params) async {
    return await repository.storeTracking(params);
  }
}
