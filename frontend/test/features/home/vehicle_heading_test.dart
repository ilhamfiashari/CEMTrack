import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/vehicle_marker.dart';

Position _at(
  double lat,
  double lng, {
  double heading = 0,
  double speed = 0,
  double accuracy = 5,
}) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: DateTime(2026),
  accuracy: accuracy,
  altitude: 0,
  altitudeAccuracy: 0,
  heading: heading,
  headingAccuracy: 0,
  speed: speed,
  speedAccuracy: 0,
);

void main() {
  test('memakai heading GPS selagi bergerak', () {
    expect(VehicleHeading().update(_at(0, 0, heading: 135, speed: 8)), 135);
  });

  test('tanpa heading, arah dihitung dari perpindahan', () {
    final heading = VehicleHeading()..update(_at(0, 0));
    expect(heading.update(_at(0, .0002)), closeTo(90, .5)); // ke timur
    expect(heading.update(_at(0, 0)), closeTo(270, .5)); // ke barat
  });

  test('getaran GPS saat diam tidak memutar mobil', () {
    final heading = VehicleHeading()..update(_at(0, 0, heading: 45, speed: 8));
    expect(heading.update(_at(.00003, 0)), 45);
    expect(heading.update(_at(-.00003, 0, accuracy: 30)), 45);
  });

  test('lingkaran akurasi tidak digambar untuk lokasi yang terlalu kasar', () {
    expect(accuracyCircles(_at(0, 0, accuracy: 12)).single.radius, 12);
    expect(accuracyCircles(_at(0, 0, accuracy: 3000)), isEmpty);
    expect(accuracyCircles(_at(0, 0, accuracy: 0)), isEmpty);
  });
}
