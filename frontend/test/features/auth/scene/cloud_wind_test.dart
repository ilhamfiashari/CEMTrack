import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/particle_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_tier_policy.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_wind.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/sky_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/weather_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

import 'scene_audit.dart';

const _size = Size(1440, 900);

AtmosphereConditions _at(
  int hour, {
  bool isDay = false,
  double cover = .6,
  double direction = 270,
}) {
  final now = DateTime(2026, 10, 29, hour);
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: 2,
      observedAt: now,
      isDay: isDay,
      cloudCover: cover,
      windSpeed: 9,
      windGusts: 16,
      windDirection: direction,
    ),
  );
}

final _noon = _at(12, isDay: true);

/// The destination rects and images of every `drawImageRect` in one frame.
List<(ui.Image, Rect)> _imageRects(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return [
    for (final recorded in canvas.invocations)
      if (recorded.invocation.memberName == #drawImageRect)
        (
          recorded.invocation.positionalArguments[0] as ui.Image,
          recorded.invocation.positionalArguments[2] as Rect,
        ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SceneSprites sprites;
  late ui.Image cloud;
  late SceneClock clock;

  setUpAll(() async {
    sprites = await SceneSprites.shared();
    final data = await rootBundle.load(AuthLandscapeGeometry.cloudAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    cloud = (await codec.getNextFrame()).image;
    codec.dispose();
  });
  tearDownAll(() => cloud.dispose());
  setUp(() => clock = SceneClock());
  tearDown(() => clock.dispose());

  SceneFrame frameFor(
    SceneQuality quality,
    AtmosphereConditions conditions, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
    bool withSprites = true,
  }) => SceneFrame(
    clock: clock,
    conditions: conditions,
    quality: quality,
    descriptor: AuthSceneDescriptor.of(scene),
    photographic: scene != AuthLandscapeScene.ecoCity,
    animate: true,
    alignment: Alignment.centerRight,
    sprites: withSprites ? sprites : null,
  );

  test('rain slants with the left-to-right wind whatever the reported '
      'direction', () {
    /// Horizontal run (head minus tail) of every rain streak in one frame.
    List<double> runs(double direction) {
      final now = DateTime(2026, 10, 29, 12);
      final rain = AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: 63,
          observedAt: now,
          isDay: true,
          cloudCover: .9,
          windSpeed: 18,
          windGusts: 30,
          windDirection: direction,
        ),
      );
      final canvas = TestRecordingCanvas();
      WeatherLayerPainter(
        frameFor(SceneQuality.rich, rain),
      ).paint(canvas, _size);
      return [
        for (final recorded in canvas.invocations)
          if (recorded.invocation.memberName == #drawLine)
            (recorded.invocation.positionalArguments[1] as Offset).dx -
                (recorded.invocation.positionalArguments[0] as Offset).dx,
      ];
    }

    for (final direction in [90.0, 270.0, 0.0, 180.0]) {
      final slants = runs(direction);
      expect(slants, isNotEmpty, reason: '$direction');
      // Every streak's head is downwind (right) of its tail.
      expect(
        slants.every((run) => run * SceneWind.direction > 0),
        isTrue,
        reason: 'wind from $direction°',
      );
    }
    // The reported direction no longer changes the slant at all.
    expect(runs(90), runs(270));
  });

  test('cloudX moves right and wraps', () {
    const span = 1400.0, width = 300.0;
    var previous = SkyLayerPainter.cloudX(
      origin: 120,
      wind: 0,
      parallax: .8,
      span: span,
      width: width,
    );
    var wraps = 0;
    for (var wind = 5.0; wind <= 4000; wind += 5) {
      final next = SkyLayerPainter.cloudX(
        origin: 120,
        wind: wind,
        parallax: .8,
        span: span,
        width: width,
      );
      expect(next, greaterThanOrEqualTo(-width));
      expect(next, lessThan(span - width));
      if (next < previous) {
        wraps++;
        // A wrap re-enters on the left; a reversal would be a small step.
        expect(previous - next, greaterThan(span / 2), reason: 'at $wind');
      } else {
        expect(next - previous, greaterThanOrEqualTo(0));
      }
      previous = next;
    }
    expect(wraps, greaterThanOrEqualTo(1));
  });

  test('clouds never move left across 60 simulated seconds, whatever '
      'direction the weather reports', () {
    for (final direction in [90.0, 270.0]) {
      final conditions = _at(12, isDay: true, direction: direction);
      final c = SceneClock();
      double x() => SkyLayerPainter.cloudX(
        origin: 300,
        wind: c.sky,
        parallax: .65,
        span: 1800,
        width: 400,
      );
      var previous = x();
      for (var i = 0; i < 60 * 30; i++) {
        c.advance(1 / 30, conditions);
        final next = x();
        if (next < previous) {
          expect(previous - next, greaterThan(900), reason: '$direction');
        }
        previous = next;
      }
      expect(c.sky, greaterThan(0));
      c.dispose();
    }
  });

  test('clouds are rigid sprites carried right by the wind', () {
    for (final scene in [
      AuthLandscapeScene.roadside,
      AuthLandscapeScene.ecoCity,
    ]) {
      final painter = SkyLayerPainter(
        frameFor(SceneQuality.rich, _noon, scene: scene),
        cloudImage: cloud,
      );
      clock.sky = 400;
      final before = _imageRects(painter, _size);
      clock.sky = 440;
      final after = _imageRects(painter, _size);
      final image = scene == AuthLandscapeScene.ecoCity ? sprites.cloud : cloud;
      expect(before, isNotEmpty, reason: '$scene');
      var moved = 0;
      for (final (img, rect) in after) {
        expect(img, same(image), reason: '$scene');
        for (final (_, earlier) in before) {
          if (earlier.size == rect.size && earlier.top == rect.top) {
            expect(rect.left, greaterThan(earlier.left), reason: '$scene');
            moved++;
          }
        }
      }
      expect(moved, greaterThanOrEqualTo(2), reason: '$scene');
    }
  });

  test('a cloud re-entering from the left is a different bank: its height '
      'and place change at every wrap', () {
    for (final scene in [
      AuthLandscapeScene.roadside,
      AuthLandscapeScene.ecoCity,
    ]) {
      final painter = SkyLayerPainter(
        frameFor(SceneQuality.rich, _noon, scene: scene),
        cloudImage: cloud,
      );
      // The bob is time-based; hold time so only the wind moves clouds.
      clock.t = 12;
      final perFrame = _imageRects(painter, _size).length;
      final bands = <(double, double)>{};
      for (var wind = 0.0; wind < 40000; wind += 250) {
        clock.sky = wind;
        for (final (_, rect) in _imageRects(painter, _size)) {
          bands.add((
            (rect.top * 10).roundToDouble(),
            (rect.height * 10).roundToDouble(),
          ));
        }
      }
      // Without per-lap variation every bank keeps one (top, height) for
      // ever, so there would be at most one pair per cloud.
      expect(bands.length, greaterThan(perFrame * 3), reason: '$scene');
    }
  });

  test('cloud laps: x only increases within a lap, and a new lap brings a '
      'new height or place', () {
    for (final photographic in [true, false]) {
      for (var index = 0; index < 8; index++) {
        const span = 1900.0, width = 420.0, parallax = .7;
        final origin = index * 211.0;
        var lap = SkyLayerPainter.cloudLap(
          origin: origin,
          wind: 0,
          parallax: parallax,
          span: span,
        );
        var x = SkyLayerPainter.cloudX(
          origin: origin,
          wind: 0,
          parallax: parallax,
          span: span,
          width: width,
        );
        var laps = 0;
        var changed = 0;
        for (var wind = 10.0; wind < 20000; wind += 10) {
          final nextLap = SkyLayerPainter.cloudLap(
            origin: origin,
            wind: wind,
            parallax: parallax,
            span: span,
          );
          final nextX = SkyLayerPainter.cloudX(
            origin: origin,
            wind: wind,
            parallax: parallax,
            span: span,
            width: width,
          );
          if (nextLap == lap) {
            expect(nextX, greaterThan(x));
          } else {
            expect(nextLap, lap + 1);
            expect(nextX, lessThan(x), reason: 'a wrap jumps back left');
            laps++;
            final a = SkyLayerPainter.cloudPass(
              index: index,
              lap: lap,
              photographic: photographic,
            );
            final b = SkyLayerPainter.cloudPass(
              index: index,
              lap: nextLap,
              photographic: photographic,
            );
            if (a != b) changed++;
          }
          lap = nextLap;
          x = nextX;
        }
        expect(laps, greaterThan(3));
        expect(changed, laps, reason: 'index $index');
      }
    }
  });

  test('a gust leaves clouds alone: they are far too large to flinch', () {
    final painter = SkyLayerPainter(
      frameFor(SceneQuality.rich, _noon, scene: AuthLandscapeScene.ecoCity),
    );
    clock.gust = .22;
    final calm = _imageRects(painter, _size);
    clock.gust = 1;
    final gusty = _imageRects(painter, _size);
    expect(calm.length, gusty.length);
    for (var i = 0; i < calm.length; i++) {
      final (_, a) = calm[i];
      final (_, b) = gusty[i];
      expect(b.left, a.left);
      expect(b.height, a.height);
      expect(b.width, a.width);
    }
  });

  test('clouds drift slowly: minutes to cross the view, gusts ignored', () {
    // Pixels per second at a calm, a breezy and a stormy wind speed.
    for (final speed in [0.0, 9.0, 45.0, 120.0]) {
      final velocity = SceneWind.cloudVelocity(speed);
      expect(velocity, greaterThan(1), reason: '$speed km/h');
      expect(velocity, lessThan(6), reason: '$speed km/h');
    }
    final calm = SceneClock(), gusty = SceneClock();
    addTearDown(calm.dispose);
    addTearDown(gusty.dispose);
    AtmosphereConditions gusts(double value) {
      final now = DateTime(2026, 10, 29, 12);
      return AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: 2,
          observedAt: now,
          isDay: true,
          windSpeed: 9,
          windGusts: value,
        ),
      );
    }

    for (var i = 0; i < 60 * 30; i++) {
      calm.advance(1 / 30, gusts(9));
      gusty.advance(1 / 30, gusts(60));
    }
    expect(gusty.sky, closeTo(calm.sky, 1e-6));
    // A minute moves a cloud by less than a sixth of a desktop view.
    expect(calm.sky, lessThan(_size.width / 6));
  });

  test('non-photographic clouds wait for the baked sprite', () {
    final painter = SkyLayerPainter(
      frameFor(
        SceneQuality.rich,
        _noon,
        scene: AuthLandscapeScene.ecoCity,
        withSprites: false,
      ),
    );
    final canvas = TestRecordingCanvas();
    painter.paint(canvas, _size);
    expect(
      canvas.invocations.where(
        (r) =>
            r.invocation.memberName == #drawImageRect ||
            r.invocation.memberName == #drawPath,
      ),
      isEmpty,
    );
  });

  test('sky layer: no saveLayer, no blur, no mesh in the day', () {
    for (final quality in [
      SceneQuality.rich,
      SceneQuality.balanced,
      SceneQuality.lite,
    ]) {
      for (final scene in [
        AuthLandscapeScene.roadside,
        AuthLandscapeScene.resetLake,
        AuthLandscapeScene.ecoCity,
      ]) {
        for (final cover in [.1, .9]) {
          final audit = auditFrame(
            SkyLayerPainter(
              frameFor(
                quality,
                _at(12, isDay: true, cover: cover),
                scene: scene,
              ),
              cloudImage: cloud,
            ),
            _size,
          );
          final reason = '$quality $scene $cover';
          expect(audit.saveLayers, 0, reason: reason);
          expect(audit.blurredPaints, 0, reason: reason);
          expect(audit.drawVerticesCalls, 0, reason: reason);
        }
      }
    }
  });

  test('streaks travel left to right', () {
    for (var index = 0; index < 19; index++) {
      for (var wind = 0.0; wind < 3000; wind += 37) {
        final a = ParticleLayerPainter.streakPosition(
          index: index,
          wind: wind,
          size: _size,
        );
        final b = ParticleLayerPainter.streakPosition(
          index: index,
          wind: wind + 1,
          size: _size,
        );
        if (b.dx < a.dx) {
          // Wrapped from the right edge back to the left.
          expect(a.dx - b.dx, greaterThan(_size.width / 2));
        } else {
          expect(b.dx, greaterThan(a.dx));
          // The air slopes slightly downward as it travels.
          expect(b.dy - a.dy, closeTo((b.dx - a.dx) * SceneWind.slope, 1e-6));
        }
      }
    }
  });

  test('half of the streaks cross the cloud band', () {
    var inBand = 0;
    for (var index = 0; index < 19; index++) {
      final y = ParticleLayerPainter.streakMidY(index: index, size: _size);
      if (y < _size.height * .35) inBand++;
    }
    expect(inBand, greaterThanOrEqualTo(9));
  });

  test('streak alpha peaks with the gust', () {
    expect(
      ParticleLayerPainter.streakAlpha(gust: 1, windSpeed: 9, seed: .5),
      greaterThan(
        ParticleLayerPainter.streakAlpha(gust: .22, windSpeed: 9, seed: .5),
      ),
    );
  });

  test('particle layer streak count follows policy', () {
    for (final quality in SceneQuality.values) {
      for (final scene in [
        AuthLandscapeScene.roadside,
        AuthLandscapeScene.ecoCity,
      ]) {
        final painter = ParticleLayerPainter(
          frameFor(quality, _noon, scene: scene),
        );
        final audit = auditFrame(painter, _size);
        final expected = SceneTierPolicy(quality).streakCount;
        expect(painter.streakEntriesDrawn, expected, reason: '$quality');
        if (expected > 0) {
          expect(audit.drawAtlasCalls, greaterThanOrEqualTo(1));
        }
        expect(audit.saveLayers, 0, reason: '$quality');
      }
    }
    // Without sprites there is nothing to draw streaks with.
    final bare = ParticleLayerPainter(
      frameFor(SceneQuality.rich, _noon, withSprites: false),
    );
    auditFrame(bare, _size);
    expect(bare.streakEntriesDrawn, 0);
  });

  test(
    'cloudEdgeFade smoothly enters from left and dissolves near right canopy '
    'on both desktop and mobile viewports',
    () {
      for (final (visibleLeft, visibleRight, width) in [
        (0.0, 1065.0, 380.0), // desktop
        (0.0, 390.0, 210.0), // mobile
      ]) {
        final farLeft = SkyLayerPainter.cloudEdgeFade(
          left: visibleLeft - width,
          width: width,
          visibleLeft: visibleLeft,
          visibleRight: visibleRight,
        );
        final midSky = SkyLayerPainter.cloudEdgeFade(
          left: (visibleLeft + visibleRight - width) * .45,
          width: width,
          visibleLeft: visibleLeft,
          visibleRight: visibleRight,
        );
        final nearRight = SkyLayerPainter.cloudEdgeFade(
          left: visibleRight - width * .45,
          width: width,
          visibleLeft: visibleLeft,
          visibleRight: visibleRight,
        );
        final pastRight = SkyLayerPainter.cloudEdgeFade(
          left: visibleRight,
          width: width,
          visibleLeft: visibleLeft,
          visibleRight: visibleRight,
        );
        expect(farLeft, 0.0);
        expect(midSky, greaterThan(.95));
        expect(nearRight, inExclusiveRange(0.0, midSky));
        expect(pastRight, 0.0);
      }
    },
  );

  test('cloudTintFor keeps daytime, afternoon, and wet clouds luminous', () {
    final now = DateTime(2026, 10, 29, 16, 20);
    final rainyAfternoon = AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: 61,
        observedAt: now,
        isDay: true,
        cloudCover: .6,
        sunrise: [DateTime(2026, 10, 29, 6)],
        sunset: [DateTime(2026, 10, 29, 18)],
      ),
    );
    final dayTint = SkyLayerPainter.cloudTintFor(_noon);
    final wetTint = SkyLayerPainter.cloudTintFor(rainyAfternoon);
    expect(dayTint.r, greaterThan(.98));
    expect(dayTint.g, greaterThan(.98));
    expect(dayTint.b, greaterThan(.98));
    // Wet clouds stay airy pearl-silver rather than muddy dark charcoal.
    expect(wetTint.r, greaterThan(.88));
    expect(wetTint.g, greaterThan(.90));
    expect(wetTint.b, greaterThan(.92));
  });
}
