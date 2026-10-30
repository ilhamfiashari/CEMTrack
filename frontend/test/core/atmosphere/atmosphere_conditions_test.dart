import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

void main() {
  final now = DateTime.utc(2026, 10, 29, 12);
  for (final (code, kind) in [
    (0, SkyWeather.clear),
    (1, SkyWeather.clear),
    (2, SkyWeather.cloudy),
    (3, SkyWeather.overcast),
    (45, SkyWeather.fog),
    (48, SkyWeather.fog),
    (51, SkyWeather.drizzle),
    (56, SkyWeather.drizzle),
    (57, SkyWeather.drizzle),
    (61, SkyWeather.rain),
    (65, SkyWeather.rain),
    (66, SkyWeather.rain),
    (80, SkyWeather.rain),
    (82, SkyWeather.rain),
    (71, SkyWeather.snow),
    (77, SkyWeather.snow),
    (85, SkyWeather.snow),
    (86, SkyWeather.snow),
    (95, SkyWeather.storm),
    (97, SkyWeather.storm),
    (96, SkyWeather.hail),
    (99, SkyWeather.hail),
    (999, SkyWeather.unknown),
  ]) {
    test('WMO $code maps to $kind', () {
      expect(AtmosphereWeather(code: code, observedAt: now).kind, kind);
    });
  }

  for (final (hour, minute, phase) in [
    (4, 59, SkyPhase.night),
    (5, 0, SkyPhase.sunrise),
    (6, 59, SkyPhase.sunrise),
    (7, 0, SkyPhase.day),
    (12, 0, SkyPhase.day),
    (15, 0, SkyPhase.afternoon),
    (17, 0, SkyPhase.sunset),
    (18, 29, SkyPhase.sunset),
    (18, 30, SkyPhase.night),
    (23, 0, SkyPhase.night),
  ]) {
    test('offline local clock $hour:$minute becomes $phase', () {
      final conditions = AtmosphereConditions(
        now: DateTime(2026, 10, 29, hour, minute),
      );
      expect(conditions.phase, phase);
      expect(conditions.kind, SkyWeather.unknown);
      expect(conditions.rainStrength, 0);
    });
  }

  test(
    'actual sunrise/sunset are absolute instants across timezone offsets',
    () {
      final time = DateTime.parse('2026-10-29T18:15:00+07:00');
      final weather = AtmosphereWeather(
        code: 0,
        observedAt: time,
        sunrise: [DateTime.parse('2026-10-29T06:20:00+07:00')],
        sunset: [DateTime.parse('2026-10-29T18:30:00+07:00')],
      );
      final conditions = AtmosphereConditions(now: time, weather: weather);
      expect(conditions.phase, SkyPhase.sunset);
      expect(conditions.sunProgress, greaterThan(.95));
    },
  );

  test('stale storms expire without inventing clear weather', () {
    final conditions = AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: 95,
        observedAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    expect(conditions.kind, SkyWeather.unknown);
    expect(conditions.storm, false);
    expect(conditions.current, isNull);
  });

  test('polar night remains night when sunrise/sunset are absent', () {
    final conditions = AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(code: 71, observedAt: now, isDay: false),
    );
    expect(conditions.phase, SkyPhase.night);
    expect(conditions.kind, SkyWeather.snow);
  });

  test(
    'unavailable/malformed responses have no weather; measurements are bounded',
    () {
      expect(AtmosphereWeather.fromJson({'available': false}), isNull);
      expect(AtmosphereWeather.fromJson({'available': true}), isNull);
      final weather = AtmosphereWeather.fromJson({
        'available': true,
        'weather_code': 63,
        'observed_at': now.millisecondsSinceEpoch ~/ 1000,
        'wind_speed': 10000,
        'cloud_cover': -12,
        'temperature': double.nan,
        'sunrise': [double.nan, 'bad', -1],
      })!;
      expect(weather.windSpeed, 100);
      expect(weather.cloudCover, 0);
      expect(weather.temperature, isNull);
      expect(weather.sunrise, isEmpty);
    },
  );
}
