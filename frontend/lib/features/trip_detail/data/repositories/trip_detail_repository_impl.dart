import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/datasources/trip_detail_remote_datasource.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/models/trip_detail_model.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/entities/trip_detail_entity.dart';
import 'package:smart_emission_tracker/features/trip_detail/domain/repositories/trip_detail_repository.dart';
import 'package:smart_emission_tracker/imports.dart';

class TripDetailRepositoryImpl implements TripDetailRepository {
  final TripDetailRemoteDatasource remoteDatasource;

  const TripDetailRepositoryImpl({required this.remoteDatasource});

  @override
  Future<Either<Failure, TripDetailEntity>> fetchTripDetail({
    required int tripId,
    bool asAdmin = false,
  }) async {
    try {
      final response = await remoteDatasource.fetchTripDetail(
        tripId: tripId,
        asAdmin: asAdmin,
      );
      final responseModel = TripDetailModel.fromJson(response);

      return Right(responseModel.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
