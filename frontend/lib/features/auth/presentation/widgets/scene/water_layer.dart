import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'scene_art.dart';
import 'scene_clock.dart';
import 'scene_layers.dart';
import 'scene_models.dart';
import 'scene_wind.dart';

/// Lake ripples and the moon or sun path, ducks with their wakes, and the car
/// exhaust. Everything is drawn in the plate's reference coordinates from
/// baked images: two tiled ripple rects and at most three `drawAtlas` calls
/// (glints, ducks, exhaust) per frame, with no blur and no offscreen layer.
class WaterLayerPainter extends SceneLayerPainter {
  WaterLayerPainter(super.frame, {this.duckImage, this.plate});

  /// The mallard sheet; ducks are skipped until it has loaded.
  final ui.Image? duckImage;

  /// The photograph the water program refracts; without it the lake stays
  /// the still picture below.
  final ui.Image? plate;

  /// Ripple tile size per layer, in reference units per tile pixel. Squashed
  /// vertically so crests read as horizontal wavelets seen at a low angle.
  static const _rippleScale = [Offset(1.6, .16), Offset(2.4, .24)];
  static const _rippleAlpha = [.13, .08];
  static const _rippleSpeed = .35;

  /// One cached shader per ripple layer for each tile image.
  static final _rippleShaders = Expando<List<ui.ImageShader>>();

  /// Scroll of ripple [layer] in reference units. Water follows the wind
  /// left to right with a slight downward slope; the second layer runs at
  /// 0.6x speed, on a flatter slope and from an offset phase. Not wrapped.
  @visibleForTesting
  static Offset rippleOffset(SceneClock clock, int layer) {
    final travel =
        SceneWind.direction * clock.wind * _rippleSpeed * (layer == 0 ? 1 : .6);
    final slope = SceneWind.slope * (layer == 0 ? 1 : .5);
    return Offset(travel, travel.abs() * slope) +
        (layer == 0 ? Offset.zero : const Offset(57, 23));
  }

  @override
  void paintLayer(Canvas canvas, Size size) {
    // A still frame keeps the glints under the moon or low sun; the policy
    // gives it no ripples and no ducks, and lite tiers have no exhaust.
    // The illustrated maintenance plate has water too, but no mallards.
    if (!photographic && scene != AuthLandscapeScene.ecoCity) return;
    final reference = frame.descriptor.referenceSize;
    final rect = frame.imageRect(size);
    final visible = Rect.fromLTRB(
      (-rect.left / rect.width * reference.width).clamp(0.0, reference.width),
      (-rect.top / rect.height * reference.height).clamp(0.0, reference.height),
      ((size.width - rect.left) / rect.width * reference.width).clamp(
        0.0,
        reference.width,
      ),
      ((size.height - rect.top) / rect.height * reference.height).clamp(
        0.0,
        reference.height,
      ),
    );
    final lake = frame.descriptor.lake;
    final water = lake.getBounds().intersect(visible);
    if (water.isEmpty) return;
    final sprites = frame.sprites;
    if (photographic) _surface(canvas, size, rect);
    canvas.save();
    canvas.translate(rect.left, rect.top);
    canvas.scale(rect.width / reference.width, rect.height / reference.height);
    canvas.save();
    canvas.clipPath(lake);
    if (sprites != null) {
      // The photographic lake already has detailed water. A rectangular
      // moving texture clipped to the hand-drawn shore makes an obvious
      // diagonal edge against the photographed trees. Keep the extra tiled
      // ripples on the illustrated city scene only; duck wakes stay local.
      if (!photographic) {
        _ripples(canvas, sprites.rippleTile, water);
      }
      _glints(canvas, sprites.glint);
    }
    canvas.restore();
    // Masts rise above the shoreline, so bodies are outside the lake clip;
    // only wakes and mirror images are held inside it.
    if (photographic) {
      frame.models?.paintWater(canvas, lake);
    }
    canvas.save();
    canvas.clipPath(lake);
    if (photographic && duckImage != null && frame.models == null) {
      _ducks(canvas, duckImage!, sprites?.wake, visible);
    }
    canvas.restore();
    if (sprites != null &&
        !lite &&
        photographic &&
        scene == AuthLandscapeScene.roadside &&
        visible.left <= AuthLandscapeGeometry.tailpipe.dx + 80 &&
        visible.right >= AuthLandscapeGeometry.tailpipe.dx - 80) {
      _exhaust(canvas, sprites.glow);
    }
    canvas.restore();
  }

