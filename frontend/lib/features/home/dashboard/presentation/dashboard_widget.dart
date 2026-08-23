import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_osm_plugin/flutter_osm_plugin.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/usecases/reverse_geocode_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/services/tracking_foreground_service.dart';
import 'package:smart_emission_tracker/features/home/notification/domain/usecases/get_unread_notification_count_usecase.dart';
import 'package:smart_emission_tracker/features/home/notification/presentation/notification_screen.dart';

import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/header_widget.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/tracking_widget.dart';
import 'package:smart_emission_tracker/imports.dart';

import 'bloc/dashboard_bloc.dart';
import 'bloc/dashboard_state.dart';

class DashboardWidget extends StatefulWidget {
  final VoidCallback? onHistoryTap;

  const DashboardWidget({super.key, this.onHistoryTap});

  @override
  State<DashboardWidget> createState() => _DashboardWidgetState();
}

class _DashboardWidgetState extends State<DashboardWidget> {
  late MapController _mapController;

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
  final List<GeoPoint> _routePoints = [];

  Timer? _timer;

  // ignore: unused_field
  bool _isMapReady = false;
  // ignore: unused_field
  bool _isGpsOn = false;
  bool _isLocationAcquired = false;
  StreamSubscription<ServiceStatus>? _serviceStatusStream;
  int _unreadNotificationCount = 0;

  @override
  void initState() {
    super.initState();
    _mapController = MapController.cyclOSMLayer(
      initMapWithUserPosition: const UserTrackingOption(
        enableTracking: true,
        unFollowUser: false,
      ),
    );

    // FlutterForegroundTask (background service saat tracking) tidak
    // didukung di web - lewati inisialisasi ini di platform web.
    if (!kIsWeb) {
      TrackingForegroundService.init();
      FlutterForegroundTask.addTaskDataCallback(_onForegroundTaskData);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkLocationService();
    });

