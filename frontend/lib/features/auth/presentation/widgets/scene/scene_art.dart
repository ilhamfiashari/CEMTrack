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
    this.noise,
    this.masks = const {},
  });

  final ui.FragmentProgram? water;
  final ui.FragmentProgram? sky;
  final ui.FragmentProgram? cloud;

  /// Tiling fbm (red, green) and caustic web (blue).
  final ui.Image? noise;

  /// Water (red), open sky (green) and shallow shore (blue) of each plate.
  final Map<AuthLandscapeScene, ui.Image> masks;

  static const _root = 'assets/images';
  static const _maskAssets = {
    AuthLandscapeScene.roadside: '$_root/scene_mask_roadside.webp',
    AuthLandscapeScene.resetLake: '$_root/scene_mask_reset.webp',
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
    ]);
    final noise = await _image('$_root/scene_noise.webp');
    final masks = <AuthLandscapeScene, ui.Image>{};
    for (final MapEntry(:key, :value) in _maskAssets.entries) {
      final image = await _image(value);
      if (image != null) masks[key] = image;
    }
    return SceneArt(
      water: programs[0],
      sky: programs[1],
      cloud: programs[2],
      noise: noise,
      masks: masks,
    );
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
