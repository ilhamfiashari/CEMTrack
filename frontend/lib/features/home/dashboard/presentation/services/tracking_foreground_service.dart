import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// ID data yang dikirim dari notifikasi foreground service ke aplikasi
/// ketika pengguna menekan tombol "Berhenti" pada notifikasi.
const String stopTrackingTaskDataId = 'stop_tracking';

/// Handler untuk foreground service. Tidak melakukan pekerjaan berkala apa
/// pun sendiri — pelacakan GPS tetap berjalan di isolate utama seperti
/// biasa. Handler ini hanya menjaga notifikasi tetap tampil selama
/// pengukuran berlangsung dan meneruskan tap tombol "Berhenti" kembali ke
/// aplikasi.
class TrackingTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) {
    if (id == stopTrackingTaskDataId) {
      FlutterForegroundTask.sendDataToMain(stopTrackingTaskDataId);
    }
  }
}

/// Callback harus berupa top-level/static function agar bisa dijalankan
/// di isolate milik foreground service.
@pragma('vm:entry-point')
void startTrackingCallback() {
  FlutterForegroundTask.setTaskHandler(TrackingTaskHandler());
}

/// Wrapper tipis di atas [FlutterForegroundTask] khusus untuk sesi
/// pengukuran emisi, supaya notifikasi + tombol berhenti tetap tampil
/// selama tracking berjalan di latar depan/belakang.
class TrackingForegroundService {
  TrackingForegroundService._();

  static bool _isInitialized = false;

  static void init() {
    if (_isInitialized) return;
    _isInitialized = true;

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'cemtrack_tracking_channel',
        channelName: 'Pengukuran Emisi',
        channelDescription:
            'Notifikasi ini tampil selama pengukuran emisi kendaraan berlangsung.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        allowWakeLock: true,
        allowWifiLock: false,
      ),
    );
  }

  static Future<void> start() async {
    final permission =
        await FlutterForegroundTask.checkNotificationPermission();
    if (permission != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }

    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.restartService();
      return;
    }

    await FlutterForegroundTask.startService(
      serviceId: 2001,
      notificationTitle: 'CEMTrack sedang mengukur emisi',
      notificationText: 'Ketuk untuk kembali ke aplikasi',
      notificationButtons: const [
        NotificationButton(id: stopTrackingTaskDataId, text: 'Berhenti'),
      ],
      callback: startTrackingCallback,
    );
  }

  static Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }
}
