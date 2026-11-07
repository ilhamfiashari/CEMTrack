import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import 'scene_wind.dart';

/// Single time and wind accumulator driving the auth scene. `wind` is the
/// distance air has travelled and only ever increases.
class SceneClock extends ChangeNotifier {
  double t = 12;
  double wind = 0;
  double gust = .5;

  void advance(double dt, AtmosphereConditions conditions) {
    t += dt;
    final weather = conditions.current;
    gust = SceneWind.gustAt(t);
    final speed = weather?.windSpeed ?? 2;
    final peak = math.max(speed, weather?.windGusts ?? 4);
    wind += SceneWind.velocity(speed: speed, peak: peak, gust: gust) * dt;
    notifyListeners();
  }
}
