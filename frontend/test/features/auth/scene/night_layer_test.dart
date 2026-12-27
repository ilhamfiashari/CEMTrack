import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/night_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/particle_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_tier_policy.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/sky_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/water_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

import 'scene_audit.dart';

const _size = Size(1440, 900);

AtmosphereConditions _at(int hour, {bool isDay = false}) {
  final now = DateTime(2026, 10, 29, hour);
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: 0,
      observedAt: now,
      isDay: isDay,
      cloudCover: .1,
      windSpeed: 9,
      windGusts: 16,
    ),
  );
}

final _night = _at(22);
final _noon = _at(12, isDay: true);

/// No report: the clock alone puts 17:30 in the sunset phase.
final _dusk = AtmosphereConditions(now: DateTime(2026, 10, 29, 17, 30));

Future<ui.Image> _load(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}

/// The recorded `drawRawAtlas` calls of one frame.
List<Invocation> _rawAtlases(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return [
    for (final recorded in canvas.invocations)
      if (recorded.invocation.memberName == #drawRawAtlas) recorded.invocation,
  ];
}

/// The `drawImageRect` calls of one frame as (image, destination, paint).
List<(ui.Image, Rect, Paint)> _imageRects(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return [
    for (final recorded in canvas.invocations)
      if (recorded.invocation.memberName == #drawImageRect)
        (
          recorded.invocation.positionalArguments[0] as ui.Image,
          recorded.invocation.positionalArguments[2] as Rect,
          recorded.invocation.positionalArguments[3] as Paint,
        ),
  ];
}

int _alphaOf(int argb) => (argb >> 24) & 0xFF;

double _luma(Uint8List rgba, int width, int x, int y) {
  final i = (y * width + x) * 4;
  return .2126 * rgba[i] + .7152 * rgba[i + 1] + .0722 * rgba[i + 2];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SceneSprites sprites;
  late SceneClock clock;
  late ui.Image nightPlate;

  setUpAll(() async {
    sprites = await SceneSprites.shared();
    nightPlate = await _load(AuthLandscapeGeometry.nightAsset);
  });
  tearDownAll(() => nightPlate.dispose());
  setUp(() => clock = SceneClock());
  tearDown(() => clock.dispose());

  SceneFrame frameFor(
    SceneQuality quality,
    AtmosphereConditions conditions, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
    Alignment alignment = Alignment.centerRight,
    bool withSprites = true,
  }) => SceneFrame(
    clock: clock,
    conditions: conditions,
    quality: quality,
    descriptor: AuthSceneDescriptor.of(scene),
    photographic: scene != AuthLandscapeScene.ecoCity,
    animate: true,
    alignment: alignment,
    sprites: withSprites ? sprites : null,
  );

  test('light level follows the sky phase', () {
    expect(NightLayerPainter.lightLevel(SkyPhase.day), 0);
    expect(NightLayerPainter.lightLevel(SkyPhase.afternoon), 0);
    expect(NightLayerPainter.lightLevel(SkyPhase.night), 1);
    for (final phase in [SkyPhase.sunset, SkyPhase.sunrise]) {
      final level = NightLayerPainter.lightLevel(phase);
      expect(level, greaterThan(0), reason: '$phase');
      expect(level, lessThan(1), reason: '$phase');
    }
    expect(_dusk.phase, SkyPhase.sunset);
  });

  test('water reflections: off at noon, partial at dusk, full at night', () {
    expect(NightLayerPainter.waterReflectionLevel(SkyPhase.day), 0);
    expect(NightLayerPainter.waterReflectionLevel(SkyPhase.afternoon), 0);
    expect(NightLayerPainter.waterReflectionLevel(SkyPhase.night), 1);
    for (final phase in [SkyPhase.sunset, SkyPhase.sunrise]) {
      final level = NightLayerPainter.waterReflectionLevel(phase);
      expect(level, greaterThan(0), reason: '$phase');
      expect(level, lessThan(1), reason: '$phase');
    }
    // The still frame has its static exposure; only live tiers shimmer.
    expect(const SceneTierPolicy(SceneQuality.still).lightFlickerHz, 0);
  });

  test('night layer draws lights only at night, dimmer at dusk', () {
    for (final scene in AuthLandscapeScene.values) {
      final day = auditFrame(
        NightLayerPainter(frameFor(SceneQuality.rich, _noon, scene: scene)),
        _size,
      );
      expect(day.drawAtlasCalls, 0, reason: '$scene');

      final night = _rawAtlases(
        NightLayerPainter(frameFor(SceneQuality.rich, _night, scene: scene)),
        _size,
      );
      // Water reflections and the windows, each one raw-atlas call.
      expect(night, hasLength(2), reason: '$scene');
      final dusk = _rawAtlases(
        NightLayerPainter(frameFor(SceneQuality.rich, _dusk, scene: scene)),
        _size,
      );
      expect(dusk, hasLength(2), reason: '$scene');

      // Additive glow sprites, tinted per window by the atlas colours.
      final call = night.last;
      expect(call.positionalArguments[0], same(sprites.glow));
      expect((call.positionalArguments[6] as Paint).blendMode, BlendMode.plus);

      int maxAlpha(Invocation call) =>
          (call.positionalArguments[3] as Int32List)
              .map(_alphaOf)
              .reduce((a, b) => a > b ? a : b);
      expect(maxAlpha(dusk.last), greaterThan(0), reason: '$scene');
      expect(
        maxAlpha(dusk.last),
        lessThan(maxAlpha(night.last)),
        reason: '$scene',
      );
    }
  });

  test('window stride follows the tier', () {
    for (final scene in AuthLandscapeScene.values) {
      final windows = AuthSceneDescriptor.of(scene).windows.length;
      for (final quality in SceneQuality.values) {
        final painter = NightLayerPainter(
          frameFor(quality, _night, scene: scene),
        );
        auditFrame(painter, _size);
        final stride = SceneTierPolicy(quality).windowStride;
        expect(
          painter.windowEntriesDrawn,
          (windows / stride).ceil(),
          reason: '$scene $quality',
        );
        final atlas = _rawAtlases(painter, _size).last;
        expect(
          (atlas.positionalArguments[1] as Float32List).length,
          4 * (windows / stride).ceil(),
          reason: '$scene $quality',
        );
      }
    }
  });

  test('still lights are steady at brightness .8, other tiers flicker', () {
    List<int> colors(SceneQuality quality, double t) {
      clock.t = t;
      return (_rawAtlases(
                NightLayerPainter(frameFor(quality, _night)),
                _size,
              ).last.positionalArguments[3]
              as Int32List)
          .map(_alphaOf)
          .toList();
    }

    final still = colors(SceneQuality.still, 12);
    expect(colors(SceneQuality.still, 40), still);
    // Every window at the same steady alpha.
    expect(still.toSet(), hasLength(1));
    expect(still.first, greaterThan(0));
    for (final quality in [
      SceneQuality.rich,
      SceneQuality.balanced,
      SceneQuality.lite,
    ]) {
      expect(
        colors(quality, 12),
        isNot(colors(quality, 15)),
        reason: '$quality',
      );
    }
  });

  test('water reflections shimmer on the clock, clipped to the lake', () {
    List<int> colors(double t) {
      clock.t = t;
      final calls = _rawAtlases(
        NightLayerPainter(frameFor(SceneQuality.rich, _dusk)),
        _size,
      );
      return (calls.first.positionalArguments[3] as Int32List)
          .map(_alphaOf)
          .toList();
    }

    expect(colors(12), isNot(equals(colors(13))));

    final canvas = TestRecordingCanvas();
    NightLayerPainter(frameFor(SceneQuality.rich, _dusk)).paint(canvas, _size);
    final names = canvas.invocations.map((r) => r.invocation.memberName);
    expect(names, contains(#clipPath));
    // Still one additive atlas draw for the reflections, no blur or layer.
    final audit = auditFrame(
      NightLayerPainter(frameFor(SceneQuality.rich, _dusk)),
      _size,
    );
    expect(audit.saveLayers, 0);
    expect(audit.blurredPaints, 0);
  });

  test('window fades are slow: per-window periods match the old 10-26 s', () {
    // A window's rate multiplier spans .6..1.4 of the tier's Hz.
    (double, double) periods(SceneQuality quality) {
      final hz = SceneTierPolicy(quality).lightFlickerHz;
      return (1 / (hz * 1.4), 1 / (hz * .6));
    }

    for (final (quality, low, high) in const [
      (SceneQuality.rich, 10.0, 26.0),
      (SceneQuality.balanced, 11.5, 28.5),
      (SceneQuality.lite, 23.0, 56.0),
    ]) {
      final (fastest, slowest) = periods(quality);
      expect(fastest, inInclusiveRange(low, high), reason: '$quality');
      expect(slowest, inInclusiveRange(low, high), reason: '$quality');
      // The fastest window really repeats only after that period.
      final hz = SceneTierPolicy(quality).lightFlickerHz;
      double at(double t) => NightLayerPainter.brightness(
        t: t,
        hz: hz,
        rateSeed: 1,
        phaseSeed: .1,
      );
      expect(at(3 + fastest), moreOrLessEquals(at(3), epsilon: 1e-9));
      // Within one second a window drifts only slightly: subtle, no blink.
      for (var t = 0.0; t < 60; t += .5) {
        expect(
          (at(t + 1) - at(t)).abs(),
          lessThan(.45),
          reason: '$quality t=$t',
        );
      }
    }
    expect(const SceneTierPolicy(SceneQuality.still).lightFlickerHz, 0);
  });

  test('without sprites the night layer draws no lights', () {
    final audit = auditFrame(
      NightLayerPainter(
        frameFor(SceneQuality.rich, _night, withSprites: false),
      ),
      _size,
    );
    expect(audit.drawAtlasCalls, 0);
    expect(audit.blurredPaints, 0);
  });

  test('moon is the baked sprite with its glow, no craters per frame', () {
    for (final scene in AuthLandscapeScene.values) {
      final painter = SkyLayerPainter(
        frameFor(SceneQuality.rich, _night, scene: scene),
      );
      final images = _imageRects(painter, _size).map((e) => e.$1).toList();
      expect(images, contains(same(sprites.moon)), reason: '$scene');
      expect(images, contains(same(sprites.moonGlow)), reason: '$scene');
      expect(
        images.indexOf(sprites.moonGlow),
        lessThan(images.indexOf(sprites.moon)),
        reason: 'the halo sits behind the disc ($scene)',
      );
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, _size);
      final names = canvas.invocations.map((r) => r.invocation.memberName);
      expect(names, isNot(contains(#drawPath)), reason: '$scene');
      expect(names, isNot(contains(#drawArc)), reason: '$scene');
    }
  });

  test('moonlight washes the canopy and lake at night only', () {
    for (final scene in AuthLandscapeScene.values) {
      final night = _imageRects(
        NightLayerPainter(frameFor(SceneQuality.rich, _night, scene: scene)),
        _size,
      ).where((e) => identical(e.$1, sprites.glow)).toList();
      expect(night, hasLength(1), reason: '$scene');
      final (_, rect, paint) = night.single;
      expect(paint.blendMode, BlendMode.plus);
      // A wide, faint wash rather than a spot.
      expect(rect.width, greaterThan(_size.width * .5), reason: '$scene');
      expect(rect.height, greaterThan(_size.height * .5), reason: '$scene');
      final day = _imageRects(
        NightLayerPainter(frameFor(SceneQuality.rich, _noon, scene: scene)),
        _size,
      );
      expect(day, isEmpty, reason: '$scene');
    }
  });

  test('sky, night, water and particle layers: no blur, no saveLayer', () {
    for (final scene in AuthLandscapeScene.values) {
      for (final quality in SceneQuality.values) {
        for (final conditions in [_noon, _dusk, _night]) {
          for (final withSprites in [true, false]) {
            final frame = frameFor(
              quality,
              conditions,
              scene: scene,
              withSprites: withSprites,
            );
            final reason =
                '$scene $quality ${conditions.phase} sprites=$withSprites';
            for (final painter in <CustomPainter>[
              SkyLayerPainter(frame),
              NightLayerPainter(frame),
              WaterLayerPainter(frame),
              ParticleLayerPainter(frame),
            ]) {
              final audit = auditFrame(painter, _size);
              expect(
                audit.saveLayers,
                0,
                reason: '${painter.runtimeType} $reason',
              );
              expect(
                audit.blurredPaints,
                0,
                reason: '${painter.runtimeType} $reason',
              );
            }
          }
        }
      }
    }
  });

  test('still keeps the moon, stars, lights and glints in the frame', () {
    final frame = frameFor(SceneQuality.still, _night);
    final sky = _imageRects(SkyLayerPainter(frame), _size);
    expect(sky.map((e) => e.$1), contains(same(sprites.moon)));
    expect(auditFrame(SkyLayerPainter(frame), _size).drawAtlasCalls, 1);
    // Water reflections and the lit windows.
    expect(auditFrame(NightLayerPainter(frame), _size).drawAtlasCalls, 2);
    // The moon's column of glints on the lake.
    expect(auditFrame(WaterLayerPainter(frame), _size).drawAtlasCalls, 1);
    // No leaves or streaks in a still frame: only save, clipRect, restore.
    expect(auditFrame(ParticleLayerPainter(frame), _size).totalCalls, 3);
  });

  test('lights stay on the skyline when the viewport is a phone crop', () {
    for (final scene in AuthLandscapeScene.values) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final reference = descriptor.referenceSize;
      for (final viewport in const [Size(390, 844), Size(1440, 900)]) {
        for (final alignment in const [
          Alignment.centerRight,
          Alignment(-.25, -.1),
        ]) {
          final frame = frameFor(
            SceneQuality.rich,
            _night,
            scene: scene,
            alignment: alignment,
          );
          // The plate is a RawImage with BoxFit.cover: paintImage crops the
          // source with the alignment and fills the viewport.
          final fitted = applyBoxFit(BoxFit.cover, reference, viewport);
          final source = alignment.inscribe(
            fitted.source,
            Offset.zero & reference,
          );
          final sx = viewport.width / source.width;
          final sy = viewport.height / source.height;
          for (final window in descriptor.windows) {
            final expected = Rect.fromLTRB(
              (window.left - source.left) * sx,
              (window.top - source.top) * sy,
              (window.right - source.left) * sx,
              (window.bottom - source.top) * sy,
            );
            final actual = NightLayerPainter.windowRect(
              frame,
              viewport,
              window,
            );
            for (final (a, e) in [
              (actual.left, expected.left),
              (actual.top, expected.top),
              (actual.right, expected.right),
              (actual.bottom, expected.bottom),
            ]) {
              expect(
                a,
                moreOrLessEquals(e, epsilon: 1e-6),
                reason: '$scene $viewport $alignment',
              );
            }
          }
        }
      }
    }
  });

  testWidgets('still frame is complete and static', (tester) async {
    tester.view.physicalSize = _size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const boundaryKey = ValueKey('capture');

    Future<Uint8List> capture() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      final bytes = await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
        image.dispose();
        return data!.buffer.asUint8List();
      });
      return bytes!;
    }

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(
          key: boundaryKey,
          child: SkyAmbience(
            isDark: true,
            photographic: true,
            landscapeImage: nightPlate,
            conditions: _night,
            sprites: sprites,
            debugQuality: SceneQuality.still,
          ),
        ),
      ),
    );
    // Let the canopy cutout bake, then let 10 s pass.
    await pumpUntilCanopyBaked(tester);
    expect(find.byKey(const ValueKey('sky-still')), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    expect(tester.binding.transientCallbackCount, 0);
    final first = await capture();
    await tester.pump(const Duration(seconds: 3));
    final second = await capture();
    expect(second, first);

    // The plate alone, fitted exactly as SkyAmbience fits it.
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: RawImage(
          image: nightPlate,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          filterQuality: FilterQuality.medium,
        ),
      ),
    );
    await tester.pump();
    final plate = await capture();
    final width = _size.width.toInt();
    final frame = frameFor(SceneQuality.still, _night);
    var brighter = 0;
    final windows = AuthSceneDescriptor.of(AuthLandscapeScene.roadside).windows;
    for (final window in windows) {
      final center = NightLayerPainter.windowRect(frame, _size, window).center;
      final x = center.dx.round();
      final y = center.dy.round();
      if (_luma(first, width, x, y) > _luma(plate, width, x, y) + 8) {
        brighter++;
      }
    }
    expect(brighter, greaterThan(windows.length ~/ 2));
    // The moon disc is drawn over the plate's sky.
    final moon = frame.worldPoint(_size, const Offset(.36, .13));
    expect(
      _luma(first, width, moon.dx.round(), moon.dy.round()),
      greaterThan(_luma(plate, width, moon.dx.round(), moon.dy.round()) + 40),
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('hazard and tail lamps follow the weather', () {
    AtmosphereConditions at(int code) {
      final now = DateTime(2026, 10, 29, 12);
      return AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(code: code, observedAt: now, isDay: true),
      );
    }

    for (final code in [45, 53, 63, 82, 95, 96]) {
      // Drizzle asks for lamps, not for a warning.
      expect(NightLayerPainter.hazard(at(code)), code != 53, reason: '$code');
      expect(NightLayerPainter.tailLevel(at(code), 0), 1, reason: '$code');
    }
    expect(NightLayerPainter.hazard(at(0)), isFalse);
    expect(NightLayerPainter.tailLevel(at(0), 0), 0);
    expect(NightLayerPainter.hazard(_night), isFalse);
    expect(NightLayerPainter.tailLevel(_night, 0), 1);
  });

  test('brake and hazard lamps come and go, never faster than is safe', () {
    expect(NightLayerPainter.brake(5), 1);
    expect(NightLayerPainter.brake(12), 0);
    var starts = 0;
    var lit = false;
    for (var t = 0.0; t < 60; t += .01) {
      final now = NightLayerPainter.blink(t) > .5;
      if (now && !lit) starts++;
      lit = now;
    }
    // Car rules ask for 60 to 120 a minute; three a second can harm.
    expect(starts, inInclusiveRange(60, 120));
  });
}
