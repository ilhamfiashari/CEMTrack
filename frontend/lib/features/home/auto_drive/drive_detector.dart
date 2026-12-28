import 'dart:math' as math;

/// Satu titik GPS, sejauh yang dibutuhkan untuk mengenali perjalanan.
class DriveSample {
  const DriveSample({
    required this.time,
    required this.lat,
    required this.lng,
    this.speed = 0,
    this.accuracy = 0,
  });

  final DateTime time;
  final double lat;
  final double lng;

  /// Meter per detik; 0 bila perangkat tidak mengirimnya.
  final double speed;

  /// Jari-jari ketidakpastian, dalam meter.
  final double accuracy;

  double metersTo(DriveSample other) {
    const earth = 6371000.0;
    double rad(double degrees) => degrees * math.pi / 180;
    final dLat = rad(other.lat - lat);
    final dLng = rad(other.lng - lng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) *
            math.cos(rad(other.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return earth * 2 * math.asin(math.min(1, math.sqrt(a)));
  }
}

/// Kabar dari sensor gerak perangkat.
enum DriveActivity { vehicle, vehicleEnd, bicycle, walking }

/// Mengenali awal perjalanan dengan mobil atau motor dari kecepatan GPS,
/// dibantu sensor gerak bila ada.
///
/// Satu titik yang meloncat tidak boleh memulai pengukuran: kecepatannya harus
/// bertahan di beberapa titik. Sensor gerak menurunkan ambangnya, karena ia
/// sudah membedakan kendaraan dari lari dan sepeda.
class DriveDetector {
  /// Tanpa sensor gerak, di atas kecepatan lari dan kebanyakan sepeda.
  static const drivingSpeed = 5.6; // 20 km/jam
  static const drivingSpeedKnown = 3.4; // 12 km/jam

  /// Lama kecepatan itu harus bertahan.
  static const _hold = Duration(seconds: 8);
  static const _holdKnown = Duration(seconds: 4);
  static const _minMeters = 45.0;

  static const _maxAccuracy = 50.0;

  /// Lokasi hemat baterai sering hanya seteliti ratusan meter. Ia tidak cukup
  /// untuk memulai pengukuran, tetapi perpindahan sejauh dan secepat ini
  /// cukup untuk menyalakan GPS.
  static const _coarseMeters = 150.0;
  static const _coarseSpeed = 2.5;
  static const _anchorLife = Duration(seconds: 60);
  static const _maxGap = Duration(seconds: 45);

  /// Lebih cepat dari ini adalah loncatan GPS.
  static const _maxSpeed = 70.0;

  static const _activityLife = Duration(minutes: 3);
  static const _bicycleLife = Duration(minutes: 5);
  static const _still = Duration(seconds: 90);
  static const _longestPause = Duration(minutes: 10);

  final List<DriveSample> _run = [];
  DriveSample? _last;
  DateTime? _vehicleAt;
  DateTime? _bicycleAt;

  /// Diisi setelah pengguna menghentikan sendiri pengukurannya.
  DateTime? _pausedAt;
  DateTime? _stillSince;

  /// Titik kasar yang menjadi pembanding, dan apakah perangkat sudah jelas
  /// berpindah darinya.
  DriveSample? _anchor;
  bool _moved = false;

  /// Perlu dipastikan dengan GPS yang rapat dan akurat.
  bool get isSuspicious => _run.isNotEmpty || _moved;

  void reset() {
    _run.clear();
    _last = null;
    _anchor = null;
    _moved = false;
    _vehicleAt = null;
    _pausedAt = null;
    _stillSince = null;
  }

  /// Pengukuran dihentikan pengguna: jangan langsung mulai lagi selama
  /// kendaraannya masih melaju. Siaga lagi setelah ia sempat berhenti.
  void pause(DateTime now) {
    reset();
    _pausedAt = now;
  }

  void onActivity(DriveActivity activity, DateTime now) {
    switch (activity) {
      case DriveActivity.vehicle:
        _vehicleAt = now;
        _bicycleAt = null;
      case DriveActivity.bicycle:
        _bicycleAt = now;
        _vehicleAt = null;
        _run.clear();
      case DriveActivity.vehicleEnd:
      case DriveActivity.walking:
        _vehicleAt = null;
        _run.clear();
    }
  }

  bool _recent(DateTime? at, Duration life, DateTime now) =>
      at != null && now.difference(at) <= life;

  /// Titik-titik awal perjalanan begitu ia pasti, selain itu null.
  List<DriveSample>? add(DriveSample sample) {
    _moved = _movedCoarsely(sample);
    if (sample.accuracy > _maxAccuracy) return null;
    final last = _last;
    if (last != null && !sample.time.isAfter(last.time)) return null;
    _last = sample;

    final speed = _speedOf(sample, last);
    if (_paused(sample.time, speed)) return null;
    if (_recent(_bicycleAt, _bicycleLife, sample.time)) return null;
    if (speed > _maxSpeed) {
      _run.clear();
      return null;
    }

    final known = _recent(_vehicleAt, _activityLife, sample.time);
    if (speed < (known ? drivingSpeedKnown : drivingSpeed)) {
      _run.clear();
      return null;
    }
    if (_run.isNotEmpty && sample.time.difference(_run.last.time) > _maxGap) {
      _run.clear();
    }
    _run.add(sample);

    final lasted = sample.time.difference(_run.first.time);
    var meters = 0.0;
    for (var i = 1; i < _run.length; i++) {
      meters += _run[i - 1].metersTo(_run[i]);
    }
    if (_run.length < 3 ||
        lasted < (known ? _holdKnown : _hold) ||
        meters < (known ? _minMeters / 2 : _minMeters)) {
      return null;
    }
    final seed = List.of(_run);
    _run.clear();
    return seed;
  }

  bool _movedCoarsely(DriveSample sample) {
    final anchor = _anchor;
    if (anchor == null) {
      _anchor = sample;
      return false;
    }
    final seconds = sample.time.difference(anchor.time).inMilliseconds / 1000;
    if (seconds <= 0) return false;
    final meters = anchor.metersTo(sample);
    final moved =
        meters > math.max(_coarseMeters, anchor.accuracy + sample.accuracy) &&
        meters / seconds >= _coarseSpeed;
    if (moved || seconds >= _anchorLife.inSeconds) _anchor = sample;
    return moved &&
        _pausedAt == null &&
        !_recent(_bicycleAt, _bicycleLife, sample.time);
  }

  double _speedOf(DriveSample sample, DriveSample? last) {
    if (sample.speed > 0) return sample.speed;
    if (last == null) return 0;
    final seconds = sample.time.difference(last.time).inMilliseconds / 1000;
    if (seconds <= 0 || seconds > _maxGap.inSeconds) return 0;
    final meters = last.metersTo(sample);
    // Pergeseran di dalam ketidakpastian GPS bukan gerakan.
    return meters <= math.max(last.accuracy, sample.accuracy)
        ? 0
        : meters / seconds;
  }

  bool _paused(DateTime now, double speed) {
    final pausedAt = _pausedAt;
    if (pausedAt == null) return false;
    if (speed >= 1.4) {
      _stillSince = null;
    } else {
      _stillSince ??= now;
    }
    final still = _stillSince;
    if ((still != null && now.difference(still) >= _still) ||
        now.difference(pausedAt) >= _longestPause) {
      _pausedAt = null;
      _stillSince = null;
      return false;
    }
    return true;
  }
}

/// Mengenali akhir perjalanan yang dimulai otomatis.
///
/// Lampu merah dan macet tidak mengakhirinya; parkir mengakhirinya, lebih cepat
/// bila sensor gerak melihat pengguna turun dan berjalan.
class TripEndDetector {
  TripEndDetector(DateTime startedAt) : _lastDriving = startedAt;

  static const movingSpeed = 3.0; // sekitar 11 km/jam
  static const parked = Duration(minutes: 5);
  static const leftVehicle = Duration(minutes: 2);
  static const walkedAway = Duration(seconds: 75);

  DateTime _lastDriving;
  static const _overruled = Duration(seconds: 30);

  DriveActivity? _since;
  DateTime? _sinceAt;

  /// Kapan kendaraan terakhir benar-benar melaju.
  DateTime get lastDriving => _lastDriving;

  void onDriving(DateTime now) {
    _lastDriving = now;
    // Titik GPS yang terlambat datang sesudah pengguna turun tidak membantah
    // sensor gerak; terus melaju membantahnya.
    final at = _sinceAt;
    if (at != null && now.difference(at) >= _overruled) _since = null;
  }

  void onActivity(DriveActivity activity, DateTime now) {
    _since = activity == DriveActivity.vehicle ? null : activity;
    _sinceAt = now;
  }

  bool isOver(DateTime now) {
    final quiet = now.difference(_lastDriving);
    return quiet >=
        switch (_since) {
          DriveActivity.walking => walkedAway,
          DriveActivity.vehicleEnd => leftVehicle,
          _ => parked,
        };
  }
}
