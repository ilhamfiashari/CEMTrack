import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../repositories/history_repository.dart';

class DeleteVehicleUseCase implements UseCase<bool, int> {
  final HistoryRepository repository;

  DeleteVehicleUseCase(this.repository);

  @override
  Future<Either<Failure, bool>> call(int vehicleId) async {
    return await repository.deleteVehicle(vehicleId: vehicleId);
  }
}
