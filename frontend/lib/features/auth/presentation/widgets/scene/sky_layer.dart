import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import '../scene_frame_budget.dart';
import 'canopy_cutout.dart';
import 'scene_art.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';

const _tau = math.pi * 2;

/// Sun or moon, stars, clouds and birds. On the photographic plate the layer
/// is clipped to the canopy cutout's area; the canopy layer drawn above it
/// hides everything behind the photographed tree.
class SkyLayerPainter extends SceneLayerPainter {
  SkyLayerPainter(
    super.frame, {
    this.plate,
    this.cloudImage,
    this.canopyReady = true,
  });

  /// The photograph whose own clouds the sky program moves.
  final ui.Image? plate;

  final ui.Image? cloudImage;

  /// Whether the canopy cutout is drawn above this layer. Until it is,
  /// photographic clouds and birds are held back so they never flash over
  /// the tree.
  final bool canopyReady;

  @override
  void paintLayer(Canvas canvas, Size size) {
    if (photographic) {
      final rect = AuthLandscapeGeometry.imageRect(size, landscapeAlignment);
      final region = CanopyCutout.region(rect);
      // One pixel inside the cutout on the right and bottom, where it is
      // opaque, so no partly covered edge pixel lets a cloud through.
      canvas.save();
      canvas.clipRect(
        Rect.fromLTRB(
          region.left,
          region.top,
          region.right - 1,
          region.bottom - 1,
        ),
      );
      if (canopyReady) _photographedSky(canvas, size, rect);
      // Both celestial objects and birds belong behind the photographed
      // canopy. The day plates already hold their own sun.
      if (conditions.night) _celestial(canvas, size);
      if (canopyReady) {
        if (quality != SceneQuality.still && !_litClouds(canvas, size, rect)) {
          _clouds(canvas, size);
        }
        if (!conditions.storm &&
            conditions.kind != SkyWeather.snow &&
            !conditions.night) {
          canvas.save();
          canvas.translate(rect.left, rect.top);
          canvas.scale(rect.width / 1555, rect.height / 1011);
          if (frame.models case final models?) {
            models.paintSky(canvas);
          } else {
            _birds(canvas);
          }
          canvas.restore();
        }
      }
      canvas.restore();
    } else {
      _celestial(canvas, size);
      _clouds(canvas, size);
    }
  }

  /// A closed deck hides moon, stars and the separate cumulus banks: the
  /// regraded plate already holds the clouds themselves.
  bool get _closed => (frame.mood?.deck ?? 0) > .6;