    _refreshUnreadNotificationCount();
  }

  /// Ambil ulang jumlah notifikasi yang belum dibaca dari backend - dipanggil
  /// saat layar pertama dibuka, setelah selesai pengukuran (notifikasi baru
  /// otomatis dibuat), dan setelah kembali dari halaman Notifikasi (ada yang
  /// mungkin baru ditandai terbaca di sana).
  Future<void> _refreshUnreadNotificationCount() async {
    final result =
        await sl<GetUnreadNotificationCountUseCase>().call(NoParams());
    if (!mounted) return;

    result.fold(
      (_) => null,
      (count) => setState(() => _unreadNotificationCount = count),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _positionStream?.cancel();
    _serviceStatusStream?.cancel();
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
    await _checkLocationService();
    if (!kIsWeb) {
      await TrackingForegroundService.start();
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
    unawaited(_mapController.clearAllRoads());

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
        GeoPoint(
          latitude: _startPosition!.latitude,
          longitude: _startPosition!.longitude,
        ),
      );
      unawaited(_resolveLocationName(_startPosition!, isStart: true));
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _sendUpdateToBloc(isStop: false);
    });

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
      _routePoints.add(
        GeoPoint(latitude: position.latitude, longitude: position.longitude),
      );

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
      _mapController.moveTo(
        GeoPoint(latitude: position.latitude, longitude: position.longitude),
      );
    });
  }

  void _stopTracking() async {
    _timer?.cancel();
    _endTime = DateTime.now();
    _positionStream?.cancel();
    _positionStream = null;
    if (!kIsWeb) {
      TrackingForegroundService.stop();
    }

    // Resolve nama lokasi titik akhir sebelum data final dikirim, supaya
    // ikut tersimpan di riwayat perjalanan.
    if (_lastPosition != null) {
      await _resolveLocationName(_lastPosition!, isStart: false);
    }

    // Kirim data final setelah pelacakan berhenti
    _sendUpdateToBloc(isStop: true);
  }

  /// Mengubah koordinat GPS menjadi nama lokasi (mis. "ITERA") lewat backend,
  /// murni untuk ditampilkan di UI - kegagalan di sini tidak boleh
  /// mengganggu alur tracking utama, jadi errornya didiamkan saja.
  Future<void> _resolveLocationName(
    Position position, {
    required bool isStart,
  }) async {
    try {
      final result = await sl<ReverseGeocodeUseCase>().call(
        ReverseGeocodeParams(lat: position.latitude, lng: position.longitude),
      );
      result.fold(
        (failure) => null,
        (name) {
          if (!mounted) return;
          setState(() {
            if (isStart) {
              _startLocationName = name;
            } else {
              _endLocationName = name;
            }
          });
        },
      );
    } catch (_) {
      // Diamkan - nama lokasi bersifat kosmetik.
    }
  }

  /// Ambil posisi GPS terkini lalu arahkan (pusatkan) kamera peta ke sana -
  /// dipakai tombol "Lokasi Saya". Sengaja tidak memakai
  /// MapController.currentLocation() bawaan plugin: di Android ia
  /// mengecek ulang permission lewat Platform.isAndroid (bisa throw kalau
  /// ditolak), dan hasil center/zoom-nya tidak konsisten antar platform -
  /// lebih andal ambil posisi sendiri lewat Geolocator (sudah dipakai di
  /// alur lain) lalu pindahkan kamera secara eksplisit.
  Future<void> _goToCurrentLocation() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _lastPosition = pos;
      await _mapController.moveTo(
        GeoPoint(latitude: pos.latitude, longitude: pos.longitude),
        animate: true,
      );
      await _mapController.setZoom(zoomLevel: 17);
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
  Future<void> _showRoute() async {
    if (_routePoints.length < 2) {
      if (mounted) {
        CommonUtils.showSnackbar(
          context: context,
          content: 'Belum ada rute untuk ditampilkan.',
          bgColor: Colors.orange,
        );
      }
      return;
    }

    await _mapController.clearAllRoads();
    await _mapController.drawRoadManually(
      _routePoints,
      const RoadOption(
        roadColor: kPrimaryColor,
        roadWidth: 6,
        zoomInto: true,
      ),
    );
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
            _refreshUnreadNotificationCount();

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
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              HeaderWidget(
                unreadNotificationCount: _unreadNotificationCount,
                onNotificationTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const NotificationScreen(),
                    ),
                  );
                  // Bisa jadi ada notifikasi yang ditandai terbaca selama
                  // di halaman Notifikasi - sinkronkan ulang badge-nya.
                  _refreshUnreadNotificationCount();
                },
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Container(
                    // Sebelumnya cuma ClipRRect tanpa border eksplisit, jadi
                    // sudut membulat map nyaris tidak terlihat batasnya di
                    // atas background terang/gelap. Border eksplisit di sini,
                    // radius ClipRRect di dalam sengaja sedikit lebih kecil
                    // (16 - lebar border) supaya konten peta pas berhenti
                    // tepat di tepi dalam garis border, bukan menumpuk di
                    // atasnya.
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ThemeCubit.isDarkActive
                            ? Colors.white24
                            : Colors.grey.shade300,
                        width: 1.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14.5),
                      child: Stack(
                        children: [
                          OSMFlutter(
                            controller: _mapController,
                            osmOption: OSMOption(
                              userTrackingOption: const UserTrackingOption(
                                enableTracking: true,
                                unFollowUser: false,
                              ),
                              zoomOption: const ZoomOption(
                                initZoom: 17,
                                minZoomLevel: 8,
                              ),
                              userLocationMarker: UserLocationMaker(
                                personMarker: const MarkerIcon(
                                  icon: Icon(
                                    Icons.location_history,
                                    color: kSecondaryColor,
                                    size: 80,
                                  ),
                                ),
                                directionArrowMarker: const MarkerIcon(
                                  icon: Icon(
                                    Icons.location_history,
                                    color: kSecondaryColor,
                                    size: 80,
                                  ),
                                ),
                              ),
                              roadConfiguration: const RoadOption(
                                roadColor: Colors.blueAccent,
                              ),
                            ),
                            onMapIsReady: (isReady) {
                              if (isReady && mounted) {
                                setState(() {
                                  _isMapReady = true;
                                });
                              }
                            },
                          ),
                          // Selama lokasi awal belum didapat, peta (platform
                          // view di web) belum benar-benar terbentuk sehingga
                          // area ini tetap abu-abu polos tanpa keterangan apa
                          // pun kalau tidak diberi indikator eksplisit di sini.
                          // Ditumpuk SETELAH OSMFlutter (bukan sebelum) supaya
                          // benar-benar tergambar di atas, bukan tertutup.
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
                                                fontSize: 12, color: textColor),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'Pastikan izin lokasi sudah diaktifkan',
                                            style: styleTextGrey(fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ),
                          // Di web, peta dirender lewat <iframe> (platform
                          // view) yang selalu "menang" menerima tap di browser
                          // - tombol Flutter yang digambar di atasnya lewat
                          // Stack/Positioned tidak akan pernah bisa disentuh
                          // walau tampil visual di atas. Jadi tombol overlay
                          // di sini HANYA dipasang di platform native (mobile);
                          // versi web-nya dipindah ke row terpisah di bawah
                          // peta (lihat kIsWeb check setelah map).
                          if (!kIsWeb) ...[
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
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Versi web dari tombol "lokasi saya" & "Lihat Rute" - taruh
              // di luar area peta sama sekali (bukan menumpuk di atasnya)
              // supaya benar-benar bisa disentuh.
              if (kIsWeb)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _goToCurrentLocation,
                          icon: const Icon(Icons.location_on_outlined,
                              size: 18, color: kSecondaryColor),
                          label: const Text('Lokasi Saya'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kSecondaryColor,
                            side: const BorderSide(color: kSecondaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _showRoute,
                          icon: const Icon(Icons.alt_route,
                              size: 18, color: kPrimaryColor),
                          label: const Text('Lihat Rute'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kPrimaryColor,
                            side: const BorderSide(color: kPrimaryColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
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
