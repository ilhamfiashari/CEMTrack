import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

import '../living_landscape.dart';
import 'scene_frame.dart';
import 'scene_layers.dart';
import 'scene_noise.dart';
import 'scene_wind.dart';

const _tau = math.pi * 2;

/// What falls and drifts between the viewer and the hills: rain with its
/// rings on the lake and splashes on the road, snow, hail, fog banks and
/// lightning. The grey sky, the haze and the wet road are in the regraded
/// plate; only motion is drawn here, in batches: one atlas call per kind of
/// particle, three paths for the rings, one image per fog bank. No blur and
/// no `saveLayer`.
class WeatherLayerPainter extends SceneLayerPainter {
  WeatherLayerPainter(super.frame) : super(animated: drawsAnything(frame));

  /// Whether the weather in [frame] has anything to draw: fog, rain (and
  /// storms), snow or hail. Clear and cloudy skies draw nothing here.
  @visibleForTesting
  static bool drawsAnything(SceneFrame frame) {
    final conditions = frame.conditions;
    return conditions.kind == SkyWeather.fog ||
        conditions.wet ||
        conditions.kind == SkyWeather.snow ||
        conditions.kind == SkyWeather.hail;
  }

  @override
  void paintLayer(Canvas canvas, Size size) {
    if (conditions.storm && animate) _lightning(canvas, size);
    if (conditions.kind == SkyWeather.fog) {
      _banks(canvas, size, count: 9, strength: 1, pace: .55);
    }
    if (conditions.wet) {
      // Rain is drops, not fog. Only a storm whips spray off the lake.
      if (conditions.storm) {
        _banks(canvas, size, count: 4, strength: .16, pace: 7);
      }
      _rings(canvas, size);
      _rain(canvas, size);
    }
    if (conditions.kind == SkyWeather.snow) _snow(canvas, size);
    if (conditions.kind == SkyWeather.hail) _hail(canvas, size);
  }

  /// [bright] in the light of the hour.
  Color _lit(Color bright, {double night = .5}) {
    final mood = frame.mood;
    if (mood == null) return tinted(bright);
    final level = conditions.night
        ? night
        : (.55 + mood.exposure * .6).clamp(.0, 1.0);
    final air = Color.lerp(bright, mood.haze, .25)!;
    return Color.from(
      alpha: 1,
      red: air.r * level,
      green: air.g * level,
      blue: air.b * level,
    );
  }

  // --- Rain ----------------------------------------------------------------

  /// Distance bands, far to near: share of the drops, length, speed (both in
  /// logical pixels), opacity. Near drops are few, long and out of focus.
  static const _bands = [
    (share: .52, length: 20.0, speed: 760.0, alpha: .58),
    (share: .36, length: 46.0, speed: 1180.0, alpha: .66),
    (share: .12, length: 116.0, speed: 1900.0, alpha: .38),
  ];

  /// Horizontal run per unit of fall. Rain leans with the scene's one wind
  /// (left to right); the report's speed only sets how far it leans.
  double get _slant =>
      SceneWind.direction *
      (clock.force * .52 * (.75 + .5 * clock.gust)).clamp(.03, .60);

  /// How dense the drops fall. Drizzle is fine but not sparse: many short
  /// threads instead of a few long ones.
  double get _density => conditions.kind == SkyWeather.drizzle
      ? .95
      : .35 + conditions.rainStrength * .75;

  int _drops(Size size) =>
      particleCount(((size.width > 900 ? 760 : 380) * _density).round());

