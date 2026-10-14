import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';

import '../../../../../core/error/failures.dart';
import '../../domain/entities/active_session_entity.dart';
import '../../domain/entities/login_attempt_entity.dart';
import '../../domain/entities/security_policy_entity.dart';
import '../../domain/entities/security_stats_entity.dart';
import '../../domain/repositories/security_repository.dart';
import '../datasources/security_remote_data_source.dart';

class SecurityRepositoryImpl implements SecurityRepository {
  final SecurityRemoteDataSource remoteDataSource;

  SecurityRepositoryImpl(this.remoteDataSource);

  RoleStatEntity _roleStat(Map<String, dynamic>? raw) {
    if (raw == null) return RoleStatEntity.zero();
    return RoleStatEntity(
      total: raw['total'] as int? ?? 0,
      newLast30Days: raw['new_last_30_days'] as int? ?? 0,
    );
  }

  @override
  Future<Either<Failure, SecurityStatsEntity>> getStats() async {
    try {
      final response = await remoteDataSource.getStats();
      final data = response['data'] as Map<String, dynamic>;

      return Right(SecurityStatsEntity(
        total: _roleStat(data['total'] as Map<String, dynamic>?),
        admin: _roleStat(data['admin'] as Map<String, dynamic>?),
        user: _roleStat(data['user'] as Map<String, dynamic>?),
        superadmin: data['superadmin'] != null
            ? _roleStat(data['superadmin'] as Map<String, dynamic>?)
            : null,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActiveSessionPageEntity>> getSessions({
    int? page,
    int? userId,
  }) async {
    try {
      final response = await remoteDataSource.getSessions(
        page: page,
        userId: userId,
      );
      final items = (response['data'] as List? ?? []).map((raw) {
        final row = raw as Map<String, dynamic>;
        final userRaw = row['user'] as Map<String, dynamic>?;

        return ActiveSessionEntity(
          id: row['id'] as int,
          user: userRaw != null
              ? SessionUserEntity(
                  id: userRaw['id'] as int,
                  name: userRaw['name'] as String? ?? '',
                  email: userRaw['email'] as String? ?? '',
                  role: userRaw['role'] as String? ?? '',
                )
              : null,
          ipAddress: row['ip_address'] as String?,
          userAgent: row['user_agent'] as String?,
          location: row['location'] as String?,
          loggedInAt: row['logged_in_at'] != null
              ? DateTime.tryParse(row['logged_in_at'] as String)
              : null,
          lastUsedAt: row['last_used_at'] != null
              ? DateTime.tryParse(row['last_used_at'] as String)
              : null,
        );
      }).toList();

      final pagination = response['pagination'] as Map<String, dynamic>?;
      return Right(ActiveSessionPageEntity(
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
  Future<Either<Failure, void>> revokeSession(int loginLogId) async {
    try {
      await remoteDataSource.revokeSession(loginLogId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LoginAttemptPageEntity>> getLoginAttempts({
    int? page,
    bool? successful,
    int? days,
  }) async {
    try {
      final response = await remoteDataSource.getLoginAttempts(
        page: page,
        successful: successful,
        days: days,
      );
      final items = (response['data'] as List? ?? []).map((raw) {
        final row = raw as Map<String, dynamic>;
        final userRaw = row['user'] as Map<String, dynamic>?;

        return LoginAttemptEntity(
          id: row['id'] as int,
          email: row['email'] as String? ?? '',
          user: userRaw != null
              ? LoginAttemptUserEntity(
                  id: userRaw['id'] as int,
                  name: userRaw['name'] as String? ?? '',
                  role: userRaw['role'] as String? ?? '',
                )
              : null,
          ipAddress: row['ip_address'] as String?,
          userAgent: row['user_agent'] as String?,
          successful: row['successful'] as bool? ?? false,
          reason: row['reason'] as String?,
          createdAt: row['created_at'] != null
              ? DateTime.tryParse(row['created_at'] as String)
              : null,
        );
      }).toList();

      final pagination = response['pagination'] as Map<String, dynamic>?;
      return Right(LoginAttemptPageEntity(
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

  SecurityPolicyEntity _policyFromJson(Map<String, dynamic> data) {
    return SecurityPolicyEntity(
      minPasswordLength: data['min_password_length'] as int? ?? 8,
      maxLoginAttempts: data['max_login_attempts'] as int? ?? 10,
      loginLockoutMinutes: data['login_lockout_minutes'] as int? ?? 15,
      sessionIdleTimeoutMinutes: data['session_idle_timeout_minutes'] as int?,
      require2faForAdmin: data['require_2fa_for_admin'] as bool? ?? false,
      updatedAt: data['updated_at'] != null
          ? DateTime.tryParse(data['updated_at'] as String)
          : null,
    );
  }

  @override
  Future<Either<Failure, SecurityPolicyEntity>> getPolicy() async {
    try {
      final response = await remoteDataSource.getPolicy();
      return Right(_policyFromJson(response['data'] as Map<String, dynamic>));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, SecurityPolicyEntity>> updatePolicy(
    SecurityPolicyEntity policy,
  ) async {
    try {
      final response = await remoteDataSource.updatePolicy({
        'min_password_length': policy.minPasswordLength,
        'max_login_attempts': policy.maxLoginAttempts,
        'login_lockout_minutes': policy.loginLockoutMinutes,
        'session_idle_timeout_minutes': policy.sessionIdleTimeoutMinutes,
        'require_2fa_for_admin': policy.require2faForAdmin,
      });
      return Right(_policyFromJson(response['data'] as Map<String, dynamic>));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ActivityLogPageEntity>> getSecurityActivity({
    int? page,
  }) async {
    try {
      final response = await remoteDataSource.getSecurityActivity(page: page);
      final items = (response['data'] as List? ?? []).map((raw) {
        final row = raw as Map<String, dynamic>;
        return ActivityLogEntryEntity(
          id: row['id'] as int,
          type: row['type'] as String? ?? '',
          description: row['description'] as String? ?? '',
          status: row['status'] as String? ?? 'success',
          createdAt: row['created_at'] != null
              ? DateTime.tryParse(row['created_at'] as String)
              : null,
          userName: row['user_name'] as String?,
          userEmail: row['user_email'] as String?,
        );
      }).toList();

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
}
