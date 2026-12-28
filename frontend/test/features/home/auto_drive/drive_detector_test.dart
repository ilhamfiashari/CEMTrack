import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/auto_drive/drive_detector.dart';

final _start = DateTime(2026, 12, 29, 7);
const _metersPerDegree = 111195.0;

/// Titik-titik yang melaju lurus ke utara dengan [kmh], satu tiap [every].
class _Ride {
  DateTime now = _start;
  double lat = -5.36;

  DriveSample step(
    double kmh, {
    int every = 2,
    double accuracy = 6,
    bool reportsSpeed = true,
  }) {
    now = now.add(Duration(seconds: every));
    lat += kmh / 3.6 * every / _metersPerDegree;
    return DriveSample(
      time: now,
      lat: lat,
      lng: 105.31,
      speed: reportsSpeed ? kmh / 3.6 : 0,
      accuracy: accuracy,
    );
  }
}

/// Detik sampai perjalanan dikenali, atau null bila tidak dalam [seconds].
int? _detectedAfter(
  DriveDetector detector,
  _Ride ride,
  double kmh, {
  int seconds = 60,
  int every = 2,
  double accuracy = 6,
  bool reportsSpeed = true,
}) {
  final from = ride.now;
  while (ride.now.difference(from).inSeconds < seconds) {
    final seed = detector.add(
      ride.step(
        kmh,
        every: every,
        accuracy: accuracy,
        reportsSpeed: reportsSpeed,
      ),
    );
    if (seed != null) return ride.now.difference(from).inSeconds;
  }
  return null;
}

