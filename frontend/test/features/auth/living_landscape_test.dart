import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_cutout.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_clock.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_descriptor.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_frame.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/sky_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ui.Image image;
  late ui.Image cloud;
  late ui.Image ducks;
  late ui.Image resetImage;
  late ui.Image dayCutout;
  late ui.Image resetCutout;

  setUpAll(() async {
    final bytes = await rootBundle.load(AuthLandscapeGeometry.dayAsset);
    final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
    image = (await codec.getNextFrame()).image;
    codec.dispose();
    Future<ui.Image> load(String asset) async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      return image;
    }

    cloud = await load(AuthLandscapeGeometry.cloudAsset);
    ducks = await load(AuthLandscapeGeometry.duckAsset);
    resetImage = await load(
      AuthLandscapeGeometry.dayFor(AuthLandscapeScene.resetLake),
    );
    dayCutout = await CanopyCutout.bake(image);
    resetCutout = await CanopyCutout.bake(resetImage);
  });
  tearDownAll(() {
    image.dispose();
    cloud.dispose();
    ducks.dispose();
    resetImage.dispose();
    dayCutout.dispose();
    resetCutout.dispose();
  });

  test('leaf flutter never reverses horizontal travel against the wind', () {
    for (final depth in [.3, .5, .8, 1.0]) {
      for (final phase in [0.0, 1.5, 3.0, 4.5]) {
        for (var wind = -400.0; wind < 400; wind += .5) {
          final before = AuthSceneMotion.leafDrift(wind, depth, phase);
          final after = AuthSceneMotion.leafDrift(wind + .5, depth, phase);
          expect(after, greaterThan(before));
        }
      }
    }
  });

  test('reset lake has six moving ducks without changing the login school', () {
    const scene = AuthLandscapeScene.resetLake;
    expect(AuthDuckSchool.countFor(scene), 6);
    expect(AuthDuckSchool.countFor(AuthLandscapeScene.roadside), 10);
    final water = AuthLandscapeGeometry.lakeFor(scene);
    var movers = 0;
    for (var i = 0; i < AuthDuckSchool.countFor(scene); i++) {
      if ((AuthDuckSchool.poseAt(i, 18, scene: scene).center -
                  AuthDuckSchool.poseAt(i, 12, scene: scene).center)
              .distance >
          20) {
        movers++;
      }
      for (var t = 0; t < 120; t += 2) {
        expect(
          water.contains(
            AuthDuckSchool.poseAt(i, t.toDouble(), scene: scene).center,
          ),
          isTrue,
          reason: 'Reset duck $i left the lake at $t seconds',
        );
      }
    }
    expect(movers, greaterThanOrEqualTo(4));
  });

  test(
    'ten ducks travel visibly in both directions and stay in open water',
    () {
      expect(AuthDuckSchool.count, 10);
      final poses = [
        for (var i = 0; i < AuthDuckSchool.count; i++)
          AuthDuckSchool.poseAt(i, 12),
      ];
      expect(poses.any((pose) => pose.direction > 0), isTrue);
      expect(poses.any((pose) => pose.direction < 0), isTrue);
      var visibleTravellers = 0;
      for (var i = 0; i < AuthDuckSchool.count; i++) {
        if ((AuthDuckSchool.poseAt(i, 18).center - poses[i].center).distance >
            20) {
          visibleTravellers++;
        }
        for (var second = 0; second < 120; second += 2) {
          expect(
            AuthLandscapeGeometry.lakeMask.contains(
              AuthDuckSchool.poseAt(i, second.toDouble()).center,
            ),
            isTrue,
            reason: 'Duck $i left open water at $second seconds',
          );
        }
      }
      expect(visibleTravellers, greaterThanOrEqualTo(6));
    },
  );

  test(
    'cloud texture keeps its shape and drifts right with the wind '
    '(the LivingCloudMesh deformation was removed for a lighter frame)',
    () async {
      Future<Uint8List> cloudFrame(double wind) async {
        final clock = SceneClock()
          ..t = 20
          ..sky = wind;
        final recorder = ui.PictureRecorder();
        SkyLayerPainter(
          SceneFrame(
            clock: clock,
            conditions: AtmosphereConditions(now: DateTime(2026, 10, 29, 12)),
            quality: SceneQuality.rich,
            descriptor: AuthSceneDescriptor.of(AuthLandscapeScene.roadside),
            photographic: true,
            animate: true,
            alignment: Alignment.centerRight,
          ),
          cloudImage: cloud,
        ).paint(Canvas(recorder), AuthLandscapeGeometry.referenceSize);
        final picture = recorder.endRecording();
        final image = await picture.toImage(1555, 1011);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final pixels = Uint8List.fromList(bytes!.buffer.asUint8List());
        image.dispose();
        picture.dispose();
        clock.dispose();
        return pixels;
      }

      // Horizontal shift that best maps one frame's cloud alpha onto the
      // next: a rigid bank carried by the wind moves right, never left.
      int bestShift(Uint8List a, Uint8List b) {
        var best = 0;
        var bestError = double.infinity;
        for (var d = -40; d <= 40; d += 2) {
          var error = 0.0;
          for (var y = 0; y < 400; y += 2) {
            for (var x = 60; x < 1000; x += 2) {
              error +=
                  (a[(y * 1555 + x) * 4 + 3] - b[(y * 1555 + x + d) * 4 + 3])
                      .abs();
            }
          }
          if (error < bestError) {
            bestError = error;
            best = d;
          }
        }
        return best;
      }

      final before = await cloudFrame(500);
      final after = await cloudFrame(530);
      // Same wind, same picture: the bank is rigid and does not wobble.
      expect(await cloudFrame(500), before);
      expect(bestShift(before, after), greaterThan(0));
    },
  );

  test('canopy cutout keeps a feathered sky edge and erases the open sky '
      '(the baked cutout replaced the cached sky mask)', () async {
    final cutout = await CanopyCutout.bake(image);
    final data = await cutout.toByteData(format: ui.ImageByteFormat.rawRgba);
    final pixels = data!.buffer.asUint8List();
    var feathered = 0;
    for (var i = 3; i < pixels.length; i += 4) {
      if (pixels[i] > 5 && pixels[i] < 250) feathered++;
    }
    expect(feathered, greaterThan(1000));
    int alpha(double x, double y) =>
        pixels[((y * cutout.height).floor() * cutout.width +
                    (x * cutout.width).floor()) *
                4 +
            3];
    // The same probes the old mask used, now inverted: sky is erased and
    // the canopy is kept.
    expect(alpha(.2, .5), lessThan(5));
    expect(alpha(.94, .1), greaterThan(250));
    cutout.dispose();
  });

  Future<Uint8List> frame(
    double time, {
    bool animate = true,
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  }) async {
    final plate = scene == AuthLandscapeScene.resetLake ? resetImage : image;
    final cutout = scene == AuthLandscapeScene.resetLake
        ? resetCutout
        : dayCutout;
    final clock = SceneClock()
      ..t = time
      ..sway = time;
    final sceneFrame = SceneFrame(
      clock: clock,
      conditions: AtmosphereConditions(now: DateTime(2026, 10, 29, 12)),
      quality: SceneQuality.rich,
      descriptor: AuthSceneDescriptor.of(scene),
      photographic: true,
      animate: animate,
      alignment: Alignment.centerRight,
    );
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawImage(plate, Offset.zero, Paint());
    CanopyLayerPainter(
      sceneFrame,
      plate: plate,
      cutout: cutout,
    ).paint(canvas, AuthLandscapeGeometry.referenceSize);
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(1555, 1011);
    final data = await rendered.toByteData(format: ui.ImageByteFormat.rawRgba);
    final pixels = Uint8List.fromList(data!.buffer.asUint8List());
    rendered.dispose();
    picture.dispose();
    clock.dispose();
    return pixels;
  }

  List<int> region(Uint8List pixels, int x, int y) => [
    for (var dy = 0; dy < 8; dy++)
      for (var dx = 0; dx < 8; dx++)
        ...pixels.sublist(
          ((y + dy) * 1555 + x + dx) * 4,
          ((y + dy) * 1555 + x + dx) * 4 + 4,
        ),
  ];

  test('reset canopy moves while the skyline and shore rocks stay fixed '
      '(lake ripples moved to the water layer)', () async {
    const scene = AuthLandscapeScene.resetLake;
    final first = await frame(0, scene: scene);
    final second = await frame(3, scene: scene);
    expect(region(first, 1000, 80), isNot(equals(region(second, 1000, 80))));
    for (final point in [const Offset(850, 580), const Offset(600, 960)]) {
      expect(
        region(first, point.dx.toInt(), point.dy.toInt()),
        region(second, point.dx.toInt(), point.dy.toInt()),
      );
    }
    expect(
      await frame(0, scene: scene, animate: false),
      await frame(5, scene: scene, animate: false),
    );
  });

  test('leaves move while buildings, road and car remain anchored '
      '(the canopy mesh no longer deforms the lake)', () async {
    final first = await frame(0);
    final second = await frame(3);
    expect(region(first, 1200, 100), isNot(equals(region(second, 1200, 100))));
    expect(region(first, 900, 150), isNot(equals(region(second, 900, 150))));
    for (final point in [
      const Offset(700, 570),
      const Offset(700, 760),
      const Offset(1300, 960),
      const Offset(1490, 850),
    ]) {
      expect(
        region(first, point.dx.toInt(), point.dy.toInt()),
        region(second, point.dx.toInt(), point.dy.toInt()),
      );
    }
  });

  test('reduced motion keeps the canopy still as time advances '
      '(canopy layer instead of the plate mesh)', () async {
    expect(await frame(0, animate: false), await frame(10, animate: false));
  });

  testWidgets(
    'all weather and wildlife paint on the photograph without errors',
    (tester) async {
      final now = DateTime(2026, 10, 29, 22);
      for (final code in [0, 51, 65, 75, 95]) {
        await tester.pumpWidget(
          MaterialApp(
            home: SkyAmbience(
              isDark: true,
              photographic: true,
              landscapeImage: image,
              cloudImage: cloud,
              duckImage: ducks,
              conditions: AtmosphereConditions(
                now: now,
                weather: AtmosphereWeather(
                  code: code,
                  observedAt: now,
                  isDay: false,
                ),
              ),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 6));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(const SizedBox());
    },
  );
}