  /// Tail and head of every drop on a [size] canvas with its opacity.
  @visibleForTesting
  List<(Offset tail, Offset head, double alpha)> rainStreaks(Size size) {
    final count = _drops(size);
    final drizzle = conditions.kind == SkyWeather.drizzle;
    final slant = _slant;
    final drops = <(Offset, Offset, double)>[];
    var i = 0;
    for (final band in _bands) {
      final share = (count * band.share).round();
      for (var k = 0; k < share; k++, i++) {
        final s = SceneNoise.seeds[i % 640];
        final length =
            band.length *
            (.7 + s[2] * .6) *
            (drizzle ? .80 : 1) *
            (.75 + conditions.rainStrength * .4);
        final speed = band.speed * (.9 + s[3] * .2) * (drizzle ? .55 : 1);
        final spanY = size.height + length * 2;
        final spanX = size.width + 260;
        final fallen = s[1] * spanY + clock.t * speed;
        // Every pass starts in a new column, so no drop repeats its path.
        final pass = (fallen / spanY).floor();
        final column = (s[0] + pass * .381966) % 1;
        final y = fallen % spanY - length;
        final x = (column * spanX + (y + length) * slant) % spanX - 130;
        final head = Offset(x, y);
        drops.add((
          head - Offset(length * slant, length),
          head,
          band.alpha * (.55 + s[4] * .45) * (drizzle ? 1.35 : 1),
        ));
      }
    }
    return drops;
  }

  void _rain(Canvas canvas, Size size) {
    final drops = rainStreaks(size);
    final colour = _lit(const Color(0xFFF2F8FD), night: .62);
    final sprite = frame.sprites?.rain;
    if (sprite == null) {
      for (final (tail, head, alpha) in drops) {
        canvas.drawLine(
          tail,
          head,
          Paint()
            ..strokeWidth = .8
            ..color = colour.withValues(alpha: alpha),
        );
      }
      return;
    }
    final slant = _slant;
    final norm = math.sqrt(1 + slant * slant);
    // The sprite falls straight down; lean it so its head runs ahead.
    final cos = 1 / norm;
    final sin = -slant / norm;
    final w = sprite.width.toDouble();
    final h = sprite.height.toDouble();
    final transforms = Float32List(drops.length * 4);
    final rects = Float32List(drops.length * 4);
    final colors = Int32List(drops.length);
    for (var i = 0; i < drops.length; i++) {
      final (tail, head, alpha) = drops[i];
      final scale = (head.dy - tail.dy) * norm / h;
      final o = i * 4;
      final sc = cos * scale;
      final ss = sin * scale;
      transforms[o] = sc;
      transforms[o + 1] = ss;
      // Anchored at the head: middle of the sprite's bottom edge.
      transforms[o + 2] = head.dx - (sc * w / 2 - ss * h);
      transforms[o + 3] = head.dy - (ss * w / 2 + sc * h);
      rects[o + 2] = w;
      rects[o + 3] = h;
      colors[i] = colour.withValues(alpha: alpha).toARGB32();
    }
    canvas.drawRawAtlas(
      sprite,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  /// Reference points where drops land: on the lake, and on the road of the
  /// roadside plate. Computed once per scene.
  static final _landings = <AuthLandscapeScene, (List<Offset>, List<Offset>)>{};

  static final _road = Path()
    ..addPolygon(const [
      Offset(720, 1005),
      Offset(1040, 930),
      Offset(1290, 885),
      Offset(1410, 868),
      Offset(1550, 915),
      Offset(1550, 1005),
    ], true);

  (List<Offset>, List<Offset>) get _spots => _landings[scene] ??= () {
    final lake = frame.descriptor.lake;
    final bounds = lake.getBounds();
    final water = <Offset>[];
    final road = <Offset>[];
    for (final s in SceneNoise.seeds) {
      // More rings per picture area far away, as perspective packs them.
      final at = Offset(
        bounds.left + s[0] * bounds.width,
        bounds.top + 8 + math.pow(s[1], 1.7) * (bounds.height - 60),
      );
      if (lake.contains(at)) water.add(at);
      final on = Offset(720 + s[2] * 830, 866 + s[3] * 140);
      if (scene == AuthLandscapeScene.roadside && _road.contains(on)) {
        road.add(on);
      }
    }
    return (water, road);
  }();

  /// Rings on the lake and small crowns on the road, all in perspective.
  void _rings(Canvas canvas, Size size) {
    if (!photographic) return;
    final (water, road) = _spots;
    if (water.isEmpty) return;
    final rect = frame.imageRect(size);
    final scale = rect.width / frame.descriptor.referenceSize.width;
    final horizon = frame.descriptor.camera?.horizon ?? 650;
    final strength = conditions.rainStrength;
    // Young, spreading and fading rings: one path and one opacity each.
    final paths = [Path(), Path(), Path()];
    final count = particleCount((70 + 150 * strength).round());
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[(i * 7 + 400) % 640];
      final life = clock.t * (1.1 + s[3] * .7) + s[0];
      final age = life % 1;
      final at = water[(i * 13 + life.floor() * 101) % water.length];
      final d = ((at.dy - horizon) / 360).clamp(.02, 1.0);
      final width = (3 + d * 30) * (.12 + age * .88) * scale;
      final centre = rect.topLeft + at * scale;
      if (centre.dx < -20 || centre.dx > size.width + 20) continue;
      paths[math.min(2, (age * 3).floor())].addOval(
        Rect.fromCenter(
          center: centre,
          width: width,
          height: width * (.13 + d * .20),
        ),
      );
    }
    final light = _lit(const Color(0xFFF4FAFF), night: .55);
    for (final (i, path) in paths.indexed) {
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = (1.1 - i * .2) * math.max(.8, scale)
          ..color = light.withValues(
            alpha: const [.42, .26, .11][i] * (.5 + strength * .5),
          ),
      );
    }
    if (road.isEmpty || lite) return;
    // A drop on asphalt: a crown that jumps and is gone in a tenth of a second.
    final crowns = Path();
    for (var i = 0; i < particleCount((46 * strength).round()); i++) {
      final s = SceneNoise.seeds[(i * 5 + 200) % 640];
      final life = clock.t * (3.4 + s[3] * 1.6) + s[1];
      final age = life % 1;
      if (age > .55) continue;
      final at = road[(i * 17 + life.floor() * 53) % road.length];
      final centre = rect.topLeft + at * scale;
      final near = ((at.dy - 860) / 145).clamp(.1, 1.0);
      final r = (1.5 + near * 4.5) * (.3 + age * 1.4) * scale;
      final up = (1 - age * 1.8).clamp(.0, 1.0) * (2 + near * 6) * scale;
      crowns.addArc(
        Rect.fromCenter(center: centre, width: r * 2, height: r * .7),
        0,
        math.pi,
      );
      for (final side in const [-1.0, 1.0]) {
        crowns
          ..moveTo(centre.dx + side * r * .7, centre.dy - up * .35)
          ..lineTo(centre.dx + side * r * 1.15, centre.dy - up * .9);
      }
    }
    canvas.drawPath(
      crowns,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .8 * math.max(.9, scale)
        ..strokeCap = StrokeCap.round
        ..color = light.withValues(alpha: .34 * (.5 + strength * .5)),
    );
  }

