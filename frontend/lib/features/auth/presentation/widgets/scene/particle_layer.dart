import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'canopy_layer.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';
import 'scene_sprites.dart';
import 'scene_wind.dart';

const _tau = math.pi * 2;

/// Wind streaks, falling leaves carried by the shared wind and the leaves
/// rocking on the canopy edge. Two `drawAtlas` calls: streaks, then leaves.
class ParticleLayerPainter extends SceneLayerPainter {
  ParticleLayerPainter(super.frame);

  /// Streak entries in the last painted frame's atlas call.
  @visibleForTesting
  int streakEntriesDrawn = 0;

  /// Leaf entries (tree-edge and falling) in the last painted frame's atlas
  /// call.
  @visibleForTesting
  int leafEntriesDrawn = 0;

  /// Longest streak; the wrap leaves room for a whole streak off each edge.
  static const _maxStreak = 280.0;

  /// Height at which streak [index] crosses the middle of a [size] canvas.
  /// Even streaks run through the cloud band (top 35%) so they visibly
  /// sweep across the clouds; odd ones spread over the rest of the view.
  @visibleForTesting
  static double streakMidY({required int index, required Size size}) {
    final s = SceneNoise.seeds[220 + index];
    return size.height * (index.isEven ? .04 + s[1] * .27 : .10 + s[1] * .75);
  }

  /// Head of streak [index] after the air has travelled [wind]. Streaks run
  /// left to right three to four times faster than the clouds, sloping
  /// gently down with the wind, and wrap from the right edge to the left.
  @visibleForTesting
  static Offset streakPosition({
    required int index,
    required double wind,
    required Size size,
  }) {
    final s = SceneNoise.seeds[220 + index];
    final span = size.width + _maxStreak * 2;
    final x =
        (s[0] * span + wind * (3 + s[3]) * SceneWind.direction) % span -
        _maxStreak;
    return Offset(
      x,
      streakMidY(index: index, size: size) +
          (x - size.width / 2) * SceneWind.slope,
    );
  }

  /// Opacity of a streak: strongest at the gust's peak, faint in the calm
  /// between, and a little stronger in a stronger wind.
  @visibleForTesting
  static double streakAlpha({
    required double gust,
    required double windSpeed,
    required double seed,
  }) {
    final swell = ((gust - .22) / .78).clamp(0.0, 1.0);
    final strength = (.10 + windSpeed / 160).clamp(.10, .34);
    return strength * (.15 + .85 * swell) * (.65 + .35 * seed);
  }

  @override
  void paintLayer(Canvas canvas, Size size) {
    streakEntriesDrawn = 0;
    leafEntriesDrawn = 0;
    if (quality == SceneQuality.still) return;
    final sprites = frame.sprites;
    if (sprites == null) return;
    _sunlight(canvas, size, sprites.glow);
    _streaks(canvas, size, sprites.streak);
    _leaves(canvas, size, sprites.leafAtlas);
  }

  /// How much direct sun reaches the scene: none at night or under a grey
  /// sky, warm and long at dawn and dusk.
  @visibleForTesting
  static double sunlight(AtmosphereConditions conditions) {
    if (conditions.night ||
        conditions.wet ||
        conditions.kind == SkyWeather.overcast ||
        conditions.kind == SkyWeather.fog ||
        conditions.kind == SkyWeather.snow) {
      return 0;
    }
    return (1 - conditions.cloudCover * .55).clamp(0.0, 1.0);
  }

  static const _shafts = 6;
  static const _motes = 30;

