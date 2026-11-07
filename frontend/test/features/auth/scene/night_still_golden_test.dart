import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

import 'scene_audit.dart';

// The still night frame of the roadside scene: lit windows, the baked moon
// with its halo, and the cool moonlight wash with glints on the lake.
//
// Goldens were generated on macOS; image filtering differs slightly between
// platforms, so they are compared on macOS only. Regenerate with
// `flutter test --update-goldens test/features/auth/scene/night_still_golden_test.dart`.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SceneSprites sprites;
  late ui.Image plate;

  setUpAll(() async {
    sprites = await SceneSprites.shared();
    final data = await rootBundle.load(AuthLandscapeGeometry.nightAsset);
    final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
    plate = (await codec.getNextFrame()).image;
    codec.dispose();
  });
  tearDownAll(() => plate.dispose());

  final now = DateTime(2026, 10, 29, 22);
  final night = AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: 0,
      observedAt: now,
      isDay: false,
      cloudCover: .1,
      windSpeed: 9,
      windGusts: 16,
    ),
  );

  // testWidgets only takes a bool skip; the group carries the reason.
  group('night still golden', skip: _skipReason, () {
    // The login screen's phone and desktop framings of the plate.
    for (final (size, alignment) in const [
      (Size(390, 844), Alignment(-.25, -.1)),
      (Size(1440, 900), Alignment.centerRight),
    ]) {
      final name = '${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('still night roadside $name', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: const ValueKey('golden'),
              child: SkyAmbience(
                isDark: true,
                photographic: true,
                landscapeImage: plate,
                landscapeAlignment: alignment,
                conditions: night,
                sprites: sprites,
                debugQuality: SceneQuality.still,
              ),
            ),
          ),
        );
        // Let the canopy cutout bake so the frame matches the app's.
        await pumpUntilCanopyBaked(tester);
        await expectLater(
          find.byKey(const ValueKey('golden')),
          matchesGoldenFile('goldens/night_still_roadside_$name.png'),
        );
        await tester.pumpWidget(const SizedBox());
      });
    }
  });
}

/// Null on macOS, where the goldens were generated.
final String? _skipReason = Platform.isMacOS
    ? null
    : 'Goldens were generated on macOS; image filtering differs slightly on '
          'other platforms.';
