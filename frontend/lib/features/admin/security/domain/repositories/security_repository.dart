import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';

import '../../../../../core/error/failures.dart';
import '../entities/active_session_entity.dart';
import '../entities/login_attempt_entity.dart';
import '../entities/security_policy_entity.dart';
import '../entities/security_stats_entity.dart';

abstract class SecurityRepository {
  Future<Either<Failure, SecurityStatsEntity>> getStats();

  Future<Either<Failure, ActiveSessionPageEntity>> getSessions({
    int? page,
    int? userId,
  });

  Future<Either<Failure, void>> revokeSession(int loginLogId);

  Future<Either<Failure, LoginAttemptPageEntity>> getLoginAttempts({
    int? page,
    bool? successful,
    int? days,
  });

  Future<Either<Failure, SecurityPolicyEntity>> getPolicy();

  Future<Either<Failure, SecurityPolicyEntity>> updatePolicy(
    SecurityPolicyEntity policy,
  );

  /// Umpan "Aktivitas Keamanan Terbaru" - lintas pengguna (beda dari
  /// ActivityLogRepository.getMyActivityLog yang cuma milik sendiri).
  Future<Either<Failure, ActivityLogPageEntity>> getSecurityActivity({
    int? page,
  });
}
