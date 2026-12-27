import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_models.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

const _scenes = [AuthLandscapeScene.roadside, AuthLandscapeScene.resetLake];

/// Shortest way between two angles.
double _turn(double a, double b) =>
    math.atan2(math.sin(b - a), math.cos(b - a)).abs();

SceneFrame _frame(
  SceneClock clock, {
  AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  SceneQuality quality = SceneQuality.rich,
  int hour = 12,
  Alignment alignment = Alignment.centerRight,
}) => SceneFrame(
  clock: clock,
  conditions: AtmosphereConditions(now: DateTime(2026, 10, 29, hour)),
  quality: quality,
  descriptor: AuthSceneDescriptor.of(scene),
  photographic: true,
  animate: true,
  alignment: alignment,
);

void main() {
  test('every object glides: no jump or flip between two frames', () {
    for (final scene in _scenes) {
      final clock = SceneClock();
      addTearDown(clock.dispose);
      final frame = _frame(clock, scene: scene);
      var before = SceneModels.layout(frame);
      // Largest change between two frames, and where it happened.
      final worst = <String, (double, String)>{};
      for (var i = 0; i < 60 * 90; i++) {
        clock.advance(1 / 60, frame.conditions);
        final now = SceneModels.layout(frame);
        if (now.length != before.length) fail('$scene changed at ${clock.t} s');
        for (final (j, b) in now.indexed) {
          final a = before[j];
          void note(String what, double change) {
            if (change > (worst[what]?.$1 ?? -1)) {
              worst[what] = (change, '$scene ${b.kind} $j at ${clock.t} s');
            }
          }

          final (dx, dy, dz) = (b.x - a.x, b.y - a.y, b.z - a.z);
          note('step', math.sqrt(dx * dx + dy * dy + dz * dz));
          note('heading', _turn(a.heading, b.heading));
          note('pitch', _turn(a.pitch, b.pitch));
          note('roll', _turn(a.roll, b.roll));
        }
        before = now;
      }
      for (final (what, limit) in [
        ('step', .16),
        ('heading', .04),
        ('pitch', .06),
        ('roll', .03),
      ]) {
        final (change, where) = worst[what]!;
        expect(change, lessThan(limit), reason: '$what, $where');
      }
    }
  });

  test('ducks stay on the water and turn through every direction', () {
    for (final scene in _scenes) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final camera = descriptor.camera!;
      for (var i = 0; i < descriptor.duckCount; i++) {
        final quarters = <int>{};
        for (var t = 0.0; t < 300; t += .5) {
          final p = SceneDucks.poseAt(i, t, scene: scene, camera: camera);
          final at = camera.project(p.x, p.z);
          expect(descriptor.lake.contains(at), isTrue, reason: '$i $t $at');
          quarters.add((p.heading % (2 * math.pi)) ~/ (math.pi / 2));
        }
        expect(quarters, hasLength(4), reason: '$scene duck $i');
      }
    }
  });

  // Pages of several shapes, with the scene in a column beside the form.
  List<Rect> windows(SceneFrame frame) => [
    for (final size in const [
      Size(1440, 900),
      Size(880, 900),
      Size(780, 768),
      Size(1360, 1080),
      Size(620, 820),
    ])
      () {
        final rect = frame.imageRect(size);
        final fit = rect.width / frame.descriptor.referenceSize.width;
        return Rect.fromLTWH(
          -rect.left / fit,
          -rect.top / fit,
          size.width / fit,
          size.height / fit,
        );
      }(),
  ];

  test('no duck ever swims into a boat or another duck', () {
    for (final scene in _scenes) {
      final clock = SceneClock();
      addTearDown(clock.dispose);
      final frame = _frame(clock, scene: scene);
      for (var i = 0; i < 2400; i++) {
        clock.advance(.25, frame.conditions);
        final now = SceneModels.layout(frame);
        final ducks = now
            .where((p) => !p.kind.boat && p.kind != SceneModelKind.gull)
            .toList();
        for (final (j, duck) in ducks.indexed) {
          for (final boat in now.where((p) => p.kind.boat)) {
            // Distance along and across the hull.
            final (dx, dz) = (duck.x - boat.x, duck.z - boat.z);
            final (c, s) = (math.cos(boat.heading), math.sin(boat.heading));
            final length = boat.kind == SceneModelKind.ferry ? 11.5 : 7.4;
            final clear =
                (dx * c + dz * s).abs() > length / 2 + 1 ||
                (dz * c - dx * s).abs() > 2.6;
            expect(clear, isTrue, reason: '$scene duck $j at ${clock.t} s');
          }
          for (final other in ducks.skip(j + 1)) {
            final gap = math.sqrt(
              math.pow(duck.x - other.x, 2) + math.pow(duck.z - other.z, 2),
            );
            // A duck is .66 m long times its size in the scene.
            expect(
              gap,
              greaterThan((duck.size + other.size) * .66 * .4),
              reason:
                  '$scene ducks $j and ${ducks.indexOf(other)} '
                  'at ${clock.t} s',
            );
          }
        }
      }
    }
  });

  test('boats and gulls turn round before the edge of the picture', () {
    for (final scene in _scenes) {
      final clock = SceneClock();
      addTearDown(clock.dispose);
      final frame = _frame(
        clock,
        scene: scene,
        alignment: const Alignment(.4, 0),
      );
      final camera = frame.descriptor.camera!;
      for (var i = 0; i < 600; i++) {
        clock.advance(.5, frame.conditions);
        for (final window in windows(frame)) {
          for (final p in SceneModels.layout(frame, window: window)) {
            final at = camera.project(p.x, p.z);
            expect(
              at.dx,
              inInclusiveRange(window.left, window.right),
              reason: '$scene ${p.kind} in $window at ${clock.t} s',
            );
            if (p.kind.boat) {
              expect(
                frame.descriptor.lake.contains(at),
                isTrue,
                reason: '$scene ${p.kind} in $window at ${clock.t} s: $at',
              );
            }
          }
        }
      }
    }
  });

  test('only a few ducks are upended at once', () {
    for (var t = 0.0; t < 200; t += .5) {
      final down = [
        for (var i = 0; i < 9; i++) SceneDucks.dive(i, t),
      ].where((d) => d > .5);
      expect(down.length, lessThanOrEqualTo(2), reason: '$t s');
    }
  });

  test('boats and gulls follow the tier and the hour', () {
    final clock = SceneClock();
    addTearDown(clock.dispose);
    int count(SceneFrame f, bool Function(SceneModelKind) take) =>
        SceneModels.layout(f).where((p) => take(p.kind)).length;
    bool gull(SceneModelKind k) => k == SceneModelKind.gull;

    final noon = _frame(clock);
    expect(count(noon, (k) => k.boat), 2);
    expect(count(noon, gull), SceneGulls.count);
    expect(count(_frame(clock, hour: 23), gull), 0);
    expect(count(_frame(clock, quality: SceneQuality.still), gull), 0);
    expect(
      SceneModels.layout(_frame(clock, scene: AuthLandscapeScene.ecoCity)),
      isEmpty,
    );
  });

  test('without WebGL the scene keeps its sprites', () async {
    expect(SceneModels.supported, isFalse);
    expect(await SceneModels.load(), isFalse);
  });

  test('the web renderer and its meshes ship with the page', () {
    expect(File('web/scene3d.js').existsSync(), isTrue);
    final meshes = File('web/scene3d.bin');
    expect(meshes.existsSync(), isTrue);
    expect(meshes.lengthSync(), lessThan(500 * 1024));
  });

  test('ducks go ashore at night and in the rain; both boats stay', () {
    AtmosphereConditions under(int hour, int code) {
      final now = DateTime(2026, 10, 29, hour);
      return AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: code,
          observedAt: now,
          isDay: hour < 18,
        ),
      );
    }

    final clock = SceneClock();
    addTearDown(clock.dispose);
    for (final scene in _scenes) {
      for (final quality in SceneQuality.values) {
        for (final (hour, code, out) in [
          (12, 0, true),
          (12, 53, false),
          (12, 63, false),
          (12, 95, false),
          (22, 0, false),
        ]) {
          final conditions = under(hour, code);
          expect(SceneDucks.swimming(conditions), out, reason: '$hour $code');
          final kinds = [
            for (final pose in SceneModels.layout(
              SceneFrame(
                clock: clock,
                conditions: conditions,
                quality: quality,
                descriptor: AuthSceneDescriptor.of(scene),
                photographic: true,
                animate: true,
                alignment: Alignment.centerRight,
              ),
            ))
              pose.kind,
          ];
          if (kinds.isEmpty) continue;
          bool duck(SceneModelKind k) =>
              k == SceneModelKind.drake || k == SceneModelKind.hen;
          if (!out) expect(kinds.any(duck), isFalse, reason: '$quality $code');
          expect(
            kinds.where((k) => !duck(k) && k != SceneModelKind.gull),
            hasLength(2),
            reason: '$scene $quality $hour $code',
          );
        }
      }
    }
  });
}
