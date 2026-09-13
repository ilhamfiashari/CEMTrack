import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../notification/domain/entities/notification_entity.dart';
import '../../notification/domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;

  NotificationRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications() async {
    try {
      final raw = await remoteDataSource.getNotifications();
      final notifications = raw.map((json) {
        final map = json as Map<String, dynamic>;
        return NotificationEntity(
          id: map['id'] as int,
          startTime: _parseLocal(map['start_time'] as String?),
          endTime: _parseLocal(map['end_time'] as String?),
          distance: (map['distance'] as num?)?.toDouble() ?? 0.0,
          duration: map['duration'] as String? ?? '00:00:00',
          startLocationName: map['start_location_name'] as String?,
          endLocationName: map['end_location_name'] as String?,
          co2: (map['co2'] as num?)?.toDouble() ?? 0.0,
          createdAt:
              _parseLocal(map['created_at'] as String?) ?? DateTime.now(),
          isRead: map['read_at'] != null,
        );
      }).toList();
      return Right(notifications);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      final count = await remoteDataSource.getUnreadCount();
      return Right(count);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(int id) async {
    try {
      await remoteDataSource.markAsRead(id);
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> markAllAsRead() async {
    try {
      await remoteDataSource.markAllAsRead();
      return const Right(unit);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  /// Backend mengirim timestamp dalam UTC (bersuffix "Z") - dikonversi ke
  /// waktu lokal perangkat di sini supaya jam yang ditampilkan (mis. lewat
  /// DateFormat) sesuai WIB, bukan jam UTC mentah.
  DateTime? _parseLocal(String? value) {
    if (value == null) return null;
    return DateTime.tryParse(value)?.toLocal();
  }
}