  static final _programShaders = Expando<ui.FragmentShader>();

  /// The first plate row the water program draws: cloud shadows start on the
  /// hills above the far shore.
  static const _surfaceTop = .575;

  /// The photographed lake refracted by moving waves, with fresnel sky,
  /// sun glitter, caustics at the shore and cloud shadows. One quad.
  void _surface(Canvas canvas, Size size, Rect plateRect) {
    final photo = plate;
    final art = frame.art;
    final program = art?.water;
    final mask = art?.masks[scene];
    final noise = art?.noise;
    if (!frame.tier.shaders ||
        photo == null ||
        program == null ||
        mask == null ||
        noise == null) {
      return;
    }
    final area = Rect.fromLTRB(
      0,
      plateRect.top + plateRect.height * _surfaceTop,
      size.width,
      size.height,
    ).intersect(plateRect);
    if (area.isEmpty) return;
    final shader = (_programShaders[program] ??= program.fragmentShader())
      ..setFloats(surfaceUniforms(plateRect))
      ..setImageSampler(0, photo, filterQuality: FilterQuality.low)
      ..setImageSampler(1, mask, filterQuality: FilterQuality.low)
      ..setImageSampler(2, noise, filterQuality: FilterQuality.low);
    canvas.drawRect(area, Paint()..shader = shader);
  }

  /// Uniforms of `scene_water.frag` in declaration order.
  @visibleForTesting
  List<double> surfaceUniforms(Rect plateRect) {
    final night = conditions.night;
    final phase = conditions.phase;
    final low = phase == SkyPhase.sunrise || phase == SkyPhase.sunset;
    final grey =
        conditions.wet ||
        conditions.kind == SkyWeather.overcast ||
        conditions.kind == SkyWeather.fog ||
        conditions.kind == SkyWeather.snow;
    final mood = frame.mood;
    final clear =
        (mood?.clear ?? (grey ? 0.0 : 1.0)) * (1 - conditions.cloudCover * .6);
    final p = conditions.sunProgress;
    // The low sun and the moon keep the column of light the night layer
    // draws; by day the photographed sun decides.
    final sunU = low && mood != null
        ? mood.sunU
        : night
        ? .36
        : low
        ? .30 + (1 - (p - .5).abs() * 2).clamp(0.0, 1.0) * .22
        : (frame.descriptor.sun?.dx ?? 777) /
              frame.descriptor.referenceSize.width;
    final force = clock.force;
    final waves = .85 + force * 1.75;
    final camera = frame.descriptor.camera;
    return [
      plateRect.left, plateRect.top, plateRect.width, plateRect.height, //
      clock.t, clock.gust, clock.sky / plateRect.width * .52, waves,
      (camera?.horizon ?? 640) / frame.descriptor.referenceSize.height,
      sunU,
      clear *
          (night
              ? .30
              : low
              ? .55 * (1 - (mood?.twilight ?? 0) * .8)
              : .42),
      clear * (night || low ? 0 : .20),
      clear *
          (night || low
              ? .10
              : .22 + math.min(.2, conditions.cloudCover * .35)),
      night ? .7 : 1,
      // Crests start to break at about 30 km/h.
      ((force - .5) / .4).clamp(0.0, 1.0),
      (camera?.depth ?? 11000) / frame.descriptor.referenceSize.height,
      ...sceneRgb(
        night
            ? const Color(0xFFBFD4EC)
            : low
            ? mood?.glow ?? const Color(0xFFFFD6A0)
            : const Color(0xFFFFF6DF),
      ),
      ...sceneRgb(
        mood != null
            ? Color.lerp(mood.horizon, mood.haze, .4)!
            : night
            ? const Color(0xFF26395A)
            : grey
            ? const Color(0xFFAEBAC4)
            : low
            ? const Color(0xFFFFE2CF)
            : const Color(0xFFD3EBFF),
      ),
      ...sceneRgb(frame.plateTint),
    ];
  }

