import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import 'scene_frame.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';
import 'scene_wind.dart';

const _tau = math.pi * 2;

/// Moonlight over the canopy and lake, and the lit windows of the skyline.
/// Every window is one entry of a single additive `drawRawAtlas` of the baked
/// glow sprite; the moonlight is that sprite stretched once over the scene.
/// No blur, gradient or offscreen layer per frame.
class NightLayerPainter extends SceneLayerPainter {
  NightLayerPainter(super.frame) : super(animated: drawsAnything(frame));

  /// Whether [frame] has moonlight, water reflections or lit windows to
  /// draw. By day in clear weather, or before the sprites are baked, it has
  /// none.
  @visibleForTesting
  static bool drawsAnything(SceneFrame frame) =>
      frame.sprites != null &&
      (frame.conditions.night ||
          _hasCar(frame) ||
          (waterReflectionLevel(frame.conditions.phase) > 0 &&
              _hasWater(frame)) ||
          (_lamps(frame) > 0 && _hasWindows(frame)));

  /// Lamps follow the light there is: on in a storm at noon, too.
  static double _lamps(SceneFrame frame) => frame.conditions.night
      ? lightLevel(frame.conditions.phase)
      : frame.mood?.lamps ?? lightLevel(frame.conditions.phase);

  static bool _hasCar(SceneFrame frame) =>
      frame.photographic &&
      frame.scene == AuthLandscapeScene.roadside &&
      frame.art?.carLights != null;

  static bool _hasWindows(SceneFrame frame) =>
      frame.photographic || frame.scene == AuthLandscapeScene.ecoCity;

  static bool _hasWater(SceneFrame frame) =>
      frame.photographic || frame.scene == AuthLandscapeScene.ecoCity;

