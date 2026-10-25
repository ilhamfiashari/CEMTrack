import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/network_conts.dart';
import 'maintenance_status.dart';

/// Sumber kebenaran SINKRON status maintenance untuk penjaga rute dan layar.
///
/// Diisi dari dua arah: [refresh] (GET /maintenance/status saat aplikasi
/// dibuka dan selama layar maintenance tampil) dan [reportBlocked] (DioClient
/// menerima 503 `maintenance: true` dari endpoint apa pun). Saat aktif, status
/// dipoll tiap [pollInterval] sehingga aplikasi kembali normal sendiri begitu
/// maintenance berakhir - baik dimatikan admin maupun waktunya habis.
///
/// CATATAN KEAMANAN: ini hanya cermin tampilan. Blokir sebenarnya ditegakkan
/// server (EnforceMaintenance + AuthController::completeLogin); mengubah nilai
/// ini di perangkat tidak memberi akses apa pun.
class MaintenanceController extends ChangeNotifier {
  MaintenanceController({Dio? dio, this.pollInterval = const Duration(seconds: 15)})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: NetworkConsts.baseUrl,
              connectTimeout: const Duration(seconds: 6),
              receiveTimeout: const Duration(seconds: 6),
              headers: {'Accept': 'application/json'},
            ));

  final Dio _dio;
  final Duration pollInterval;

  MaintenanceStatus _status = const MaintenanceStatus.inactive();
  Duration _clockOffset = Duration.zero;
  DateTime? _lastCheckedAt;
  bool _reachable = true;
  bool _isRefreshing = false;
  Timer? _pollTimer;
  Timer? _endTimer;
  bool _disposed = false;

  MaintenanceStatus get status => _status;
  bool get isActive => _status.active;
  bool get isReachable => _reachable;
  bool get isRefreshing => _isRefreshing;
  DateTime? get lastCheckedAt => _lastCheckedAt;

  /// Waktu sekarang menurut server (jam perangkat dikoreksi selisihnya).
  DateTime get now => DateTime.now().add(_clockOffset);

  Future<void> refresh() async {
    if (_isRefreshing || _disposed) return;
    _isRefreshing = true;
    notifyListeners();
    try {
      final response = await _dio.get<dynamic>('/maintenance/status');
      final data = response.data;
      if (data is Map) {
        _apply(MaintenanceStatus.fromJson(data));
        _reachable = true;
      }
    } catch (_) {
      // Jaringan/server tidak terjangkau: status terakhir dipertahankan
      // (jangan membuka halaman terkunci hanya karena satu poll gagal).
      _reachable = false;
    } finally {
      _isRefreshing = false;
      _lastCheckedAt = DateTime.now();
      if (!_disposed) notifyListeners();
    }
  }

  /// Dipanggil DioClient saat sebuah request dijawab 503 `maintenance: true`.
  void reportBlocked(Map<dynamic, dynamic> body) {
    final raw = body['maintenance_status'];
    _apply(
      raw is Map
          ? MaintenanceStatus.fromJson(raw)
          : const MaintenanceStatus(active: true),
    );
    _reachable = true;
    if (!_disposed) notifyListeners();
  }

  void _apply(MaintenanceStatus next) {
    final server = next.serverTime;
    if (server != null) _clockOffset = server.difference(DateTime.now());
    _status = next;
    _syncTimers();
  }

  void _syncTimers() {
    _endTimer?.cancel();
    _endTimer = null;

    if (!_status.active) {
      _pollTimer?.cancel();
      _pollTimer = null;
      return;
    }

    _pollTimer ??= Timer.periodic(pollInterval, (_) => refresh());

    // Begitu waktu selesai lewat, tanya server saat itu juga (tanpa menunggu
    // tick poll berikutnya) supaya pengguna tidak menatap hitung mundur 0.
    final left = _status.remaining(now);
    if (left != null) {
      _endTimer = Timer(left + const Duration(seconds: 1), refresh);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _pollTimer?.cancel();
    _endTimer?.cancel();
    super.dispose();
  }
}
