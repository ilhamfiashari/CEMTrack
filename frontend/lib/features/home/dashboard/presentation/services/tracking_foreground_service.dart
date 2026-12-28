import 'package:flutter_foreground_task/flutter_foreground_task.dart';

/// ID data yang dikirim dari notifikasi foreground service ke aplikasi
/// ketika pengguna menekan salah satu tombolnya.
const String stopTrackingTaskDataId = 'stop_tracking';
const String discardTrackingTaskDataId = 'discard_tracking';
const String disableAutoDriveTaskDataId = 'disable_auto_drive';

/// Handler untuk foreground service. Tidak melakukan pekerjaan berkala apa
/// pun sendiri — pelacakan GPS tetap berjalan di isolate utama seperti
/// biasa. Handler ini hanya menjaga notifikasi tetap tampil dan meneruskan
/// tap tombolnya kembali ke aplikasi.
class TrackingTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp, bool isTimeout) async {}

  @override
  void onNotificationButtonPressed(String id) =>
      FlutterForegroundTask.sendDataToMain(id);
}

/// Callback harus berupa top-level/static function agar bisa dijalankan
/// di isolate milik foreground service.
@pragma('vm:entry-point')
void startTrackingCallback() {
  FlutterForegroundTask.setTaskHandler(TrackingTaskHandler());
}

/// Wrapper tipis di atas [FlutterForegroundTask] untuk sesi pengukuran emisi
/// dan untuk siaga menunggu perjalanan berikutnya.
///
/// Keduanya memakai satu service yang isinya diganti. Android melarang
/// memulai service lokasi dari latar belakang, jadi service siaga yang sudah
/// berjalan sejak aplikasi terbuka itulah yang membuat pengukuran bisa
/// dimulai otomatis dengan layar mati.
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
            'Tampil selama pengukuran emisi berlangsung atau siaga menunggu perjalanan.',
        onlyAlertOnce: true,
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: false,
        // CPU dijaga menyala oleh AutoDriveController hanya selama mengukur;
        // siaga seharian tidak boleh menahannya.
        allowWakeLock: false,
        allowWifiLock: false,
      ),
    );
  }

  static Future<void> _show({
    required String title,
    required String text,
    required List<NotificationButton> buttons,
  }) async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.updateService(
        notificationTitle: title,
        notificationText: text,
        notificationButtons: buttons,
      );
      return;
    }
    await FlutterForegroundTask.startService(
      serviceId: 2001,
      notificationTitle: title,
      notificationText: text,
      notificationButtons: buttons,
      callback: startTrackingCallback,
    );
  }

  /// [askPermission] hanya selagi aplikasi terbuka.
  static Future<void> start({
    bool askPermission = true,
    bool automatic = false,
  }) async {
    if (askPermission) await requestNotifications();
    await _show(
      title: automatic
          ? 'Perjalanan terdeteksi, emisi sedang diukur'
          : 'CEMTrack sedang mengukur emisi',
      text: 'Ketuk untuk kembali ke aplikasi',
      buttons: [
        const NotificationButton(id: stopTrackingTaskDataId, text: 'Berhenti'),
        if (automatic)
          const NotificationButton(
            id: discardTrackingTaskDataId,
            text: 'Buang',
          ),
      ],
    );
  }

  /// Menunggu perjalanan berikutnya; [note] menggantikan keterangannya.
  static Future<void> standby({String? note}) => _show(
    title: 'CEMTrack siaga',
    text: note ?? 'Emisi diukur otomatis saat Anda berkendara',
    buttons: const [
      NotificationButton(id: disableAutoDriveTaskDataId, text: 'Matikan'),
    ],
  );

  static Future<void> requestNotifications() async {
    final permission =
        await FlutterForegroundTask.checkNotificationPermission();
    if (permission != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }
  }

  static Future<void> stop() async {
    if (await FlutterForegroundTask.isRunningService) {
      await FlutterForegroundTask.stopService();
    }
  }

  /// Perbarui isi notifikasi dengan jarak & total emisi 3 gas terkini,
  /// dipanggil tiap kali [DashboardBloc] menghitung ulang data tracking
  /// (kira-kira tiap detik). `onlyAlertOnce: true` pada channel-nya
  /// mencegah suara/getar berulang setiap kali teks ini berubah.
  static Future<void> updateNotification({
    required double distance,
    required double co2,
    required double ch4,
    required double n2o,
  }) async {
    if (!await FlutterForegroundTask.isRunningService) return;

    await FlutterForegroundTask.updateService(
      notificationTitle: 'Mengukur emisi • ${distance.toStringAsFixed(2)} km',
      notificationText:
          'CO2 ${co2.toStringAsFixed(2)} g · '
          'CH4 ${ch4.toStringAsFixed(2)} g · '
          'N2O ${n2o.toStringAsFixed(2)} g',
    );
  }
}