  /// Strength of the sun's column of broken reflections on the water: none
  /// around noon (the plate's own water carries it), strongest over the low
  /// sun at sunrise and sunset, and the moon's full path at night. Dawn and
  /// dusk are partial, between the bright plate and the night exposure.
  @visibleForTesting
  static double waterReflectionLevel(SkyPhase phase) => switch (phase) {
    SkyPhase.day || SkyPhase.afternoon => 0,
    SkyPhase.sunrise => .55,
    SkyPhase.sunset => .7,
    SkyPhase.night => 1,
  };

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
    final mood = frame.mood;
    final waterLevel =
        waterReflectionLevel(conditions.phase) *
        (mood == null || conditions.night
            ? 1
            : mood.clear * (1 - mood.twilight * .7));
    if (waterLevel > 0 && _hasWater(frame)) {
      _waterReflections(canvas, size, sprites.glow, waterLevel);
    }
    if (conditions.night) _moonlight(canvas, size, sprites.glow);
    final level = _lamps(frame);
    if (level > 0 && _plateHasWindows) {
      _windows(canvas, size, sprites.glow, level);
    }
    if (level > .3) _boatLamps(canvas, size, sprites.glow, level);
    if (_hasCar(frame)) _car(canvas, size, sprites.glow);
  }

  // --- The parked car --------------------------------------------------------

  /// How far the tail lamps are on: whenever a driver would switch the lights
  /// on, so at dusk, at night and in fog, drizzle, rain or a storm.
  @visibleForTesting
  static double tailLevel(AtmosphereConditions conditions, double lamps) =>
      conditions.night || conditions.wet || conditions.kind == SkyWeather.fog
      ? 1
      : (lamps * 1.6).clamp(0.0, 1.0);

  /// Whether the hazard lamps blink: in rain, fog and storms.
  @visibleForTesting
  static bool hazard(AtmosphereConditions conditions) =>
      conditions.storm ||
      conditions.kind == SkyWeather.rain ||
      conditions.kind == SkyWeather.fog;

  /// The driver's foot on the brake at [t] seconds: ten seconds on, five off.
  @visibleForTesting
  static double brake(double t) {
    final at = t % 15;
    return (at / .10).clamp(0.0, 1.0) * (1 - ((at - 10) / .18).clamp(0.0, 1.0));
  }

  /// The hazard relay at [t] seconds: 80 flashes a minute, as the rules for
  /// cars ask for, with the short glow of a bulb. Well below the three a
  /// second that can harm.
  @visibleForTesting
  static double blink(double t) {
    final at = (t * 80 / 60) % 1;
    return (at / .07).clamp(0.0, 1.0) * (1 - ((at - .5) / .12).clamp(0.0, 1.0));
  }

  /// Where the three rows of the light sheet lie, in reference pixels.
  static const _lampArea = Rect.fromLTRB(1420, 806, 1556, 890);
  static const _roadArea = Rect.fromLTRB(1410, 898, 1556, 960);
  static const _lampScale = 3.0;

  /// Height of the third brake lamp in [_lampArea].
  static const _thirdLamp = 14.0;

  void _car(Canvas canvas, Size size, ui.Image glow) {
    final sheet = frame.art!.carLights!;
    final area = windowRect(frame, size, _roadArea.expandToInclude(_lampArea));
    if (!area.overlaps(Offset.zero & size)) return;
    final night = conditions.night;
    final tail = tailLevel(conditions, _lamps(frame));
    // Without motion the lamps simply stay on.
    final foot = animate ? brake(clock.t) : 1.0;
    final flash = !hazard(conditions)
        ? 0.0
        : animate
        ? blink(clock.t)
        : 1.0;
    final fog = (frame.mood?.fog ?? 0).clamp(0.0, 1.0);
    final wet = frame.mood?.wet ?? (conditions.wet ? 1.0 : 0.0);
    // In bright light a lamp shows, but lights nothing around it.
    final dark = night
        ? 1.0
        : (1.15 - (frame.mood?.exposure ?? 1)).clamp(.18, 1.0);

    void piece(Rect plate, double row, Color? colour, double alpha) {
      if (alpha <= .01) return;
      final from = Rect.fromLTWH(
        0,
        row,
        plate.width * _lampScale,
        plate.height * _lampScale,
      );
      canvas.drawImageRect(
        sheet,
        from,
        windowRect(frame, size, plate),
        Paint()
          ..filterQuality = FilterQuality.medium
          ..blendMode = colour == null ? BlendMode.srcOver : BlendMode.plus
          ..colorFilter = ColorFilter.mode(
            (colour ?? const Color(0xFFFFFFFF)).withValues(alpha: alpha),
            BlendMode.modulate,
          ),
      );
    }

    void halo(double x, double y, double width, Color colour, double alpha) {
      if (alpha <= .01) return;
      canvas.drawImageRect(
        glow,
        Rect.fromLTWH(0, 0, glow.width.toDouble(), glow.height.toDouble()),
        windowRect(
          frame,
          size,
          Rect.fromCenter(
            center: Offset(x, y),
            width: width * (1 + fog * .8),
            height: width * .72 * (1 + fog * .8),
          ),
        ),
        Paint()
          ..blendMode = BlendMode.plus
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            colour.withValues(alpha: alpha),
            BlendMode.modulate,
          ),
      );
    }

    const red = Color(0xFFFF2A1A);
    const amber = Color(0xFFFF9A1F);
    // Light on the road first: a wet road mirrors it.
    const road = 84 * _lampScale * 2 + 2;
    final mirror = (.16 + wet * .50) * dark;
    if (!lite) {
      piece(_roadArea, road, red, (tail * .45 + foot * .55) * mirror);
      piece(_roadArea, road, amber, flash * mirror);
    }
    // The photograph of the night has its tail lamps on already.
    final steady = night ? 0.0 : tail * .62;
    final lit = math.max(steady, foot * (night ? .55 : 1));
    final split = _lampArea.top + _thirdLamp;
    piece(
      Rect.fromLTRB(_lampArea.left, split, _lampArea.right, _lampArea.bottom),
      _thirdLamp * _lampScale,
      null,
      lit,
    );
    piece(
      Rect.fromLTRB(_lampArea.left, _lampArea.top, _lampArea.right, split),
      0,
      null,
      foot,
    );
    final shine = (tail * .16 + foot * .30) * dark;
    halo(1443, 844, 74, red, shine);
    halo(1527, 844, 74, red, shine);
    halo(1486, 815, 40, red, foot * .22 * dark);
    if (flash > 0) {
      piece(_lampArea, 84 * _lampScale + 1, null, flash);
      halo(1436, 844, 96, amber, flash * .62 * math.max(dark, .4));
      halo(1534, 844, 96, amber, flash * .62 * math.max(dark, .4));
    }
  }

  // --- Boats -----------------------------------------------------------------

  /// Lanterns on the boats and their broken light on the water.
  void _boatLamps(Canvas canvas, Size size, ui.Image glow, double level) {
    final camera = frame.descriptor.camera;
    final models = frame.models;
    if (camera == null || models == null) return;
    final cell = Rect.fromLTWH(
      0,
      0,
      glow.width.toDouble(),
      glow.height.toDouble(),
    );
    void light(Rect plate, Color colour, double alpha) => canvas.drawImageRect(
      glow,
      cell,
      windowRect(frame, size, plate),
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(
          colour.withValues(alpha: alpha * level),
          BlendMode.modulate,
        ),
    );
    const warm = Color(0xFFFFC27A);
    for (final (i, (at, water, scale)) in models.lamps(camera).indexed) {
      light(
        Rect.fromCenter(center: at, width: scale * 3.6, height: scale * 3.6),
        warm,
        .34,
      );
      light(
        Rect.fromCenter(center: at, width: scale * .7, height: scale * .7),
        const Color(0xFFFFF0D0),
        .95,
      );
      // Four dashes that wander with the ripples.
      for (var k = 0; k < 4; k++) {
        final y = water + scale * (.5 + k * 1.05);
        final x =
            at.dx +
            math.sin(clock.t * (1.4 + k * .3) + k * 2 + i) * scale * .22;
        light(
          Rect.fromCenter(
            center: Offset(x, y),
            width: scale * (1.0 + k * .16),
            height: scale * .62,
          ),
          warm,
          (.55 - k * .11) *
              (.75 + .25 * math.sin(clock.t * 2.6 + k * 1.9 + i * 1.3)),
        );
      }
    }
  }

  /// Broken light reflections on the lake: the moon's path at night and the
  /// low sun's at dawn and dusk. Each reflection is a thin horizontal smear
  /// of the baked glow sprite, drifting with the scene wind and gently
  /// flickering. At night one stronger smear sits on the window reflections
  /// the plate already carries. All smears are clipped to the lake mask, so
  /// they cannot spill onto the shore, and drawn in one raw-atlas call.
  void _waterReflections(
    Canvas canvas,
    Size size,
    ui.Image glow,
    double level,
  ) {
    final rect = frame.imageRect(size);
    final reference = frame.descriptor.referenceSize;
    final sx = rect.width / reference.width;
    final sy = rect.height / reference.height;
    final lakeBounds = frame.descriptor.lake.getBounds();
    final visibleLeft = -rect.left / sx;
    final visibleRight = (size.width - rect.left) / sx;
    final tier = frame.tier;
    final hz = tier.lightFlickerHz;
    final night = conditions.night;
    final visible =
        (1 - conditions.cloudCover * .9) * (conditions.storm ? .28 : 1);
    final capacity = particleCount(48);
    final transforms = Float32List(capacity * 4);
    final rects = Float32List(capacity * 4);
    final colors = Int32List(capacity);
    final cell = glow.width.toDouble();
    var n = 0;

    void add(double x, double y, double width, double height, Color color) {
      final s = height / cell;
      final cx = rect.left + x * sx;
      final cy = rect.top + y * sy;
      // Cover the window's glow core and spill; then squash horizontally.
      final o = n * 4;
      transforms[o] = s * (width / height);
      transforms[o + 1] = 0;
      transforms[o + 2] = cx - s * (width / height) * cell / 2;
      transforms[o + 3] = cy - s * cell / 2;
      rects[o] = 0;
      rects[o + 1] = 0;
      rects[o + 2] = cell;
      rects[o + 3] = glow.height.toDouble();
      colors[n] = tinted(color).toARGB32();
      n++;
    }

    // The sun or moon column: short horizontal dashes on a vertical track
    // under the celestial body, brightest near the far shore.
    if (photographic || scene == AuthLandscapeScene.ecoCity) {
      final p = conditions.sunProgress;
      final columnX = scene == AuthLandscapeScene.ecoCity
          ? reference.width * .36
          : night
          ? reference.width * .36
          : frame.mood != null
          ? reference.width * frame.mood!.sunU
          : reference.width *
                (.30 + (1 - (p - .5).abs() * 2).clamp(0.0, 1.0) * .22);
      final top = lakeBounds.top + lakeBounds.height * .12;
      final bottom = lakeBounds.bottom - lakeBounds.height * .06;
      // No moon and no sun behind a closed deck, so no path either.
      final count = (frame.mood?.deck ?? 0) > .6
          ? 0
          : math.min(capacity - n, particleCount(30));
      for (var i = 0; i < count; i++) {
        final seed = SceneNoise.seeds[300 + i];
        final depth = (i + seed[1]) / count;
        final y = top + depth * (bottom - top);
        if (y < lakeBounds.top || y > lakeBounds.bottom) continue;
        final flicker = brightness(
          t: clock.t,
          hz: hz,
          rateSeed: seed[2],
          phaseSeed: seed[0],
        );
        final drift =
            math.sin(clock.t * (.5 + seed[3]) + seed[0] * _tau) *
                (4 + depth * 10) +
            SceneWind.direction * clock.wind * .04 * (0.3 + depth);
        final x = columnX + drift;
        if (x < visibleLeft - 80 || x > visibleRight + 80) continue;
        final w = (14 + seed[4] * 26) * (0.6 + depth * 1.1);
        final h = 1.4 + depth * 2.6;
        final nearFade = 1 - depth * .55;
        final light = night
            ? const Color(0xFFBFD4EC)
            : conditions.phase == SkyPhase.sunrise
            ? const Color(0xFFFFE2B8)
            : const Color(0xFFFFC890);
        add(
          x,
          y,
          w,
          h,
          light.withValues(
            alpha: level * visible * nearFade * .22 * (.45 + flicker * .55),
          ),
        );
      }
    }

    // At night the skyline's lit windows mirror into the water as short
    // dashes under each window, like the photograph's own smeared lights.
    if (night && _plateHasWindows) {
      final windows = frame.descriptor.windows;
      final stride = tier.windowStride;
      for (var i = 0; i < windows.length && n < capacity; i += stride) {
        final window = windows[i];
        if (window.right < visibleLeft || window.left > visibleRight) {
          continue;
        }
        final seed = SceneNoise.seeds[i];
        final flicker = brightness(
          t: clock.t,
          hz: hz,
          rateSeed: seed[2],
          phaseSeed: seed[0],
        );
        final x =
            window.center.dx + math.sin(clock.t * .7 + seed[0] * _tau) * 3;
        final warm = Color.lerp(
          const Color(0xFFFFD49A),
          const Color(0xFFFFF1D2),
          seed[3],
        )!;
        for (var k = 0; k < 3 && n < capacity; k++) {
          final depth = k / 3;
          final y =
              lakeBounds.top +
              6 +
              depth * lakeBounds.height * .30 +
              seed[5] * 4;
          if (y > lakeBounds.bottom) break;
          add(
            x,
            y,
            (8 + seed[6] * 14) * (1 - depth * .5),
            1.2 + depth * 1.8,
            warm.withValues(
              alpha: level * visible * (1 - depth) * .30 * flicker,
            ),
          );
        }
      }
    }

    if (n == 0) return;
    canvas.save();
    canvas.clipPath(_lakeCanvasPath(rect));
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
    canvas.restore();
  }

  /// The lake mask scaled from reference coordinates onto the canvas, under
  /// the same cover fit as the plate.
  Path _lakeCanvasPath(Rect rect) {
    final reference = frame.descriptor.referenceSize;
    final sx = rect.width / reference.width;
    final sy = rect.height / reference.height;
    return frame.descriptor.lake.transform(
      Float64List.fromList([
        sx, 0, 0, 0, //
        0, sy, 0, 0, //
        0, 0, 1, 0, //
        rect.left, rect.top, 0, 1,
      ]),
    );
  }

  /// A faint cool wash under the moon, over the canopy and the lake.
  void _moonlight(Canvas canvas, Size size, ui.Image glow) {
    if ((frame.mood?.deck ?? 0) > .6) return;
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

  /// A lit window under a daylight sky covers what is behind it; only in the
  /// dark does its light add up.
  bool get _byDay => (frame.mood?.exposure ?? 0) > .5 && !conditions.night;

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
    final fog = _byDay ? frame.mood!.fog.clamp(0.0, 1.0) : 0.0;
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
      final diameter =
          math.max(window.width, window.height) *
          (_byDay ? 3.2 + fog * 1.8 : 2.8) *
          scale;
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
      final colour = (_byDay ? const Color(0xFFFFC37A) : warm).withValues(
        // Fog spreads the light instead of swallowing it.
        alpha: ((_byDay ? .35 + lit * .65 : lit) * level * (1 - fog * .25))
            .clamp(0.0, 1.0),
      );
      colors[n] = (frame.mood == null ? tinted(colour) : colour).toARGB32();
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
        ..blendMode = _byDay ? BlendMode.srcOver : BlendMode.plus
        ..filterQuality = FilterQuality.low,
    );
  }
}