void main() {
  group('awal perjalanan', () {
    test('mobil atau motor dikenali dalam belasan detik', () {
      for (final kmh in [25.0, 40.0, 90.0]) {
        final after = _detectedAfter(DriveDetector(), _Ride(), kmh);
        expect(after, isNotNull, reason: '$kmh km/jam');
        expect(after, lessThanOrEqualTo(14), reason: '$kmh km/jam');
      }
    });

    test('titik awalnya ikut dikembalikan supaya jaraknya tidak hilang', () {
      final detector = DriveDetector();
      final ride = _Ride();
      List<DriveSample>? seed;
      while (seed == null) {
        seed = detector.add(ride.step(36));
      }
      expect(seed.length, greaterThanOrEqualTo(3));
      expect(seed.first.metersTo(seed.last), closeTo(80, 5));
    });

    test('jalan kaki, lari, dan diam tidak memulai pengukuran', () {
      for (final kmh in [0.0, 5.0, 14.0]) {
        expect(
          _detectedAfter(DriveDetector(), _Ride(), kmh, seconds: 600),
          isNull,
          reason: '$kmh km/jam',
        );
      }
    });

    test('kecepatan dihitung dari perpindahan bila GPS tidak mengirimnya', () {
      expect(
        _detectedAfter(
          DriveDetector(),
          _Ride(),
          45,
          every: 10,
          accuracy: 20,
          reportsSpeed: false,
        ),
        isNotNull,
      );
    });

    test('satu loncatan GPS dan titik yang tidak akurat diabaikan', () {
      final detector = DriveDetector();
      final ride = _Ride();
      detector.add(ride.step(0));
      expect(detector.add(ride.step(900, reportsSpeed: false)), isNull);
      expect(_detectedAfter(detector, ride, 0), isNull);
      expect(_detectedAfter(detector, ride, 60, accuracy: 200), isNull);
    });

    test('sensor gerak mempercepat, juga di jalan yang pelan', () {
      final ride = _Ride();
      final detector = DriveDetector()
        ..onActivity(DriveActivity.vehicle, ride.now);
      expect(_detectedAfter(detector, ride, 15), lessThanOrEqualTo(10));
    });

    test('sepeda yang dikenali sensor tidak diukur', () {
      final ride = _Ride();
      final detector = DriveDetector()
        ..onActivity(DriveActivity.bicycle, ride.now);
      expect(_detectedAfter(detector, ride, 24, seconds: 120), isNull);
    });

    test('setelah dihentikan sendiri, menunggu kendaraan berhenti dulu', () {
      final ride = _Ride();
      final detector = DriveDetector()..pause(ride.now);
      expect(_detectedAfter(detector, ride, 50, seconds: 120), isNull);
      expect(_detectedAfter(detector, ride, 0, seconds: 100), isNull);
      expect(_detectedAfter(detector, ride, 50), isNotNull);
    });
  });

  group('akhir perjalanan', () {
    test('lampu merah dan macet tidak mengakhirinya', () {
      final end = TripEndDetector(_start);
      expect(end.isOver(_start.add(const Duration(minutes: 4))), isFalse);
      end.onDriving(_start.add(const Duration(minutes: 4)));
      expect(end.isOver(_start.add(const Duration(minutes: 8))), isFalse);
    });

    test('parkir mengakhirinya, dan waktunya saat terakhir melaju', () {
      final parkedAt = _start.add(const Duration(minutes: 20));
      final end = TripEndDetector(_start)..onDriving(parkedAt);
      expect(end.isOver(parkedAt.add(const Duration(minutes: 5))), isTrue);
      expect(end.lastDriving, parkedAt);
    });

    test('turun lalu berjalan mengakhirinya lebih cepat', () {
      final end = TripEndDetector(_start)
        ..onActivity(DriveActivity.walking, _start);
      expect(end.isOver(_start.add(const Duration(seconds: 60))), isFalse);
      expect(end.isOver(_start.add(const Duration(seconds: 80))), isTrue);
    });

    test('satu titik GPS yang terlambat tidak membatalkan tanda itu', () {
      final late = _start.add(const Duration(seconds: 4));
      final end = TripEndDetector(_start)
        ..onActivity(DriveActivity.walking, _start)
        ..onDriving(late);
      expect(end.isOver(late.add(const Duration(seconds: 80))), isTrue);
    });

    test('melaju lagi membatalkan tanda turun dari kendaraan', () {
      final end = TripEndDetector(_start)
        ..onActivity(DriveActivity.vehicleEnd, _start);
      final again = _start.add(const Duration(seconds: 50));
      end.onDriving(again);
      expect(end.isOver(again.add(const Duration(minutes: 3))), isFalse);
    });
  });

  group('lokasi kasar di latar belakang', () {
    test('perpindahan yang jelas menyalakan GPS, bukan pengukuran', () {
      final detector = DriveDetector();
      final ride = _Ride();
      var suspicious = false;
      for (var i = 0; i < 6; i++) {
        expect(detector.add(ride.step(35, every: 20, accuracy: 100)), isNull);
        suspicious |= detector.isSuspicious;
      }
      expect(suspicious, isTrue);
    });

    test('diam, berjalan kaki, atau lokasi yang meleset tidak', () {
      for (final kmh in [0.0, 5.0]) {
        final detector = DriveDetector();
        final ride = _Ride();
        for (var i = 0; i < 30; i++) {
          detector.add(ride.step(kmh, every: 20, accuracy: 100));
          expect(detector.isSuspicious, isFalse, reason: '$kmh km/jam');
        }
      }
      // Pindah menara seluler: jauh, tetapi masih di dalam ketidakpastiannya.
      final detector = DriveDetector();
      final ride = _Ride();
      detector
        ..add(ride.step(0, accuracy: 900))
        ..add(ride.step(200, every: 20, accuracy: 900));
      expect(detector.isSuspicious, isFalse);
    });

    test('tidak menyalakan GPS setelah pengguna menghentikan sendiri', () {
      final ride = _Ride();
      final detector = DriveDetector()..pause(ride.now);
      for (var i = 0; i < 6; i++) {
        detector.add(ride.step(35, every: 20, accuracy: 100));
        expect(detector.isSuspicious, isFalse);
      }
    });
  });
}