  // --- Snow and hail ---------------------------------------------------------

  void _snow(Canvas canvas, Size size) {
    final heavy = const [75, 86].contains(conditions.current?.code);
    final count = particleCount(
      size.width > 900 ? (heavy ? 330 : 190) : (heavy ? 170 : 100),
    );
    final colour = _lit(const Color(0xFFFFFFFF), night: .72);
    _specks(canvas, count, colour, (i) {
      final s = SceneNoise.seeds[i % 640];
      // Mostly far, small flakes; a few large ones out of focus up close.
      final depth = math.pow(s[2], 2.6).toDouble();
      final spanY = size.height + 60;
      final spanX = size.width + 80;
      final fallen = s[1] * spanY + clock.t * (22 + depth * 74);
      final pass = (fallen / spanY).floor();
      final sway =
          math.sin(clock.t * (.45 + s[4] * .6) + s[5] * _tau) *
              (7 + depth * 22) +
          math.sin(clock.t * (1.3 + s[6]) + s[3] * _tau) * (2 + depth * 5);
      return (
        Offset(
          ((s[0] + pass * .381966) * spanX + clock.wind * (.5 + depth) + sway) %
                  spanX -
              40,
          fallen % spanY - 30,
        ),
        1.5 + depth * 9.5,
        (.92 - depth * .45) * (.6 + s[7] * .4),
      );
    });
  }

