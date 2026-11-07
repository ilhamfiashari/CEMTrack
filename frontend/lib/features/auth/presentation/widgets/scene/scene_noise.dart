import 'dart:math' as math;

/// Stable, deterministic noise: clouds, leaves, and precipitation do not
/// regenerate or teleport when the minute / weather / theme changes.
abstract final class SceneNoise {
  static final List<List<double>> seeds = List.generate(640, (i) {
    final r = math.Random(7189 + i * 31);
    return List<double>.generate(8, (_) => r.nextDouble(), growable: false);
  }, growable: false);
}
