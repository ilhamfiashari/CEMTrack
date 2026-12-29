import 'dart:async';

import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../imports.dart';
import '../../add_vehicle/domain/entities/vehicle_entity.dart';
import '../../add_vehicle/presentation/vehicle_refresh_controller.dart';
import '../../../core/usecases/usecase.dart';
import '../dashboard/domain/usecases/session_heartbeat_usecase.dart';
import '../dashboard/presentation/services/tracking_foreground_service.dart';
import 'drive_detector.dart';

enum AutoDrivePhase {
  /// Dimatikan pengguna, atau izinnya belum ada.
  off,

  /// Menunggu perjalanan berikutnya.
  standby,

  /// Pengukuran sedang berjalan, otomatis maupun manual.
  measuring,
}

/// Memulai dan mengakhiri pengukuran sendiri saat pengguna berkendara dengan
/// mobil atau motor. Hanya di Android.
///
/// Selama siaga, foreground service menjaga aplikasi tetap hidup di latar
/// belakang. Lokasi dibaca jarang dan hemat; begitu ada tanda bergerak (dari
/// sensor gerak atau perpindahan) GPS dibaca rapat sebentar untuk memastikan.
class AutoDriveController extends ChangeNotifier with WidgetsBindingObserver {
  AutoDriveController();

  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Null di perangkat yang tidak mendukungnya.
  static AutoDriveController? get instance =>
      supported && sl.isRegistered<AutoDriveController>()
      ? sl<AutoDriveController>()
      : null;

  static const _channel = MethodChannel('cemtrack/drive');

  /// Lama GPS dibaca rapat setelah ada tanda bergerak.
  static const _confirmFor = Duration(seconds: 60);

  /// Perjalanan otomatis yang lebih pendek dari ini tidak disimpan: biasanya
  /// memindahkan kendaraan di parkiran.
  static const minTripMeters = 300.0;

  final DriveDetector _detector = DriveDetector();
  TripEndDetector? _end;

  AutoDrivePhase _phase = AutoDrivePhase.off;
  AutoDrivePhase get phase => _phase;

  bool _enabled = false;
  bool get enabled => _enabled;

  /// Pengguna sudah pernah memilih; kalau belum, ia ditanya sekali.
  bool _decided = false;
  bool get decided => _decided;

  /// Dipanggil saat perjalanan dikenali, dengan titik-titik awalnya. Daftarnya
  /// kosong bila pengguna memintanya dari notifikasi.
  void Function(List<DriveSample> seed)? onDrive;

  StreamSubscription<Position>? _positions;
  Timer? _confirmTimer;
  bool _confirming = false;
  bool _visible = true;
  bool _sensing = false;
  bool _attached = false;

  /// Sesi berakhir setelah 2 jam tanpa permintaan ke server. Siaga bisa
  /// berjam-jam, dan sesi yang habis berarti perjalanan berikutnya tidak
  /// tersimpan, jadi server dikabari sekali-sekali.
  static const _beatEvery = Duration(minutes: 25);
  DateTime? _beatAt;

  static const _reconnectAfter = Duration(seconds: 15);
  Timer? _reconnectTimer;

  /// Sekian lama tanpa titik sama sekali berarti langganannya sudah mati.
  static const _silence = Duration(minutes: 4);
  DateTime _heardAt = DateTime.now();
  Timer? _beatTimer;

  /// Nomor langganan GPS terakhir; yang lebih lama berhenti sendiri.
  int _turn = 0;

  Future<void> load() async {
    final saved = await CommonUtils.readFromSecureStorage(
      key: CommonConstants.autoDriveEnabled,
    );
    _decided = saved.isNotEmpty;
    _enabled = supported && saved == 'true';
    notifyListeners();
  }

  /// Mulai melayani layar pengukuran yang baru dibuka.
  void attach(void Function(List<DriveSample> seed) onDrive) {
    this.onDrive = onDrive;
    if (!supported || _attached) return;
    _attached = true;
    WidgetsBinding.instance.addObserver(this);
    sl<VehicleRefreshController>().addListener(refreshVehicle);
    _channel.setMethodCallHandler(_onPlatformCall);
  }

  /// Layar pengukuran ditutup (mis. keluar akun): tidak ada lagi yang bisa
  /// menyimpan perjalanan.
  Future<void> detach() async {
    onDrive = null;
    if (!supported || !_attached) return;
    _attached = false;
    WidgetsBinding.instance.removeObserver(this);
    sl<VehicleRefreshController>().removeListener(refreshVehicle);
    _vehicle = null;
    _channel.setMethodCallHandler(null);
    _setPhase(AutoDrivePhase.off);
    await _stopWatching();
    await _invoke('stop');
    await _invoke('keepAwake', false);
    await TrackingForegroundService.stop();
  }

