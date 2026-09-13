import '../../imports.dart';

/// Preferensi lokal "Notifikasi Perjalanan" (menu Pengaturan) - menentukan
/// apakah badge/isi lonceng notifikasi (lihat NotificationBadgeController)
/// ditampilkan atau tidak. Riwayat notifikasi di server TIDAK dihapus saat
/// dimatikan, cuma tidak lagi ditarik/ditampilkan di UI.
///
/// Mengikuti pola persist ThemeCubit (flutter_secure_storage), tapi tidak
/// perlu di-resolve sebelum runApp() karena default `true` sudah aman
/// dipakai sampai [load] selesai.
class NotificationPrefsCubit extends Cubit<bool> {
  NotificationPrefsCubit() : super(true);

  Future<void> load() async {
    final saved = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.notificationPrefEnabled,
    );
    emit(saved != 'false');
  }

  Future<void> toggle(bool enabled) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.notificationPrefEnabled,
      value: enabled.toString(),
    );
    emit(enabled);
  }
}
