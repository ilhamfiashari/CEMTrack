import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../repositories/notification_repository.dart';

class GetUnreadNotificationCountUseCase implements UseCase<int, NoParams> {
  final NotificationRepository repository;

  GetUnreadNotificationCountUseCase(this.repository);

  @override
  Future<Either<Failure, int>> call(NoParams params) async {
    return await repository.getUnreadCount();
  }
}
