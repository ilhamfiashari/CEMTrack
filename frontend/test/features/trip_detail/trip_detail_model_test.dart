import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/models/trip_detail_model.dart';

/// Tes parsing response GET /chem-track/{id} (popup "Rute Perjalanan").
///
/// Fokusnya pada hal-hal yang pernah/berpotensi bikin popup crash di
/// runtime: tipe angka yang tidak konsisten dari backend, field yang belum
/// ada di trip lama, dan konversi model -> entity.
void main() {
  Map<String, dynamic> baseJson() => {
        'id': 12,
        'start_location_name': 'Institut Teknologi Sumatera',
        'end_location_name': 'Pasar Bambu Kuning',
        'start_time': '2026-08-20T16:13:00+07:00',
        'end_time': '2026-08-20T16:34:00+07:00',
        'start_lat': -5.3599,
        'start_lng': 105.3129,
        'end_lat': -5.3971,
        'end_lng': 105.2668,
        'distance_km': 9.05,
        'duration_minutes': 21,
        'avg_speed_kmh': 26.0,
        'max_speed_kmh': 38.0,
        'route_points': [
          {'lat': -5.3599, 'lng': 105.3129},
          {'lat': -5.3700, 'lng': 105.2900},
          {'lat': -5.3971, 'lng': 105.2668},
        ],
      };

  group('TripDetailModel.fromJson', () {
    test('memetakan seluruh field dari payload lengkap', () {
      final model = TripDetailModel.fromJson(baseJson());

      expect(model.id, 12);
      expect(model.startLocationName, 'Institut Teknologi Sumatera');
      expect(model.endLocationName, 'Pasar Bambu Kuning');
      expect(model.distanceKm, 9.05);
      expect(model.durationMinutes, 21);
      expect(model.avgSpeedKmh, 26.0);
      expect(model.maxSpeedKmh, 38.0);
      expect(model.routePoints, hasLength(3));
      expect(model.routePoints.first.lat, -5.3599);
      expect(model.routePoints.last.lng, 105.2668);
    });

    test('menerima angka bulat (int) untuk field bertipe double', () {
      // MySQL/Eloquent bisa mengembalikan 9 (int) alih-alih 9.0 kalau
      // nilainya kebetulan bulat. Tanpa koersi num->double, ini melempar
      // TypeError dan popup gagal dibuka.
      final json = baseJson()
        ..['distance_km'] = 9
        ..['avg_speed_kmh'] = 26
        ..['max_speed_kmh'] = 38
        ..['start_lat'] = -5;

      final model = TripDetailModel.fromJson(json);

      expect(model.distanceKm, 9.0);
      expect(model.avgSpeedKmh, 26.0);
      expect(model.maxSpeedKmh, 38.0);
      expect(model.startLat, -5.0);
    });

    test('route_points hilang (trip lama) di-default ke list kosong', () {
      final json = baseJson()..remove('route_points');

      final model = TripDetailModel.fromJson(json);

      expect(model.routePoints, isEmpty);
    });

    test('route_points null di-default ke list kosong', () {
      final json = baseJson()..['route_points'] = null;

      final model = TripDetailModel.fromJson(json);

      expect(model.routePoints, isEmpty);
    });

    test('lokasi & koordinat null tidak melempar error', () {
      final json = baseJson()
        ..['start_location_name'] = null
        ..['end_location_name'] = null
        ..['start_lat'] = null
        ..['start_lng'] = null
        ..['end_lat'] = null
        ..['end_lng'] = null;

      final model = TripDetailModel.fromJson(json);

      expect(model.startLocationName, isNull);
      expect(model.startLat, isNull);
      expect(model.endLng, isNull);
    });
  });

  group('TripDetailModel.toEntity', () {
    test('mengurai start_time & end_time ISO8601 jadi DateTime', () {
      final entity = TripDetailModel.fromJson(baseJson()).toEntity();

      expect(entity.startTime, isNotNull);
      expect(
          entity.startTime!.toUtc().hour, 9); // 16:13 WIB (+07:00) = 09:13 UTC
      expect(entity.endTime, isNotNull);
      expect(
        entity.endTime!.difference(entity.startTime!).inMinutes,
        21,
      );
    });

    test('waktu null tetap null di entity', () {
      final json = baseJson()
        ..['start_time'] = null
        ..['end_time'] = null;

      final entity = TripDetailModel.fromJson(json).toEntity();

      expect(entity.startTime, isNull);
      expect(entity.endTime, isNull);
    });

    test('waktu dengan format tidak valid jadi null, bukan crash', () {
      final json = baseJson()..['start_time'] = 'bukan-tanggal';

      final entity = TripDetailModel.fromJson(json).toEntity();

      expect(entity.startTime, isNull);
    });

    test('route points ikut terkonversi ke entity', () {
      final entity = TripDetailModel.fromJson(baseJson()).toEntity();

      expect(entity.routePoints, hasLength(3));
      expect(entity.routePoints[1].lat, -5.3700);
    });
  });

  group('TripDetailEntity.hasRoute', () {
    // hasRoute menentukan apakah preview peta menggambar jalur asli atau
    // fallback garis lurus start-end. Polyline butuh minimal 2 titik.
    test('false kalau tidak ada titik rute sama sekali', () {
      final json = baseJson()..['route_points'] = [];
      expect(TripDetailModel.fromJson(json).toEntity().hasRoute, isFalse);
    });

    test('false kalau hanya ada 1 titik', () {
      final json = baseJson()
        ..['route_points'] = [
          {'lat': -5.3599, 'lng': 105.3129}
        ];
      expect(TripDetailModel.fromJson(json).toEntity().hasRoute, isFalse);
    });

    test('true kalau ada 2 titik atau lebih', () {
      expect(TripDetailModel.fromJson(baseJson()).toEntity().hasRoute, isTrue);
    });
  });
}
