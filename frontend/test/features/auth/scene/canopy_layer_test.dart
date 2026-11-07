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

import 'scene_audit.dart';

const _size = Size(1440, 900);

AtmosphereConditions _at(int hour, {bool isDay = false, double cover = .1}) {
  final now = DateTime(2026, 10, 29, hour);
  return AtmosphereConditions(
    now: now,
    weather: AtmosphereWeather(
      code: 2,
      observedAt: now,
      isDay: isDay,
      cloudCover: cover,
      windSpeed: 9,
      windGusts: 16,
    ),
  );
}

final _night = _at(22);
final _noon = _at(12, isDay: true);

Future<ui.Image> _load(String asset) async {
  final data = await rootBundle.load(asset);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  return image;
}

Future<Uint8List> _pixels(ui.Image image) async {
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  return Uint8List.fromList(data!.buffer.asUint8List());
}

bool _onRing(int index, int columns, int rows) {
  final row = index ~/ (columns + 1);
  final column = index % (columns + 1);
  return row == 0 || row == rows || column == 0 || column == columns;
}

double _maxLength(List<Offset> offsets) => offsets.fold(
  0,
  (longest, d) => d.distance > longest ? d.distance : longest,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ui.Image day;
  late ui.Image night;
  late ui.Image reset;
  late ui.Image cloud;
  late ui.Image dayCutout;
  late SceneClock clock;

  setUpAll(() async {
    day = await _load(AuthLandscapeGeometry.dayAsset);
    night = await _load(AuthLandscapeGeometry.nightAsset);
    reset = await _load(
      AuthLandscapeGeometry.dayFor(AuthLandscapeScene.resetLake),
    );
    cloud = await _load(AuthLandscapeGeometry.cloudAsset);
    dayCutout = await CanopyCutout.bake(day);
  });
  tearDownAll(() {
    day.dispose();
    night.dispose();
    reset.dispose();
    cloud.dispose();
    dayCutout.dispose();
  });
  setUp(() => clock = SceneClock());
  tearDown(() => clock.dispose());

  SceneFrame frameFor(
    SceneQuality quality,
    AtmosphereConditions conditions, {
    AuthLandscapeScene scene = AuthLandscapeScene.roadside,
    bool animate = true,
  }) => SceneFrame(
    clock: clock,
    conditions: conditions,
    quality: quality,
    descriptor: AuthSceneDescriptor.of(scene),
    photographic: scene != AuthLandscapeScene.ecoCity,
    animate: animate,
    alignment: Alignment.centerRight,
  );

  test('cutout is transparent in open sky and opaque in the canopy', () async {
    expect(dayCutout.width, (day.width * .74).ceil());
    expect(dayCutout.height, (day.height * .57).ceil());
    final pixels = await _pixels(dayCutout);
    int alpha(double u, double v) =>
        pixels[((v * day.height).floor() * dayCutout.width +
                    (u * day.width).floor()) *
                4 +
            3];
    expect(alpha(.10, .10), 0);
    expect(alpha(.62, .20), greaterThan(200));
  });

  test('border vertices never move', () {
    for (final scene in [
      AuthLandscapeScene.roadside,
      AuthLandscapeScene.resetLake,
    ]) {
      final regions = [
        CanopyLayerPainter.cutoutRegion,
        ...CanopyLayerPainter.strips(scene),
      ];
      for (final region in regions) {
        for (final (columns, rows) in [(12, 8), (6, 4), (4, 9), (2, 2)]) {
          final offsets = CanopyLayerPainter.displacements(
            columns: columns,
            rows: rows,
            t: 3.7,
            gust: 1,
            scene: scene,
            region: region,
          );
          expect(offsets, hasLength((columns + 1) * (rows + 1)));
          for (var i = 0; i < offsets.length; i++) {
            if (_onRing(i, columns, rows)) {
              expect(offsets[i], Offset.zero, reason: '$scene $region $i');
            }
          }
        }
      }
    }
    final rich = CanopyLayerPainter.displacements(
      columns: 12,
      rows: 8,
      t: 3.7,
      gust: 1,
    );
    expect(rich.where((d) => d != Offset.zero), isNotEmpty);
  });

  test('displacement grows with gust', () {
    for (final t in [0.0, 3.7, 11.2, 40.5]) {
      final calm = CanopyLayerPainter.displacements(
        columns: 12,
        rows: 8,
        t: t,
        gust: .25,
      );
      final gusty = CanopyLayerPainter.displacements(
        columns: 12,
        rows: 8,
        t: t,
        gust: 1,
      );
      expect(_maxLength(gusty), greaterThan(_maxLength(calm) * 1.2));
    }
  });

  test('leaves flutter: neighbouring vertices do not move as one block', () {
    final a = CanopyLayerPainter.displacements(
      columns: 12,
      rows: 8,
      t: 5,
      gust: 1,
    );
    final b = CanopyLayerPainter.displacements(
      columns: 12,
      rows: 8,
      t: 5.25,
      gust: 1,
    );
    // Vertex (8, 2) and (9, 2) sit in the full canopy; over a quarter second
    // they change by different amounts because the flutter phase differs.
    const i = 2 * 13 + 8;
    final changeA = b[i] - a[i];
    final changeB = b[i + 1] - a[i + 1];
    expect((changeA - changeB).distance, greaterThan(.2));
    // On average the canopy leans downwind (+x).
    final mean = a.fold<double>(0, (sum, d) => sum + d.dx) / a.length;
    expect(mean, greaterThan(0));
  });

  test('balanced mesh is 6x4 and lite draws a single image rect', () {
    for (final quality in SceneQuality.values) {
      final painter = CanopyLayerPainter(
        frameFor(quality, _noon),
        plate: day,
        cutout: dayCutout,
      );
      final audit = auditFrame(painter, _size);
      final canvas = TestRecordingCanvas();
      painter.paint(canvas, _size);
      final imageRects = canvas.invocations
          .where((call) => call.invocation.memberName == #drawImageRect)
          .length;
      switch (quality) {
        case SceneQuality.rich || SceneQuality.balanced:
          // The cutout plus the two plate strips, each one mesh.
          expect(audit.drawVerticesCalls, 3, reason: '$quality');
          expect(imageRects, 0, reason: '$quality');
        case SceneQuality.lite || SceneQuality.still:
          expect(audit.drawVerticesCalls, 0, reason: '$quality');
          expect(imageRects, 1, reason: '$quality');
      }
    }
    expect(
      CanopyLayerPainter.displacements(columns: 6, rows: 4, t: 1, gust: 1),
      hasLength(7 * 5),
    );
  });

  test('mesh shaders are shared per image across painter instances', () {
    // SkyAmbience builds a new painter on every rebuild; a shader per
    // instance would be a new GPU object each time and never disposed.
    List<Shader?> shaders() {
      final canvas = TestRecordingCanvas();
      CanopyLayerPainter(
        frameFor(SceneQuality.rich, _noon),
        plate: day,
        cutout: dayCutout,
      ).paint(canvas, _size);
      return [
        for (final recorded in canvas.invocations)
          if (recorded.invocation.memberName == #drawVertices)
            (recorded.invocation.positionalArguments[2] as Paint).shader,
      ];
    }

    final first = shaders();
    final second = shaders();
    expect(first, hasLength(3));
    for (var i = 0; i < first.length; i++) {
      expect(first[i], isNotNull);
      expect(identical(first[i], second[i]), isTrue, reason: 'mesh $i');
    }
    // The cutout and the plate strips sample different images.
    expect(identical(first[0], first[1]), isFalse);
  });

  test('reduced motion draws the cutout as one still image rect', () {
    final audit = auditFrame(
      CanopyLayerPainter(
        frameFor(SceneQuality.rich, _noon, animate: false),
        plate: day,
        cutout: dayCutout,
      ),
      _size,
    );
    expect(audit.drawVerticesCalls, 0);
  });

  test('canopy layer paints nothing until the cutout is baked, or on '
      'ecoCity', () {
    for (final quality in SceneQuality.values) {
      final pending = auditFrame(
        CanopyLayerPainter(frameFor(quality, _noon), plate: day, cutout: null),
        _size,
      );
      final eco = auditFrame(
        CanopyLayerPainter(
          frameFor(quality, _noon, scene: AuthLandscapeScene.ecoCity),
          plate: day,
          cutout: dayCutout,
        ),
        _size,
      );
      // save, clipRect, restore only.
      expect(pending.totalCalls, 3);
      expect(eco.totalCalls, 3);
    }
  });

  test('no blur and no saveLayer', () {
    for (final quality in SceneQuality.values) {
      for (final scene in AuthLandscapeScene.values) {
        for (final conditions in [_noon, _night]) {
          final frame = frameFor(quality, conditions, scene: scene);
          final reason = '$quality $scene ${conditions.phase}';
          final sky = auditFrame(
            SkyLayerPainter(frame, cloudImage: cloud),
            _size,
          );
          expect(sky.saveLayers, 0, reason: reason);
          // The moon is a baked sprite now, so night skies are blur-free too.
          expect(sky.blurredPaints, 0, reason: reason);
          final canopy = auditFrame(
            CanopyLayerPainter(frame, plate: day, cutout: dayCutout),
            _size,
          );
          expect(canopy.saveLayers, 0, reason: reason);
          expect(canopy.blurredPaints, 0, reason: reason);
        }
      }
    }
  });

  test('sky layer holds clouds and birds back until the canopy is ready', () {
    int skyCalls({required bool ready}) => auditFrame(
      SkyLayerPainter(
        frameFor(SceneQuality.rich, _at(12, isDay: true, cover: .9)),
        cloudImage: cloud,
        canopyReady: ready,
      ),
      _size,
    ).totalCalls;
    expect(skyCalls(ready: false), lessThan(skyCalls(ready: true)));
  });

  test('a cloud over the canopy edge is hidden behind the tree '
      '(cutout over a clipRect replaces the dstIn sky mask)', () async {
    // At the plate's own size the plate maps 1:1, so plate and cutout
    // pixels can be compared exactly.
    const size = Size(1555, 1011);
    final cutoutPixels = await _pixels(dayCutout);
    final conditions = _at(12, isDay: true, cover: .9);

    Future<Uint8List> render({required bool sky, required bool canopy}) async {
      final frame = frameFor(SceneQuality.lite, conditions);
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder);
      canvas.drawImage(day, Offset.zero, Paint());
      if (sky) {
        SkyLayerPainter(frame, cloudImage: cloud).paint(canvas, size);
      }
      if (canopy) {
        CanopyLayerPainter(
          frame,
          plate: day,
          cutout: dayCutout,
        ).paint(canvas, size);
      }
      final picture = recorder.endRecording();
      final image = await picture.toImage(1555, 1011);
      final pixels = await _pixels(image);
      image.dispose();
      picture.dispose();
      return pixels;
    }

    bool differs(Uint8List a, Uint8List b, int i, int tolerance) {
      for (var c = 0; c < 3; c++) {
        if ((a[i + c] - b[i + c]).abs() > tolerance) return true;
      }
      return false;
    }

    final plate = await render(sky: false, canopy: false);
    var found = false;
    for (var wind = 0.0; wind < 3000 && !found; wind += 100) {
      clock.wind = wind;
      final withSky = await render(sky: true, canopy: false);
      var treeCovered = 0;
      var skyCovered = 0;
      final canopyPixels = <int>[];
      for (var y = 0; y < dayCutout.height; y++) {
        for (var x = 0; x < dayCutout.width; x++) {
          final a = cutoutPixels[(y * dayCutout.width + x) * 4 + 3];
          final i = (y * 1555 + x) * 4;
          if (a == 255) {
            canopyPixels.add(i);
            if (differs(withSky, plate, i, 6)) treeCovered++;
          } else if (a == 0 && differs(withSky, plate, i, 6)) {
            skyCovered++;
          }
        }
      }
      // A cloud straddles the boundary: it covers open sky and, without the
      // canopy layer, would also cover the tree.
      if (treeCovered < 400 || skyCovered < 400) continue;
      found = true;
      final withCanopy = await render(sky: true, canopy: true);
      var visible = 0;
      for (final i in canopyPixels) {
        if (differs(withCanopy, plate, i, 2)) visible++;
      }
      expect(visible, 0, reason: 'cloud visible over the canopy at $wind');
      var skyStillCloudy = 0;
      for (var y = 0; y < dayCutout.height; y++) {
        for (var x = 0; x < dayCutout.width; x++) {
          final i = (y * 1555 + x) * 4;
          if (cutoutPixels[(y * dayCutout.width + x) * 4 + 3] == 0 &&
              differs(withCanopy, plate, i, 6)) {
            skyStillCloudy++;
          }
        }
      }
      expect(skyStillCloudy, skyCovered);
    }
    expect(found, isTrue, reason: 'no wind placed a cloud on the canopy');
  });

  testWidgets('SkyAmbience bakes one cutout per plate, caches day and night, '
      'and disposes an evicted cutout after the frame', (tester) async {
    CanopyLayerPainter canopyPainter() =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(const ValueKey('scene-canopy')),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as CanopyLayerPainter;
    SkyLayerPainter skyPainter() =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(const ValueKey('scene-sky')),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as SkyLayerPainter;

    Future<void> show(ui.Image plate, AuthLandscapeScene scene) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SkyAmbience(
              isDark: false,
              photographic: true,
              scene: scene,
              landscapeImage: plate,
              conditions: _noon,
            ),
          ),
        ),
      );
      await pumpUntilCanopyBaked(tester);
    }

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SkyAmbience(
            isDark: false,
            photographic: true,
            landscapeImage: day,
            conditions: _noon,
          ),
        ),
      ),
    );
    // Before the bake finishes there is no cutout and clouds wait for it.
    expect(canopyPainter().cutout, isNull);
    expect(skyPainter().canopyReady, isFalse);

    await show(day, AuthLandscapeScene.roadside);
    final first = canopyPainter().cutout;
    expect(first, isNotNull);
    expect(skyPainter().canopyReady, isTrue);
    expect(canopyPainter().plate, day);

    await show(night, AuthLandscapeScene.roadside);
    final second = canopyPainter().cutout;
    expect(second, isNotNull);
    expect(identical(second, first), isFalse);

    // Back to day: the day cutout is reused, not rebaked.
    await show(day, AuthLandscapeScene.roadside);
    expect(identical(canopyPainter().cutout, first), isTrue);

    // A third plate evicts the least recently used cutout (night).
    await show(reset, AuthLandscapeScene.resetLake);
    expect(canopyPainter().cutout, isNotNull);
    await tester.pump();
    expect(second!.debugDisposed, isTrue);
    expect(first!.debugDisposed, isFalse);

    await tester.pumpWidget(const SizedBox());
    expect(first.debugDisposed, isTrue);
  });

  testWidgets('the cutout cache keeps its own plate handles, so the caller '
      'may dispose its handle after a day/night swap', (tester) async {
    CanopyLayerPainter canopyPainter() =>
        tester
                .widget<CustomPaint>(
                  find.descendant(
                    of: find.byKey(const ValueKey('scene-canopy')),
                    matching: find.byType(CustomPaint),
                  ),
                )
                .painter!
            as CanopyLayerPainter;

    Future<void> show(ui.Image plate) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: SkyAmbience(
              isDark: false,
              photographic: true,
              landscapeImage: plate,
              conditions: _noon,
            ),
          ),
        ),
      );
      await pumpUntilCanopyBaked(tester);
    }

    // The backdrop hands SkyAmbience its own image handle and disposes it
    // after the frame that swaps in the next plate.
    final dayHandle = day.clone();
    await show(dayHandle);
    final dayCutout = canopyPainter().cutout;
    expect(dayCutout, isNotNull);

    final nightHandle = night.clone();
    await show(nightHandle);
    dayHandle.dispose();
    expect(tester.takeException(), isNull);

    // Back to day through a fresh handle: still cached, nothing rebaked.
    final dayAgain = day.clone();
    nightHandle.dispose();
    await show(dayAgain);
    expect(tester.takeException(), isNull);
    expect(identical(canopyPainter().cutout, dayCutout), isTrue);
    expect(dayCutout!.debugDisposed, isFalse);

    await tester.pumpWidget(const SizedBox());
    expect(dayCutout.debugDisposed, isTrue);
    dayAgain.dispose();
  });
}
