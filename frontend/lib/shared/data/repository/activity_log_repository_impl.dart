import 'package:smart_emission_tracker/imports.dart';

import '../../../core/error/failures.dart';
import '../../domain/entities/activity_log_entity.dart';
import '../../domain/repository/activity_log_repository.dart';
import '../datasource/activity_log_remote_datasource.dart';

class ActivityLogRepositoryImpl implements ActivityLogRepository {
  final ActivityLogRemoteDataSource remoteDataSource;

  ActivityLogRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, ActivityLogPageEntity>> getMyActivityLog({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  }) async {
    try {
      final response = await remoteDataSource.getMyActivityLog(
        page: page,
        type: type,
        device: device,
        days: days,
        q: q,
      );
      final items = (response['data'] as List? ?? [])
          .map((raw) {
            final row = raw as Map<String, dynamic>;
            return ActivityLogEntryEntity(
              id: row['id'] as int,
              type: row['type'] as String? ?? '',
              description: row['description'] as String? ?? '',
              status: row['status'] as String? ?? 'success',
              ipAddress: row['ip_address'] as String?,
              userAgent: row['user_agent'] as String?,
              location: row['location'] as String?,
              metadata: (row['metadata'] as Map?)?.cast<String, dynamic>(),
              createdAt: row['created_at'] != null
                  ? DateTime.tryParse(row['created_at'] as String)
                  : null,
            );
          })
          .toList();

      final pagination = response['pagination'] as Map<String, dynamic>?;
      return Right(ActivityLogPageEntity(
        items: items,
        currentPage: pagination?['current_page'] as int? ?? 1,
        lastPage: pagination?['last_page'] as int? ?? 1,
        total: pagination?['total'] as int? ?? items.length,
        perPage: pagination?['per_page'] as int? ?? items.length,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> reportActivity({
    required String type,
    required String description,
    String status = 'success',
  }) async {
    try {
      await remoteDataSource.reportActivity(
        type: type,
        description: description,
        status: status,
      );
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
