import 'package:flutter/painting.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'scene_art.dart';
import 'scene_clock.dart';
import 'scene_descriptor.dart';
import 'scene_models.dart';
import 'scene_mood.dart';
import 'scene_sprites.dart';
import 'scene_tier_policy.dart';

/// Everything a scene layer needs to paint one frame. Built once per
/// [SkyAmbience] build and shared by every layer painter.
class SceneFrame {
  const SceneFrame({
    required this.clock,
    required this.conditions,
    required this.quality,
    required this.descriptor,
    required this.photographic,
    required this.animate,
    required this.alignment,
    this.sprites,
    this.art,
    this.models,
    this.mood,
    this.tint = noTint,
  });

  /// [tint] when the plate is shown as photographed.
  static const noTint = Color(0xFFFFFFFF);

  final SceneClock clock;
  final AtmosphereConditions conditions;
  final SceneQuality quality;
  final AuthSceneDescriptor descriptor;
  final bool photographic;
  final bool animate;
  final Alignment alignment;

  /// Baked sprites; null until [SceneSprites.shared] completes.
  final SceneSprites? sprites;

  /// Shaders and textures; null until [SceneArt.shared] completes.
  final SceneArt? art;

  /// Boats, ducks and gulls in 3D; null where the platform has sprites.
  final SceneModels? models;

  /// The light the plate has been regraded to; null while the plate is the
  /// photograph as shot (and [tint], if any, colours it).
  final SceneMood? mood;

  /// What the plate itself is multiplied by: a regraded plate already holds
  /// its light.
  Color get plateTint => mood == null ? tint : noTint;

  /// Light of the hour multiplied into the whole scene (`BlendMode.modulate`):
  /// warm at sunrise and sunset, grey in rain or a storm. The plate and the
  /// canopy apply it as their images' colour filter; every other layer
  /// multiplies its own colours through [applyTint]. Modulate is linear over
  /// `srcOver` and `plus` compositing, so this equals tinting the finished
  /// frame without an offscreen layer.
  final Color tint;

  /// Whether [tint] changes anything.
  bool get hasTint => tint != noTint;

  /// [color] multiplied by [tint], alpha kept.
  Color applyTint(Color color) => hasTint
      ? Color.from(
          alpha: color.a,
          red: color.r * tint.r,
          green: color.g * tint.g,
          blue: color.b * tint.b,
        )
      : color;

  /// [paint] with [plateTint] as its colour filter, for draws of the plate.
  Paint tintPaint(Paint paint) {
    final light = plateTint;
    if (light != noTint) {
      paint.colorFilter = ColorFilter.mode(light, BlendMode.modulate);
    }
    return paint;
  }

  AuthLandscapeScene get scene => descriptor.scene;

  SceneTierPolicy get tier => SceneTierPolicy(quality);

  /// Where the plate lands on a [size] canvas (cover fit of the scene's
  /// reference size).
  Rect imageRect(Size size) => AuthLandscapeGeometry.imageRect(
    size,
    alignment,
    reference: descriptor.referenceSize,
  );

  /// Canvas position of a point given as a fraction of the plate.
  Offset worldPoint(Size size, Offset normalized) {
    final rect = imageRect(size);
    return Offset(
      rect.left + normalized.dx * rect.width,
      rect.top + normalized.dy * rect.height,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SceneFrame &&
      other.clock == clock &&
      other.conditions == conditions &&
      other.quality == quality &&
      other.descriptor == descriptor &&
      other.photographic == photographic &&
      other.animate == animate &&
      other.alignment == alignment &&
      other.sprites == sprites &&
      other.art == art &&
      other.models == models &&
      other.mood == mood &&
      other.tint == tint;

  @override
  int get hashCode => Object.hash(
    clock,
    conditions,
    quality,
    descriptor,
    photographic,
    animate,
    alignment,
    sprites,
    art,
    models,
    mood,
    tint,
  );
}
