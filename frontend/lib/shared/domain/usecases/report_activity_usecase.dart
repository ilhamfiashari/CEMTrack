import '../repository/activity_log_repository.dart';

/// Melaporkan aktivitas yang hanya diketahui klien (lihat
/// ActivityLogType.clientReportable) ke "Riwayat Aktivitas" - dipanggil
/// fire-and-forget dari titik aksi terkait (ganti tema/bahasa/satuan,
/// toggle notifikasi, hapus cache, ekspor PDF) supaya kegagalan jaringan di
/// sini TIDAK PERNAH mengganggu aksi utamanya sendiri (mis. tema tetap
/// berganti meski laporan aktivitasnya gagal terkirim).
class ReportActivityUseCase {
  final ActivityLogRepository repository;

  ReportActivityUseCase(this.repository);

  Future<void> call({
    required String type,
    required String description,
    String status = 'success',
  }) async {
    try {
      await repository.reportActivity(
        type: type,
        description: description,
        status: status,
      );
    } catch (_) {
      // Lihat dokumentasi kelas - kegagalan di sini sengaja ditelan.
    }
  }
}
