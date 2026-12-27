import 'dart:math' as math;

import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

/// Shared wind model for the auth scene. The canvas always carries air and
/// leaves left to right, whatever direction the weather report gives, so the
/// scene never runs against its own composition.
abstract final class SceneWind {
  /// Horizontal travel direction on the canvas (+1 is left to right).
  static const double direction = 1;

  /// Downwind lean applied to blown vegetation.
  static const double slope = .12;

  /// Smooth gust envelope in 0.22..1.0.
  static double gustAt(double t) {
    final swell = .5 + .5 * math.sin(t * .55 - .3);
    return .22 +
        .63 * swell * swell +
        .15 * (.5 + .5 * math.sin(t * 1.07 + 1.1));
  }

  /// How hard it blows, 0 still air .. 1 gale: what trees, leaves, waves and
  /// boats answer to. A storm is a storm even when the nearest station has
  /// not felt it yet.
  static double force(AtmosphereConditions conditions) {
    final weather = conditions.current;
    final speed = weather?.windSpeed ?? 4;
    final measured = math.max(speed, (weather?.windGusts ?? 0) * .7) / 55;
    final least = conditions.storm
        ? .9
        : conditions.kind == SkyWeather.rain
        ? .34
        : 0.0;
    return math.max(measured, least).clamp(0.0, 1.0);
  }

  /// Speed of the nearest clouds in canvas pixels per second.
  ///
  /// A cumulus a kilometre up in a 5 m/s wind crosses a 60 degree view at
  /// about a tenth of a degree per second: two to three pixels. Clouds are
  /// too large and too far to follow a gust, so gusts are left out.
  static double cloudVelocity(double speed) =>
      1.7 + speed.clamp(0, 45).toDouble() * .075;

  /// Wind travel speed in canvas pixels per second. Always positive.
  static double velocity({
    required double speed,
    required double peak,
    required double gust,
  }) => 12 + speed * 3.5 + math.max(0, peak - speed) * gust * 5;
}
