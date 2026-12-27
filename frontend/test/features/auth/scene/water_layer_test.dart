import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_tier_policy.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/water_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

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

/// Number of tiled ripple rectangles: rect draws filled by an image shader.
int _tiledRects(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return canvas.invocations.where((recorded) {
    final call = recorded.invocation;
    if (call.memberName != #drawRect) return false;
    final paint = call.positionalArguments[1] as Paint;
    return paint.shader is ui.ImageShader;
  }).length;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SceneSprites sprites;
  late ui.Image ducks;
  late SceneClock clock;

  setUpAll(() async {
    sprites = await SceneSprites.shared();
    final data = await rootBundle.load(AuthLandscapeGeometry.duckAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    ducks = (await codec.getNextFrame()).image;
    codec.dispose();
  });
  tearDownAll(() => ducks.dispose());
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

  test('water layer has no blur and no saveLayer', () {
    for (final quality in [
      SceneQuality.rich,
      SceneQuality.balanced,
      SceneQuality.lite,
    ]) {
      for (final scene in AuthLandscapeScene.values) {
        final duckImage = scene == AuthLandscapeScene.ecoCity ? null : ducks;
        for (final conditions in [_night, _noon]) {
          final audit = auditFrame(
            WaterLayerPainter(
              frameFor(quality, conditions, scene: scene),
              duckImage: duckImage,
            ),
            _size,
          );
          final reason = '$quality $scene ${conditions.phase}';
          expect(audit.saveLayers, 0, reason: reason);
          expect(audit.blurredPaints, 0, reason: reason);
        }
      }
    }
  });

  test('ducks are one atlas call', () {
    final frame = frameFor(SceneQuality.rich, _noon);
    final withDucks = auditFrame(
      WaterLayerPainter(frame, duckImage: ducks),
      _size,
    );
    expect(withDucks.drawAtlasCalls, greaterThanOrEqualTo(1));
    expect(withDucks.drawAtlasCalls, lessThanOrEqualTo(3));
    final withoutDucks = auditFrame(WaterLayerPainter(frame), _size);
    expect(withDucks.drawAtlasCalls - withoutDucks.drawAtlasCalls, 1);
  });

  test('no ducks are painted at night', () {
    final frame = frameFor(SceneQuality.rich, _night);
    int calls(WaterLayerPainter painter) =>
        auditFrame(painter, _size).drawAtlasCalls;
    expect(
      calls(WaterLayerPainter(frame, duckImage: ducks)),
      calls(WaterLayerPainter(frame)),
    );
  });

  test('ripples scroll left to right', () {
    final before0 = WaterLayerPainter.rippleOffset(clock, 0);
    final before1 = WaterLayerPainter.rippleOffset(clock, 1);
    for (var i = 0; i < 300; i++) {
      clock.advance(1 / 60, _noon);
    }
    final moved0 = WaterLayerPainter.rippleOffset(clock, 0) - before0;
    final moved1 = WaterLayerPainter.rippleOffset(clock, 1) - before1;
    expect(moved0.dx, greaterThan(0));
    expect(moved1.dx, greaterThan(0));
    expect(moved0.dx, greaterThan(moved1.dx));
    // A slight downward slope, never against the wind.
    expect(moved0.dy, greaterThan(0));
    expect(moved0.dy, lessThan(moved0.dx * .5));
  });

  test('ripple layers follow tier policy', () {
    for (final quality in SceneQuality.values) {
      final expected = SceneTierPolicy(quality).rippleLayers;
      for (final scene in AuthLandscapeScene.values) {
        final sceneExpected = scene == AuthLandscapeScene.ecoCity
            ? expected
            : 0;
        expect(
          _tiledRects(
            WaterLayerPainter(
              frameFor(quality, _noon, scene: scene),
              duckImage: ducks,
            ),
            _size,
          ),
          sceneExpected,
          reason: '$quality $scene',
        );
      }
    }
    expect(
      [
        for (final q in [
          SceneQuality.rich,
          SceneQuality.balanced,
          SceneQuality.lite,
        ])
          SceneTierPolicy(q).rippleLayers,
      ],
      [2, 1, 1],
    );
  });

  test('ecoCity water has ripples and glints but no ducks or exhaust', () {
    final frame = frameFor(
      SceneQuality.rich,
      _night,
      scene: AuthLandscapeScene.ecoCity,
    );
    final painter = WaterLayerPainter(frame, duckImage: ducks);
    expect(_tiledRects(painter, _size), 2);
    // Only the glint column; no duck or exhaust atlas.
    expect(auditFrame(painter, _size).drawAtlasCalls, 1);
    expect(
      auditFrame(
        WaterLayerPainter(
          frameFor(SceneQuality.rich, _noon, scene: AuthLandscapeScene.ecoCity),
        ),
        _size,
      ).drawAtlasCalls,
      0,
    );
    expect(AuthDuckSchool.countFor(AuthLandscapeScene.ecoCity), 0);
    expect(AuthDuckSchool.countFor(AuthLandscapeScene.roadside), 10);
    expect(AuthDuckSchool.countFor(AuthLandscapeScene.resetLake), 6);
  });

  test('water is mapped through the scene reference size', () {
    for (final scene in AuthLandscapeScene.values) {
      final frame = frameFor(SceneQuality.rich, _night, scene: scene);
      final reference = AuthSceneDescriptor.of(scene).referenceSize;
      final rect = AuthLandscapeGeometry.imageRect(
        _size,
        Alignment.centerRight,
        reference: reference,
      );
      expect(frame.imageRect(_size), rect, reason: '$scene');
      final canvas = TestRecordingCanvas();
      WaterLayerPainter(frame, duckImage: ducks).paint(canvas, _size);
      final scale = canvas.invocations
          .map((recorded) => recorded.invocation)
          .firstWhere((call) => call.memberName == #scale);
      expect(
        scale.positionalArguments[0] as double,
        closeTo(rect.width / reference.width, 1e-9),
        reason: '$scene',
      );
      expect(
        scale.positionalArguments[1] as double,
        closeTo(rect.height / reference.height, 1e-9),
        reason: '$scene',
      );
    }
  });

  test('water paints without sprites or duck image', () {
    for (final quality in SceneQuality.values) {
      for (final scene in AuthLandscapeScene.values) {
        for (final duckImage in [null, ducks]) {
          final frame = frameFor(
            quality,
            _night,
            scene: scene,
            withSprites: false,
          );
          final audit = auditFrame(
            WaterLayerPainter(frame, duckImage: duckImage),
            _size,
          );
          expect(audit.saveLayers, 0);
          expect(audit.blurredPaints, 0);
          expect(_tiledRects(WaterLayerPainter(frame), _size), 0);
        }
      }
    }
  });
}
