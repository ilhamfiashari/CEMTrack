import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';

void main() {
  test('window counts are unchanged for photo scenes', () {
    expect(
      AuthSceneDescriptor.of(AuthLandscapeScene.roadside).windows.length,
      122,
    );
    expect(
      AuthSceneDescriptor.of(AuthLandscapeScene.resetLake).windows.length,
      156,
    );
    final eco = AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity).windows;
    expect(eco.length, inInclusiveRange(60, 200));
  });

  test('duck counts and reference sizes', () {
    expect(AuthSceneDescriptor.of(AuthLandscapeScene.roadside).duckCount, 10);
    expect(AuthSceneDescriptor.of(AuthLandscapeScene.resetLake).duckCount, 6);
    expect(AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity).duckCount, 0);
    expect(
      AuthSceneDescriptor.of(AuthLandscapeScene.roadside).referenceSize,
      const Size(1555, 1011),
    );
    expect(
      AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity).referenceSize,
      const Size(1672, 941),
    );
  });

  test('every window and lake bound lies inside the reference canvas', () {
    bool inside(Rect canvas, Rect r) =>
        r.left >= canvas.left &&
        r.top >= canvas.top &&
        r.right <= canvas.right &&
        r.bottom <= canvas.bottom;
    for (final scene in AuthLandscapeScene.values) {
      final d = AuthSceneDescriptor.of(scene);
      final canvas = Offset.zero & d.referenceSize;
      for (final w in d.windows) {
        expect(inside(canvas, w), isTrue, reason: '$scene window $w');
      }
      expect(
        inside(canvas, d.lake.getBounds()),
        isTrue,
        reason: '$scene lake ${d.lake.getBounds()}',
      );
    }
  });

  test(
    'ecoCity lake is on the left and contains (200, 800) but not (1200, 800)',
    () {
      final lake = AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity).lake;
      expect(lake.contains(const Offset(200, 800)), isTrue);
      expect(lake.contains(const Offset(1200, 800)), isFalse);
      expect(lake.getBounds().right, lessThan(800));
    },
  );

  test('imageRect covers the viewport for each scene reference', () {
    for (final scene in AuthLandscapeScene.values) {
      final ref = AuthSceneDescriptor.of(scene).referenceSize;
      for (final viewport in const [Size(390, 844), Size(1440, 900)]) {
        final rect = AuthLandscapeGeometry.imageRect(
          viewport,
          Alignment.centerRight,
          reference: ref,
        );
        expect(rect.width, greaterThanOrEqualTo(viewport.width - 1e-9));
        expect(rect.height, greaterThanOrEqualTo(viewport.height - 1e-9));
        expect(
          (rect.width / rect.height - ref.width / ref.height).abs(),
          lessThan(1e-6),
        );
      }
    }
  });

  test('dayFor/nightFor ecoCity return the two login_eco_city assets', () {
    expect(
      AuthLandscapeGeometry.dayFor(AuthLandscapeScene.ecoCity),
      'assets/images/login_eco_city.webp',
    );
    expect(
      AuthLandscapeGeometry.nightFor(AuthLandscapeScene.ecoCity),
      'assets/images/login_eco_city_dark.webp',
    );
  });
}
