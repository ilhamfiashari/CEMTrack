import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart' show LatLng;

import '../../../../../imports.dart';

/// Arah hadap kendaraan, dalam derajat searah jarum jam dari utara.
///
/// Heading dari GPS hanya bermakna saat bergerak, dan banyak browser tidak
/// mengirimnya sama sekali. Selain saat itu arahnya dihitung dari perpindahan,
/// dan selama perpindahan masih di dalam ketidakpastian GPS arah terakhir
/// dipertahankan supaya mobil yang diam tidak berputar-putar.
class VehicleHeading {
  static const _minSpeed = 1.5; // m/s
  static const _minTravel = 8.0; // meter

  double _degrees = 0;
  LatLng? _anchor;

  double update(Position position) {
    final point = LatLng(position.latitude, position.longitude);
    final anchor = _anchor ??= point;

    // 0 juga dipakai sebagai "tidak diketahui", jadi tidak dipercaya.
    if (position.speed >= _minSpeed &&
        position.heading > 0 &&
        position.heading <= 360) {
      _anchor = point;
      return _degrees = position.heading;
    }

    final travelled = Geolocator.distanceBetween(
      anchor.latitude,
      anchor.longitude,
      point.latitude,
      point.longitude,
    );
    if (travelled >= math.max(_minTravel, position.accuracy)) {
      final bearing = Geolocator.bearingBetween(
        anchor.latitude,
        anchor.longitude,
        point.latitude,
        point.longitude,
      );
      _anchor = point;
      _degrees = (bearing + 360) % 360;
    }
    return _degrees;
  }
}

/// Penanda kendaraan, berpusat tepat di titik GPS.
Marker vehicleMarker(Position position, {required double heading}) => Marker(
  point: LatLng(position.latitude, position.longitude),
  width: 48,
  height: 48,
  child: VehicleIcon(heading: heading),
);

/// Lingkaran ketidakpastian GPS, seukuran aslinya di peta.
///
/// Di atas [_maxAccuracy] (lokasi dari jaringan, bukan satelit) lingkarannya
/// menutupi seluruh peta, jadi tidak digambar.
List<CircleMarker> accuracyCircles(Position position) => [
  if (position.accuracy > 0 && position.accuracy <= _maxAccuracy)
    CircleMarker(
      point: LatLng(position.latitude, position.longitude),
      radius: position.accuracy,
      useRadiusInMeter: true,
      color: kPrimaryColor.withValues(alpha: .12),
      borderColor: kPrimaryColor.withValues(alpha: .35),
      borderStrokeWidth: 1,
    ),
];

const _maxAccuracy = 500.0;

/// Mobil tampak atas yang menghadap [heading].
class VehicleIcon extends StatelessWidget {
  const VehicleIcon({super.key, required this.heading});

  final double heading;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: heading * math.pi / 180,
      child: const CustomPaint(
        size: Size.square(48),
        painter: _TopDownCarPainter(),
      ),
    );
  }
}

class _TopDownCarPainter extends CustomPainter {
  const _TopDownCarPainter();

  static const _glass = Color(0xFF12251B);

  @override
  void paint(Canvas canvas, Size size) {
    // Digambar pada kanvas 48x48 dengan hidung mobil ke utara.
    canvas.scale(size.width / 48, size.height / 48);

    final body = Path()
      ..moveTo(24, 4)
      ..cubicTo(31, 4, 34, 7, 34.5, 13)
      ..lineTo(35, 36)
      ..cubicTo(35, 42, 32, 44, 24, 44)
      ..cubicTo(16, 44, 13, 42, 13, 36)
      ..lineTo(13.5, 13)
      ..cubicTo(14, 7, 17, 4, 24, 4)
      ..close();

    final mirrors = Path()
      ..addRRect(RRect.fromLTRBR(9.5, 17, 14, 20.5, const Radius.circular(1.6)))
      ..addRRect(
        RRect.fromLTRBR(34, 17, 38.5, 20.5, const Radius.circular(1.6)),
      );

    final white = Paint()..color = Colors.white;
    final rim = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4;

    // Bayangan, lalu tepi putih supaya terbaca di atas ubin peta apa pun.
    canvas.drawPath(
      body.shift(const Offset(0, 2)),
      Paint()
        ..color = Colors.black.withValues(alpha: .32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(body, rim);
    canvas.drawPath(mirrors, rim..strokeWidth = 2);

    final paintBody = Paint()..color = kPrimaryColor;
    canvas.drawPath(mirrors, paintBody);
    canvas.drawPath(body, paintBody);

    // Kaca depan, atap, kaca belakang.
    final glass = Paint()..color = _glass;
    canvas.drawPath(
      Path()
        ..moveTo(17, 17)
        ..quadraticBezierTo(24, 13.5, 31, 17)
        ..lineTo(29.5, 22)
        ..quadraticBezierTo(24, 20.5, 18.5, 22)
        ..close(),
      glass,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(18, 23, 30, 33, const Radius.circular(3)),
      Paint()..color = Colors.white.withValues(alpha: .16),
    );
    canvas.drawPath(
      Path()
        ..moveTo(18.5, 34)
        ..quadraticBezierTo(24, 35.2, 29.5, 34)
        ..lineTo(31, 38)
        ..quadraticBezierTo(24, 40.2, 17, 38)
        ..close(),
      glass,
    );

    // Lampu depan menandai arah pada ukuran kecil.
    for (final x in const [16.0, 28.0]) {
      canvas.drawRRect(
        RRect.fromLTRBR(x, 7.5, x + 4, 9.8, const Radius.circular(1.2)),
        white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TopDownCarPainter oldDelegate) => false;
}
