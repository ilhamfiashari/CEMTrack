import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_wind.dart';

void main() {
  final now = DateTime.utc(2026, 12, 5, 12);
  late SceneClock clock;

  setUp(() => clock = SceneClock());
  tearDown(() => clock.dispose());

  test('stale weather falls back to the default wind speed and gust', () {
    final stale = AtmosphereWeather(
      code: 95,
      observedAt: now.subtract(const Duration(seconds: 5401)),
      windSpeed: 50,
      windGusts: 80,
    );

    clock.advance(.5, AtmosphereConditions(now: now, weather: stale));

    expect(clock.t, 12.5);
    expect(clock.gust, closeTo(SceneWind.gustAt(12.5), 1e-9));
    expect(clock.wind, closeTo((19 + 10 * clock.gust) * .5, 1e-9));
  });

  test('a fresh gust below sustained wind adds no extra velocity', () {
    final weather = AtmosphereWeather(
      code: 0,
      observedAt: now.subtract(const Duration(seconds: 5400)),
      windSpeed: 8,
      windGusts: 3,
    );

    clock.advance(.25, AtmosphereConditions(now: now, weather: weather));

    expect(clock.wind, closeTo(10, 1e-9));
  });

  test('advances accumulate wind and notify listeners after each update', () {
    final snapshots = <(double, double)>[];
    clock.addListener(() => snapshots.add((clock.t, clock.wind)));
    final weather = AtmosphereWeather(
      code: 63,
      observedAt: now,
      windSpeed: 4,
      windGusts: 9,
    );
    final conditions = AtmosphereConditions(now: now, weather: weather);

    clock.advance(.25, conditions);
    clock.advance(.5, conditions);

    // Rain comes with wind of its own (see SceneWind.force).
    final rush = 1 + (SceneWind.force(conditions) - .3) * 2.4;
    final firstWind = (26 + 25 * SceneWind.gustAt(12.25)) * rush * .25;
    final secondWind =
        firstWind + (26 + 25 * SceneWind.gustAt(12.75)) * rush * .5;
    expect(snapshots.map((snapshot) => snapshot.$1), [12.25, 12.75]);
    expect(snapshots[0].$2, closeTo(firstWind, 1e-9));
    expect(snapshots[1].$2, closeTo(secondWind, 1e-9));
  });

  test('a storm hurries the branches and quickens over a few seconds', () {
    AtmosphereConditions under(int code) => AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(code: code, observedAt: now),
    );
    expect(SceneWind.force(under(95)), greaterThanOrEqualTo(.9));
    expect(
      SceneWind.force(under(63)),
      inInclusiveRange(.3, SceneWind.force(under(95))),
    );
    expect(SceneWind.force(under(0)), lessThan(.2));

    clock.advance(.1, under(0));
    final calm = clock.force;
    clock.advance(.1, under(95));
    expect(clock.force, greaterThan(calm));
    expect(clock.force, lessThan(.5));
    for (var i = 0; i < 200; i++) {
      clock.advance(.1, under(95));
    }
    expect(clock.force, closeTo(SceneWind.force(under(95)), .01));
    final (sway, t) = (clock.sway, clock.t);
    clock.advance(1, under(95));
    expect(clock.sway - sway, greaterThan((clock.t - t) * 1.8));
  });
}