  void _ripples(Canvas canvas, ui.Image tile, Rect water) {
    final shaders = _rippleShaders[tile] ??= [
      for (final scale in _rippleScale)
        ui.ImageShader(
          tile,
          TileMode.repeated,
          TileMode.repeated,
          Float64List.fromList([
            scale.dx, 0, 0, 0, //
            0, scale.dy, 0, 0, //
            0, 0, 1, 0, //
            0, 0, 0, 1,
          ]),
          filterQuality: FilterQuality.low,
        ),
    ];
    final tint = conditions.night
        ? const Color(0xFFB0D0F1)
        : conditions.storm
        ? const Color(0xFFC9D6DC)
        : const Color(0xFFF3FCFF);
    final layers = math.min(frame.tier.rippleLayers, _rippleScale.length);
    for (var layer = 0; layer < layers; layer++) {
      final scale = _rippleScale[layer];
      final offset = rippleOffset(clock, layer);
      // Wrap to one tile so the translation stays small after hours.
      final dx = offset.dx % (256 * scale.dx);
      final dy = offset.dy % (128 * scale.dy);
      canvas.save();
      canvas.translate(dx, dy);
      canvas.drawRect(
        water.shift(Offset(-dx, -dy)),
        Paint()
          ..shader = shaders[layer]
          ..colorFilter = ColorFilter.mode(
            tinted(
              tint.withValues(
                alpha: _rippleAlpha[layer] * (conditions.night ? .85 : 1),
              ),
            ),
            BlendMode.modulate,
          ),
      );
      canvas.restore();
    }
  }

