import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../entities/notification_entity.dart';

abstract class NotificationRepository {
  Future<Either<Failure, List<NotificationEntity>>> getNotifications();

  Future<Either<Failure, int>> getUnreadCount();

  Future<Either<Failure, Unit>> markAsRead(int id);

  Future<Either<Failure, Unit>> markAllAsRead();
}