  /// Light shafts from the photographed sun, its breathing bloom, and motes
  /// of pollen that catch it. One vertex mesh and one atlas, both additive.
  void _sunlight(Canvas canvas, Size size, ui.Image glow) {
    final sun = frame.descriptor.sun;
    final level = sunlight(conditions);
    if (!photographic || sun == null || level <= 0) return;
    final rect = frame.imageRect(size);
    final scale = rect.width / frame.descriptor.referenceSize.width;
    final origin = rect.topLeft + sun * scale;
    final mood = frame.mood;
    // A low sun stands elsewhere; the shafts belong to the photographed one.
    final low = (mood?.burst ?? 0) > .3;
    final warm = low ? mood!.glow : tinted(const Color(0xFFFFE9BC));
    final t = clock.t;
    if (!lite && !low) {
      final (from, to) = frame.descriptor.shafts;
      // Bright along the middle, clear at both sides and at both ends, so a
      // shaft reads as lit air and never as a line.
      const across = [0.0, .55, 1.0, .55, 0.0];
      const along = [(.05, 0.0), (.24, 1.0), (.58, .5), (1.0, 0.0)];
      const quads = _shafts * 4 * 3;
      final positions = Float32List(quads * 12);
      final colors = Int32List(quads * 6);
      var p = 0;
      var c = 0;
      void vertex(Offset at, double alpha) {
        positions[p++] = at.dx;
        positions[p++] = at.dy;
        colors[c++] = warm.withValues(alpha: alpha).toARGB32();
      }

      for (var i = 0; i < _shafts; i++) {
        final s = SceneNoise.seeds[260 + i];
        // Leaves open and close each gap slowly; the fan itself holds still.
        final open = .5 + .5 * math.sin(t * (.16 + s[0] * .14) + s[1] * _tau);
        final angle =
            from +
            (to - from) * (i + .2 + s[2] * .6) / _shafts +
            math.sin(t * .05 + i) * .012;
        final spread = .055 + s[3] * .06;
        final reach = (620 + s[4] * 420) * scale;
        final alpha = level * (.03 + .11 * open);
        void corner(int ray, int ring) {
          final a = angle + spread * (ray / 2 - 1);
          final (distance, fade) = along[ring];
          vertex(
            origin + Offset(math.cos(a), math.sin(a)) * reach * distance,
            alpha * across[ray] * fade,
          );
        }

        for (var ray = 0; ray < 4; ray++) {
          for (var ring = 0; ring < 3; ring++) {
            corner(ray, ring);
            corner(ray + 1, ring);
            corner(ray + 1, ring + 1);
            corner(ray, ring);
            corner(ray + 1, ring + 1);
            corner(ray, ring + 1);
          }
        }
      }
      final mesh = ui.Vertices.raw(
        ui.VertexMode.triangles,
        positions,
        colors: colors,
      );
      canvas.drawVertices(
        mesh,
        BlendMode.dst,
        Paint()..blendMode = BlendMode.plus,
      );
      mesh.dispose();
    }
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final tints = <Color>[];
    final cell = glow.width.toDouble();
    void spot(Offset at, double radius, double alpha) {
      transforms.add(
        RSTransform.fromComponents(
          rotation: 0,
          scale: radius * 2 / cell,
          anchorX: cell / 2,
          anchorY: cell / 2,
          translateX: at.dx,
          translateY: at.dy,
        ),
      );
      rects.add(Rect.fromLTWH(0, 0, cell, glow.height.toDouble()));
      tints.add(warm.withValues(alpha: alpha.clamp(0.0, 1.0)));
    }

    spot(
      low
          ? rect.topLeft +
                Offset(
                  mood!.sunU * rect.width,
                  (frame.descriptor.camera?.horizon ?? 650) * scale -
                      34 * scale,
                )
          : origin,
      ((low ? 210 : 150) + math.sin(t * .42) * 14) * scale,
      level *
          (low ? .8 * (1 - mood!.twilight) : 1) *
          (.30 + math.sin(t * .9) * .05 + math.sin(t * 2.3) * .03),
    );
    for (var i = 0; i < particleCount(_motes); i++) {
      final s = SceneNoise.seeds[280 + i];
      final x =
          (s[0] * size.width + clock.wind * (.10 + s[2] * .14)) % size.width;
      final y =
          size.height * (.30 + s[1] * .62) +
          math.sin(t * (.22 + s[3] * .2) + s[4] * _tau) * 22;
      final twinkle = math.pow(
        .5 + .5 * math.sin(t * (.5 + s[5]) + s[6] * _tau),
        3,
      );
      spot(
        Offset(x, y),
        1.8 + s[7] * 3.2,
        level * twinkle * .75 * (1 - (mood?.twilight ?? 0)),
      );
    }
    canvas.drawAtlas(
      glow,
      transforms,
      rects,
      tints,
      BlendMode.modulate,
      null,
      Paint()
        ..blendMode = BlendMode.plus
        ..filterQuality = FilterQuality.low,
    );
  }

