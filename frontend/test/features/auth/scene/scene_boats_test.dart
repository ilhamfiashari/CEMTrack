import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';

const _scenes = [AuthLandscapeScene.roadside, AuthLandscapeScene.resetLake];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every boat stays on the water for a whole round', () {
    for (final scene in _scenes) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final camera = descriptor.camera!;
      expect(descriptor.boats, hasLength(2), reason: '$scene');
      for (final course in descriptor.boats) {
        for (var t = 0.0; t < 400; t += 2) {
          final at = course.poseAt(t, camera).position;
          expect(
            descriptor.lake.contains(at),
            isTrue,
            reason: '$scene ${course.kind} at $t s: $at',
          );
        }
      }
    }
  });

  test('boats travel at walking pace, bow first, larger when nearer', () {
    for (final scene in _scenes) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final camera = descriptor.camera!;
      for (final course in descriptor.boats) {
        for (var t = 0.0; t < 400; t += 5) {
          final a = course.poseAt(t, camera);
          final b = course.poseAt(t + 1, camera);
          final step = b.position.dx - a.position.dx;
          expect(step.abs(), lessThan(45), reason: '$scene at $t s');
          // Broadside, the bow points where the boat is going.
          if (a.across.abs() > .8) {
            expect(step * a.across, greaterThan(0), reason: '$scene at $t s');
          }
          if (a.distance < b.distance) {
            expect(a.scale, greaterThan(b.scale));
            expect(a.position.dy, greaterThan(b.position.dy));
          }
          expect(a.heading, inInclusiveRange(0, 2 * math.pi));
        }
      }
    }
  });

  test('two boats of one lake never sail through each other', () {
    for (final scene in _scenes) {
      final descriptor = AuthSceneDescriptor.of(scene);
      final [a, b] = descriptor.boats;
      final gap = (a.z - b.z).abs() - a.radiusZ - b.radiusZ;
      expect(gap, greaterThan(5), reason: '$scene');
    }
  });
}
