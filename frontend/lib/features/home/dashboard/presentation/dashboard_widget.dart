import 'dart:async';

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
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/dashboard_bloc.dart';
import 'bloc/dashboard_state.dart';

class DashboardWidget extends StatefulWidget {
  final VoidCallback? onHistoryTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onVehiclesTap;

  const DashboardWidget({
    super.key,
    this.onHistoryTap,
    this.onProfileTap,
    this.onVehiclesTap,
  });

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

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
      _checkLocationService();
    });
  }

  void _updateCarMarker(Position position) {
    if (!mounted) return;
    setState(() {
      _markers = [
        Marker(
          point: LatLng(position.latitude, position.longitude),
          width: 52,
          height: 52,
          alignment: Alignment.center,
          child: const Icon(
            Icons.directions_car,
            color: kSecondaryColor,
            size: 52,
          ),
        ),
      ];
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
      _mapController.move(
        camera.center,
        camera.zoom + (zoomIn ? 1 : -1),
      );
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
    if (!_isLocationAcquired || !_isMapReady) {
      CommonUtils.showSnackbar(
        context: context,
        content: 'Mohon tunggu lokasi GPS dan peta siap.',
        bgColor: Colors.orange,
      );
      return;
    }

    final bloc = sl<AddVehicleBloc>();
    final selectedVehicle = await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => BlocProvider.value(
        value: bloc,
        child: VehiclePickerBottomSheet(
          onVehicleSelected: (vehicle) {
            context.read<DashboardBloc>().add(
                  DashboardEvent.setSelectedVehicle(vehicle: vehicle),
                );
            Navigator.of(sheetContext).pop(vehicle);
          },
        ),
      ),
    );

    if (!mounted || selectedVehicle == null) return;
    _handleStatusChanged('tracking');
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionStream?.cancel();
    _serviceStatusStream?.cancel();
    _stopSessionHeartbeat();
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
    if (data == stopTrackingTaskDataId) {
      _handleStatusChanged('stopping');
    }
  }

  /// Satu titik masuk untuk semua perubahan status tracking, baik dari
  /// tombol di dalam aplikasi maupun dari tombol "Berhenti" pada notifikasi
  /// foreground service.
  void _handleStatusChanged(String status) {
    _currentStatus = status;

    if (_currentStatus == 'tracking') {
      context.read<DashboardBloc>().add(
            const DashboardEvent.startTracking(),
          );

      _startTracking();
    } else if (_currentStatus == 'stopping') {
      _stopTracking();
    }

    if (mounted) setState(() {});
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

    _serviceStatusStream ??=
        Geolocator.getServiceStatusStream().listen((ServiceStatus status) {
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
        setState(() {
          _isLocationAcquired = true;
          _lastPosition = pos;
        });
        _updateCarMarker(pos);
        _moveCamera(LatLng(pos.latitude, pos.longitude), zoom: _followZoom);
      }
    } catch (e) {
      // Jika gagal, coba lagi nanti atau biarkan user menunggu
      debugPrint('Error fetching location: $e');
      if (kIsWeb && mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: 'Gagal mengambil lokasi GPS: $e',
          bgColor: Colors.red,
        );
      }
    }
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
          content:
              'Izin lokasi ditolak. Aktifkan izin lokasi untuk situs ini di pengaturan browser Anda, lalu muat ulang halaman.',
          bgColor: Colors.red,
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
  void _startTracking() async {
    // Mencegah layar mengunci otomatis selama pengukuran berjalan - kalau
    // layar mati (terutama di web/PWA), browser/OS menghentikan sepenuhnya
    // stream GPS (watchPosition/getPositionStream berhenti dipanggil sama
    // sekali, bukan cuma diperlambat), sehingga titik GPS terakhir yang
    // tercatat "tertinggal" jauh dari posisi sebenarnya saat layar
    // dinyalakan lagi. Wakelock menjaga layar tetap menyala selama
    // pengukuran aktif supaya GPS terus mengalir.
    unawaited(WakelockPlus.enable());

    await _checkLocationService();
    if (!kIsWeb) {
      await TrackingForegroundService.start();
    } else {
      // Tidak ada konsep foreground service di browser - notifikasi Web
      // Notifications API dipakai sebagai padanan paling dekat, jadi minta
      // izinnya di sini (dalam alur klik tombol "Mulai", supaya browser
      // mengizinkan prompt izin yang butuh gestur pengguna).
      await requestWebNotificationPermission();
    }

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
    _startPosition = _lastPosition;
    if (_startPosition != null) {
      _routePoints.add(
        LatLng(_startPosition!.latitude, _startPosition!.longitude),
      );
      unawaited(_resolveLocationName(_startPosition!, isStart: true));
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _sendUpdateToBloc(isStop: false);
    });

    _startSessionHeartbeat();

    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 2, // Sensitivitas diperketat untuk akurasi jarak
      ),
    ).listen((Position position) {
      if (_lastPosition != null) {
        // 1. Hitung Jarak Kumulatif
        double distance = Geolocator.distanceBetween(
          _lastPosition!.latitude,
          _lastPosition!.longitude,
          position.latitude,
          position.longitude,
        );
        _totalDistance += distance;
      }

      // Fallback kalau _lastPosition masih null saat tracking baru
      // dimulai (mis. GPS belum sempat terbaca sama sekali) - titik GPS
      // pertama pada sesi ini dijadikan lokasi awal perjalanan.
      if (_startPosition == null) {
        _startPosition = position;
        _resolveLocationName(position, isStart: true);
      }

      // Rekam jejak titik GPS supaya rute lengkap (bukan cuma titik awal &
      // akhir) bisa digambar nanti lewat "Lihat Rute".
      _routePoints.add(LatLng(position.latitude, position.longitude));

      // 2. Simpan kecepatan (m/s) beserta waktunya untuk rata-rata bergulir
      if (position.speed > 0) {
        _speedSamples.add(MapEntry(DateTime.now(), position.speed));

        final speedKmh = position.speed * 3.6;
        if (speedKmh > _maxSpeedKmh) {
          _maxSpeedKmh = speedKmh;
        }
      }

      _lastPosition = position;

      // 3. Update Peta
      _updateCarMarker(position);
      _moveCamera(LatLng(position.latitude, position.longitude));
    });
  }

  void _stopTracking() async {
    _timer?.cancel();
    _endTime = DateTime.now();
    _positionStream?.cancel();
    _positionStream = null;
    _stopSessionHeartbeat();
    unawaited(WakelockPlus.disable());
    if (!kIsWeb) {
      TrackingForegroundService.stop();
    } else {
      closeWebTrackingNotification();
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
      await resolveEnd.timeout(
        const Duration(seconds: 3),
        onTimeout: () {},
      );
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
    final name = await _nativeReverseGeocode(position) ??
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
      if (!mounted) return;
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
          content: 'Gagal mengambil lokasi saat ini.',
          bgColor: Colors.red,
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
        content: 'Belum ada rute untuk ditampilkan.',
        bgColor: Colors.orange,
      );
      return;
    }

    setState(() {
      _polylines = [
        Polyline(
          points: List<LatLng>.from(_routePoints),
          color: kPrimaryColor,
          strokeWidth: 6,
        ),
      ];
    });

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
      final sumSpeed =
          _speedSamples.fold<double>(0, (sum, sample) => sum + sample.value);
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
      maxSpeed: isStop ? _maxSpeedKmh : null,
      routePoints: isStop
          ? _routePoints
              .map((p) => {'lat': p.latitude, 'lng': p.longitude})
              .toList()
          : null,
    );

    context.read<DashboardBloc>().add(
          DashboardEvent.updateTrackingData(
            trackingEntity: entity,
            isStop: isStop,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return WithForegroundTask(
      child: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state.successUpdateTrackingData) {
            _currentStatus = 'idle';

            _timer?.cancel();
            _timer = null;

            _positionStream?.cancel();
            _positionStream = null;
            setState(() {});

            // Pengukuran baru saja tersimpan di backend, yang otomatis
            // membuat satu notifikasi baru yang belum dibaca - tarik ulang
            // hitungannya supaya badge di lonceng langsung ter-update.
            _bumpNotificationRefreshToken();

            CommonUtils.showSnackbar(
              context: context,
              content: 'Data berhasil direkam',
            );
          } else if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.errorMessage!)),
            );
            _currentStatus = 'idle';
            setState(() {});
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
              polylines: _polylines,
              isMapReady: _isMapReady,
              isLocationAcquired: _isLocationAcquired,
              status: _currentStatus,
              onLocate: _goToCurrentLocation,
              onShowRoute: _showRoute,
              onPrimaryAction: () {
                if (_currentStatus == 'idle') {
                  _startTrackingWithVehicle();
                } else if (_currentStatus == 'tracking') {
                  _handleStatusChanged('stopping');
                }
              },
              onMapReady: () {
                if (!mounted) return;
                setState(() => _isMapReady = true);
                final position = _lastPosition;
                if (position != null) {
                  _updateCarMarker(position);
                  _moveCamera(
                    LatLng(position.latitude, position.longitude),
                    zoom: _followZoom,
                  );
                }
              },
              notificationRefreshToken: _notificationRefreshToken,
              onProfileTap: widget.onProfileTap ?? () {},
              onHistoryTap: widget.onHistoryTap ?? () {},
              onVehiclesTap: widget.onVehiclesTap ?? () {},
            );
          }

          return Column(
            children: [
              HeaderWidget(
                notificationRefreshToken: _notificationRefreshToken,
                onProfileTap: widget.onProfileTap ?? () {},
                onHistoryTap: widget.onHistoryTap ?? () {},
                onVehiclesTap: widget.onVehiclesTap ?? () {},
              ),
              Expanded(
                child: Padding(
                  // Disamakan dengan margin kiri-kanan header di atas (28).
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    // Sebelumnya cuma ClipRRect tanpa border eksplisit, jadi
                    // sudut membulat map nyaris tidak terlihat batasnya.
                    // Border hitam solid dipasang di sini (permintaan
                    // langsung, bukan mengikuti dark/light seperti border
                    // kartu lain), radius ClipRRect di dalam sengaja
                    // sedikit lebih kecil (16 - lebar border) supaya konten
                    // peta pas berhenti tepat di tepi dalam garis border,
                    // bukan menumpuk di atasnya.
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.black,
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.5),
                      child: Stack(
                        children: [
                          FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _initialCenter,
                              initialZoom: _initialZoom,
                              minZoom: _minZoom,
                              maxZoom: _maxZoom,
                              // Gestur sentuh/scroll (drag, pinch, scroll-
                              // wheel/trackpad) sengaja dimatikan - peta
                              // sering ikut bergeser tak sengaja waktu
                              // pengguna scroll 2 jari di trackpad. Zoom
                              // tetap bisa lewat tombol +/- (_changeMapZoom)
                              // yang menggerakkan _mapController langsung.
                              interactionOptions: const InteractionOptions(
                                flags: InteractiveFlag.none,
                              ),
                              onMapReady: () {
                                if (!mounted) return;
                                setState(() => _isMapReady = true);
                                final position = _lastPosition;
                                if (position != null) {
                                  _updateCarMarker(position);
                                  _moveCamera(
                                    LatLng(
                                      position.latitude,
                                      position.longitude,
                                    ),
                                    zoom: _followZoom,
                                  );
                                }
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName:
                                    'com.example.smart_emission_tracker',
                              ),
                              PolylineLayer(polylines: _polylines),
                              MarkerLayer(markers: _markers),
                              // RichAttributionWidget (bukan
                              // SimpleAttributionWidget) - yang terakhir
                              // SELALU menampilkan teks "flutter_map | © ..."
                              // penuh dan permanen menutupi sudut peta.
                              // RichAttributionWidget default-nya cuma ikon
                              // kecil yang baru menampilkan teks atribusi
                              // saat disentuh - tetap memenuhi syarat wajib
                              // atribusi OpenStreetMap tanpa mengganggu
                              // tampilan peta.
                              const RichAttributionWidget(
                                alignment: AttributionAlignment.bottomRight,
                                showFlutterMapAttribution: false,
                                attributions: [
                                  TextSourceAttribution(
                                      'OpenStreetMap contributors'),
                                ],
                              ),
                            ],
                          ),
                          // Selama lokasi awal belum didapat, tampilkan
                          // indikator eksplisit di atas peta - baru
                          // ditumpuk SETELAH FlutterMap (bukan sebelum)
                          // supaya benar-benar tergambar di atas.
                          if (!_isLocationAcquired)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: Builder(builder: (context) {
                                  final isDark = ThemeCubit.isDarkActive;
                                  final textColor = isDark
                                      ? Colors.white
                                      : const Color(0xFF1E232C);
                                  return Container(
                                    color: isDark
                                        ? const Color(0xFF14162A)
                                        : Colors.grey.shade100,
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const SizedBox(
                                            width: 28,
                                            height: 28,
                                            child: CircularProgressIndicator(
                                                strokeWidth: 2.5),
                                          ),
                                          const SizedBox(height: 12),
                                          Text(
                                            'Menunggu lokasi GPS...',
                                            style: TextStyle(
                                                fontSize: 14, color: textColor),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Pastikan izin lokasi sudah diaktifkan',
                                            style: styleTextGrey(fontSize: 13),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          if (_isLocationAcquired)
                            Positioned(
                              top: 16,
                              left: 16,
                              child: Material(
                                color: colorWhite,
                                elevation: 3,
                                borderRadius: BorderRadius.circular(10),
                                clipBehavior: Clip.antiAlias,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: IconButton(
                                        tooltip: 'Perbesar peta',
                                        onPressed: () =>
                                            _changeMapZoom(zoomIn: true),
                                        icon: const Icon(Icons.add),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 30,
                                      child: Divider(height: 1),
                                    ),
                                    SizedBox(
                                      width: 42,
                                      height: 42,
                                      child: IconButton(
                                        tooltip: 'Perkecil peta',
                                        onPressed: () =>
                                            _changeMapZoom(zoomIn: false),
                                        icon: const Icon(Icons.remove),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          // flutter_map dirender sebagai widget Flutter
                          // biasa (bukan platform-view/iframe), jadi tombol
                          // overlay di sini bisa disentuh di SEMUA platform
                          // termasuk web - tidak perlu lagi dipisah ke row
                          // di bawah peta khusus untuk web seperti dulu.
                          Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: _goToCurrentLocation,
                              child: Container(
                                padding: const EdgeInsetsGeometry.all(8),
                                margin: const EdgeInsets.all(16),
                                decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: colorWhite,
                                    boxShadow: [
                                      BoxShadow(
                                          color: Colors.black12,
                                          blurRadius: 4,
                                          spreadRadius: 2)
                                    ]),
                                child: const Icon(
                                  Icons.location_on_outlined,
                                  color: kSecondaryColor,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 16,
                            bottom: 16,
                            child: GestureDetector(
                              onTap: _showRoute,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 10),
                                decoration: BoxDecoration(
                                  color: colorWhite,
                                  borderRadius: BorderRadius.circular(30),
                                  boxShadow: const [
                                    BoxShadow(
                                        color: Colors.black12,
                                        blurRadius: 4,
                                        spreadRadius: 2)
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.alt_route,
                                        size: 18, color: kPrimaryColor),
                                    const SizedBox(width: 6),
                                    Text('Lihat Rute',
                                        style: styleTextPrimary(
                                            weight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TrackingWidget(
                  status: _currentStatus,
                  isReadyToTrack: _isLocationAcquired,
                  onStatusChanged: _handleStatusChanged,
                  onHistoryTap: widget.onHistoryTap,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