  /// Passing veils of air: one baked tapered stroke per streak, all in one
  /// `drawAtlas` call, tinted and faded through the atlas colours.
  void _streaks(Canvas canvas, Size size, ui.Image streak) {
    final count = frame.tier.streakCount;
    if (count == 0) return;
    final speed = conditions.current?.windSpeed ?? 2;
    final rotation = math.atan(SceneWind.slope);
    final cell = Rect.fromLTWH(
      0,
      0,
      streak.width.toDouble(),
      streak.height.toDouble(),
    );
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[220 + i];
      final head = streakPosition(index: i, wind: clock.wind, size: size);
      final length = 110 + s[2] * (_maxStreak - 110);
      transforms.add(
        RSTransform.fromComponents(
          rotation: rotation,
          scale: length / cell.width,
          // The sprite's bright end is its head; the tail trails upwind.
          anchorX: cell.width,
          anchorY: cell.height / 2,
          translateX: head.dx,
          translateY: head.dy,
        ),
      );
      rects.add(cell);
      // Pale only: a dark streak over the sky reads as a scratch.
      final color = conditions.night
          ? const Color(0xFFD4E6EF)
          : const Color(0xFFF3FAFC);
      colors.add(
        color.withValues(
          alpha: streakAlpha(gust: clock.gust, windSpeed: speed, seed: s[4]),
        ),
      );
    }
    canvas.drawAtlas(
      streak,
      transforms,
      rects,
      tintedAll(colors),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
    streakEntriesDrawn = count;
  }

  /// Falling leaves on a [size] canvas: today's weather rules (3 in snow,
  /// 24 in rain, 46 on wide and 27 on narrow screens) scaled by the tier.
  @visibleForTesting
  int fallingLeafCount(Size size) => math.min(
    particleCount(
      conditions.kind == SkyWeather.snow
          ? 3
          // A storm tears leaves off; in steady rain they are heavy and only
          // a few come down.
          : conditions.storm
          ? 34
          : conditions.wet
          ? 9
          : conditions.kind == SkyWeather.fog
          ? 12
          : size.width > 900
          ? 46
          : 27,
    ),
    frame.tier.fallingLeafCap,
  );

  /// Leaves hanging on the canopy edge: the first `tier.treeLeaves` of the
  /// scene's anchors, on the photographic plates only.
  @visibleForTesting
  int get treeLeafCount => photographic
      ? math.min(frame.tier.treeLeaves, frame.descriptor.treeLeafAnchors.length)
      : 0;

  /// Rocking amplitude of a tree-edge leaf: up to ±.35 rad in a full gust,
  /// about half of that in the calm between gusts (gust .22).
  /// A gale doubles it.
  static double treeLeafRock(double gust, [double force = 0]) =>
      .35 * (.3 + .7 * gust) * (1 + force);

  /// One transform per leaf of the leaf atlas call, in draw order: the
  /// [treeLeafCount] tree-edge leaves in anchor order, then the falling
  /// leaves from the farthest (highest index) to the nearest (index 0).
  /// Falling leaves are anchored at their cell centre, tree-edge leaves at
  /// their stem ([SceneSprites.leafStem]). When [flips] is given, each
  /// leaf's signed width factor (the cosine of its turn) is appended to it.
  @visibleForTesting
  List<RSTransform> leafTransforms(Size size, {List<double>? flips}) {
    final transforms = <RSTransform>[];
    final trees = treeLeafCount;
    if (trees > 0) {
      final descriptor = frame.descriptor;
      final reference = descriptor.referenceSize;
      final rect = frame.imageRect(size);
      final sx = rect.width / reference.width;
      final sy = rect.height / reference.height;
      // Where the canopy mesh sways, the leaves ride on it; at lite the mesh
      // is off and the rocking leaves are the foliage's only motion.
      final follow = animate && frame.tier.canopyColumns > 0;
      final lean =
          -SceneWind.direction * (.18 + clock.force * .55) * clock.gust;
      for (var i = 0; i < trees; i++) {
        final s = SceneNoise.seeds[300 + i];
        final u = descriptor.treeLeafAnchors[i].dx / reference.width;
        final v = descriptor.treeLeafAnchors[i].dy / reference.height;
        final sway = follow
            ? CanopyLayerPainter.displacementAt(
                scene,
                u,
                v,
                clock.sway,
                clock.gust,
                clock.force,
              )
            : Offset.zero;
        final rock =
            math.sin(clock.sway * (1.7 + s[0] * 1.3) + s[1] * _tau) *
            treeLeafRock(clock.gust, clock.force);
        final stem = SceneSprites.leafStem(i % 3);
        transforms.add(
          RSTransform.fromComponents(
            // Turned by π so the leaf hangs from its stem.
            rotation: math.pi + (s[2] - .5) * .8 + lean + rock,
            scale: (10 + s[5] * 4) * (sx + sy) / 2 / SceneSprites.leafUnit,
            anchorX: stem.dx,
            anchorY: stem.dy,
            translateX: rect.left + u * rect.width + sway.dx * sx,
            translateY: rect.top + v * rect.height + sway.dy * sy,
          ),
        );
        // A gust twists the leaf part way edge-on and back.
        flips?.add(
          1 -
              .55 *
                  clock.gust *
                  (.5 +
                      .5 *
                          math.sin(clock.t * (2.4 + s[3] * 1.6) + s[4] * _tau)),
        );
      }
    }
    final count = fallingLeafCount(size);
    for (var i = count - 1; i >= 0; i--) {
      final s = SceneNoise.seeds[250 + i];
      final near = i < 3;
      final depth = near ? 1.0 : .30 + s[2] * .5;
      final spanX = size.width + 90;
      final spanY = size.height + 100;
      final speed = conditions.current?.windSpeed ?? 2;
      final x =
          (s[0] * spanX +
                  // Flutter stays smaller than advection, so a leaf can roll
                  // and tumble without travelling against the breeze.
                  AuthSceneMotion.leafDrift(clock.wind, depth, s[4] * _tau)) %
              spanX -
          45;
      final y =
          (s[1] * spanY +
                  clock.t * (12 + depth * 23) -
                  math.sin(clock.t * .8 + s[3] * _tau) *
                      clock.gust *
                      (15 + speed * 2)) %
              spanY -
          50;
      final radius = near ? 18 + s[5] * 6 : 5 + s[5] * 10;
      transforms.add(
        RSTransform.fromComponents(
          // Rocks side to side while slowly spinning.
          rotation:
              s[6] * _tau +
              math.sin(clock.sway * .65 + s[3] * 4) * .9 +
              clock.sway * .22,
          scale: radius / SceneSprites.leafUnit,
          anchorX: 32,
          anchorY: 32,
          translateX: x,
          translateY: y,
        ),
      );
      final flip = math.cos(clock.sway * (1.1 + s[3]) + s[4] * _tau);
      flips?.add(flip.abs() < .09 ? .09 * (flip < 0 ? -1 : 1) : flip);
    }
    return transforms;
  }