  Future<void> setEnabled(bool value) async {
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.autoDriveEnabled,
      value: value.toString(),
    );
    _decided = true;
    _enabled = supported && value;
    notifyListeners();
    if (_phase == AutoDrivePhase.measuring) return;
    if (_enabled) {
      await _askPermissions();
      await arm();
    } else {
      _setPhase(AutoDrivePhase.off);
      await _stopWatching();
      await _invoke('stop');
      await TrackingForegroundService.stop();
    }
  }

  /// Tanpa sensor gerak deteksi tetap jalan dari kecepatan GPS, jadi izin yang
  /// ditolak tidak menghalangi.
  Future<void> _askPermissions() async {
    try {
      await Permission.activityRecognition.request();
      await TrackingForegroundService.requestNotifications();
    } catch (error) {
      debugPrint('Izin deteksi berkendara: $error');
    }
  }

  /// Siaga menunggu perjalanan; tidak melakukan apa pun bila dimatikan atau
  /// izin lokasi belum ada.
  Future<void> arm({String? note}) async {
    if (!supported || !_enabled || !_attached) return;
    if (_phase == AutoDrivePhase.measuring) return;
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always &&
        permission != LocationPermission.whileInUse) {
      _setPhase(AutoDrivePhase.off);
      return;
    }
    if (!_attached || _phase == AutoDrivePhase.measuring) return;
    _setPhase(AutoDrivePhase.standby);
    _beatAt = DateTime.now();
    _beatTimer?.cancel();
    _beatTimer = Timer.periodic(const Duration(minutes: 5), (_) => _beat());
    await TrackingForegroundService.standby(note: note);
    unawaited(refreshVehicle());
    _sensing = await _invoke('start') == true;
    if (_phase == AutoDrivePhase.standby) await _watch();
  }

  /// Notifikasi "Sedang berkendara?" yang membuka aplikasi tadi.
  Future<bool> takeStartRequest() async =>
      supported && await _invoke('takeStartRequest') == true;

  /// Pengukuran dimulai. [automatic]: ia juga akan diakhiri otomatis.
  Future<void> begin({required bool automatic, DateTime? startedAt}) async {
    if (!supported) return;
    _end = automatic ? TripEndDetector(startedAt ?? DateTime.now()) : null;
    _setPhase(AutoDrivePhase.measuring);
    // Geolocator hanya melayani satu langganan: yang siaga harus selesai
    // sebelum pengukuran membuka miliknya.
    await _stopWatching();
    await _invoke('keepAwake', true);
  }

  bool get endsItself => _end != null;
  DateTime? get lastDriving => _end?.lastDriving;

  void onDriving(DateTime now) => _end?.onDriving(now);

  bool isTripOver(DateTime now) => _end?.isOver(now) ?? false;

  /// Pengukuran selesai; kembali siaga. [byUser]: jangan mulai lagi sebelum
  /// kendaraannya sempat berhenti.
  Future<void> finish({required bool byUser, String? note}) async {
    if (!supported) return;
    _end = null;
    _setPhase(AutoDrivePhase.off);
    byUser ? _detector.pause(DateTime.now()) : _detector.reset();
    await _invoke('keepAwake', false);
    if (_enabled && _attached) {
      await arm(note: note);
    } else {
      await _invoke('stop');
      await TrackingForegroundService.stop();
    }
  }

  /// Kendaraan untuk perjalanan otomatis: yang terakhir dipakai, atau yang
  /// aktif pertama. Null bila belum ada yang terdaftar.
  VehicleEntity? get vehicle => _vehicle;
  VehicleEntity? _vehicle;

  Future<VehicleEntity?> refreshVehicle() async {
    try {
      final response = await sl<DioClient>().get(endpoint: '/vehicles');
      final data = response is Map<String, dynamic>
          ? response['data']
          : response;
      final active = [
        for (final item in data is List ? data : const [])
          VehicleEntity.fromJson(Map<String, dynamic>.from(item as Map)),
      ].where((vehicle) => vehicle.status == 'aktif').toList();
      final saved = int.tryParse(
        await CommonUtils.readFromSecureStorage(
          key: CommonConstants.autoDriveVehicle,
        ),
      );
      _vehicle =
          active.where((vehicle) => vehicle.id == saved).firstOrNull ??
          active.firstOrNull;
      notifyListeners();
    } catch (error) {
      // Sinyal bisa hilang di jalan: pakai yang terakhir diketahui.
      debugPrint('Kendaraan untuk pengukuran otomatis: $error');
    }
    return _vehicle;
  }

  Future<void> remember(VehicleEntity vehicle) async {
    if (!supported) return;
    _vehicle = vehicle;
    notifyListeners();
    await CommonUtils.writeToSecureStorage(
      key: CommonConstants.autoDriveVehicle,
      value: '${vehicle.id}',
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final visible = state == AppLifecycleState.resumed;
    if (visible == _visible || state == AppLifecycleState.inactive) return;
    _visible = visible;
    if (_phase == AutoDrivePhase.standby) {
      unawaited(_watch());
    } else if (visible && _phase == AutoDrivePhase.off) {
      // Izin lokasi mungkin baru saja diberikan di pengaturan sistem.
      unawaited(arm());
    }
  }

  Future<void> _onPlatformCall(MethodCall call) async {
    switch (call.method) {
      case 'startRequested':
        if (await takeStartRequest() && _phase != AutoDrivePhase.measuring) {
          onDrive?.call(const []);
        }
      case 'activity':
        final activity = DriveActivity.values.asNameMap()[call.arguments];
        if (activity == null) return;
        _end?.onActivity(activity, DateTime.now());
        _detector.onActivity(activity, DateTime.now());
        if (activity == DriveActivity.vehicle &&
            _phase == AutoDrivePhase.standby) {
          await _confirm();
        }
    }
  }

  Future<void> _confirm() async {
    _confirmTimer?.cancel();
    _confirmTimer = Timer(_confirmFor, () {
      _confirming = false;
      if (_phase != AutoDrivePhase.standby) return;
      unawaited(_invoke('keepAwake', false));
      unawaited(_watch());
    });
    if (_confirming) return;
    _confirming = true;
    await _invoke('keepAwake', true);
    await _watch();
  }

  LocationSettings get _settings {
    if (_confirming || _visible) {
      return AndroidSettings(
        accuracy: LocationAccuracy.high,
        intervalDuration: const Duration(seconds: 2),
      );
    }
    // Sensor gerak yang membangunkan GPS; lokasi hemat ini cadangannya.
    // Tanpa sensor itu, GPS sendiri yang harus melihat perjalanannya.
    return AndroidSettings(
      accuracy: _sensing ? LocationAccuracy.medium : LocationAccuracy.high,
      intervalDuration: Duration(seconds: _sensing ? 20 : 15),
    );
  }

  Future<void> _watch() async {
    final turn = ++_turn;
    await _positions?.cancel();
    if (turn != _turn || _phase != AutoDrivePhase.standby) return;
    _positions = Geolocator.getPositionStream(locationSettings: _settings)
        .listen(
          _onPosition,
          // GPS dimatikan, atau Play Services dimulai ulang: langganan yang
          // gagal tidak pulih sendiri.
          onError: (Object error) {
            debugPrint('GPS siaga: $error');
            _reconnectTimer?.cancel();
            _reconnectTimer = Timer(_reconnectAfter, _watch);
          },
        );
  }

  /// Timer bisa tertahan selagi CPU tidur, jadi titik GPS yang membangunkan
  /// aplikasi ikut memeriksanya.
  void _beat() {
    final now = DateTime.now();
    if (now.difference(_heardAt) > _silence) {
      _heardAt = now;
      unawaited(_watch());
    }
    final last = _beatAt;
    if (last != null && now.difference(last) < _beatEvery) return;
    _beatAt = now;
    unawaited(_sendBeat());
  }

  Future<void> _sendBeat() async {
    try {
      await sl<SessionHeartbeatUseCase>()(NoParams());
    } catch (error) {
      debugPrint('Heartbeat siaga: $error');
    }
  }

  Future<void> _stopWatching() async {
    _turn++;
    _beatTimer?.cancel();
    _reconnectTimer?.cancel();
    _confirmTimer?.cancel();
    if (_confirming) await _invoke('keepAwake', false);
    _confirming = false;
    await _positions?.cancel();
    _positions = null;
  }

  void _onPosition(Position position) {
    if (_phase != AutoDrivePhase.standby) return;
    _heardAt = DateTime.now();
    _beat();
    // Lokasi tiruan tidak pernah memulai perjalanan.
    if (position.isMocked) return;
    final seed = _detector.add(
      DriveSample(
        time: position.timestamp,
        lat: position.latitude,
        lng: position.longitude,
        speed: position.speed,
        accuracy: position.accuracy,
      ),
    );
    if (seed != null) {
      onDrive?.call(seed);
    } else if (_detector.isSuspicious && !_visible) {
      unawaited(_confirm());
    }
  }

  void _setPhase(AutoDrivePhase phase) {
    if (_phase == phase) return;
    _phase = phase;
    notifyListeners();
  }

  Future<Object?> _invoke(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<Object?>(method, arguments);
    } catch (error) {
      debugPrint('Deteksi berkendara ($method): $error');
      return null;
    }
  }
}
