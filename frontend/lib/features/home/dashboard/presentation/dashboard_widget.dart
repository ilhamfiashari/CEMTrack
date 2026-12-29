import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geocoding/geocoding.dart' as geocoding;
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/reverse_geocode_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/session_heartbeat_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/services/tracking_foreground_service.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/services/tracking_web_notification.dart';

import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/header_widget.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/desktop_measurement_dashboard.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/tracking_widget.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/vehicle_marker.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/auto_drive_controller.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/auto_drive_widgets.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/drive_detector.dart';
import 'package:smart_emission_tracker/features/home/gps/fake_gps_notice.dart';
import 'package:smart_emission_tracker/features/home/gps/location_guard.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/report_activity_usecase.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/confirmation_dialog_widget.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/dashboard_bloc.dart';
import 'bloc/dashboard_state.dart';

class DashboardWidget extends StatefulWidget {
  /// Dipanggil sekali setelah pengukuran tersimpan, dengan id perjalanannya.
  final ValueChanged<int?>? onTripSaved;

  /// Berubah setiap kali pengukuran mulai atau selesai.
  final ValueChanged<bool>? onMeasuringChanged;

  /// Pengukuran dimulai sendiri karena pengguna berkendara.
  final VoidCallback? onAutoStarted;

  const DashboardWidget({
    super.key,
    this.onTripSaved,
    this.onMeasuringChanged,
    this.onAutoStarted,
  });

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

/// Keadaan perjalanan saat kendaraan terakhir melaju. Perjalanan otomatis
/// dipotong sampai di sini supaya waktu parkir dan berjalan kaki tidak ikut.
typedef _DriveMark = ({
  DateTime time,
  double meters,
  int points,
  Position position,
});

class _DashboardWidgetState extends State<DashboardWidget> {
  // Titik tengah netral (Indonesia) sebelum lokasi GPS pertama didapat.
  static const LatLng _initialCenter = LatLng(-2.5489, 118.0149);
  static const double _initialZoom = 4;
  static const double _minZoom = 3;
  static const double _maxZoom = 19;
  // Zoom kamera saat mengunci ke lokasi pengguna (lokasi awal, tombol
  // "Lokasi Saya", & saat peta pertama siap) - sebelumnya 17 (sangat dekat,
  // cuma menampilkan jalan/bangunan persis di sekitar), diturunkan supaya
  // ikut kelihatan landmark/area besar di sekitarnya (taman, kampus, dst)
  // mirip framing di preview rute "Rute Perjalanan". Selama tracking
  // berjalan, kamera tetap mempertahankan zoom yang sedang dipakai (lihat
  // _moveCamera tanpa parameter zoom di listener posisi) - ini cuma
  // memengaruhi framing AWAL, bukan memaksa tetap di zoom ini terus.
  static const double _followZoom = 14;

  // flutter_map: peta digambar sebagai widget Flutter biasa (bukan iframe
  // atau platform-view seperti flutter_osm_plugin/Google Maps di web),
  // jadi tidak ada masalah "ukuran container 0x0 sampai digeser" yang
  // dulu bikin peta OSM lewat plugin lama abu-abu polos di web.
  final MapController _mapController = MapController();
  bool _isMapReady = false;
  List<Marker> _markers = [];
  List<CircleMarker> _accuracy = [];
  final VehicleHeading _heading = VehicleHeading();
  List<Polyline> _polylines = [];

  // Sampel kecepatan (m/s) beserta waktunya - hanya sampel dalam
  // [_speedWindow] terakhir yang dipakai, supaya kecepatan yang ditampilkan
  // mencerminkan kondisi SAAT INI (mirip speedometer), bukan rata-rata
  // sejak awal perjalanan yang bisa sangat lag (mis. masih rendah lama
  // setelah macet awal padahal sekarang sudah melaju lancar).
  final List<MapEntry<DateTime, double>> _speedSamples = [];
  static const Duration _speedWindow = Duration(seconds: 15);

  // Kecepatan tertinggi (km/jam) sepanjang trip - tidak seperti
  // _speedSamples (jendela bergulir 15 detik), ini akumulasi sejak trip
  // dimulai sampai berhenti, dikirim ke backend sebagai max_speed untuk
  // ditampilkan di layar detail rute.
  double _maxSpeedKmh = 0.0;

  String _currentStatus = 'idle';

  /// Null di web dan iOS.
  final AutoDriveController? _auto = AutoDriveController.instance;

  /// Perjalanan ini dimulai sendiri, jadi juga berakhir sendiri.
  bool _automatic = false;
  bool _startingAutomatically = false;
  bool _stoppedByUser = true;
  _DriveMark? _mark;

  /// Jeda sebelum perjalanan otomatis yang gagal tersimpan dicoba lagi:
  /// sinyal di jalan atau parkiran sering hilang sebentar.
  static const _saveRetries = [
    Duration(seconds: 5),
    Duration(seconds: 30),
    Duration(minutes: 2),
  ];
  int _saveAttempts = 0;
  Timer? _saveRetryTimer;
  Timer? _reconnectTimer;

  /// Posisi yang lebih tua dari ini bukan lagi tempat perjalanan dimulai.
  static const _freshPosition = Duration(minutes: 1);

  StreamSubscription<Position>? _positionStream;

  double _totalDistance = 0.0;
  Position? _lastPosition;
  Position? _startPosition;
  DateTime? _startTime;
  DateTime? _endTime;
  String? _startLocationName;
  String? _endLocationName;

  // Jejak titik GPS sepanjang perjalanan (dari titik awal sampai akhir),
  // dipakai untuk menggambar rute yang benar-benar dilalui saat "Lihat
  // Rute" ditekan - bukan cuma garis lurus antara titik awal & akhir.
  final List<LatLng> _routePoints = [];

