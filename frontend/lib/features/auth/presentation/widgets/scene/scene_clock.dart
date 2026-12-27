import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import 'scene_wind.dart';

/// Single time and wind accumulator driving the auth scene. `wind` is the
/// distance the air near the ground has travelled, `sky` the distance of the
/// clouds overhead; both only ever increase.
class SceneClock extends ChangeNotifier {
  double t = 12;
  double wind = 0;
  double sky = 0;
  double gust = .5;

  /// How hard it blows (see [SceneWind.force]); follows a change of weather
  /// over a few seconds.
  double force = .1;

  /// Time as branches feel it: it runs faster in a strong wind, so a storm
  /// hurries the trees without a jump in their movement.
  double sway = 12;

  bool _started = false;

  void advance(double dt, AtmosphereConditions conditions) {
    t += dt;
    final weather = conditions.current;
    gust = SceneWind.gustAt(t);
    final speed = weather?.windSpeed ?? 2;
    final peak = math.max(speed, weather?.windGusts ?? 4);
    final target = SceneWind.force(conditions);
    force = _started ? force + (target - force) * math.min(1, dt * .8) : target;
    _started = true;
    sway += dt * (1 + force * 1.1);
    wind +=
        SceneWind.velocity(speed: speed, peak: peak, gust: gust) *
        (1 + math.max(0, force - .3) * 2.4) *
        dt;
    sky += SceneWind.cloudVelocity(speed) * dt;
    notifyListeners();
  }
}
