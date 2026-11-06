import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/living_landscape.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ui.Image image;
  late ui.Image cloud;
  late ui.Image ducks;
  late ui.Image resetImage;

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
  });
  tearDownAll(() {
    image.dispose();
    cloud.dispose();
    ducks.dispose();
    resetImage.dispose();
  });

  test('west and east winds carry the scene in the matching direction', () {
    for (final speed in [0.0, 2.0, 18.0, 60.0]) {
      for (final gust in [0.0, .5, 1.0]) {
        double velocity(double direction) =>
            AuthSceneMotion.horizontalWindVelocity(
              speed: speed,
              peak: speed + 12,
              direction: direction,
              gust: gust,
            );
        expect(velocity(270), greaterThan(0));
        expect(velocity(90), lessThan(0));
        expect(velocity(0), closeTo(0, 1e-10));
        expect(velocity(180), closeTo(0, 1e-10));
        // A slightly westward crosswind must not be forced to the right.
        expect(velocity(5), lessThan(0));
        expect(velocity(355), greaterThan(0));
      }
    }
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
    'cloud texture deforms visibly without moving its placement rectangle',
    () async {
      Future<Uint8List> cloudFrame(double time) async {
        final recorder = ui.PictureRecorder();
        LivingCloudMesh().paint(
          Canvas(recorder),
          cloud,
          const Rect.fromLTWH(20, 20, 580, 250),
          time,
          .4,
          Colors.white,
          .9,
        );
        final picture = recorder.endRecording();
        final image = await picture.toImage(640, 320);
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawRgba,
        );
        final pixels = Uint8List.fromList(bytes!.buffer.asUint8List());
        image.dispose();
        picture.dispose();
        return pixels;
      }

      final before = await cloudFrame(0);
      final after = await cloudFrame(4);
      var changingPixels = 0;
      for (var i = 3; i < before.length; i += 4) {
        if ((before[i] - after[i]).abs() > 16) changingPixels++;
      }
      expect(changingPixels, greaterThan(500));
    },
  );

  test(
    'cached canopy mask retains feathered alpha and clears the canopy',
    () async {
      final mask = await AuthLandscapeGeometry.prepareSkyMask();
      final data = await mask.toByteData(format: ui.ImageByteFormat.rawRgba);
      final pixels = data!.buffer.asUint8List();
      var feathered = 0;
      for (var i = 3; i < pixels.length; i += 4) {
        if (pixels[i] > 5 && pixels[i] < 250) feathered++;
      }
      expect(feathered, greaterThan(1000));
      int alpha(double x, double y) =>
          pixels[((y * mask.height).floor() * mask.width +
                      (x * mask.width).floor()) *
                  4 +
              3];
      expect(alpha(.2, .5), greaterThan(250));
      expect(alpha(.94, .1), lessThan(5));
      mask.dispose();
    },
  );

  Future<Uint8List> frame(
    double time, {
    bool animate = true,
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
  }) async {
    final recorder = ui.PictureRecorder();
    LivingLandscapeMesh().paint(
      Canvas(recorder),
      AuthLandscapeGeometry.referenceSize,
      scene == AuthLandscapeScene.resetLake ? resetImage : image,
      Alignment.centerRight,
      time,
      8,
      animate,
      scene: scene,
    );
    final picture = recorder.endRecording();
    final rendered = await picture.toImage(1555, 1011);
    final data = await rendered.toByteData(format: ui.ImageByteFormat.rawRgba);
    final pixels = Uint8List.fromList(data!.buffer.asUint8List());
    rendered.dispose();
    picture.dispose();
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

  test(
    'reset water and canopy move while the skyline and shore rocks stay fixed',
    () async {
      const scene = AuthLandscapeScene.resetLake;
      final first = await frame(0, scene: scene);
      final second = await frame(3, scene: scene);
      expect(
        region(first, 1000, 850),
        isNot(equals(region(second, 1000, 850))),
      );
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
    },
  );

  test(
    'water and leaves move while buildings, road and car remain anchored',
    () async {
      final first = await frame(0);
      final second = await frame(3);
      expect(region(first, 700, 760), isNot(equals(region(second, 700, 760))));
      expect(
        region(first, 1200, 100),
        isNot(equals(region(second, 1200, 100))),
      );
      for (final point in [
        const Offset(700, 570),
        const Offset(1300, 960),
        const Offset(1490, 850),
      ]) {
        expect(
          region(first, point.dx.toInt(), point.dy.toInt()),
          region(second, point.dx.toInt(), point.dy.toInt()),
        );
      }
    },
  );

  test(
    'reduced motion leaves the photograph unchanged as time advances',
    () async {
      expect(await frame(0, animate: false), await frame(10, animate: false));
    },
  );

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
