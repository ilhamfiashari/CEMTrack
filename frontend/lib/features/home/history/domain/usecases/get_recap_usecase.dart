import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../repositories/history_repository.dart';

class GetRecapUseCase implements UseCase<HistoryRecapEntity, GetRecapParams> {
  final HistoryRepository repository;

  GetRecapUseCase(this.repository);

  @override
  Future<Either<Failure, HistoryRecapEntity>> call(
      GetRecapParams params) async {
    return await repository.fetchRecap(
      period: params.period,
      vehicleId: params.vehicleId,
    );
  }
}

class GetRecapParams {
  final String period;
  final String vehicleId;
  final String? date;

  GetRecapParams({required this.period, required this.vehicleId, this.date});
}
