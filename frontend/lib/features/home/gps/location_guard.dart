import 'dart:math' as math;

import 'package:geolocator/geolocator.dart';

enum LocationVerdict {
  genuine,

  /// Ditandai sistem operasi sebagai lokasi tiruan (aplikasi GPS palsu).
  fake,

  /// Loncatan yang tidak mungkin dilakukan kendaraan; tunggu titik berikutnya.
  jump,

  /// Loncatan tadi ternyata menetap. Perjalanan berlanjut dari titik ini,
  /// tanpa menghitung jarak loncatannya.
  relocated,
}

/// Menyaring titik GPS sebelum dihitung sebagai perjalanan.
///
/// Dua hal diperiksa: tanda lokasi tiruan dari Android/iOS, lalu apakah
/// perpindahannya mungkin dilakukan kendaraan. Yang kedua juga menangkap
/// pemalsuan yang menyembunyikan tandanya, dan loncatan GPS biasa.
class LocationGuard {
  /// Lebih cepat dari ini (252 km/jam) bukan mobil atau motor.
  static const maxSpeed = 70.0;

  /// Pergeseran di bawah ini, di luar ketidakpastian GPS, belum disebut
  /// loncatan.
  static const _slackMeters = 100.0;

  /// Sekian titik yang saling cocok membuktikan loncatan yang menetap.
  static const _settledAfter = 3;

  Position? _anchor;
  final List<Position> _elsewhere = [];

  /// Mulai perjalanan baru dari [anchor], bila tempatnya sudah diketahui.
  void reset([Position? anchor]) {
    _anchor = anchor;
    _elsewhere.clear();
  }

  LocationVerdict check(Position position) {
    if (position.isMocked) return LocationVerdict.fake;
    final anchor = _anchor;
    if (anchor == null || _reachable(anchor, position)) {
      _anchor = position;
      _elsewhere.clear();
      return LocationVerdict.genuine;
    }
    if (_elsewhere.isNotEmpty && !_reachable(_elsewhere.last, position)) {
      _elsewhere.clear();
    }
    _elsewhere.add(position);
    if (_elsewhere.length < _settledAfter) return LocationVerdict.jump;
    _anchor = position;
    _elsewhere.clear();
    return LocationVerdict.relocated;
  }

  static bool _reachable(Position from, Position to) {
    final meters = Geolocator.distanceBetween(
      from.latitude,
      from.longitude,
      to.latitude,
      to.longitude,
    );
    final seconds = math.max(
      1.0,
      to.timestamp.difference(from.timestamp).inMilliseconds / 1000,
    );
    return meters <=
        _slackMeters + from.accuracy + to.accuracy + maxSpeed * seconds;
  }
}
