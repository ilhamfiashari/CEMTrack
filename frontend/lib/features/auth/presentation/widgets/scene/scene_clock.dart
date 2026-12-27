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

  void advance(double dt, AtmosphereConditions conditions) {
    t += dt;
    final weather = conditions.current;
    gust = SceneWind.gustAt(t);
    final speed = weather?.windSpeed ?? 2;
    final peak = math.max(speed, weather?.windGusts ?? 4);
    wind += SceneWind.velocity(speed: speed, peak: peak, gust: gust) * dt;
    sky += SceneWind.cloudVelocity(speed) * dt;
    notifyListeners();
  }
}
