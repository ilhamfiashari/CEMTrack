import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../dashboard/domain/home_tracking_entity.dart';
import '../../dashboard/domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_datasource.dart';
import '../models/chem_track_request_model.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final TrackingRemoteDataSource remoteDataSource;

  TrackingRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, int?>> storeTracking(
      HomeTrackingEntity tracking) async {
    try {
      final id = await remoteDataSource.storeTracking(
        ChemTrackRequestModel.fromEntity(tracking),
      );
      return Right(id);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> reverseGeocode({
    required double lat,
    required double lng,
  }) async {
    try {
      final locationName = await remoteDataSource.reverseGeocode(
        lat: lat,
        lng: lng,
      );
      return Right(locationName);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> sessionHeartbeat() async {
    try {
      await remoteDataSource.sessionHeartbeat();
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
