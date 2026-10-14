import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../entities/activity_log_entity.dart';

abstract class ActivityLogRepository {
  /// Riwayat aktivitas akun sendiri, dipaginasi + difilter - dipakai
  /// [ActivityHistoryView]. `type`/`device` 'all' (atau null) berarti tanpa
  /// filter itu; `days` null berarti semua waktu.
  Future<Either<Failure, ActivityLogPageEntity>> getMyActivityLog({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  });

  /// Melaporkan aktivitas yang hanya diketahui klien (lihat
  /// ActivityLogType.clientReportable) - dibiarkan gagal diam-diam oleh
  /// pemanggil (lihat ReportActivityUseCase), karena ini cuma telemetri,
  /// bukan bagian dari alur utama aksi yang dilaporkannya.
  Future<Either<Failure, void>> reportActivity({
    required String type,
    required String description,
    String status = 'success',
  });
}