  void _hail(Canvas canvas, Size size) {
    final colour = _lit(const Color(0xFFFFFFFF), night: .8);
    _specks(canvas, particleCount(size.width > 900 ? 150 : 80), colour, (i) {
      final s = SceneNoise.seeds[(440 + i) % 640];
      final spanY = size.height + 60;
      final spanX = size.width + 120;
      final fallen = s[1] * spanY + clock.t * (900 + s[2] * 500);
      final pass = (fallen / spanY).floor();
      final y = fallen % spanY - 30;
      return (
        Offset(((s[0] + pass * .381966) * spanX + y * _slant) % spanX - 60, y),
        1.6 + s[3] * 2.6,
        .9,
      );
    });
  }

  /// [count] soft round grains in one atlas call; [grain] gives centre,
  /// radius and opacity.
  void _specks(
    Canvas canvas,
    int count,
    Color colour,
    (Offset, double, double) Function(int) grain,
  ) {
    final glow = frame.sprites?.glow;
    if (glow == null) {
      for (var i = 0; i < count; i++) {
        final (at, radius, alpha) = grain(i);
        canvas.drawCircle(
          at,
          radius * .6,
          Paint()..color = colour.withValues(alpha: alpha),
        );
      }
      return;
    }
    final cell = glow.width.toDouble();
    final transforms = Float32List(count * 4);
    final rects = Float32List(count * 4);
    final colors = Int32List(count);
    for (var i = 0; i < count; i++) {
      final (at, radius, alpha) = grain(i);
      final scale = radius * 2 / cell;
      final o = i * 4;
      transforms[o] = scale;
      transforms[o + 2] = at.dx - radius;
      transforms[o + 3] = at.dy - radius;
      rects[o + 2] = cell;
      rects[o + 3] = cell;
      colors[i] = colour.withValues(alpha: alpha).toARGB32();
    }
    canvas.drawRawAtlas(
      glow,
      transforms,
      rects,
      colors,
      BlendMode.modulate,
      null,
      Paint()..filterQuality = FilterQuality.medium,
    );
  }

  // --- Fog -------------------------------------------------------------------

