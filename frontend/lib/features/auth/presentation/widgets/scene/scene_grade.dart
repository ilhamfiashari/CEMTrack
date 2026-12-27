import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../living_landscape.dart';
import 'scene_art.dart';
import 'scene_descriptor.dart';
import 'scene_mood.dart';

/// Turns the photograph of a scene into the photograph of another hour or
/// weather. Runs once per [SceneMood]; the result is an ordinary image that
/// every layer (plate, sky, lake, canopy) samples as if it had been shot so.
abstract final class SceneGrade {
  /// Whether [art] has what it takes to relight [scene].
  static bool available(SceneArt? art, AuthLandscapeScene scene) =>
      art?.grade != null &&
      art?.masks[scene] != null &&
      art?.depths[scene] != null;

  static Future<ui.Image> bake(
    ui.Image photo, {
    required SceneArt art,
    required SceneMood mood,
    required AuthLandscapeScene scene,
  }) async {
    final size = Size(photo.width.toDouble(), photo.height.toDouble());
    final shader = art.grade!.fragmentShader()
      ..setFloats(mood.uniforms(size, AuthSceneDescriptor.of(scene)))
      ..setImageSampler(0, photo, filterQuality: FilterQuality.low)
      ..setImageSampler(1, art.depths[scene]!, filterQuality: FilterQuality.low)
      ..setImageSampler(2, art.masks[scene]!, filterQuality: FilterQuality.low);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawRect(Offset.zero & size, Paint()..shader = shader);
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(photo.width, photo.height);
    } finally {
      picture.dispose();
      shader.dispose();
    }
  }
}
