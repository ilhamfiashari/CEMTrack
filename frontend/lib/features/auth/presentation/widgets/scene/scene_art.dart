import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../living_landscape.dart';

/// GPU programs and textures of the photographic scenes, loaded once per
/// process and shared by every page.
///
/// Each part is optional. A renderer without fragment shaders, or a missing
/// texture, leaves that field null and the layers fall back to sprites or to
/// the still photograph; the page never fails because of its scenery.
class SceneArt {
  const SceneArt({
    this.water,
    this.sky,
    this.cloud,
    this.grade,
    this.noise,
    this.carLights,
    this.masks = const {},
    this.depths = const {},
  });

  final ui.FragmentProgram? water;
  final ui.FragmentProgram? sky;
  final ui.FragmentProgram? cloud;

  /// Relights a whole plate; run once per change of light, never per frame.
  final ui.FragmentProgram? grade;

  /// Tiling fbm (red, green) and caustic web (blue).
  final ui.Image? noise;

  /// The parked car with its lamps lit, cut out of the night photograph: red
  /// lamps, amber hazard lamps and their light on the road, one below the
  /// other (see [NightLayerPainter]).
  final ui.Image? carLights;

  /// Water (red), open sky (green) and shallow shore (blue) of each plate.
  final Map<AuthLandscapeScene, ui.Image> masks;

  /// Distance (red), exact sky outline (green) and road (blue).
  final Map<AuthLandscapeScene, ui.Image> depths;

  static const _root = 'assets/images';
  static const _maskAssets = {
    AuthLandscapeScene.roadside: '$_root/scene_mask_roadside.webp',
    AuthLandscapeScene.resetLake: '$_root/scene_mask_reset.webp',
  };
  static const _depthAssets = {
    AuthLandscapeScene.roadside: '$_root/scene_depth_roadside.webp',
    AuthLandscapeScene.resetLake: '$_root/scene_depth_reset.webp',
  };

  static Future<SceneArt>? _shared;

  static Future<SceneArt> shared() => _shared ??= _load();

  @visibleForTesting
  static void debugReset() => _shared = null;

  static Future<SceneArt> _load() async {
    final programs = await Future.wait([
      _program('shaders/scene_water.frag'),
      _program('shaders/scene_sky.frag'),
      _program('shaders/scene_cloud.frag'),
      _program('shaders/scene_grade.frag'),
    ]);
    final (noise, carLights, masks, depths) = await (
      _image('$_root/scene_noise.webp'),
      _image('$_root/scene_car_lights.webp'),
      _images(_maskAssets),
      _images(_depthAssets),
    ).wait;
    return SceneArt(
      water: programs[0],
      sky: programs[1],
      cloud: programs[2],
      grade: programs[3],
      noise: noise,
      carLights: carLights,
      masks: masks,
      depths: depths,
    );
  }

  static Future<Map<AuthLandscapeScene, ui.Image>> _images(
    Map<AuthLandscapeScene, String> assets,
  ) async {
    final images = await Future.wait(assets.values.map(_image));
    return {
      for (final (i, scene) in assets.keys.indexed)
        if (images[i] case final image?) scene: image,
    };
  }

  static Future<ui.FragmentProgram?> _program(String asset) async {
    try {
      return await ui.FragmentProgram.fromAsset(asset);
    } catch (error) {
      debugPrint('Scene shader $asset unavailable: $error');
      return null;
    }
  }

  static Future<ui.Image?> _image(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    } catch (error) {
      debugPrint('Scene texture $asset unavailable: $error');
      return null;
    }
  }
}

/// Writes consecutive float uniforms in declaration order.
extension SceneUniforms on ui.FragmentShader {
  void setFloats(List<double> values) {
    for (var i = 0; i < values.length; i++) {
      setFloat(i, values[i]);
    }
  }
}

/// Red, green and blue of a colour as shader uniforms.
List<double> sceneRgb(ui.Color color) => [color.r, color.g, color.b];
