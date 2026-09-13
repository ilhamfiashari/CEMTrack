import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_unread_notification_count_usecase.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Sumber kebenaran TUNGGAL untuk badge jumlah notifikasi belum dibaca -
/// didaftarkan sebagai singleton di GetIt supaya SEMUA [NotificationBellButton]
/// di seluruh tab (Beranda, Pengukuran Emisi, Riwayat, Statistik, Kendaraan)
/// berbagi nilai yang sama.
///
/// Sebelumnya tiap instance nyimpan `_unreadCount` sendiri-sendiri - karena
/// tab-tab itu semua tetap hidup bersamaan di IndexedStack, menandai
/// notifikasi terbaca di satu tab tidak pernah terlihat oleh lonceng di tab
/// lain sampai widget itu di-mount ulang. Dengan satu ValueNotifier
/// bersama, menandai terbaca di mana pun langsung memperbarui semua badge
/// sekaligus.
class NotificationBadgeController extends ValueNotifier<int> {
  NotificationBadgeController() : super(0);

  Future<void> refresh() async {
    if (!sl<NotificationPrefsCubit>().state) {
      value = 0;
      return;
    }

    final result =
        await sl<GetUnreadNotificationCountUseCase>().call(NoParams());
    result.fold((_) {}, (count) => value = count);
  }

  void set(int count) => value = count;
}