  final LocationGuard _guard = LocationGuard();

  /// Titik GPS terakhir adalah lokasi tiruan.
  bool _fakeGps = false;

  /// Lokasi tiruan muncul selama perjalanan ini.
  bool _fakeDuringTrip = false;

  /// Perjalanan dengan GPS palsu yang jarak aslinya di bawah ini tidak
  /// disimpan: isinya cuma ponsel yang diam.
  static const _minGenuineMeters = 100.0;

  Timer? _timer;

  /// Pengirim "saya masih aktif" ke server selama pengukuran berjalan.
  ///
  /// Sesi berakhir setelah 2 jam tanpa aktivitas, sementara selama
  /// pengukuran aplikasi TIDAK memanggil endpoint apa pun (jarak & emisi
  /// dihitung lokal). Tanpa heartbeat ini, perjalanan yang panjang - apalagi
  /// dengan layar HP mati - bisa berakhir dengan sesi kadaluarsa tepat saat
  /// tombol "Berhenti" ditekan, dan seluruh datanya gagal tersimpan.
  Timer? _sessionHeartbeatTimer;

  /// Jauh lebih rapat dari batas idle 2 jam, supaya beberapa kali gagal
  /// kirim (sinyal hilang di jalan) masih menyisakan banyak kesempatan.
  static const Duration _sessionHeartbeatInterval = Duration(minutes: 10);

  // ignore: unused_field
  bool _isGpsOn = false;
  bool _isLocationAcquired = false;
  StreamSubscription<ServiceStatus>? _serviceStatusStream;
  // Bell notifikasi (NotificationBellButton) mengambil jumlah belum
  // dibacanya sendiri - counter ini cuma dinaikkan supaya widget tahu kapan
  // harus menarik ulang datanya (mis. setelah trip baru selesai dan
  // notifikasi baru otomatis dibuat).
  int _notificationRefreshToken = 0;

  @override
  void initState() {
    super.initState();

    // FlutterForegroundTask (background service saat tracking) tidak
    // didukung di web - lewati inisialisasi ini di platform web.
    if (!kIsWeb) {
      TrackingForegroundService.init();
      FlutterForegroundTask.addTaskDataCallback(_onForegroundTaskData);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _prepare();
    });
  }

  Future<void> _prepare() async {
    await _checkLocationService();
    final auto = _auto;
    if (auto == null || !mounted) return;
    auto.attach(_startAutomatically);
    await auto.load();
    if (!mounted) return;
    if (!auto.decided) {
      final enable = await askForAutoDrive(context);
      if (!mounted) return;
      await auto.setEnabled(enable);
    } else {
      await auto.arm();
    }
    if (await auto.takeStartRequest()) await _startAutomatically(const []);
  }

  void _setStatus(String status) {
    if (_currentStatus == status) return;
    _currentStatus = status;
    widget.onMeasuringChanged?.call(status == 'tracking');
    if (mounted) setState(() {});
  }

  /// Dipanggil [AutoDriveController] saat pengguna mulai berkendara. [seed]
  /// adalah titik-titik yang membuktikannya, bagian awal dari perjalanan.
  Future<void> _startAutomatically(List<DriveSample> seed) async {
    final auto = _auto;
    if (auto == null || !mounted) return;
    if (_currentStatus != 'idle' || _startingAutomatically) return;
    _startingAutomatically = true;
    final vehicle = auto.vehicle ?? await auto.refreshVehicle();
    _startingAutomatically = false;
    if (!mounted || _currentStatus != 'idle') return;
    if (vehicle == null) {
      final message = AppLocalizations.of(context)!.autoDriveNoVehicle;
      CommonUtils.showSnackbar(
        context: context,
        content: message,
        bgColor: colorWarning,
      );
      await auto.finish(byUser: true, note: message);
      return;
    }
    context.read<DashboardBloc>()
      ..add(DashboardEvent.setSelectedVehicle(vehicle: vehicle))
      ..add(const DashboardEvent.startTracking());
    _automatic = true;
    _setStatus('tracking');
    widget.onAutoStarted?.call();
    CommonUtils.showSnackbar(
      context: context,
      content: AppLocalizations.of(context)!.autoDriveStarted,
    );
    await _startTracking(seed: seed);
  }

