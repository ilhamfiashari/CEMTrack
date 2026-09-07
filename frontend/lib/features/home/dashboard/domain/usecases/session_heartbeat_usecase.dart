import 'package:fpdart/fpdart.dart';
import '../../../../../core/error/failures.dart';
import '../../../../../core/usecases/usecase.dart';
import '../repositories/tracking_repository.dart';

/// Memberi tahu server bahwa pengguna masih aktif, supaya sesinya tidak
/// kedaluwarsa karena idle timeout 2 jam.
///
/// Dipakai HANYA selama pengukuran emisi berjalan: pada mode itu aplikasi
/// bisa berjam-jam tanpa memanggil endpoint apa pun (jarak & emisi dihitung
/// lokal di perangkat), sehingga tanpa heartbeat sesi bisa habis persis
/// sebelum perjalanan disimpan - dan seluruh datanya hilang.
class SessionHeartbeatUseCase implements UseCase<Unit, NoParams> {
  final TrackingRepository repository;

  SessionHeartbeatUseCase(this.repository);

  @override
  Future<Either<Failure, Unit>> call(NoParams params) async {
    return await repository.sessionHeartbeat();
  }
}