  void _celestial(Canvas canvas, Size size) {
    if (_closed) return;
    final obscured = conditions.cloudCover;
    final p = conditions.sunProgress;
    final night = conditions.night;
    final sprites = frame.sprites;
    if (night) _stars(canvas, size, sprites?.glow, obscured);
    final center = photographic
        ? frame.worldPoint(
            size,
            night
                ? const Offset(.36, .13)
                : Offset(
                    .39 + p * .06,
                    .14 + math.pow((p - .5).abs() * 2, 3) * .20,
                  ),
          )
        : night
        ? Offset(size.width * .72, size.height * .14)
        : Offset(
            size.width * (.18 + p * .32),
            size.height * (.23 - math.sin(p * math.pi) * .13),
          );
    final radius = photographic
        ? (size.width * (night ? .014 : .0045)).clamp(
            night ? 11.0 : 4.0,
            night ? 22.0 : 8.0,
          )
        : (size.width * (night ? .019 : .021)).clamp(11.0, 30.0);
    final warm =
        conditions.phase == SkyPhase.sunrise ||
        conditions.phase == SkyPhase.sunset ||
        conditions.phase == SkyPhase.afternoon;
    final light = tinted(
      night
          ? const Color(0xFFDAE5F7)
          : warm
          ? const Color(0xFFFFD29A)
          : const Color(0xFFFFF7D5),
    );
    final visible = (1 - obscured * .9) * (conditions.storm ? .28 : 1);
    final glowRadius =
        radius * (night ? 3.8 : 7) * (1 + math.sin(clock.t * .32) * .025);
    if (night && sprites != null) {
      // The baked halo and lunar disc: two image draws, nothing evaluated.
      _sprite(
        canvas,
        sprites.moonGlow,
        Rect.fromCircle(center: center, radius: glowRadius),
        light.withValues(alpha: visible * .20),
      );
      _sprite(
        canvas,
        sprites.moon,
        Rect.fromCircle(center: center, radius: radius),
        tinted(Colors.white.withValues(alpha: visible)),
      );
      return;
    }
    // The sun, and the moon as a plain disc until the sprites are baked.
    canvas.drawCircle(
      center,
      glowRadius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          glowRadius,
          [
            light.withValues(alpha: visible * (night ? .20 : .28)),
            light.withValues(alpha: visible * (night ? .08 : .06)),
            light.withValues(alpha: 0),
          ],
          const [0, .32, 1],
        ),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center - Offset(radius * .3, radius * .3),
          radius * 1.5,
          [
            light.withValues(alpha: visible),
            tinted(
              (night ? const Color(0xFF9BAECF) : const Color(0xFFFFCB7A))
                  .withValues(alpha: visible),
            ),
          ],
        ),
    );
    if (!night && !photographic) {
      for (var ray = 0; ray < 12; ray++) {
        final angle = ray * _tau / 12 + clock.t * .018;
        final vector = Offset(math.cos(angle), math.sin(angle));
        final start = center + vector * radius * 1.2;
        final end = center + vector * radius * (3.2 + math.sin(ray * 3.1) * .6);
        canvas.drawLine(
          start,
          end,
          Paint()
            ..strokeWidth = 1.7
            ..shader = ui.Gradient.linear(start, end, [
              light.withValues(alpha: visible * .10),
              light.withValues(alpha: 0),
            ]),
        );
      }
    }
  }

  /// Draws the whole of [image] into [target], tinted by [tint].
  static void _sprite(Canvas canvas, ui.Image image, Rect target, Color tint) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      target,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(tint, BlendMode.modulate),
    );
  }

  /// Twinkling stars: one atlas of the baked glow sprite, or plain dots
  /// until it is baked. A still frame keeps the full sky.
  void _stars(Canvas canvas, Size size, ui.Image? glow, double obscured) {
    final count = quality == SceneQuality.still ? 70 : particleCount(70);
    final transforms = glow == null ? null : Float32List(count * 4);
    final rects = glow == null ? null : Float32List(count * 4);
    final colors = glow == null ? null : Int32List(count);
    final cell = glow?.width.toDouble() ?? 0;
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[i];
      final twinkle =
          .25 +
          .75 * (.5 + .5 * math.sin(clock.t * (1.2 + s[3] * 2) + s[2] * _tau));
      final point = photographic
          ? frame.worldPoint(size, Offset(s[0] * .53, s[1] * .47))
          : Offset(s[0] * size.width, s[1] * size.height * .48);
      final radius = .45 + s[3] * .9;
      final color = tinted(
        const Color(
          0xFFDBE7FF,
        ).withValues(alpha: (1 - obscured) * twinkle * .7),
      );
      if (glow == null) {
        canvas.drawCircle(point, radius, Paint()..color = color);
        continue;
      }
      // The glow's soft core reads as a dot about half its radius wide.
      final scale = radius * 2.2 * 2 / cell;
      final o = i * 4;
      transforms![o] = scale;
      transforms[o + 1] = 0;
      transforms[o + 2] = point.dx - scale * cell / 2;
      transforms[o + 3] = point.dy - scale * cell / 2;
      rects![o] = 0;
      rects[o + 1] = 0;
      rects[o + 2] = cell;
      rects[o + 3] = glow.height.toDouble();
      colors![i] = color.toARGB32();
    }
    if (glow == null) return;
    canvas.drawRawAtlas(
      glow,
      transforms!,
      rects!,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// Left edge of a cloud [width] wide carried by [wind] at [parallax]
  /// along a wrap of [span]. Only ever increases between wraps; a wrap takes
  /// the cloud from past the right edge back to just off the left one.
  @visibleForTesting
  static double cloudX({
    required double origin,
    required double wind,
    required double parallax,
    required double span,
    required double width,
  }) => (origin + wind * parallax) % span - width;

  /// How many times a cloud carried by [wind] at [parallax] has wrapped
  /// along [span]; it steps by one exactly when [cloudX] jumps back left.
  @visibleForTesting
  static int cloudLap({
    required double origin,
    required double wind,
    required double parallax,
    required double span,
  }) => ((origin + wind * parallax) / span).floor();

  /// Top (fraction of the canvas height) and height factor of cloud [index]
  /// on its [lap]-th pass. Both change at every wrap, while the cloud is off
  /// screen, so a bank re-entering from the left is a new one. Width stays
  /// per index because it sets the wrap span. Lap 0 keeps the original
  /// placement.
  @visibleForTesting
  static ({double top, double height}) cloudPass({
    required int index,
    required int lap,
    required bool photographic,
  }) {
    final l = SceneNoise.seeds[(100 + index + lap * 13) % 640];
    return photographic
        ? (
            top: .015 + (index * .147 + lap * l[1]) % .30,
            height: .84 + l[5] * .24,
          )
        : (top: .025 + l[1] * .28, height: .20 + l[3] * .06);
  }

  /// Smoothstep fade in [0..1] between [edge0] and [edge1].
  static double _smoothstep(double edge0, double edge1, double x) {
    if (edge1 <= edge0) return 1.0;
    final t = ((x - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  /// Harmonious cloud tint for [conditions]. Photographic plates already apply
  /// `plateTint` via `frame.applyTint`, so wet/overcast states stay luminous
  /// pearl-silver instead of double-darkening into muddy grey.
  @visibleForTesting
  static Color cloudTintFor(AtmosphereConditions conditions) {
    if (conditions.storm) return const Color(0xFF9FB0C4);
    if (conditions.night) return const Color(0xFF95ACC9);
    if (conditions.wet || conditions.kind == SkyWeather.overcast) {
      return const Color(0xFFEAF0F6);
    }
    return switch (conditions.phase) {
      SkyPhase.sunrise => const Color(0xFFFFEFE0),
      SkyPhase.sunset => const Color(0xFFFFE4D2),
      SkyPhase.afternoon => const Color(0xFFFFF8EE),
      _ => const Color(0xFFFFFFFF),
    };
  }

  /// Soft atmospheric fade near the visible sky boundaries so drifting clouds
  /// enter gently and dissolve naturally behind the foliage/viewport edge
  /// instead of abruptly popping out when clipped.
  @visibleForTesting
  static double cloudEdgeFade({
    required double left,
    required double width,
    required double visibleLeft,
    required double visibleRight,
  }) {
    final center = left + width * .5;
    final fadeIn = _smoothstep(
      visibleLeft - width * .42,
      visibleLeft + width * .20,
      center,
    );
    final fadeOut =
        1 -
        _smoothstep(
          visibleRight - width * .52,
          visibleRight + width * .16,
          center,
        );
    return (fadeIn * fadeOut).clamp(0.0, 1.0);
  }

  /// Cloud banks are sprites translated by the shared wind: the photographed
  /// cloud texture on the plates, the baked vector cumulus elsewhere. No
  /// mesh, no blur and no path union per frame.
  void _clouds(Canvas canvas, Size size) {
    if (_closed) return;
    // While a texture loads, keep the bare sky rather than flash a fallback.
    final image = photographic ? cloudImage : frame.sprites?.cloud;
    if (image == null) return;
    final cover = conditions.cloudCover;
    final count = math.max(
      2,
      ((photographic ? 4 + (cover * 4).round() : 2 + (cover * 7).round()) *
              (rich
                  ? 1
                  : lite
                  ? .5
                  : .75))
          .round(),
    );
    final mood = frame.mood;
    final tint = mood == null
        ? tinted(cloudTintFor(conditions))
        : Color.lerp(mood.cloudShade, mood.cloudLit, .7)!;
    final compact = size.width < 600;
    final skyRegion = photographic
        ? CanopyCutout.region(
            AuthLandscapeGeometry.imageRect(size, landscapeAlignment),
          )
        : Offset.zero & size;
    final visibleLeft = math.max(0.0, skyRegion.left);
    final visibleRight = math.min(size.width, skyRegion.right);
    final source = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[100 + i];
      final width = photographic
          ? compact
                ? (size.width * (.46 + s[2] * .26)).clamp(160.0, 320.0)
                : (size.width * (.24 + s[2] * .18)).clamp(220.0, 560.0)
          : (size.width * (.17 + s[2] * .16)).clamp(120.0, 420.0);
      final span = size.width + width * 1.5;
      // Every bank is advected by the same wind as gusts and leaves. No
      // extra time-based drift can overpower or reverse that direction.
      final origin = photographic ? i / count * span + s[0] * 80 : s[0] * span;
      final parallax = photographic ? .58 + s[4] * .30 : .3 + s[4] * .2;
      final x = cloudX(
        origin: origin,
        wind: clock.sky,
        parallax: parallax,
        span: span,
        width: width,
      );
      final pass = cloudPass(
        index: i,
        lap: cloudLap(
          origin: origin,
          wind: clock.sky,
          parallax: parallax,
          span: span,
        ),
        photographic: photographic,
      );
      final height = photographic
          ? width * image.height / image.width * pass.height
          : width * pass.height;
      // Gentle thermal drift keeps motion serene and atmospheric.
      final y =
          size.height * pass.top + math.sin(clock.t * .11 + i * 1.4) * 2.5;
      // Deeper/higher clouds sit slightly softer for atmospheric perspective.
      final depthScale = photographic ? .78 + s[4] * .22 : 1.0;
      final baseOpacity =
          (photographic ? .86 + cover * .10 : .68 + cover * .27) *
          depthScale *
          (i % 3 == 0 ? .92 : 1.0);
      final edgeFade = photographic
          ? cloudEdgeFade(
              left: x,
              width: width,
              visibleLeft: visibleLeft,
              visibleRight: visibleRight,
            )
          : 1.0;
      final opacity = (baseOpacity * edgeFade).clamp(0.0, 1.0);
      final target = Rect.fromLTWH(x, y, width, height);
      if (opacity <= .01 || target.right < 0 || target.left > size.width) {
        continue;
      }
      final paint = Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = ColorFilter.mode(
          tint.withValues(alpha: opacity),
          BlendMode.modulate,
        );
      if (i.isOdd) {
        // Mirrored banks hide that every cloud shares one texture.
        canvas.save();
        canvas.translate(target.left + target.right, 0);
        canvas.scale(-1, 1);
        canvas.drawImageRect(image, source, target, paint);
        canvas.restore();
      } else {
        canvas.drawImageRect(image, source, target, paint);
      }
    }
  }

  static final _programShaders = Expando<ui.FragmentShader>();

  static ui.FragmentShader _shaderOf(ui.FragmentProgram program) =>
      _programShaders[program] ??= program.fragmentShader();

  /// Slides the clouds of the photograph itself along the wind.
  void _photographedSky(Canvas canvas, Size size, Rect plateRect) {
    final photo = plate;
    final art = frame.art;
    final program = art?.sky;
    final mask = art?.masks[scene];
    final noise = art?.noise;
    if (!frame.tier.shaders ||
        photo == null ||
        program == null ||
        mask == null ||
        noise == null) {
      return;
    }
    // Canvas pixels one copy of the photo travels before it hands over.
    const reach = 46.0;
    final shader = _shaderOf(program)
      ..setFloats([
        plateRect.left, plateRect.top, plateRect.width, plateRect.height, //
        (clock.sky * .42 / reach) % 1, reach / plateRect.width, clock.t, 0,
        ...sceneRgb(frame.plateTint),
      ])
      ..setImageSampler(0, photo, filterQuality: FilterQuality.low)
      ..setImageSampler(1, mask, filterQuality: FilterQuality.low)
      ..setImageSampler(2, noise, filterQuality: FilterQuality.low);
    canvas.drawRect(
      Rect.fromLTRB(
        plateRect.left,
        plateRect.top,
        plateRect.right,
        plateRect.top + plateRect.height * .5,
      ).intersect(Offset.zero & size),
      Paint()..shader = shader,
    );
  }

  /// Parts of the cloud photograph used as separate banks: whole, the tall
  /// right mass, the long left shoulder and the middle.
  static const _bankSources = [
    Rect.fromLTWH(0, 0, 1, 1),
    Rect.fromLTWH(.44, 0, .56, 1),
    Rect.fromLTWH(0, .12, .56, .88),
    Rect.fromLTWH(.20, 0, .60, 1),
  ];

  /// Lit and shaded cloud colours for [conditions], before the scene tint.
  @visibleForTesting
  static (Color lit, Color shade) cloudLight(AtmosphereConditions conditions) {
    if (conditions.night) {
      return conditions.storm
          ? (const Color(0xFF55637C), const Color(0xFF1A2336))
          : (const Color(0xFF7F93B4), const Color(0xFF243350));
    }
    if (conditions.storm) {
      return (const Color(0xFFB9C4D0), const Color(0xFF66758A));
    }
    if (conditions.wet || conditions.kind == SkyWeather.overcast) {
      return (const Color(0xFFF0F4F8), const Color(0xFFA9B6C6));
    }
    return switch (conditions.phase) {
      SkyPhase.sunrise => (const Color(0xFFFFF4E6), const Color(0xFFC9BDD0)),
      SkyPhase.sunset => (const Color(0xFFFFEBD6), const Color(0xFFB7A4BE)),
      SkyPhase.afternoon => (const Color(0xFFFFFAF0), const Color(0xFFC3CBD9)),
      _ => (const Color(0xFFFFFFFF), const Color(0xFFBCCCE0)),
    };
  }

  /// Cumulus banks lit per pixel. Returns false when the renderer has no
  /// cloud program, so the caller draws plain sprites instead.
  bool _litClouds(Canvas canvas, Size size, Rect plateRect) {
    if (_closed) return true;
    final image = cloudImage;
    final program = frame.art?.cloud;
    final noise = frame.art?.noise;
    final mask = frame.art?.masks[scene];
    if (!frame.tier.shaders ||
        image == null ||
        program == null ||
        mask == null ||
        noise == null) {
      return false;
    }
    final cover = conditions.cloudCover;
    final count = ((3 + cover * 5) * (rich ? 1 : .75)).round();
    final region = CanopyCutout.region(plateRect);
    final left = math.max(0.0, region.left);
    final right = math.min(size.width, region.right);
    final mood = frame.mood;
    final (lit, shade) = mood == null
        ? cloudLight(conditions)
        : (mood.cloudLit, mood.cloudShade);
    final haze =
        mood?.haze ??
        (conditions.night ? const Color(0xFF3A4C6B) : const Color(0xFFE3EEF8));
    Color light(Color c) => mood == null ? tinted(c) : c;
    final base = math.max(size.width, plateRect.width * .62);
    final shader = _shaderOf(program);
    // Far banks first: small, low, slow and pale. Near ones pass above them.
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[100 + i];
      final near = count == 1 ? 1.0 : i / (count - 1);
      final part = _bankSources[(i * 3 + 1) % _bankSources.length];
      final aspect = part.width * image.width / (part.height * image.height);
      final width =
          base * (.14 + near * .24 + s[2] * .07) * math.min(1, aspect / 2.4);
      final span = (right - left) + width * 1.6;
      final origin = (i * .618 + .52) % 1 * span;
      final parallax = .40 + near * .60;
      final x =
          left +
          cloudX(
            origin: origin,
            wind: clock.sky,
            parallax: parallax,
            span: span,
            width: width,
          );
      final lap = cloudLap(
        origin: origin,
        wind: clock.sky,
        parallax: parallax,
        span: span,
      );
      final l = SceneNoise.seeds[(100 + i + lap * 13) % 640];
      final height = width / aspect * (.86 + l[5] * .24);
      // Bases line up towards the horizon as real cloud decks do.
      final floor =
          plateRect.top + plateRect.height * (.43 - near * .17 + l[1] * .05);
      final top = floor - height;
      final opacity =
          cloudEdgeFade(
            left: x,
            width: width,
            visibleLeft: left,
            visibleRight: right,
          ) *
          (.80 + near * .18);
      if (opacity <= .01 || x + width < 0 || x > size.width) continue;
      final mirrored = (i + lap).isOdd;
      final far = (1 - near) * .45;
      final target = Rect.fromLTWH(x, top, width, height);
      shader
        ..setFloats([
          target.left, target.top, target.width, target.height, //
          plateRect.left, plateRect.top, plateRect.width, plateRect.height,
          mirrored ? part.right : part.left, part.top,
          mirrored ? -part.width : part.width, part.height,
          clock.t, s[6] * 7 + lap * 1.37,
          // Banks grow and thin out over a few minutes.
          0.0 + .16 * (.5 + .5 * math.sin(clock.t * .021 + s[3] * _tau)),
          opacity,
          .030, -.055, conditions.night ? .25 : .7, 0,
          ...sceneRgb(light(Color.lerp(lit, haze, far * .6)!)),
          ...sceneRgb(light(Color.lerp(shade, haze, far)!)),
        ])
        ..setImageSampler(0, image, filterQuality: FilterQuality.medium)
        ..setImageSampler(1, noise, filterQuality: FilterQuality.low)
        ..setImageSampler(2, mask, filterQuality: FilterQuality.low);
      canvas.drawRect(target, Paint()..shader = shader);
    }
    return true;
  }

  void _birds(Canvas canvas) {
    final visibility = conditions.wet ? .55 : .90;
    // A small flock glides above the far shore, with independent wing beats.
    for (var i = 0; i < (lite ? 2 : 5); i++) {
      final t = (clock.t * 20 + i * 190 + 260) % 1800;
      final x = t - 120;
      final y = 422 + math.sin(t / 310 + i * .4) * 45 + i * 11;
      final span = 10.0 + (i % 3) * 2;
      final flap = math.sin(clock.t * (4.2 + i * .19) + i * 1.8);
      final path = Path()
        ..moveTo(x - span, y - flap * span * .55)
        ..cubicTo(x - span * .55, y - 2.7, x - 2, y - 1, x, y + 1)
        ..cubicTo(
          x + 2,
          y - 1,
          x + span * .55,
          y - 2.7,
          x + span,
          y - flap * span * .55,
        );
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round
          ..color = tinted(
            const Color(0xFF394D5B).withValues(alpha: visibility),
          ),
      );
      canvas.drawLine(
        Offset(x - 1, y),
        Offset(x + 2.5, y + 2.4),
        Paint()
          ..strokeWidth = 1.5
          ..color = tinted(
            const Color(0xFF35464C).withValues(alpha: visibility),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(SkyLayerPainter oldDelegate) =>
      super.shouldRepaint(oldDelegate) ||
      oldDelegate.plate != plate ||
      oldDelegate.cloudImage != cloudImage ||
      oldDelegate.canopyReady != canopyReady;
}
