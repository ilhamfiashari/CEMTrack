import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import 'scene_frame.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';

const _tau = math.pi * 2;

/// Moonlight over the canopy and lake, and the lit windows of the skyline.
/// Every window is one entry of a single additive `drawRawAtlas` of the baked
/// glow sprite; the moonlight is that sprite stretched once over the scene.
/// No blur, gradient or offscreen layer per frame.
class NightLayerPainter extends SceneLayerPainter {
  NightLayerPainter(super.frame) : super(animated: drawsAnything(frame));

  /// Whether [frame] has moonlight or lit windows to draw. By day, in clear
  /// weather or before the sprites are baked it has neither.
  @visibleForTesting
  static bool drawsAnything(SceneFrame frame) =>
      frame.sprites != null &&
      (frame.conditions.night ||
          (lightLevel(frame.conditions.phase) > 0 && _hasWindows(frame)));

  static bool _hasWindows(SceneFrame frame) =>
      frame.photographic || frame.scene == AuthLandscapeScene.ecoCity;

  /// Window glows in the last frame; for tests.
  @visibleForTesting
  int windowEntriesDrawn = 0;

  /// Brightness of every window when the tier does not flicker (still).
  static const steadyBrightness = .8;

  /// How far the city lights are on in [phase]: off by day, partly on at
  /// dawn and dusk, fully on at night.
  @visibleForTesting
  static double lightLevel(SkyPhase phase) => switch (phase) {
    SkyPhase.day || SkyPhase.afternoon => 0,
    SkyPhase.sunrise => .35,
    SkyPhase.sunset => .6,
    SkyPhase.night => 1,
  };

  /// Brightness of one window at time [t]: an independent slow fade whose
  /// rate and phase come from the window's seeds. [hz] 0 holds it steady.
  @visibleForTesting
  static double brightness({
    required double t,
    required double hz,
    required double rateSeed,
    required double phaseSeed,
  }) {
    if (hz == 0) return steadyBrightness;
    final wave = math.sin(
      t * hz * _tau * (.6 + rateSeed * .8) + phaseSeed * _tau,
    );
    return (.35 + wave * .65).clamp(0.0, 1.0);
  }

  /// Canvas rect of [window] (scene reference coordinates) on a [size]
  /// canvas: the same cover fit as the plate.
  @visibleForTesting
  static Rect windowRect(SceneFrame frame, Size size, Rect window) {
    final rect = frame.imageRect(size);
    final reference = frame.descriptor.referenceSize;
    final sx = rect.width / reference.width;
    final sy = rect.height / reference.height;
    return Rect.fromLTRB(
      rect.left + window.left * sx,
      rect.top + window.top * sy,
      rect.left + window.right * sx,
      rect.top + window.bottom * sy,
    );
  }

  /// The descriptor's windows sit on the photographic plates and on the
  /// illustrated eco city plate.
  bool get _plateHasWindows => _hasWindows(frame);

  @override
  void paintLayer(Canvas canvas, Size size) {
    windowEntriesDrawn = 0;
    final sprites = frame.sprites;
    if (sprites == null) return;
    if (conditions.night) _moonlight(canvas, size, sprites.glow);
    final level = lightLevel(conditions.phase);
    if (level > 0 && _plateHasWindows) {
      _windows(canvas, size, sprites.glow, level);
    }
  }

  /// A faint cool wash under the moon, over the canopy and the lake.
  void _moonlight(Canvas canvas, Size size, ui.Image glow) {
    final visible =
        (1 - conditions.cloudCover * .9) * (conditions.storm ? .28 : 1);
    final Rect wash;
    if (photographic) {
      // The plate's moon sits at (.36, .13); its light falls on the canopy
      // to the left and the lake below.
      final rect = frame.imageRect(size);
      wash = Rect.fromCenter(
        center: rect.topLeft + Offset(rect.width * .40, rect.height * .56),
        width: rect.width * 1.1,
        height: rect.height,
      );
    } else {
      wash = Rect.fromCenter(
        center: Offset(size.width * .62, size.height * .60),
        width: size.width * 1.2,
        height: size.height,
      );
    }
    canvas.drawImageRect(
      glow,
      Rect.fromLTWH(0, 0, glow.width.toDouble(), glow.height.toDouble()),
      wash,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low
        ..colorFilter = ColorFilter.mode(
          tinted(const Color(0xFFB4C8E6).withValues(alpha: .10 * visible)),
          BlendMode.modulate,
        ),
    );
  }

  void _windows(Canvas canvas, Size size, ui.Image glow, double level) {
    final descriptor = frame.descriptor;
    final windows = descriptor.windows;
    final reference = descriptor.referenceSize;
    final rect = frame.imageRect(size);
    final scale = rect.width / reference.width;
    final visibleLeft = -rect.left / scale;
    final visibleRight = (size.width - rect.left) / scale;
    final tier = frame.tier;
    final stride = tier.windowStride;
    final hz = tier.lightFlickerHz;
    final capacity = (windows.length / stride).ceil();
    final transforms = Float32List(capacity * 4);
    final rects = Float32List(capacity * 4);
    final colors = Int32List(capacity);
    final cellSize = glow.width.toDouble();
    var n = 0;
    for (var i = 0; i < windows.length; i += stride) {
      final window = windows[i];
      if (window.right < visibleLeft || window.left > visibleRight) continue;
      final seed = SceneNoise.seeds[i];
      // Independent, slow fades: occupied floors glow steadily while some
      // rooms dim and brighten. The skyline never flashes as one block.
      final lit = brightness(
        t: clock.t,
        hz: hz,
        rateSeed: seed[2],
        phaseSeed: seed[0],
      );
      final warm = Color.lerp(
        const Color(0xFFFFD49A),
        const Color(0xFFFFF1D2),
        seed[3],
      )!;
      final center = Offset(
        rect.left + window.center.dx * scale,
        rect.top + window.center.dy * scale,
      );
      // The glow core covers the window; its falloff is the light spill.
      final diameter = math.max(window.width, window.height) * 2.6 * scale;
      final s = diameter / cellSize;
      final o = n * 4;
      transforms[o] = s;
      transforms[o + 1] = 0;
      transforms[o + 2] = center.dx - s * cellSize / 2;
      transforms[o + 3] = center.dy - s * cellSize / 2;
      rects[o] = 0;
      rects[o + 1] = 0;
      rects[o + 2] = cellSize;
      rects[o + 3] = glow.height.toDouble();
      colors[n] = tinted(warm.withValues(alpha: lit * level * .9)).toARGB32();
      n++;
    }
    windowEntriesDrawn = n;
    if (n == 0) return;
    canvas.drawRawAtlas(
      glow,
      Float32List.sublistView(transforms, 0, n * 4),
      Float32List.sublistView(rects, 0, n * 4),
      Int32List.sublistView(colors, 0, n),
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low,
    );
  }
}
