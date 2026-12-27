import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/particle_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_tier_policy.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

import 'scene_audit.dart';

const _size = Size(1440, 900);

AtmosphereConditions _at(int code, {int hour = 12, bool isDay = true}) {
  final now = DateTime(2026, 10, 29, hour);
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: code,
      observedAt: now,
      isDay: isDay,
      windSpeed: 9,
      windGusts: 16,
    ),
  );
}

final _noon = _at(2);

/// Where the sprite point [local] (cell coordinates) lands under [t].
Offset _map(RSTransform t, Offset local) => Offset(
  t.tx + t.scos * local.dx - t.ssin * local.dy,
  t.ty + t.ssin * local.dx + t.scos * local.dy,
);

/// Rotation of [t] in 0..2π.
double _angle(RSTransform t) => math.atan2(t.ssin, t.scos) % (math.pi * 2);

/// Every `drawAtlas` in one frame: its image and entry count.
List<(ui.Image, int)> _atlases(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  return [
    for (final recorded in canvas.invocations)
      if (recorded.invocation.memberName == #drawAtlas)
        (
          recorded.invocation.positionalArguments[0] as ui.Image,
          (recorded.invocation.positionalArguments[1] as List).length,
        ),
  ];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SceneSprites sprites;
  late SceneClock clock;

  setUpAll(() async => sprites = await SceneSprites.shared());
  setUp(() => clock = SceneClock());
  tearDown(() => clock.dispose());

  SceneFrame frameFor(
    SceneQuality quality, {
    AtmosphereConditions? conditions,
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
    bool photographic = true,
  }) => SceneFrame(
    clock: clock,
    conditions: conditions ?? _noon,
    quality: quality,
    descriptor: AuthSceneDescriptor.of(scene),
    photographic: photographic,
    animate: true,
    alignment: Alignment.centerRight,
    sprites: sprites,
  );

  test('leaves are one atlas call beside the streaks and the sunlit '
      'pollen', () {
    for (final conditions in [_noon, _at(2, hour: 18), _at(0, hour: 23)]) {
      final painter = ParticleLayerPainter(frameFor(SceneQuality.rich));
      final frame = frameFor(SceneQuality.rich, conditions: conditions);
      final audit = auditFrame(ParticleLayerPainter(frame), _size);
      expect(audit.drawAtlasCalls, lessThanOrEqualTo(3));
      expect(audit.saveLayers, 0);
      expect(audit.blurredPaints, 0);
      final atlases = _atlases(ParticleLayerPainter(frame), _size);
      final leaves = atlases.where((a) => a.$1 == sprites.leafAtlas).toList();
      expect(leaves, hasLength(1));
      expect(
        leaves.single.$2,
        painter.treeLeafCount + painter.fallingLeafCount(_size),
      );
      expect(leaves.single.$2, 14 + 46);
    }
  });

  test('a still frame draws no leaves', () {
    final painter = ParticleLayerPainter(frameFor(SceneQuality.still));
    expect(painter.leafTransforms(_size), isEmpty);
    expect(auditFrame(painter, _size).drawAtlasCalls, 0);
  });

  test('falling leaves never travel against the wind over 60 s', () {
    final painter = ParticleLayerPainter(frameFor(SceneQuality.rich));
    final trees = painter.treeLeafCount;
    final falling = painter.fallingLeafCount(_size);
    const span = 1440.0 + 90;
    double xOf(int leaf) => _map(
      painter.leafTransforms(_size)[trees + falling - 1 - leaf],
      const Offset(32, 32),
    ).dx;
    var previous = [for (var leaf = 0; leaf <= 10; leaf++) xOf(leaf)];
    final travel = List.filled(11, 0.0);
    for (var second = 1; second <= 60; second++) {
      for (var step = 0; step < 30; step++) {
        clock.advance(1 / 30, _noon);
      }
      for (var leaf = 0; leaf <= 10; leaf++) {
        final x = xOf(leaf);
        var dx = x - previous[leaf];
        if (dx < -span / 2) dx += span;
        expect(dx, greaterThanOrEqualTo(0), reason: 'leaf $leaf at $second s');
        travel[leaf] += dx;
        previous[leaf] = x;
      }
    }
    for (final distance in travel) {
      expect(distance, greaterThan(200));
    }
  });

  test('tree-edge leaf count follows the tier', () {
    final counts = [
      for (final quality in SceneQuality.values)
        ParticleLayerPainter(frameFor(quality)).treeLeafCount,
    ];
    expect(counts, [14, 8, 5, 0]);
    for (final quality in SceneQuality.values) {
      expect(counts[quality.index], SceneTierPolicy(quality).treeLeaves);
      final painter = ParticleLayerPainter(frameFor(quality));
      expect(
        painter.leafTransforms(_size),
        hasLength(
          quality == SceneQuality.still
              ? 0
              : painter.treeLeafCount + painter.fallingLeafCount(_size),
        ),
      );
    }
    // No canopy edge on the eco-city plate or on the illustrated scenes.
    for (final photographic in [true, false]) {
      final eco = ParticleLayerPainter(
        frameFor(
          SceneQuality.rich,
          scene: AuthLandscapeScene.ecoCity,
          photographic: photographic,
        ),
      );
      expect(eco.treeLeafCount, 0);
    }
    expect(
      ParticleLayerPainter(
        frameFor(SceneQuality.rich, photographic: false),
      ).treeLeafCount,
      0,
    );
    expect(
      AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity).treeLeafAnchors,
      isEmpty,
    );
  });

  test('tree-edge anchors sit on the canopy, outside the open sky', () {
    for (final scene in [
      AuthLandscapeScene.roadside,
      AuthLandscapeScene.resetLake,
    ]) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final reference = Offset.zero & descriptor.referenceSize;
      final sky = AuthLandscapeGeometry.skyMaskFor(reference);
      expect(descriptor.treeLeafAnchors, hasLength(14));
      for (final anchor in descriptor.treeLeafAnchors) {
        expect(reference.contains(anchor), isTrue);
        // The cutout erases the sky mask (16 px feather): stay clear of it.
        for (final probe in [
          anchor,
          anchor - const Offset(16, 0),
          anchor - const Offset(0, 16),
        ]) {
          expect(sky.contains(probe), isFalse, reason: '$scene $anchor');
        }
        // In the upper canopy band, not down on the shore.
        expect(anchor.dy, lessThan(reference.height * .52));
      }
      // The lite subset still spans the canopy edge.
      final lite = descriptor.treeLeafAnchors.take(5).map((a) => a.dx);
      expect(lite.reduce(math.max) - lite.reduce(math.min), greaterThan(200));
    }
  });

  test('tree-edge leaves hang from their anchors at lite', () {
    final frame = frameFor(SceneQuality.lite);
    final painter = ParticleLayerPainter(frame);
    final transforms = painter.leafTransforms(_size);
    final anchors = frame.descriptor.treeLeafAnchors;
    final reference = frame.descriptor.referenceSize;
    for (var i = 0; i < painter.treeLeafCount; i++) {
      final stem = _map(transforms[i], SceneSprites.leafStem(i % 3));
      final expected = frame.worldPoint(
        _size,
        Offset(
          anchors[i].dx / reference.width,
          anchors[i].dy / reference.height,
        ),
      );
      expect((stem - expected).distance, lessThan(.01));
    }
  });

  test('tree-edge leaves follow the swaying canopy mesh at rich', () {
    clock.sway = 31.7;
    clock.gust = .9;
    final frame = frameFor(SceneQuality.rich);
    final painter = ParticleLayerPainter(frame);
    final transforms = painter.leafTransforms(_size);
    final anchors = frame.descriptor.treeLeafAnchors;
    final reference = frame.descriptor.referenceSize;
    final rect = frame.imageRect(_size);
    for (var i = 0; i < painter.treeLeafCount; i++) {
      final u = anchors[i].dx / reference.width;
      final v = anchors[i].dy / reference.height;
      final sway = CanopyLayerPainter.displacementAt(
        AuthLandscapeScene.roadside,
        u,
        v,
        clock.sway,
        clock.gust,
        clock.force,
      );
      final expected =
          frame.worldPoint(_size, Offset(u, v)) +
          Offset(
            sway.dx * rect.width / reference.width,
            sway.dy * rect.height / reference.height,
          );
      final stem = _map(transforms[i], SceneSprites.leafStem(i % 3));
      expect((stem - expected).distance, lessThan(.01));
    }
  });

  test('tree-edge leaves rock more in a gust', () {
    final painter = ParticleLayerPainter(frameFor(SceneQuality.lite));
    double amplitude(double gust, int leaf) {
      var low = double.infinity, high = -double.infinity;
      for (var t = 0.0; t < 30; t += .05) {
        clock
          ..sway = t
          ..force = 0
          ..gust = gust;
        final angle = _angle(painter.leafTransforms(_size)[leaf]);
        low = math.min(low, angle);
        high = math.max(high, angle);
      }
      return (high - low) / 2;
    }

    for (var leaf = 0; leaf < painter.treeLeafCount; leaf++) {
      final calm = amplitude(.25, leaf);
      final gust = amplitude(1, leaf);
      expect(gust, greaterThan(calm * 1.5), reason: 'leaf $leaf');
      expect(gust, lessThanOrEqualTo(.35 + 1e-9));
      expect(calm, greaterThan(0));
    }
  });

  test('snow keeps three falling leaves, and no tier exceeds its cap', () {
    final snow = ParticleLayerPainter(
      frameFor(SceneQuality.rich, conditions: _at(73), photographic: false),
    );
    expect(snow.fallingLeafCount(_size), 3);
    expect(snow.leafTransforms(_size), hasLength(3));
    for (final quality in SceneQuality.values) {
      for (final code in [0, 61, 73, 95]) {
        for (final size in [_size, const Size(390, 844)]) {
          final painter = ParticleLayerPainter(
            frameFor(quality, conditions: _at(code)),
          );
          expect(
            painter.fallingLeafCount(size),
            lessThanOrEqualTo(SceneTierPolicy(quality).fallingLeafCap),
          );
        }
      }
    }
  });

  test('falling leaves still cover the illustrated scenes', () {
    for (final scene in AuthLandscapeScene.values) {
      final painter = ParticleLayerPainter(
        frameFor(SceneQuality.balanced, scene: scene, photographic: false),
      );
      expect(painter.treeLeafCount, 0);
      expect(painter.leafTransforms(_size), hasLength(23));
    }
  });
}
