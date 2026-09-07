import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../home_tracking_entity.dart';

abstract class TrackingRepository {
  Future<Either<Failure, Unit>> storeTracking(HomeTrackingEntity tracking);

  Future<Either<Failure, String?>> reverseGeocode({
    required double lat,
    required double lng,
  });

  /// Menahan idle timeout sesi selama pengukuran emisi berjalan.
  Future<Either<Failure, Unit>> sessionHeartbeat();
}
