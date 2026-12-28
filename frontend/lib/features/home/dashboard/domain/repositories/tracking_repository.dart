import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../home_tracking_entity.dart';

abstract class TrackingRepository {
  /// Berhasil berarti id perjalanan yang baru, atau null bila tak dikirim.
  Future<Either<Failure, int?>> storeTracking(HomeTrackingEntity tracking);

  Future<Either<Failure, String?>> reverseGeocode({
    required double lat,
    required double lng,
  });

  /// Menahan idle timeout sesi selama pengukuran emisi berjalan.
  Future<Either<Failure, Unit>> sessionHeartbeat();
}