  /// Perjalanan otomatis yang bukan milik pengguna, mis. saat naik bus.
  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmationDialogWidget(
        title: l10n.autoDriveDiscardTitle,
        content: l10n.autoDriveDiscardBody,
        confirmLabel: l10n.autoDriveDiscard,
        danger: true,
        onConfirm: () => Navigator.of(context).pop(true),
      ),
    );
    if (discard == true && mounted && _currentStatus == 'tracking') {
      await _discardTrip(
        AppLocalizations.of(context)!.autoDriveDiscarded,
        byUser: true,
      );
    }
  }

  Future<void> _discardTrip(String message, {required bool byUser}) async {
    _endSensors();
    _automatic = false;
    context.read<DashboardBloc>().add(const DashboardEvent.startTracking());
    _polylines = [];
    _setStatus('idle');
    CommonUtils.showSnackbar(
      context: context,
      content: message,
      bgColor: colorWarning,
    );
    await _auto?.finish(byUser: byUser, note: message);
  }

  void _updateCarMarker(Position position) {
    if (!mounted) return;
    final heading = _heading.update(position);
    setState(() {
      _markers = [vehicleMarker(position, heading: heading)];
      _accuracy = accuracyCircles(position);
    });
  }

  void _moveCamera(LatLng target, {double? zoom}) {
    if (!_isMapReady) return;
    try {
      _mapController.move(target, zoom ?? _mapController.camera.zoom);
    } catch (_) {
      debugPrint('Unable to move the map camera.');
    }
  }

  void _changeMapZoom({required bool zoomIn}) {
    if (!_isMapReady) return;
    try {
      final camera = _mapController.camera;
      _mapController.move(camera.center, camera.zoom + (zoomIn ? 1 : -1));
    } catch (_) {
      debugPrint('Unable to change the map zoom.');
    }
  }

  /// Memaksa [NotificationBellButton] menarik ulang badge-nya - dipanggil
  /// setelah selesai pengukuran (notifikasi baru otomatis dibuat) dan
  /// setelah kembali dari halaman Notifikasi (ada yang mungkin baru ditandai
  /// terbaca di sana).
  void _bumpNotificationRefreshToken() {
    if (!mounted) return;
    setState(() => _notificationRefreshToken++);
  }

  /// Desktop memakai pemilih kendaraan yang sama dengan tampilan mobile.
  /// Dengan begitu faktor emisi selalu dihitung dari kendaraan nyata yang
  /// dipilih pengguna sebelum GPS tracking dimulai.
  Future<void> _startTrackingWithVehicle() async {
    if (_fakeGps || await _lastKnownIsFake()) {
      if (!mounted) return;
      // Mungkin aplikasi GPS palsunya baru saja dimatikan.
      await _fetchLocation();
      if (!mounted) return;
      if (_fakeGps) {
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(context)!.fakeGpsBlocked,
          bgColor: colorDanger,
        );
        return;
      }
    }
    if (!mounted) return;
    if (!_isLocationAcquired || !_isMapReady) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.gpsWait,
        bgColor: Colors.orange,
      );
      return;
    }

    final vehicle = await showVehiclePicker(context);
    // Perjalanan bisa saja sudah dimulai otomatis selagi memilih.
    if (!mounted || vehicle == null || _currentStatus != 'idle') return;
    context.read<DashboardBloc>().add(
      DashboardEvent.setSelectedVehicle(vehicle: vehicle),
    );
    unawaited(_auto?.remember(vehicle));
    _handleStatusChanged('tracking');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _saveRetryTimer?.cancel();
    _reconnectTimer?.cancel();
    _positionStream?.cancel();
    _serviceStatusStream?.cancel();
    _stopSessionHeartbeat();
    unawaited(_auto?.detach());
    unawaited(WakelockPlus.disable());
    if (!kIsWeb) {
      FlutterForegroundTask.removeTaskDataCallback(_onForegroundTaskData);
    }
    _mapController.dispose();
    super.dispose();
  }

  /// Menerima data dari [TrackingTaskHandler], mis. tombol "Berhenti" yang
  /// ditekan langsung dari notifikasi foreground service.
  void _onForegroundTaskData(Object data) {
    switch (data) {
      case stopTrackingTaskDataId when _currentStatus == 'tracking':
        _handleStatusChanged('stopping');
      case discardTrackingTaskDataId when _currentStatus == 'tracking':
        unawaited(
          _discardTrip(
            AppLocalizations.of(context)!.autoDriveDiscarded,
            byUser: true,
          ),
        );
      case disableAutoDriveTaskDataId:
        unawaited(_auto?.setEnabled(false));
    }
  }

  /// Satu titik masuk untuk semua perubahan status tracking, baik dari
  /// tombol di dalam aplikasi maupun dari tombol "Berhenti" pada notifikasi
  /// foreground service.
  void _handleStatusChanged(String status) {
    if (status == 'tracking') {
      _automatic = false;
      _setStatus(status);
      context.read<DashboardBloc>().add(const DashboardEvent.startTracking());

      _startTracking();
    } else if (status == 'stopping') {
      _setStatus(status);
      _stopTracking();
    }
  }

  Future<void> _checkLocationService() async {
    // Di web, getCurrentPosition() (dipanggil dari _fetchLocation) sudah
    // menangani seluruh alur izin lewat prompt bawaan browser. Alur
    // checkPermission()/requestPermission() ala mobile di bawah ini butuh
    // navigator.permissions.query untuk geolocation, yang di beberapa
    // WebKit (Safari & semua browser di iOS, karena wajib pakai mesin
    // Safari) tidak reliable/bisa hang - sehingga prompt asli tidak pernah
    // muncul. Lewati saja pengecekan itu di web dan langsung minta lokasi.
    if (kIsWeb) {
      if (mounted) {
        setState(() {
          _isGpsOn = true;
        });
      }
      await _fetchLocation();
      return;
    }

    bool serviceEnabled;
    LocationPermission permission;

    // 1. Cek apakah hardware GPS aktif
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (mounted) {
      setState(() {
        _isGpsOn = serviceEnabled;
      });
    }

    _serviceStatusStream ??= Geolocator.getServiceStatusStream().listen((
      ServiceStatus status,
    ) {
      if (mounted) {
        final isOn = status == ServiceStatus.enabled;
        setState(() {
          _isGpsOn = isOn;
        });
        if (isOn && !_isLocationAcquired) {
          _fetchLocation();
        }
      }
    });

    if (!serviceEnabled) {
      await Geolocator.openLocationSettings();
    }

    // 2. Cek Izin Aplikasi
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        _closeApp();
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      _closeApp();
      return;
    }

    // 3. Get initial location
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (mounted) {
        if (_rejectFake(pos)) return;
        setState(() {
          _isLocationAcquired = true;
          _lastPosition = pos;
        });
        _updateCarMarker(pos);
        _moveCamera(LatLng(pos.latitude, pos.longitude), zoom: _followZoom);
        // Pengukuran dimulai sebelum lokasinya terbaca.
        if (_currentStatus == 'tracking' &&
            _startTime != null &&
            _startPosition == null) {
          _beginAt(pos);
        }
      }
    } catch (e) {
      // Jika gagal, coba lagi nanti atau biarkan user menunggu
      debugPrint('Error fetching location: $e');
      if (kIsWeb && mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(context)!.gpsReadFailed,
          bgColor: colorDanger,
        );
      }
    }
  }

  /// GPS palsu bisa dinyalakan setelah layar ini terakhir membaca lokasi.
  /// Browser tidak punya lokasi terakhir maupun penandanya.
  Future<bool> _lastKnownIsFake() async {
    if (kIsWeb) return false;
    try {
      return (await Geolocator.getLastKnownPosition())?.isMocked ?? false;
    } catch (_) {
      return false;
    }
  }

  /// True bila [position] lokasi tiruan: ia tidak dipakai sama sekali, dan
  /// pengguna diberi tahu.
  bool _rejectFake(Position position) {
    if (!position.isMocked) {
      if (_fakeGps && mounted) setState(() => _fakeGps = false);
      return false;
    }
    final measuring = _currentStatus == 'tracking';
    // Satu perjalanan atau satu percobaan mulai cukup dilaporkan sekali.
    if (measuring ? !_fakeDuringTrip : !_fakeGps) {
      unawaited(
        sl<ReportActivityUseCase>()(
          type: ActivityLogType.fakeGps,
          description: measuring
              ? 'GPS palsu terdeteksi saat mengukur perjalanan'
              : 'GPS palsu terdeteksi sebelum mengukur perjalanan',
          status: 'failed',
        ),
      );
    }
    _fakeDuringTrip = _fakeDuringTrip || measuring;
    if (!_fakeGps && mounted) setState(() => _fakeGps = true);
    return true;
  }

  void _closeApp() {
    // Di web tidak ada konsep "menutup aplikasi" - Platform.isAndroid/exit()
    // dari dart:io juga tidak didukung dan akan crash bila dipanggil.
    // Tampilkan pesan yang jelas saja supaya pengguna tahu harus mengaktifkan
    // izin lokasi lewat pengaturan browser lalu memuat ulang halaman.
    if (kIsWeb) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(context)!.gpsReadFailed,
          bgColor: colorDanger,
        );
      }
      return;
    }

    if (Platform.isAndroid) {
      SystemNavigator.pop(); // Cara halus menutup app di Android
    } else {
      // Menutup paksa di iOS (tidak disarankan oleh Apple tapi efektif)
      exit(0);
    }
  }

  // Fungsi untuk memulai tracking
  Future<void> _startTracking({List<DriveSample> seed = const []}) async {
    // Belum ada perjalanan sampai semuanya siap; lihat _stopTracking.
    _startTime = null;
    _stoppedByUser = true;
    _mark = null;
    _saveAttempts = 0;

    // Mencegah layar mengunci otomatis selama pengukuran berjalan - kalau
    // layar mati (terutama di web/PWA), browser/OS menghentikan sepenuhnya
    // stream GPS (watchPosition/getPositionStream berhenti dipanggil sama
    // sekali, bukan cuma diperlambat), sehingga titik GPS terakhir yang
    // tercatat "tertinggal" jauh dari posisi sebenarnya saat layar
    // dinyalakan lagi. Wakelock menjaga layar tetap menyala selama
    // pengukuran aktif supaya GPS terus mengalir.
    // Perjalanan otomatis tidak menahan layar: di Android foreground service
    // sudah menjaga GPS-nya, dan ponselnya biasanya di saku.
    if (!_automatic) {
      unawaited(WakelockPlus.enable());
      await _checkLocationService();
    }
    await _auto?.begin(automatic: _automatic);
    if (!kIsWeb) {
      await TrackingForegroundService.start(
        askPermission: !_automatic,
        automatic: _automatic,
      );
    } else {
      // Tidak ada konsep foreground service di browser - notifikasi Web
      // Notifications API dipakai sebagai padanan paling dekat, jadi minta
      // izinnya di sini (dalam alur klik tombol "Mulai", supaya browser
      // mengizinkan prompt izin yang butuh gestur pengguna).
      await requestWebNotificationPermission();
    }

    // Dihentikan lagi selagi menunggu izin di atas.
    if (!mounted || _currentStatus != 'tracking') return;

    // Reset semua data saat mulai baru
    _startTime = DateTime.now();
    _endTime = null;
    _totalDistance = 0.0;
    _startLocationName = null;
    _endLocationName = null;
    _speedSamples.clear();
    _routePoints.clear();
    _maxSpeedKmh = 0.0;
    setState(() => _polylines = []);

    // Titik & lokasi awal LANGSUNG diambil dari posisi GPS yang sudah
    // diketahui (hasil _fetchLocation lewat _checkLocationService() di
    // atas) - TIDAK menunggu event pertama dari _positionStream di bawah.
    // Beberapa platform/browser baru memancarkan event stream setelah
    // perangkat benar-benar bergerak (distanceFilter), jadi kalau device
    // diam sesaat setelah "Mulai" ditekan, lokasi awal (dan ikutannya
    // lokasi akhir, karena _lastPosition tidak pernah terisi) bisa gagal
    // tercatat sama sekali sepanjang perjalanan.
    //
    // Posisi lama tidak dipakai: jarak dari sana ke tempat mulai yang
    // sebenarnya akan ikut terhitung sebagai perjalanan.
    _startPosition = null;
    _fakeDuringTrip = false;
    if (seed.isNotEmpty) {
      _beginWithSeed(seed);
    } else {
      final last = _lastPosition;
      if (last != null &&
          DateTime.now().difference(last.timestamp).abs() <= _freshPosition) {
        _beginAt(last);
      } else {
        _lastPosition = null;
        if (_automatic) unawaited(_fetchLocation());
      }
    }
    _guard.reset(_lastPosition);

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _sendUpdateToBloc(isStop: false);
      if (_automatic && (_auto?.isTripOver(DateTime.now()) ?? false)) {
        _stoppedByUser = false;
        _handleStatusChanged('stopping');
      }
    });

    _startSessionHeartbeat();

    _listenToPositions();
  }

  /// Aliran GPS yang gagal (GPS dimatikan sebentar, Play Services dimulai
  /// ulang) tidak pulih sendiri, jadi disambung lagi selama masih mengukur.
  void _listenToPositions() {
    _positionStream?.cancel();
    _positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 2, // Sensitivitas diperketat untuk akurasi jarak
          ),
        ).listen(
          _onPosition,
          onError: (Object error) {
            debugPrint('GPS pengukuran: $error');
            _reconnectTimer?.cancel();
            _reconnectTimer = Timer(const Duration(seconds: 5), () {
              if (mounted && _currentStatus == 'tracking') _listenToPositions();
            });
          },
        );
  }

  void _onPosition(Position position) {
    if (_rejectFake(position)) return;
    final verdict = _guard.check(position);
    if (verdict == LocationVerdict.jump) return;
    // Setelah loncatan yang menetap, jaraknya dihitung lagi dari sini.
    final previous = verdict == LocationVerdict.relocated
        ? null
        : _lastPosition;
    var distance = 0.0;
    if (previous != null) {
      // 1. Hitung Jarak Kumulatif
      distance = Geolocator.distanceBetween(
        previous.latitude,
        previous.longitude,
        position.latitude,
        position.longitude,
      );
      _totalDistance += distance;
    }

    // Fallback kalau _lastPosition masih null saat tracking baru
    // dimulai (mis. GPS belum sempat terbaca sama sekali) - titik GPS
    // pertama pada sesi ini dijadikan lokasi awal perjalanan.
    if (_startPosition == null) {
      _beginAt(position);
    } else {
      // Rekam jejak titik GPS supaya rute lengkap (bukan cuma titik awal &
      // akhir) bisa digambar.
      _routePoints.add(LatLng(position.latitude, position.longitude));
    }

    // 2. Simpan kecepatan (m/s) beserta waktunya untuk rata-rata bergulir
    if (position.speed > 0) {
      _speedSamples.add(MapEntry(DateTime.now(), position.speed));

      final speedKmh = position.speed * 3.6;
      if (speedKmh > _maxSpeedKmh) {
        _maxSpeedKmh = speedKmh;
      }
    }

    _lastPosition = position;
    if (_automatic) _markDriving(position, previous, distance);

    // 3. Update Peta
    _polylines = _drawnRoute();
    _updateCarMarker(position);
    _moveCamera(LatLng(position.latitude, position.longitude));
  }

  void _beginAt(Position position) {
    _startPosition = position;
    _routePoints.add(LatLng(position.latitude, position.longitude));
    unawaited(_resolveLocationName(position, isStart: true));
  }

  /// Perjalanan sudah berjalan beberapa detik saat ia dikenali.
  void _beginWithSeed(List<DriveSample> seed) {
    _startTime = DateTime.now().subtract(
      seed.last.time.difference(seed.first.time),
    );
    for (final (i, sample) in seed.indexed) {
      if (i > 0) _totalDistance += seed[i - 1].metersTo(sample);
      _maxSpeedKmh = math.max(_maxSpeedKmh, sample.speed * 3.6);
      _routePoints.add(LatLng(sample.lat, sample.lng));
    }
    Position at(DriveSample sample) => Position(
      latitude: sample.lat,
      longitude: sample.lng,
      timestamp: sample.time,
      accuracy: sample.accuracy,
      speed: sample.speed,
      altitude: 0,
      altitudeAccuracy: 0,
      heading: 0,
      headingAccuracy: 0,
      speedAccuracy: 0,
    );
    _startPosition = at(seed.first);
    _lastPosition = at(seed.last);
    _speedSamples.add(MapEntry(DateTime.now(), seed.last.speed));
    unawaited(_resolveLocationName(_startPosition!, isStart: true));
    setState(() => _isLocationAcquired = true);
  }

  /// Mencatat sampai di mana kendaraan benar-benar melaju.
  void _markDriving(Position position, Position? previous, double meters) {
    var speed = position.speed;
    if (speed <= 0 && previous != null) {
      final seconds =
          position.timestamp.difference(previous.timestamp).inMilliseconds /
          1000;
      speed = seconds > 0 ? meters / seconds : 0;
    }
    if (speed < TripEndDetector.movingSpeed) return;
    final now = DateTime.now();
    _auto?.onDriving(now);
    _mark = (
      time: now,
      meters: _totalDistance,
      points: _routePoints.length,
      position: position,
    );
  }

  List<Polyline> _drawnRoute() => [
    if (_routePoints.length > 1)
      Polyline(
        points: List.of(_routePoints),
        color: AppPalette.light.accent,
        strokeWidth: 6,
        borderColor: Colors.white,
        borderStrokeWidth: 2,
      ),
  ];

  void _endSensors() {
    _reconnectTimer?.cancel();
    _timer?.cancel();
    _timer = null;
    _positionStream?.cancel();
    _positionStream = null;
    _stopSessionHeartbeat();
    unawaited(WakelockPlus.disable());
    if (kIsWeb) closeWebTrackingNotification();
  }

  void _stopTracking() async {
    _endSensors();
    if (_startTime == null) {
      // Dihentikan sebelum sempat mulai: tidak ada yang disimpan.
      _setStatus('idle');
      await _release();
      return;
    }
    _endTime = DateTime.now();

    if (_fakeDuringTrip && _totalDistance < _minGenuineMeters) {
      await _discardTrip(
        AppLocalizations.of(context)!.fakeGpsNotSaved,
        byUser: _stoppedByUser,
      );
      return;
    }

    if (_automatic && !_stoppedByUser) {
      final mark = _mark;
      if (mark == null || mark.meters < AutoDriveController.minTripMeters) {
        await _discardTrip(
          AppLocalizations.of(context)!.autoDriveTooShort,
          byUser: false,
        );
        return;
      }
      _endTime = mark.time;
      _totalDistance = mark.meters;
      _routePoints.length = mark.points;
      _lastPosition = mark.position;
      _polylines = _drawnRoute();
    }

    // Nama lokasi akhir diusahakan ikut terkirim dalam payload penyimpanan,
    // tapi dengan BATAS WAKTU pendek: geocoder bawaan perangkat biasanya
    // menjawab di bawah satu detik, sedangkan tombol "Berhenti" tidak boleh
    // terasa menggantung kalau jaringan/geocoder sedang lambat. Kalau lewat
    // batas ini, penyimpanan tetap jalan duluan - backend masih
    // me-resolve-nya sendiri dari lat/lng (lihat ChemTrackingController::
    // store), dan hasil resolve yang telat tetap menyusul ke tampilan lewat
    // pembaruan bloc di _resolveLocationName.
    if (_lastPosition != null) {
      final resolveEnd = _resolveLocationName(_lastPosition!, isStart: false);
      await resolveEnd.timeout(const Duration(seconds: 3), onTimeout: () {});
    }

    // Kirim data final setelah pelacakan berhenti
    _sendUpdateToBloc(isStop: true);
  }

  /// Mengubah koordinat GPS menjadi nama lokasi (mis. "ITERA"), murni untuk
  /// ditampilkan di UI - kegagalan di sini tidak boleh mengganggu alur
  /// tracking utama. Coba geocoder BAWAAN PERANGKAT dulu (cepat, jalan
  /// langsung di HP tanpa bolak-balik ke backend/Nominatim kita yang
  /// lambat), baru jatuh ke backend kalau itu gagal/tidak tersedia (mis.
  /// di web, yang tidak didukung paket `geocoding`).
  Future<void> _resolveLocationName(
    Position position, {
    required bool isStart,
  }) async {
    final name =
        await _nativeReverseGeocode(position) ??
        await _backendReverseGeocode(position);

    // Nama kosong diperlakukan sama dengan "tidak ketemu" - geocoder bisa
    // mengembalikan string kosong untuk titik tanpa nama, dan menyimpannya
    // apa adanya hanya membuat kolom lokasi tampil melompong.
    if (name == null || name.trim().isEmpty || !mounted) return;
    setState(() {
      if (isStart) {
        _startLocationName = name;
      } else {
        _endLocationName = name;
      }
    });

    // Lokasi akhir di-resolve setelah _sendUpdateToBloc(isStop: true) sudah
    // terkirim (lihat _stopTracking) - tanpa baris ini, kartu "Lokasi Akhir"
    // di TrackingWidget permanen menampilkan "Belum selesai" karena state
    // bloc tidak pernah tahu nama lokasi ini sudah ketemu. isStop sengaja
    // false di sini (bukan panggilan _sendUpdateToBloc lagi) supaya cuma
    // memperbarui tampilan, tidak memicu ulang stopTracking/penyimpanan ke
    // backend yang sudah selesai lebih dulu.
    if (!isStart) {
      final bloc = context.read<DashboardBloc>();
      final current = bloc.state.trackingEntity;
      if (current.endTime != null && current.endLocationName == null) {
        bloc.add(
          DashboardEvent.updateTrackingData(
            trackingEntity: current.copyWith(endLocationName: name),
            isStop: false,
          ),
        );
      }
    }
  }

  /// Mulai mengirim heartbeat sesi selama pengukuran berjalan.
  ///
  /// Dikirim sekali di awal lalu berkala - kegagalannya sengaja didiamkan:
  /// kalau sinyal sedang hilang, satu heartbeat yang gagal tidak boleh
  /// mengganggu pengukuran yang sedang jalan, dan masih ada banyak
  /// kesempatan berikutnya sebelum batas 2 jam tercapai.
  void _startSessionHeartbeat() {
    _sessionHeartbeatTimer?.cancel();

    unawaited(_sendSessionHeartbeat());

    _sessionHeartbeatTimer = Timer.periodic(
      _sessionHeartbeatInterval,
      (_) => unawaited(_sendSessionHeartbeat()),
    );
  }

  Future<void> _sendSessionHeartbeat() async {
    try {
      await sl<SessionHeartbeatUseCase>().call(NoParams());
    } catch (_) {
      // Diamkan - lihat catatan di _startSessionHeartbeat().
    }
  }

  void _stopSessionHeartbeat() {
    _sessionHeartbeatTimer?.cancel();
    _sessionHeartbeatTimer = null;
  }

  /// Reverse-geocode langsung di perangkat lewat geocoder bawaan OS
  /// (CLGeocoder di iOS, Geocoder Android) - tidak tersedia di web, jadi
  /// selalu null di sana dan otomatis jatuh ke _backendReverseGeocode.
  Future<String?> _nativeReverseGeocode(Position position) async {
    if (kIsWeb) return null;
    try {
      final placemarks = await geocoding.Geocoding().placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      for (final candidate in [
        p.name,
        p.thoroughfare,
        p.street,
        p.subLocality,
        p.locality,
      ]) {
        if (candidate != null && candidate.trim().isNotEmpty) {
          return candidate;
        }
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<String?> _backendReverseGeocode(Position position) async {
    try {
      final result = await sl<ReverseGeocodeUseCase>().call(
        ReverseGeocodeParams(lat: position.latitude, lng: position.longitude),
      );
      return result.fold<String?>((failure) => null, (name) => name);
    } catch (_) {
      // Diamkan - nama lokasi bersifat kosmetik.
      return null;
    }
  }

  /// Ambil posisi GPS terkini lalu arahkan (pusatkan) kamera peta ke sana -
  /// dipakai tombol "Lokasi Saya".
  Future<void> _goToCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      if (!mounted || _rejectFake(pos)) return;
      setState(() {
        _isLocationAcquired = true;
        _lastPosition = pos;
      });
      _updateCarMarker(pos);
      _moveCamera(LatLng(pos.latitude, pos.longitude), zoom: _followZoom);
    } catch (e) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: AppLocalizations.of(context)!.gpsReadFailed,
          bgColor: colorDanger,
        );
      }
    }
  }

  /// Menggambar rute yang benar-benar dilalui (dari titik awal sampai
  /// titik terakhir yang terekam) di atas peta, memakai jejak GPS di
  /// [_routePoints] - bukan hasil hitung ulang lewat routing engine.
  void _showRoute() {
    if (_routePoints.length < 2) {
      CommonUtils.showSnackbar(
        context: context,
        content: AppLocalizations.of(context)!.gpsNoRoute,
        bgColor: Colors.orange,
      );
      return;
    }

    setState(() => _polylines = _drawnRoute());

    if (_isMapReady) {
      try {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: _routePoints,
            padding: const EdgeInsets.all(48),
          ),
        );
      } catch (_) {
        debugPrint('Unable to fit the map camera to the route.');
      }
    }
  }

  /// Server menerima paling banyak 2000 titik; rute yang lebih panjang
  /// dijarangkan merata, dengan titik terakhirnya tetap ikut.
  static const _maxSavedPoints = 2000;

  List<Map<String, double>> _savedRoute() {
    final step = (_routePoints.length / (_maxSavedPoints - 1)).ceil();
    return [
      for (final (i, point) in _routePoints.indexed)
        if (i % step == 0 || i == _routePoints.length - 1)
          {'lat': point.latitude, 'lng': point.longitude},
    ];
  }

  /// Pengukuran selesai diurus: kembali siaga, atau matikan service-nya.
  Future<void> _release({String? note}) async {
    final auto = _auto;
    if (auto != null) {
      await auto.finish(byUser: _stoppedByUser, note: note);
    } else if (!kIsWeb) {
      await TrackingForegroundService.stop();
    }
  }

  /// True bila penyimpanan yang gagal akan dicoba lagi.
  bool _retrySaving() {
    if (!_automatic || _saveAttempts >= _saveRetries.length) return false;
    _saveRetryTimer = Timer(_saveRetries[_saveAttempts++], () {
      if (!mounted) return;
      context.read<DashboardBloc>().add(const DashboardEvent.stopTracking());
    });
    return true;
  }

  void _sendUpdateToBloc({required bool isStop}) {
    if (!mounted || _startTime == null) return;

    // Hitung Durasi Total
    final now = _endTime ?? DateTime.now();
    final durationDiff = now.difference(_startTime!);

    final hours = durationDiff.inHours.toString().padLeft(2, '0');
    final minutes = (durationDiff.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (durationDiff.inSeconds % 60).toString().padLeft(2, '0');
    final durationString = "$hours:$minutes:$seconds";

    // Hitung Kecepatan Rata-rata dalam jendela [_speedWindow] terakhir saja
    // (km/jam) - mencerminkan kecepatan SAAT INI, bukan rata-rata sejak
    // awal perjalanan.
    final windowCutoff = DateTime.now().subtract(_speedWindow);
    _speedSamples.removeWhere((sample) => sample.key.isBefore(windowCutoff));

    double avgSpeed = 0.0;
    if (_speedSamples.isNotEmpty) {
      final sumSpeed = _speedSamples.fold<double>(
        0,
        (sum, sample) => sum + sample.value,
      );
      avgSpeed =
          (sumSpeed / _speedSamples.length) * 3.6; // Konversi m/s ke km/jam
    }

    final entity = HomeTrackingEntity(
      distance: _totalDistance / 1000, // Konversi ke KM
      duration: durationString,
      startTime: _startTime,
      endTime: isStop ? _endTime : null,
      speed: avgSpeed,
      startLat: _startPosition?.latitude,
      startLng: _startPosition?.longitude,
      endLat: isStop ? _lastPosition?.latitude : null,
      endLng: isStop ? _lastPosition?.longitude : null,
      startLocationName: _startLocationName,
      endLocationName: isStop ? _endLocationName : null,
      // Loncatan GPS bisa memberi angka yang ditolak server.
      maxSpeed: isStop ? math.min(_maxSpeedKmh, 300) : null,
      routePoints: isStop ? _savedRoute() : null,
    );

    context.read<DashboardBloc>().add(
      DashboardEvent.updateTrackingData(trackingEntity: entity, isStop: isStop),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DashboardBloc, DashboardState>(
      listener: (context, state) {
        if (state.successUpdateTrackingData) {
          _setStatus('idle');
          final km = (state.trackingEntity.distance ?? 0).toStringAsFixed(2);
          unawaited(_release(note: 'Perjalanan $km km tersimpan'));

          // Pengukuran baru saja tersimpan di backend, yang otomatis
          // membuat satu notifikasi baru yang belum dibaca - tarik ulang
          // hitungannya supaya badge di lonceng langsung ter-update.
          _bumpNotificationRefreshToken();

          // Riwayat punya pemberitahuannya sendiri; snackbar hanya bila
          // tidak ada yang membawa pengguna ke sana.
          final onTripSaved = widget.onTripSaved;
          if (onTripSaved != null) {
            onTripSaved(state.savedTripId);
          } else {
            CommonUtils.showSnackbar(
              context: context,
              content: AppLocalizations.of(context)!.tripRecorded,
            );
          }
        } else if (state.errorMessage != null) {
          if (_retrySaving()) return;
          CommonUtils.showSnackbar(
            context: context,
            content: state.errorMessage!,
            bgColor: colorDanger,
          );
          _setStatus('idle');
          unawaited(_release());
        } else if (_currentStatus == 'tracking') {
          // Setiap kali DashboardBloc menghitung ulang jarak & emisi
          // (kira-kira tiap detik selama tracking berjalan), sinkronkan
          // nilainya ke notifikasi supaya pengguna tetap bisa memantau
          // pengukuran tanpa harus membuka aplikasi.
          final entity = state.trackingEntity;
          if (kIsWeb) {
            showOrUpdateWebTrackingNotification(
              distance: entity.distance ?? 0.0,
              co2: entity.co2 ?? 0.0,
              ch4: entity.nmvoc ?? 0.0,
              n2o: entity.n2o ?? 0.0,
            );
          } else {
            unawaited(
              TrackingForegroundService.updateNotification(
                distance: entity.distance ?? 0.0,
                co2: entity.co2 ?? 0.0,
                ch4: entity.nmvoc ?? 0.0,
                n2o: entity.n2o ?? 0.0,
              ),
            );
          }
        }
      },
      builder: (context, state) {
        if (MediaQuery.sizeOf(context).width >= 1024) {
          return DesktopMeasurementDashboard(
            state: state,
            mapController: _mapController,
            markers: _markers,
            accuracy: _accuracy,
            polylines: _polylines,
            isMapReady: _isMapReady,
            isLocationAcquired: _isLocationAcquired,
            fakeGps: _fakeGps,
            status: _currentStatus,
            onLocate: _goToCurrentLocation,
            onShowRoute: _showRoute,
            onPrimaryAction: _onPrimaryAction,
            onMapReady: _onMapReady,
            notificationRefreshToken: _notificationRefreshToken,
          );
        }

        return _buildPhone(context, state);
      },
    );
  }

  void _onMapReady() {
    if (!mounted) return;
    setState(() => _isMapReady = true);
    final position = _lastPosition;
    if (position == null) return;
    _updateCarMarker(position);
    _moveCamera(
      LatLng(position.latitude, position.longitude),
      zoom: _followZoom,
    );
  }

  void _onPrimaryAction() {
    if (_currentStatus == 'idle') {
      _startTrackingWithVehicle();
    } else if (_currentStatus == 'tracking') {
      _handleStatusChanged('stopping');
    }
  }

  /// Peta memenuhi layar, lembar rinciannya menutupi bagian bawahnya dan bisa
  /// ditarik ke atas.
  Widget _buildPhone(BuildContext context, DashboardState state) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        HeaderWidget(
          notificationRefreshToken: _notificationRefreshToken,
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.maxHeight;
              // Spidometer dan tombolnya selalu terlihat di atas dok.
              final sheet =
                  ((272 + MediaQuery.paddingOf(context).bottom) / height).clamp(
                    .5,
                    .8,
                  );
              return Stack(
                children: [
                  // Berhenti sedikit di bawah tepi lembar, supaya mobilnya
                  // tetap di tengah bagian peta yang terlihat.
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: height * (1 - sheet) + 28,
                    child: _buildMap(context, l10n),
                  ),
                  Positioned.fill(
                    child: DraggableScrollableSheet(
                      initialChildSize: sheet,
                      minChildSize: sheet,
                      maxChildSize: math.max(sheet, .96),
                      snap: true,
                      builder: (context, controller) => TrackingWidget(
                        controller: controller,
                        state: state,
                        status: _currentStatus,
                        isReadyToTrack: _isLocationAcquired,
                        onPrimaryAction: _onPrimaryAction,
                        onDiscard: _automatic ? _confirmDiscard : null,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMap(BuildContext context, AppLocalizations l10n) => Stack(
    children: [
      FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: _initialCenter,
          initialZoom: _initialZoom,
          minZoom: _minZoom,
          maxZoom: _maxZoom,
          // Gestur sentuh/scroll sengaja dimatikan - peta sering ikut
          // bergeser tak sengaja. Zoom lewat tombol +/- (_changeMapZoom).
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.none,
          ),
          onMapReady: _onMapReady,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.smart_emission_tracker',
          ),
          CircleLayer(circles: _accuracy),
          PolylineLayer(polylines: _polylines),
          MarkerLayer(markers: _markers),
          // Atribusi wajib OpenStreetMap: ikon kecil yang membuka
          // teksnya saat disentuh. Di atas tepi lembar.
          Padding(
            padding: const EdgeInsets.only(bottom: 28),
            child: ExpandableAttributionLayer(
              alignment: Alignment.bottomLeft,
              initialExpansionDuration: Duration.zero,
              expandedBuilder: (context) =>
                  const Text('© OpenStreetMap contributors'),
            ),
          ),
        ],
      ),
      if (!_isLocationAcquired && !_fakeGps)
        Positioned.fill(
          child: ColoredBox(
            color: AppPalette.of(context).surface,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: AppMessage(
                text:
                    '${l10n.measurementSearchingGps}. '
                    '${l10n.measurementWaitGpsMessage}',
              ),
            ),
          ),
        ),
      if (_fakeGps)
        Positioned(
          top: 12,
          left: 12,
          right: 64,
          child: FakeGpsNotice(measuring: _currentStatus == 'tracking'),
        ),
      Positioned(
        top: 12,
        right: 12,
        child: Column(
          children: [
            AppMapIconButton(
              icon: AppIcons.gpsFix,
              label: l10n.overviewMyLocation,
              onTap: _goToCurrentLocation,
            ),
            if (_isLocationAcquired) ...[
              const SizedBox(height: 8),
              AppMapZoom(
                onIn: () => _changeMapZoom(zoomIn: true),
                onOut: () => _changeMapZoom(zoomIn: false),
              ),
            ],
            if (_routePoints.length > 1) ...[
              const SizedBox(height: 8),
              AppMapIconButton(
                icon: AppIcons.path,
                label: l10n.overviewViewRoute,
                onTap: _showRoute,
              ),
            ],
          ],
        ),
      ),
    ],
  );
}
