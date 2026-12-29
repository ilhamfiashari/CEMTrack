import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_emission_tracker/features/home/gps/location_guard.dart';

void main() {
  final start = DateTime(2026, 12, 29, 8);

  /// [north] meter di utara titik awal, [seconds] detik setelah mulai.
  Position at(
    double north,
    double seconds, {
    bool mocked = false,
    double accuracy = 8,
  }) => Position(
    latitude: -5.3599 + north / 111195,
    longitude: 105.3129,
    timestamp: start.add(Duration(milliseconds: (seconds * 1000).round())),
    accuracy: accuracy,
    speed: 0,
    altitude: 0,
    altitudeAccuracy: 0,
    heading: 0,
    headingAccuracy: 0,
    speedAccuracy: 0,
    isMocked: mocked,
  );

  late LocationGuard guard;
  setUp(() => guard = LocationGuard());

  test('perjalanan biasa diterima seluruhnya, juga di tol', () {
    for (var i = 0; i < 60; i++) {
      // 35 m/s = 126 km/jam.
      expect(guard.check(at(i * 35, i.toDouble())), LocationVerdict.genuine);
    }
  });

  test('lokasi tiruan ditolak dan tidak menjadi acuan', () {
    guard.reset(at(0, 0));
    expect(guard.check(at(50000, 1, mocked: true)), LocationVerdict.fake);
    expect(guard.check(at(20, 2)), LocationVerdict.genuine);
  });

  test('satu loncatan dilewati, lalu perjalanan berlanjut', () {
    guard.reset(at(0, 0));
    expect(guard.check(at(8000, 1)), LocationVerdict.jump);
    expect(guard.check(at(30, 2)), LocationVerdict.genuine);
  });

  test('loncatan yang menetap menjadi titik lanjut, bukan jarak', () {
    guard.reset(at(0, 0));
    expect(guard.check(at(8000, 1)), LocationVerdict.jump);
    expect(guard.check(at(8015, 2)), LocationVerdict.jump);
    expect(guard.check(at(8030, 3)), LocationVerdict.relocated);
    expect(guard.check(at(8045, 4)), LocationVerdict.genuine);
  });

  test('loncatan yang berpindah-pindah tidak pernah diterima', () {
    guard.reset(at(0, 0));
    for (var i = 1; i < 12; i++) {
      expect(
        guard.check(at(i.isEven ? 90000 : 40000, i.toDouble())),
        LocationVerdict.jump,
      );
    }
  });

  test('sinyal hilang di terowongan bukan loncatan', () {
    guard.reset(at(0, 0));
    expect(guard.check(at(3000, 120)), LocationVerdict.genuine);
  });

  test('titik awal yang kasar tidak dianggap loncatan', () {
    guard.reset(at(0, 0, accuracy: 1500));
    expect(guard.check(at(1400, 1)), LocationVerdict.genuine);
  });
}
