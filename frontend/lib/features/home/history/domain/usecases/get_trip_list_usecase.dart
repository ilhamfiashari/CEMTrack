import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../entities/trip_history_entity.dart';
import '../repositories/history_repository.dart';

class GetTripListParams {
  final int page;
  final int perPage;
  final String sort;
  final String? vehicleId;
  final String? startDate;
  final String? endDate;
  final String? query;

  GetTripListParams({
    required this.page,
    this.perPage = 5,
    this.sort = 'desc',
    this.vehicleId,
    this.startDate,
    this.endDate,
    this.query,
  });
}

class GetTripListUseCase
    implements UseCase<TripHistoryPageEntity, GetTripListParams> {
  final HistoryRepository repository;

  GetTripListUseCase(this.repository);

  @override
  Future<Either<Failure, TripHistoryPageEntity>> call(
      GetTripListParams params) async {
    return await repository.getTripList(
      page: params.page,
      perPage: params.perPage,
      sort: params.sort,
      vehicleId: params.vehicleId,
      startDate: params.startDate,
      endDate: params.endDate,
      query: params.query,
    );
  }
}
