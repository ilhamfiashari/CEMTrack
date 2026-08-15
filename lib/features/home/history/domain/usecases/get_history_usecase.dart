import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/history_entity.dart';
import '../repositories/history_repository.dart';

class GetHistoryUseCase implements UseCase<HistoryEntity, GetHistoryParams> {
  final HistoryRepository repository;

  GetHistoryUseCase(this.repository);

  @override
  Future<Either<Failure, HistoryEntity>> call(GetHistoryParams params) async {
    return await repository.getHistory(
      period: params.period,
      date: params.date,
    );
  }
}

class GetHistoryParams {
  final String period;
  final String? date;

  GetHistoryParams({required this.period, this.date});
}
