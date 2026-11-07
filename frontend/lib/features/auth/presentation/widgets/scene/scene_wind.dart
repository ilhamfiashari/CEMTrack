import 'dart:math' as math;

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

  /// Wind travel speed in canvas pixels per second. Always positive.
  static double velocity({
    required double speed,
    required double peak,
    required double gust,
  }) => 12 + speed * 3.5 + math.max(0, peak - speed) * gust * 5;
}
