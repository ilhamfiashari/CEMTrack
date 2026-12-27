import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_cutout.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/night_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/particle_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_tier_policy.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/sky_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/water_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/weather_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

import 'scene_audit.dart';

const _layerKeys = [
  'scene-plate',
  'scene-sky',
  'scene-canopy',
  'scene-water',
  'scene-night',
  'scene-particles',
  'scene-weather',
];

AtmosphereConditions _night(int code) {
  final now = DateTime(2026, 10, 29, 22);
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: code,
      observedAt: now,
      isDay: false,
      cloudCover: .9,
      precipitation: 12,
      windSpeed: 18,
      windGusts: 28,
    ),
  );
}

class _ExpensivePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());
    canvas.drawRect(
      Offset.zero & size,
      Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..imageFilter = ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
    );
    canvas.drawCircle(Offset.zero, 4, Paint());
    canvas.drawVertices(
      ui.Vertices(ui.VertexMode.triangles, const [
        Offset.zero,
        Offset(10, 0),
        Offset(0, 10),
      ]),
      BlendMode.srcOver,
      Paint(),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ExpensivePainter oldDelegate) => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ui.Image image;
  late ui.Image cloud;
  late ui.Image ducks;
  late ui.Image cutout;
  late SceneSprites sprites;

  setUpAll(() async {
    Future<ui.Image> load(String asset) async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    }

    image = await load(AuthLandscapeGeometry.dayAsset);
    cloud = await load(AuthLandscapeGeometry.cloudAsset);
    ducks = await load(AuthLandscapeGeometry.duckAsset);
    cutout = await CanopyCutout.bake(image);
    sprites = await SceneSprites.shared();
  });
  tearDownAll(() {
    cutout.dispose();
    image.dispose();
    cloud.dispose();
    ducks.dispose();
  });

  test('tier policy table', () {
    const rich = SceneTierPolicy(SceneQuality.rich);
    const balanced = SceneTierPolicy(SceneQuality.balanced);
    const lite = SceneTierPolicy(SceneQuality.lite);
    const still = SceneTierPolicy(SceneQuality.still);
    final roadside = AuthSceneDescriptor.of(AuthLandscapeScene.roadside);
    final resetLake = AuthSceneDescriptor.of(AuthLandscapeScene.resetLake);
    final ecoCity = AuthSceneDescriptor.of(AuthLandscapeScene.ecoCity);

    expect(
      [
        rich.canopyColumns,
        balanced.canopyColumns,
        lite.canopyColumns,
        still.canopyColumns,
      ],
      [12, 6, 0, 0],
    );
    expect(
      [rich.canopyRows, balanced.canopyRows, lite.canopyRows, still.canopyRows],
      [8, 4, 0, 0],
    );
    expect(
      [rich.treeLeaves, balanced.treeLeaves, lite.treeLeaves, still.treeLeaves],
      [14, 8, 5, 0],
    );
    expect(
      [
        rich.rippleLayers,
        balanced.rippleLayers,
        lite.rippleLayers,
        still.rippleLayers,
      ],
      [2, 1, 1, 0],
    );
    expect(
      [
        rich.windowStride,
        balanced.windowStride,
        lite.windowStride,
        still.windowStride,
      ],
      [1, 2, 4, 1],
    );
    // The largest existing falling-leaf (46) and wind-streak (19) counts,
    // scaled by particleScale exactly as the painters scale them.
    expect(
      [
        rich.fallingLeafCap,
        balanced.fallingLeafCap,
        lite.fallingLeafCap,
        still.fallingLeafCap,
      ],
      [46, 23, 10, 0],
    );
    expect(
      [
        rich.streakCount,
        balanced.streakCount,
        lite.streakCount,
        still.streakCount,
      ],
      [19, 10, 4, 0],
    );
    expect(
      [
        rich.duckCount(roadside),
        balanced.duckCount(roadside),
        lite.duckCount(roadside),
        still.duckCount(roadside),
      ],
      [10, 6, 3, 0],
    );
    expect(
      [
        rich.duckCount(resetLake),
        balanced.duckCount(resetLake),
        lite.duckCount(resetLake),
        still.duckCount(resetLake),
      ],
      [6, 6, 3, 0],
    );
    for (final tier in [rich, balanced, lite, still]) {
      expect(tier.duckCount(ecoCity), 0);
    }
    expect(
      [
        rich.lightFlickerHz,
        balanced.lightFlickerHz,
        lite.lightFlickerHz,
        still.lightFlickerHz,
      ],
      [.07, .06, .03, 0],
    );
  });

  test('scene frame maps the plate and exposes its tier', () {
    final clock = SceneClock();
    final frame = SceneFrame(
      clock: clock,
      conditions: _night(0),
      quality: SceneQuality.balanced,
      descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
      photographic: true,
      animate: true,
      alignment: Alignment.centerRight,
    );
    const size = Size(900, 600);
    final rect = AuthLandscapeGeometry.imageRect(size, Alignment.centerRight);
    expect(frame.imageRect(size), rect);
    expect(
      frame.worldPoint(size, const Offset(.5, .25)),
      Offset(rect.left + rect.width * .5, rect.top + rect.height * .25),
    );
    expect(frame.tier.rippleLayers, 1);
    clock.dispose();
  });

  test('auditFrame counts layers, blurred paints and batched draws', () {
    final audit = auditFrame(_ExpensivePainter(), const Size(40, 40));
    expect(audit.saveLayers, 1);
    expect(audit.blurredPaints, 2);
    expect(audit.drawAtlasCalls, 0);
    expect(audit.drawVerticesCalls, 1);
    expect(audit.totalCalls, 6);
  });

  test('a tinted frame equals the untinted frame modulated by the tint '
      '(what the ColorFiltered over the stack did), in every layer', () async {
    const size = Size(720, 450);
    const tint = Color(0xFFCF9B9F);
    final clock = SceneClock()
      // Gusty air, clouds over the canopy edge.
      ..t = 17 * 3 + .1
      ..wind = 900
      ..gust = .8;

    Future<List<int>> render(
      List<CustomPainter> painters, {
      Color? modulate,
      Color ground = const Color(0xFF101010),
    }) async {
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      // A dark ground (the plate), so no layer saturates a channel:
      // modulate is only linear below white.
      canvas.drawColor(ground, BlendMode.src);
      for (final painter in painters) {
        painter.paint(canvas, size);
      }
      if (modulate != null) canvas.drawColor(modulate, BlendMode.modulate);
      final picture = recorder.endRecording();
      final rendered = await picture.toImage(
        size.width.toInt(),
        size.height.toInt(),
      );
      final data = await rendered.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );
      rendered.dispose();
      picture.dispose();
      return data!.buffer.asUint8List();
    }

    AtmosphereConditions at(int hour, int minute, int code) {
      final now = DateTime(2026, 10, 29, hour, minute);
      return AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: code,
          observedAt: now,
          isDay: hour >= 6 && hour < 18,
          cloudCover: .7,
          precipitation: 6,
          windSpeed: 14,
          windGusts: 26,
          sunrise: [DateTime(2026, 10, 29, 6)],
          sunset: [DateTime(2026, 10, 29, 18)],
        ),
      );
    }

    List<CustomPainter> layers(AtmosphereConditions conditions, Color tint) {
      final frame = SceneFrame(
        clock: clock,
        conditions: conditions,
        quality: SceneQuality.rich,
        descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
        photographic: true,
        animate: true,
        alignment: Alignment.centerRight,
        sprites: sprites,
        tint: tint,
      );
      return [
        SkyLayerPainter(frame, cloudImage: cloud),
        CanopyLayerPainter(frame, plate: image, cutout: cutout),
        WaterLayerPainter(frame, duckImage: ducks),
        NightLayerPainter(frame),
        ParticleLayerPainter(frame),
        WeatherLayerPainter(frame),
      ];
    }

    for (final (name, conditions) in [
      ('rainy sunset', at(17, 45, 63)),
      ('night storm', at(22, 0, 95)),
    ]) {
      final ground = layers(conditions, tint).first as SkyLayerPainter;
      final groundTinted = ground.tinted(const Color(0xFF101010));
      // Layer by layer over a dark ground standing in for the plate: the
      // canopy redraws bright plate pixels, and a stack over them could
      // saturate, where modulate stops being linear.
      final untintedLayers = layers(conditions, SceneFrame.noTint);
      final tintedLayers = layers(conditions, tint);
      var drawn = 0;
      for (var k = 0; k < untintedLayers.length; k++) {
        final reference = await render([untintedLayers[k]], modulate: tint);
        final tinted = await render([tintedLayers[k]], ground: groundTinted);
        var worst = 0;
        var layerDrawn = 0;
        final groundBytes = [
          (groundTinted.r * 255).round(),
          (groundTinted.g * 255).round(),
          (groundTinted.b * 255).round(),
        ];
        for (var i = 0; i < reference.length; i++) {
          final d = (reference[i] - tinted[i]).abs();
          if (d > worst) worst = d;
          if (i % 4 == 0 && tinted[i] > 0x18) drawn++;
          if (i % 4 < 3 && (tinted[i] - groundBytes[i % 4]).abs() > 2) {
            layerDrawn++;
          }
        }
        // A layer that draws nothing would match trivially.
        expect(
          layerDrawn,
          greaterThan(50),
          reason: '$name ${untintedLayers[k].runtimeType} drew nothing',
        );
        // Only 8-bit rounding tells the two apart; the overlapping veils of
        // rain round once each.
        expect(
          worst,
          lessThanOrEqualTo(untintedLayers[k] is WeatherLayerPainter ? 6 : 3),
          reason: '$name ${untintedLayers[k].runtimeType}',
        );
      }
      expect(drawn, greaterThan(1000), reason: name);
    }
    clock.dispose();
  });

  test('a tinted frame adds no saveLayer and no blur to any layer', () {
    final clock = SceneClock()..t = 37;
    final now = DateTime(2026, 10, 29, 17, 45);
    final sunset = AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: 2,
        observedAt: now,
        cloudCover: .7,
        windSpeed: 12,
        windGusts: 22,
        sunrise: [DateTime(2026, 10, 29, 6)],
        sunset: [DateTime(2026, 10, 29, 18)],
      ),
    );
    expect(sunset.phase, SkyPhase.sunset);
    for (final quality in SceneQuality.values) {
      final frame = SceneFrame(
        clock: clock,
        conditions: sunset,
        quality: quality,
        descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
        photographic: true,
        animate: true,
        alignment: Alignment.centerRight,
        sprites: sprites,
        // The backdrop's sunset tint.
        tint: const Color(0xFFCF9B9F),
      );
      for (final painter in <CustomPainter>[
        SkyLayerPainter(frame, cloudImage: cloud),
        CanopyLayerPainter(frame, plate: image, cutout: cutout),
        WaterLayerPainter(frame, duckImage: ducks),
        NightLayerPainter(frame),
        ParticleLayerPainter(frame),
      ]) {
        final audit = auditFrame(painter, const Size(1440, 900));
        final reason = '$quality ${painter.runtimeType}';
        expect(audit.saveLayers, 0, reason: reason);
        expect(audit.blurredPaints, 0, reason: reason);
      }
    }
    clock.dispose();
  });

  test('night and weather layers do not repaint on the clock when they have '
      'nothing to draw', () {
    final clock = SceneClock();
    AtmosphereConditions at(int hour, int code) {
      final now = DateTime(2026, 10, 29, hour);
      return AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: code,
          observedAt: now,
          isDay: hour >= 6 && hour < 18,
          windSpeed: 9,
          windGusts: 16,
        ),
      );
    }

    bool repaintsOnTick(CustomPainter painter) {
      var ticks = 0;
      void listener() => ticks++;
      painter.addListener(listener);
      clock.advance(1 / 30, at(12, 0));
      painter.removeListener(listener);
      return ticks > 0;
    }

    SceneFrame frame(AtmosphereConditions conditions, {bool baked = true}) =>
        SceneFrame(
          clock: clock,
          conditions: conditions,
          quality: SceneQuality.rich,
          descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
          photographic: true,
          animate: true,
          alignment: Alignment.centerRight,
          sprites: baked ? sprites : null,
        );

    // Clear noon: no lights, no weather.
    expect(repaintsOnTick(NightLayerPainter(frame(at(12, 0)))), isFalse);
    expect(repaintsOnTick(WeatherLayerPainter(frame(at(12, 0)))), isFalse);
    // Night lights flicker; rain falls.
    expect(repaintsOnTick(NightLayerPainter(frame(at(22, 0)))), isTrue);
    expect(repaintsOnTick(WeatherLayerPainter(frame(at(12, 63)))), isTrue);
    expect(repaintsOnTick(WeatherLayerPainter(frame(at(12, 45)))), isTrue);
    // No sprites yet: the night layer has nothing to draw either.
    expect(
      repaintsOnTick(NightLayerPainter(frame(at(22, 0), baked: false))),
      isFalse,
    );
    // The other layers always move with the clock.
    expect(repaintsOnTick(SkyLayerPainter(frame(at(12, 0)))), isTrue);
    clock.dispose();
  });

  test('every layer painter paints without sprites or images', () {
    final clock = SceneClock();
    for (final quality in SceneQuality.values) {
      for (final code in [0, 45, 65, 75, 95, 96]) {
        for (final photographic in [true, false]) {
          final frame = SceneFrame(
            clock: clock,
            conditions: _night(code),
            quality: quality,
            descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
            photographic: photographic,
            animate: true,
            alignment: Alignment.centerRight,
          );
          for (final painter in <CustomPainter>[
            SkyLayerPainter(frame),
            CanopyLayerPainter(frame, plate: image, cutout: null),
            WaterLayerPainter(frame),
            NightLayerPainter(frame),
            ParticleLayerPainter(frame),
            WeatherLayerPainter(frame),
          ]) {
            expect(
              () => auditFrame(painter, const Size(900, 600)),
              returnsNormally,
            );
          }
        }
      }
    }
    clock.dispose();
  });

  testWidgets('layer stack keys (photographic scenes gain scene-canopy, '
      'which replaced the plate mesh)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SkyAmbience(
          isDark: true,
          photographic: true,
          landscapeImage: image,
          cloudImage: cloud,
          duckImage: ducks,
          conditions: _night(0),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    for (final key in _layerKeys) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    final plate = find.descendant(
      of: find.byKey(const ValueKey('scene-plate')),
      matching: find.byType(RawImage),
    );
    expect(plate, findsOneWidget);
    expect(tester.widget<RawImage>(plate).image, image);

    await tester.pumpWidget(
      MaterialApp(
        home: SkyAmbience(
          isDark: true,
          scene: AuthLandscapeScene.ecoCity,
          conditions: _night(0),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const ValueKey('scene-plate')), findsNothing);
    expect(find.byKey(const ValueKey('scene-canopy')), findsNothing);
    for (final key in _layerKeys.where(
      (key) => key != 'scene-plate' && key != 'scene-canopy',
    )) {
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('layers paint nothing without images', (tester) async {
    for (final code in [0, 65, 95]) {
      await tester.pumpWidget(
        MaterialApp(
          home: SkyAmbience(
            isDark: true,
            photographic: true,
            conditions: _night(code),
          ),
        ),
      );
      for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull);
      }
    }
    await tester.pumpWidget(const SizedBox());
  });
}
