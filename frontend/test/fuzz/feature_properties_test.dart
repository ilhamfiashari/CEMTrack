import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/core/maintenance/maintenance_status.dart';
import 'package:smart_emission_tracker/core/utils/pagination_items.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/trip_detail/data/models/trip_detail_model.dart';

const _seed = int.fromEnvironment('FUZZ_SEED', defaultValue: 20261205);
const _rounds = int.fromEnvironment('FUZZ_ROUNDS', defaultValue: 256);
final _epoch = DateTime.utc(2026, 12, 5, 5);

void _fuzz(String name, int stream, void Function(Random, String) verify) {
  test('$name (seed $_seed; $_rounds cases)', () {
    final random = Random(_seed + stream);
    for (var i = 0; i < _rounds; i++) {
      verify(random, 'seed=$_seed stream=$stream case=$i');
    }
  });
}

void main() {
  _fuzz('pager preserves boundaries, current page, and order', 1, (
    rng,
    context,
  ) {
    final total = rng.nextBool() ? rng.nextInt(16) - 2 : rng.nextInt(100000);
    final current = rng.nextBool()
        ? rng.nextInt(14) - 3
        : total - rng.nextInt(16) + 4;
    final items = paginationItems(current: current, total: total);
    if (total <= 0) {
      expect(items, isEmpty, reason: context);
      return;
    }

    final pages = items.whereType<int>().toList();
    expect(items.length, lessThanOrEqualTo(7), reason: context);
    expect(pages.first, 1, reason: context);
    expect(pages.last, total, reason: context);
    expect(pages, contains(current.clamp(1, total)), reason: context);
    for (var i = 1; i < items.length; i++) {
      final previous = items[i - 1];
      final next = items[i];
      if (next == null) {
        expect(previous, isNotNull, reason: context);
        expect(items[i + 1]! - previous!, greaterThan(1), reason: context);
      } else if (previous != null) {
        expect(next, previous + 1, reason: context);
      }
    }
  });

  _fuzz('weather parser bounds optional values and filters epoch lists', 2, (
    rng,
    context,
  ) {
    final samples = <Object?>[
      null,
      '42',
      false,
      double.nan,
      double.infinity,
      rng.nextDouble() * 500 - 200,
    ];
    final input = <String, Object?>{
      'available': true,
      'weather_code': 63,
      'observed_at': _epoch.millisecondsSinceEpoch ~/ 1000,
      for (final key in [
        'cloud_cover',
        'precipitation',
        'wind_speed',
        'wind_gusts',
        'wind_direction',
        'temperature',
      ])
        key: samples[rng.nextInt(samples.length)],
      'sunrise': [
        double.nan,
        -4,
        _epoch.millisecondsSinceEpoch ~/ 1000,
        4102444800,
        '100',
      ],
    };

    final weather = AtmosphereWeather.fromJson(input)!;
    expect(weather.observedAt, _epoch, reason: context);
    expect(weather.kind, SkyWeather.rain, reason: context);
    expect(weather.cloudCover, inInclusiveRange(0, 1), reason: context);
    expect(weather.precipitation, inInclusiveRange(0, 200), reason: context);
    expect(weather.windSpeed, inInclusiveRange(0, 100), reason: context);
    expect(weather.windGusts, inInclusiveRange(0, 120), reason: context);
    expect(weather.windDirection, inInclusiveRange(0, 360), reason: context);
    expect(weather.sunrise, [_epoch], reason: context);
    final temperature = input['temperature'];
    expect(
      weather.temperature,
      temperature is num && temperature.isFinite
          ? temperature.clamp(-100, 70)
          : null,
      reason: context,
    );
  });

  _fuzz(
    'maintenance countdown decreases and progress grows across a window',
    3,
    (rng, context) {
      final span = rng.nextInt(18000) + 1;
      final left = rng.nextInt(span + 200) - 100;
      final right = left + rng.nextInt(span + 100);
      final status = MaintenanceStatus.fromJson({
        'active': true,
        'starts_at': _epoch.toIso8601String(),
        'ends_at': _epoch.add(Duration(seconds: span)).toIso8601String(),
        'message': '  Pemeliharaan terjadwal  ',
      });
      final first = _epoch.add(Duration(seconds: left));
      final last = _epoch.add(Duration(seconds: right));

      expect(status.message, 'Pemeliharaan terjadwal', reason: context);
      expect(
        status.remaining(first)!.inSeconds,
        max(0, span - left),
        reason: context,
      );
      expect(
        status.remaining(last)!.inSeconds,
        max(0, span - right),
        reason: context,
      );
      final p1 = status.progress(first)!;
      final p2 = status.progress(last)!;
      expect(p1, inInclusiveRange(0, 1), reason: context);
      expect(p2, inInclusiveRange(p1, 1), reason: context);
    },
  );

  _fuzz('trip JSON preserves route order and numeric field values', 4, (
    rng,
    context,
  ) {
    final points = List.generate(
      rng.nextInt(14),
      (i) => {
        'lat': i.isEven ? rng.nextInt(90) : rng.nextDouble() * 180 - 90,
        'lng': rng.nextDouble() * 360 - 180,
      },
    );
    final distance = rng.nextBool()
        ? rng.nextInt(2000)
        : rng.nextDouble() * 2000;
    final duration = rng.nextInt(10000);
    final encoded = jsonEncode({
      'id': 42,
      'distance_km': distance,
      'duration_minutes': duration,
      'avg_speed_kmh': 18,
      'max_speed_kmh': 30.5,
      'route_points': points,
    });

    final detail = TripDetailModel.fromJson(
      jsonDecode(encoded) as Map<String, dynamic>,
    ).toEntity();
    expect(detail.distanceKm, distance.toDouble(), reason: context);
    expect(detail.durationMinutes, duration, reason: context);
    expect(detail.hasRoute, points.length >= 2, reason: context);
    expect(detail.routePoints, hasLength(points.length), reason: context);
    for (final (index, point) in detail.routePoints.indexed) {
      expect(point.lat, points[index]['lat']!.toDouble(), reason: context);
      expect(point.lng, points[index]['lng']!.toDouble(), reason: context);
    }
  });

  _fuzz('scene clock integrates irregular frame deltas without reversing', 5, (
    rng,
    context,
  ) {
    final clock = SceneClock();
    try {
      final weather = AtmosphereWeather(
        code: 0,
        observedAt: _epoch,
        windSpeed: rng.nextDouble() * 100,
        windGusts: rng.nextDouble() * 120,
      );
      final conditions = AtmosphereConditions(now: _epoch, weather: weather);
      var time = clock.t;
      var notifications = 0;
      clock.addListener(() => notifications++);
      for (var frame = 0; frame < 12; frame++) {
        final dt = (rng.nextInt(160) + 1) / 1000;
        final before = clock.wind;
        clock.advance(dt, conditions);
        time += dt;
        expect(clock.t, closeTo(time, 1e-10), reason: context);
        expect(clock.wind, greaterThan(before), reason: context);
        expect(clock.gust, inInclusiveRange(.22, 1), reason: context);
      }
      expect(notifications, 12, reason: context);
    } finally {
      clock.dispose();
    }
  });
}