  /// The moon's (or low sun's) path on the water breaks into small moving
  /// reflections. The lake clip trims entries past the shore.
  void _glints(Canvas canvas, ui.Image glint) {
    final night = conditions.night;
    if (!night &&
        conditions.phase != SkyPhase.sunrise &&
        conditions.phase != SkyPhase.sunset) {
      return;
    }
    final mood = frame.mood;
    final strength = mood == null ? 1.0 : mood.clear * (1 - mood.twilight * .7);
    if (strength < .05) return;
    final light = night
        ? const Color(0xFFBFD4EC)
        : mood?.glow ?? const Color(0xFFFFD19A);
    // Under the plate's moon; on the illustrated plate the moon sits over
    // the city, so the column runs down the open middle of its lake.
    final (anchorX, anchorY, step) = scene == AuthLandscapeScene.ecoCity
        ? (330.0, 668.0, 4.6)
        : (
            mood == null || night
                ? 557.0
                : mood.sunU * frame.descriptor.referenceSize.width,
            699.0,
            5.0,
          );
    final count = quality == SceneQuality.still ? 20 : particleCount(20);
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    const cell = Rect.fromLTWH(0, 0, 32, 8);
    for (var i = 0; i < count; i++) {
      final shimmer = .6 + .4 * math.sin(clock.t * 2.3 + i * 2.1);
      transforms.add(
        RSTransform.fromComponents(
          rotation: 0,
          scale: (9 + i * 1.8) / 32,
          anchorX: 16,
          anchorY: 4,
          translateX:
              anchorX + math.sin(clock.t * 1.2 + i * 1.7) * (3 + i * .35),
          translateY: anchorY + i * step,
        ),
      );
      rects.add(cell);
      colors.add(
        light.withValues(alpha: (1 - i / 22) * .34 * shimmer * strength),
      );
    }
    canvas.drawAtlas(
      glint,
      transforms,
      rects,
      tintedAll(colors),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  /// Wakes, reflections and bodies of the whole school in one atlas call.
  void _ducks(Canvas canvas, ui.Image ducks, ui.Image? wake, Rect visible) {
    final count = frame.tier.duckCount(frame.descriptor);
    if (count == 0 || !SceneDucks.swimming(conditions)) return;
    final atlas = _DuckAtlas.of(ducks, wake);
    final wakeCell = atlas.wakeCell;
    final wakes = wakeCell == null
        ? 0
        : rich
        ? 4
        : lite
        ? 2
        : 3;
    final tint = conditions.night
        ? const Color(0xFF8094B6)
        : conditions.storm
        ? const Color(0xFFC1CDD3)
        : Colors.white;
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    void add(
      _DuckCell cell,
      double rotation,
      double scale,
      Offset at,
      Color c,
    ) {
      transforms.add(
        RSTransform.fromComponents(
          rotation: rotation,
          scale: scale,
          anchorX: cell.anchor.dx,
          anchorY: cell.anchor.dy,
          translateX: at.dx,
          translateY: at.dy,
        ),
      );
      rects.add(cell.rect);
      colors.add(c);
    }

    for (var i = 0; i < count; i++) {
      final pose = AuthDuckSchool.poseAt(i, clock.t, scene: scene);
      if (pose.center.dx < visible.left - 100 ||
          pose.center.dx > visible.right + 100) {
        continue;
      }
      final variant = (i % 3 != 0 ? 1 : 0) + (pose.direction < 0 ? 2 : 0);
      // The wake stretches with swimming speed and opens behind the tail.
      final wakeLength = 36 + pose.velocity.abs() * 1.2;
      // A short bow wave remains next to the breast even in lite mode.
      // Atlas rendering keeps every duck and ripple in the same draw call.
      if (wakeCell != null) {
        add(
          wakeCell,
          0,
          29 * pose.scale / _DuckAtlas.wakeWidth,
          pose.center + Offset(pose.direction * 7 * pose.scale, 3 * pose.scale),
          const Color(0xFFEAF8FC).withValues(alpha: .70),
        );
      }
      for (var ripple = 0; ripple < wakes; ripple++) {
        final life = (clock.t * .65 + ripple / 4 + i * .23) % 1;
        add(
          wakeCell!,
          0,
          (30 + life * 44) * pose.scale / _DuckAtlas.wakeWidth,
          pose.center +
              Offset(
                -pose.direction * life * wakeLength * .65 * pose.scale,
                3 * pose.scale,
              ),
          const Color(0xFFDCEEF3).withValues(alpha: (1 - life) * .68),
        );
      }
      final scale = pose.scale / atlas.unit;
      if (!lite) {
        add(
          atlas.reflections[variant],
          0,
          scale,
          pose.center,
          tint.withValues(alpha: .22),
        );
      }
      add(
        atlas.bodies[variant],
        math.sin(clock.t * 3.4 + i * 1.7) * .016 * pose.direction,
        scale,
        pose.center,
        tint.withValues(alpha: conditions.night ? .78 : 1),
      );
    }
    if (transforms.isEmpty) return;
    canvas.drawAtlas(
      atlas.image,
      transforms,
      rects,
      tintedAll(colors),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// A continuous stream leaves the tailpipe, rolls upward, spreads with the
  /// breeze and dissipates: soft glow sprites along the old ribbon curve,
  /// then shaded and lit puffs, all in one atlas call.
  void _exhaust(Canvas canvas, ui.Image glow) {
    const origin = AuthLandscapeGeometry.tailpipe;
    const cell = Rect.fromLTWH(0, 0, 64, 64);
    final transforms = <RSTransform>[];
    final rects = <Rect>[];
    final colors = <Color>[];
    void puff(Offset center, double radius, Color color) {
      transforms.add(
        RSTransform.fromComponents(
          rotation: 0,
          scale: radius / 32,
          anchorX: 32,
          anchorY: 32,
          translateX: center.dx,
          translateY: center.dy,
        ),
      );
      rects.add(cell);
      colors.add(color);
    }

    final curl = math.sin(clock.t * 1.7) * 7;
    final ribbon = [
      origin,
      origin + const Offset(-16, -1),
      origin + Offset(-32, -17 + curl),
      origin + const Offset(-51, -13),
      origin + Offset(-71, -8 - curl),
      origin + const Offset(-77, -28),
      origin + const Offset(-105, -24),
    ];
    const samples = 20;
    for (var k = 0; k < samples; k++) {
      final s = k / (samples - 1);
      final first = s < .5;
      final u = first ? s * 2 : (s - .5) * 2;
      final o = first ? 0 : 3;
      final point = _cubic(
        ribbon[o],
        ribbon[o + 1],
        ribbon[o + 2],
        ribbon[o + 3],
        u,
      );
      // The old ribbon's gradient (.18 -> .32 -> 0), thinned because the
      // neighbouring sprites overlap.
      final alpha =
          .6 * (s < .35 ? .18 + (.32 - .18) * s / .35 : .32 * (1 - s) / .65);
      puff(
        point,
        3.4 + s * 2.2,
        Color.lerp(
          const Color(0xFF8E9FA2),
          const Color(0xFFA4B4B3),
          s,
        )!.withValues(alpha: alpha),
      );
    }
    final night = conditions.night;
    for (var i = 0; i < particleCount(17); i++) {
      final life = (clock.t * .32 + i / 17) % 1;
      final center = Offset(
        origin.dx -
            life * (91 + clock.gust * 17) +
            math.sin(clock.t * 2 + i) * life * 3,
        origin.dy -
            math.pow(life, 1.3).toDouble() * 29 +
            math.sin(clock.t * 1.8 + i * .9) * life * 6,
      );
      final radius = 2.5 + life * 19;
      final alpha =
          math.pow(math.sin(life * math.pi), .8).toDouble() *
          (night ? .30 : .46);
      puff(
        center + Offset(0, radius * .17),
        radius * .9,
        const Color(0xFF43545C).withValues(alpha: alpha * .45),
      );
      puff(
        center,
        radius * 1.1,
        (night ? const Color(0xFFC6D6DA) : const Color(0xFF819295)).withValues(
          alpha: alpha,
        ),
      );
    }
    canvas.drawAtlas(
      glow,
      transforms,
      rects,
      tintedAll(colors),
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.low,
    );
  }

  static Offset _cubic(Offset a, Offset b, Offset c, Offset d, double t) {
    final m = 1 - t;
    return a * (m * m * m) +
        b * (3 * m * m * t) +
        c * (3 * m * t * t) +
        d * (t * t * t);
  }

  @override
  bool shouldRepaint(WaterLayerPainter oldDelegate) =>
      super.shouldRepaint(oldDelegate) ||
      oldDelegate.duckImage != duckImage ||
      oldDelegate.plate != plate;
}

/// A region of [_DuckAtlas.image] and the point in it that sits on the
/// duck's waterline origin (or the wake's centre).
class _DuckCell {
  const _DuckCell(this.rect, this.anchor);

  final Rect rect;
  final Offset anchor;
}

/// The mallard sheet re-baked once into upright, mirrored and reflected
/// cells plus the wake ring, so a whole school is a single `drawAtlas` call.
/// `RSTransform` cannot mirror or squash, so those variants are baked.
class _DuckAtlas {
  _DuckAtlas._({
    required this.image,
    required this.source,
    required this.wake,
    required this.unit,
    required this.bodies,
    required this.reflections,
    required this.wakeCell,
  });

  final ui.Image image;
  final ui.Image source;
  final ui.Image? wake;

  /// Atlas pixels per duck-space unit (a duck is 48 units wide).
  final double unit;

  /// Male right, female right, male left, female left.
  final List<_DuckCell> bodies;

  /// Same order as [bodies], flipped under the waterline and squashed.
  final List<_DuckCell> reflections;

  /// The wake ring at its native 96x24 size; null without sprites.
  final _DuckCell? wakeCell;

  /// Width of the ring inside the 96x24 wake sprite.
  static const wakeWidth = 78.0;

  static _DuckAtlas? _cached;

  /// Bakes on first use and again only when the duck sheet or the wake
  /// sprite changes. Replaced atlases are left to the garbage collector so
  /// a picture still in flight never samples a disposed image.
  static _DuckAtlas of(ui.Image ducks, ui.Image? wake) {
    final cached = _cached;
    if (cached != null &&
        identical(cached.source, ducks) &&
        identical(cached.wake, wake)) {
      return cached;
    }
    return _cached = _bake(ducks, wake);
  }

  static const _pad = 2.0;

  static _DuckAtlas _bake(ui.Image ducks, ui.Image? wake) {
    final male = Rect.fromLTWH(
      0,
      ducks.height * .18,
      ducks.width / 2,
      ducks.height * .64,
    );
    final female = male.shift(Offset(ducks.width / 2, 0));
    final height = 48 * male.height / male.width;
    final unit = (male.width / 48).clamp(1.0, 2.0);
    final body = Rect.fromLTRB(-24 - _pad, -height - _pad, 24 + _pad, 3 + _pad);
    final reflection = Rect.fromLTRB(
      -24 - _pad,
      4 - _pad,
      24 + _pad,
      4 + height * .32 + _pad,
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    var x = 0.0;
    var atlasHeight = 0.0;

    _DuckCell cell(Rect bounds, void Function(Canvas canvas) draw) {
      final rect = Rect.fromLTWH(
        x,
        0,
        (bounds.width * unit).ceilToDouble(),
        (bounds.height * unit).ceilToDouble(),
      );
      final anchor = Offset(-bounds.left * unit, -bounds.top * unit);
      canvas.save();
      canvas.clipRect(rect);
      canvas.translate(rect.left + anchor.dx, anchor.dy);
      canvas.scale(unit);
      draw(canvas);
      canvas.restore();
      x = rect.right + 1;
      atlasHeight = math.max(atlasHeight, rect.height);
      return _DuckCell(rect, anchor);
    }

    void duck(Canvas canvas, Rect source) => canvas.drawImageRect(
      ducks,
      source,
      Rect.fromLTWH(-24, -height, 48, height),
      // The sheet is several times larger: mipmaps, or feathers alias.
      Paint()..filterQuality = FilterQuality.medium,
    );

    final bodies = <_DuckCell>[];
    final reflections = <_DuckCell>[];
    for (final mirrored in [false, true]) {
      for (final source in [male, female]) {
        bodies.add(
          cell(body, (c) {
            if (mirrored) c.scale(-1, 1);
            c.drawOval(
              const Rect.fromLTWH(-20, -1, 37, 4),
              Paint()..color = const Color(0x24263F42),
            );
            duck(c, source);
          }),
        );
      }
    }
    for (final mirrored in [false, true]) {
      for (final source in [male, female]) {
        reflections.add(
          cell(reflection, (c) {
            c.translate(0, 4);
            c.scale(mirrored ? -1 : 1, -.32);
            duck(c, source);
          }),
        );
      }
    }
    _DuckCell? wakeCell;
    if (wake != null) {
      final rect = Rect.fromLTWH(
        x,
        0,
        wake.width.toDouble(),
        wake.height.toDouble(),
      );
      canvas.drawImage(wake, rect.topLeft, Paint());
      wakeCell = _DuckCell(rect, Offset(wake.width / 2, wake.height / 2));
      x = rect.right + 1;
      atlasHeight = math.max(atlasHeight, rect.height);
    }
    final picture = recorder.endRecording();
    final image = picture.toImageSync(x.ceil(), atlasHeight.ceil());
    picture.dispose();
    return _DuckAtlas._(
      image: image,
      source: ducks,
      wake: wake,
      unit: unit,
      bodies: bodies,
      reflections: reflections,
      wakeCell: wakeCell,
    );
  }
}