  /// Falling and tree-edge leaves in one `drawAtlas` call. Atlas colours
  /// tint the grey leaf: green by day, dimmed at night and in a storm, and
  /// darker while a tumbling leaf shows its underside.
  void _leaves(Canvas canvas, Size size, ui.Image atlas) {
    final flips = <double>[];
    final transforms = leafTransforms(size, flips: flips);
    if (transforms.isEmpty) return;
    final trees = treeLeafCount;
    final falling = transforms.length - trees;
    final dim = conditions.night
        ? .46
        : conditions.storm && frame.mood == null
        ? .23
        : 0.0;
    // The canopy on the night plates is nearly black; hanging leaves sink
    // into it instead of glowing at its edge.
    final treeDim = conditions.night ? .78 : dim;
    const shade = Color(0xFF112934);
    // Without direct sun leaves lose their yellow, as the canopy does.
    final mood = frame.mood;
    final soft = mood == null ? 0.0 : 1 - mood.saturation;
    Color green(Color c) {
      if (soft <= 0) return c;
      final grey = c.computeLuminance() * .55 + .10;
      return Color.lerp(
        c,
        Color.from(alpha: 1, red: grey * .8, green: grey, blue: grey * .9),
        soft,
      )!;
    }

    final rects = <Rect>[];
    final colors = <Color>[];
    for (var k = 0; k < transforms.length; k++) {
      final flip = flips[k];
      final stage = SceneSprites.leafFlipStage(flip);
      if (k < trees) {
        final s = SceneNoise.seeds[300 + k];
        rects.add(SceneSprites.leafCell(k % 3, stage));
        // Sunlit yellow-green to shaded green, as on the photographed tree.
        final base = Color.lerp(
          const Color(0xFFC2D04A),
          const Color(0xFF62852A),
          s[6],
        )!;
        colors.add(Color.lerp(green(base), shade, treeDim)!);
      } else {
        final index = falling - 1 - (k - trees);
        final s = SceneNoise.seeds[250 + index];
        rects.add(SceneSprites.leafCell(index % 3, stage));
        final base = Color.lerp(
          const Color(0xFF7AB94E),
          const Color(0xFF4E9440),
          s[7],
        )!;
        colors.add(Color.lerp(green(base), shade, dim + (flip < 0 ? .12 : 0))!);
      }
    }
    canvas.drawAtlas(
      atlas,
      transforms,
      rects,
      tintedAll(colors),
      BlendMode.modulate,
      null,
      // Far leaves shrink to a fifth of the cell: mipmaps keep them steady.
      Paint()..filterQuality = FilterQuality.medium,
    );
    leafEntriesDrawn = transforms.length;
  }
}
