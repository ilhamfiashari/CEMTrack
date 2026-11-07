import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_wind.dart';

void main() {
  test('velocity is positive for every speed and gust', () {
    for (final speed in [0.0, 2.0, 18.0, 60.0]) {
      for (final gust in [0.0, .5, 1.0]) {
        expect(
          SceneWind.velocity(speed: speed, peak: speed + 12, gust: gust),
          greaterThan(0),
        );
      }
    }
  });

  test('gust stays in 0.22..1.0 over ten minutes', () {
    for (var t = 0.0; t < 600; t += .1) {
      final gust = SceneWind.gustAt(t);
      expect(gust, greaterThanOrEqualTo(.22));
      expect(gust, lessThanOrEqualTo(1.0 + 1e-9));
    }
  });

  test('clock wind only increases, even for an east wind report', () {
    final now = DateTime(2026, 10, 29, 22);
    final conditions = AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: 0,
        observedAt: now,
        isDay: false,
        windSpeed: 18,
        windGusts: 30,
        windDirection: 90,
      ),
    );
    final clock = SceneClock();
    var previous = clock.wind;
    for (var i = 0; i < 500; i++) {
      clock.advance(.04, conditions);
      expect(clock.wind, greaterThanOrEqualTo(previous));
      previous = clock.wind;
    }
    expect(clock.wind, greaterThan(0));
    clock.dispose();
  });
}
