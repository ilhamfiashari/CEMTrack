import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'scene_clock.dart';
import 'scene_frame.dart';

/// Keys of the layer stack inside [SkyAmbience], back to front.
abstract final class SceneLayerKeys {
  static const plate = 'scene-plate';
  static const sky = 'scene-sky';
  static const canopy = 'scene-canopy';
  static const water = 'scene-water';
  static const night = 'scene-night';
  static const particles = 'scene-particles';
  static const weather = 'scene-weather';
}

/// Shared base of the scene layer painters. Each layer repaints on the scene
/// clock, clips to its canvas and reads the same [SceneFrame].
///
/// A layer with nothing to draw in [frame] passes `animated: false` and does
/// not listen to the clock, so it is not re-recorded as an empty picture on
/// every tick. A new frame (new phase, weather or sprites) builds a new
/// painter, which decides again.
abstract class SceneLayerPainter extends CustomPainter {
  SceneLayerPainter(this.frame, {bool animated = true})
    : super(repaint: animated ? frame.clock : null);

  final SceneFrame frame;

  SceneClock get clock => frame.clock;
  AtmosphereConditions get conditions => frame.conditions;
  SceneQuality get quality => frame.quality;
  bool get animate => frame.animate;
  bool get photographic => frame.photographic;
  AuthLandscapeScene get scene => frame.scene;
  Alignment get landscapeAlignment => frame.alignment;
  bool get rich => quality == SceneQuality.rich;
  bool get lite => quality.index >= SceneQuality.lite.index;

  /// [color] under the scene's tint (see [SceneFrame.tint]).
  Color tinted(Color color) => frame.applyTint(color);

  /// [colors] under the scene's tint.
  List<Color> tintedAll(List<Color> colors) =>
      frame.hasTint ? [for (final c in colors) frame.applyTint(c)] : colors;

  /// [full] scaled by the tier's particle scale, never below one.
  int particleCount(int full) =>
      math.max(1, (full * quality.particleScale).round());

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    paintLayer(canvas, size);
    canvas.restore();
  }

  /// Paints this layer inside a clip to the canvas bounds.
  void paintLayer(Canvas canvas, Size size);

  @override
  bool shouldRepaint(covariant SceneLayerPainter oldDelegate) =>
      oldDelegate.frame != frame;
}
