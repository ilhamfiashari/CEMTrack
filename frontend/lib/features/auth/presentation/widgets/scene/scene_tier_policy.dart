import 'dart:math' as math;

import '../scene_frame_budget.dart';
import 'scene_descriptor.dart';

/// What each quality tier draws. Tiers remove elements, not only frames.
class SceneTierPolicy {
  const SceneTierPolicy(this.quality);

  final SceneQuality quality;

  /// Whether the GPU programs run (water, photographed sky, lit clouds).
  /// Lite and still use sprites and the photograph alone.
  bool get shaders => switch (quality) {
    SceneQuality.rich || SceneQuality.balanced => true,
    SceneQuality.lite || SceneQuality.still => false,
  };

  /// Boats on the lake. A still frame keeps one: it costs a single image.
  int get boats => switch (quality) {
    SceneQuality.rich || SceneQuality.balanced => 2,
    SceneQuality.lite || SceneQuality.still => 1,
  };

  /// Canopy mesh resolution; lite and still draw no mesh.
  int get canopyColumns => switch (quality) {
    SceneQuality.rich => 12,
    SceneQuality.balanced => 6,
    SceneQuality.lite || SceneQuality.still => 0,
  };

  int get canopyRows => switch (quality) {
    SceneQuality.rich => 8,
    SceneQuality.balanced => 4,
    SceneQuality.lite || SceneQuality.still => 0,
  };

  /// Leaf sprites rocking on the tree edge.
  int get treeLeaves => switch (quality) {
    SceneQuality.rich => 14,
    SceneQuality.balanced => 8,
    SceneQuality.lite => 5,
    SceneQuality.still => 0,
  };

  int get rippleLayers => switch (quality) {
    SceneQuality.rich => 2,
    SceneQuality.balanced || SceneQuality.lite => 1,
    SceneQuality.still => 0,
  };

  /// Every n-th lit window is drawn. Still draws all of them: one frame.
  int get windowStride => switch (quality) {
    SceneQuality.rich || SceneQuality.still => 1,
    SceneQuality.balanced => 2,
    SceneQuality.lite => 4,
  };

  /// Largest falling-leaf count (46 on wide screens) scaled per tier.
  int get fallingLeafCap => _scaled(46);

  /// Largest wind-streak count (19 in strong wind) scaled per tier.
  int get streakCount => _scaled(19);

  int duckCount(AuthSceneDescriptor d) => switch (quality) {
    SceneQuality.rich => d.duckCount,
    SceneQuality.balanced => math.min(6, d.duckCount),
    SceneQuality.lite => math.min(3, d.duckCount),
    SceneQuality.still => 0,
  };

  /// Base rate of the window fades. Each window runs at .6..1.4 of it, so
  /// rich windows cycle every 10-24 s, balanced 12-28 s and lite 24-56 s:
  /// slow, independent fades. Still holds the lights steady.
  double get lightFlickerHz => switch (quality) {
    SceneQuality.rich => .07,
    SceneQuality.balanced => .06,
    SceneQuality.lite => .03,
    SceneQuality.still => 0,
  };

  int _scaled(int full) => quality == SceneQuality.still
      ? 0
      : math.max(1, (full * quality.particleScale).round());
}