  /// Banks of fog (or fine rain) lying on the lake, sliding with the wind.
  /// The far ones are thin and slow and hug the opposite shore.
  void _banks(
    Canvas canvas,
    Size size, {
    required int count,
    required double strength,
    required double pace,
  }) {
    final glow = frame.sprites?.glow;
    final rect = frame.imageRect(size);
    final mood = frame.mood;
    final colour =
        mood?.haze ??
        tinted(
          conditions.night ? const Color(0xFF6C7D92) : const Color(0xFFC5D4DF),
        );
    final base = math.max(size.width, rect.height * .9);
    for (var i = 0; i < count; i++) {
      final s = SceneNoise.seeds[520 + i];
      final near = count == 1 ? 0.0 : i / (count - 1);
      final width = base * (.55 + near * .45 + s[2] * .25);
      final height = rect.height * (.07 + near * .15 + s[3] * .05);
      final span = size.width + width;
      final x =
          (s[0] * span + clock.sky * pace * (.7 + near * 1.6)) % span - width;
      final y =
          rect.top +
          rect.height * (.605 + near * .24) +
          math.sin(clock.t * (.05 + s[4] * .05) + s[5] * _tau) * height * .10;
      final breath = .72 + .28 * math.sin(clock.t * .07 + s[6] * _tau);
      final alpha = strength * breath * (.60 - near * .46);
      final target = Rect.fromLTWH(x, y - height / 2, width, height);
      if (glow == null) {
        canvas.drawOval(
          target,
          Paint()..color = colour.withValues(alpha: alpha * .3),
        );
        continue;
      }
      canvas.drawImageRect(
        glow,
        Rect.fromLTWH(0, 0, glow.width.toDouble(), glow.height.toDouble()),
        target,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            colour.withValues(alpha: alpha),
            BlendMode.modulate,
          ),
      );
    }
  }

  // --- Lightning -------------------------------------------------------------

  static const _strikeEvery = 12.0;

  /// Light of a strike [since] seconds after it began: the stroke and one
  /// weaker return, then nothing. Two pulses in half a second stay well below
  /// what can trigger photosensitivity.
  @visibleForTesting
  static double flash(double since) {
    if (since < 0 || since > .9) return 0;
    double pulse(double at, double width) =>
        math.exp(-math.pow((since - at) / width, 2).toDouble());
    return (pulse(.05, .04) + .55 * pulse(.36, .11)).clamp(0.0, 1.0);
  }

  void _lightning(Canvas canvas, Size size) {
    final n = (clock.t / _strikeEvery).floor();
    final s = SceneNoise.seeds[(n * 17 + 31) % 640];
    final light = flash(clock.t - n * _strikeEvery - 1 - s[0] * 6);
    if (light < .01) return;
    final rect = frame.imageRect(size);
    // Over the hills in the open part of the sky.
    final u = .06 + s[1] * .30;
    final top = rect.topLeft + Offset(rect.width * u, rect.height * .17);
    final foot =
        rect.topLeft +
        Offset(rect.width * (u + (s[2] - .5) * .10), rect.height * .565);
    const flare = Color(0xFFC9DAF2);
    final sky = Rect.fromLTRB(0, 0, size.width, rect.top + rect.height * .62);
    canvas.drawRect(
      sky,
      Paint()
        ..blendMode = BlendMode.plus
        ..shader = ui.Gradient.linear(sky.topCenter, sky.bottomCenter, [
          flare.withValues(alpha: .15 * light),
          flare.withValues(alpha: 0),
        ]),
    );
    final glow = frame.sprites?.glow;
    if (glow != null) {
      // The cloud it comes from lights up from inside.
      canvas.drawImageRect(
        glow,
        Rect.fromLTWH(0, 0, glow.width.toDouble(), glow.height.toDouble()),
        Rect.fromCenter(
          center: top,
          width: rect.width * .62,
          height: rect.height * .46,
        ),
        Paint()
          ..blendMode = BlendMode.plus
          ..filterQuality = FilterQuality.medium
          ..colorFilter = ColorFilter.mode(
            flare.withValues(alpha: .42 * light),
            BlendMode.modulate,
          ),
      );
    }
    // Every third strike stays inside the cloud.
    if (n % 3 == 2) return;
    final bolt = _bolt(n, top, foot);
    for (final (width, alpha) in const [(7.0, .07), (3.2, .20), (1.3, .95)]) {
      canvas.drawPath(
        bolt,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width * rect.width / 1555
          ..color = const Color(0xFFEAF2FF).withValues(alpha: alpha * light),
      );
    }
  }

  /// A channel from [top] to [foot], broken at every scale, with side
  /// branches that die out in the air.
  static Path _bolt(int seed, Offset top, Offset foot) {
    final random = math.Random(seed * 7919 + 3);
    List<Offset> crack(Offset a, Offset b, double spread) {
      var points = [a, b];
      var reach = spread;
      for (var level = 0; level < 5; level++) {
        final next = <Offset>[points.first];
        for (var i = 1; i < points.length; i++) {
          final middle = Offset.lerp(points[i - 1], points[i], .5)!;
          next
            ..add(
              middle +
                  Offset(
                    (random.nextDouble() - .5) * reach,
                    (random.nextDouble() - .5) * reach * .35,
                  ),
            )
            ..add(points[i]);
        }
        points = next;
        reach *= .54;
      }
      return points;
    }

    final length = (foot - top).distance;
    final main = crack(top, foot, length * .30);
    final path = Path()..addPolygon(main, false);
    for (var i = 0; i < 4; i++) {
      final from = main[4 + random.nextInt(main.length - 10)];
      final side = random.nextBool() ? 1.0 : -1.0;
      final reach = length * (.10 + random.nextDouble() * .16);
      path.addPolygon(
        crack(from, from + Offset(side * reach * .8, reach), reach * .30),
        false,
      );
    }
    return path;
  }
}
