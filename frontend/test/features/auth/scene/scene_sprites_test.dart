import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_noise.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';

Future<ByteData> _rgba(ui.Image image) async =>
    (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;

int _alpha(ByteData data, int width, int x, int y) =>
    data.getUint8((y * width + x) * 4 + 3);

double _columnDiff(ByteData d, int w, int h, int a, int b) {
  var sum = 0.0;
  for (var y = 0; y < h; y++) {
    for (var c = 0; c < 4; c++) {
      sum += (d.getUint8((y * w + a) * 4 + c) - d.getUint8((y * w + b) * 4 + c))
          .abs();
    }
  }
  return sum / (h * 4);
}

double _rowDiff(ByteData d, int w, int a, int b) {
  var sum = 0.0;
  for (var x = 0; x < w; x++) {
    for (var c = 0; c < 4; c++) {
      sum += (d.getUint8((a * w + x) * 4 + c) - d.getUint8((b * w + x) * 4 + c))
          .abs();
    }
  }
  return sum / (w * 4);
}

void main() {
  testWidgets('every sprite has the documented size', (tester) async {
    await tester.runAsync(() async {
      final s = await SceneSprites.shared();
      final sizes = <ui.Image, (int, int)>{
        // Three shapes across, one row per flip stage: `drawAtlas` can only
        // scale uniformly, so the tumble's edge-on squash is baked.
        s.leafAtlas: (192, 64 * SceneSprites.leafFlipStages),
        s.glow: (64, 64),
        s.moon: (256, 256),
        s.moonGlow: (256, 256),
        s.rippleTile: (256, 128),
        s.glint: (32, 8),
        s.wake: (96, 24),
        s.streak: (256, 8),
        s.cloud: (512, 128),
        s.shadow: (128, 64),
      };
      for (final entry in sizes.entries) {
        expect(entry.key.width, entry.value.$1);
        expect(entry.key.height, entry.value.$2);
      }
    });
  });

  testWidgets('shared() returns the same instance twice', (tester) async {
    await tester.runAsync(() async {
      final a = await SceneSprites.shared();
      final b = await SceneSprites.shared();
      expect(identical(a, b), isTrue);
    });
  });

  testWidgets('a failed bake is not cached: the next shared() bakes again', (
    tester,
  ) async {
    await tester.runAsync(() async {
      SceneSprites.debugReset();
      var attempts = 0;
      SceneSprites.debugBake = () async {
        attempts++;
        throw StateError('no image snapshots on this engine');
      };
      addTearDown(() => SceneSprites.debugBake = null);
      await expectLater(SceneSprites.shared(), throwsStateError);
      expect(attempts, 1);

      // The engine recovers (or the failure was transient): retried.
      SceneSprites.debugBake = null;
      final sprites = await SceneSprites.shared();
      expect(sprites.rippleTile.width, 256);
      expect(identical(await SceneSprites.shared(), sprites), isTrue);
    });
  });

  testWidgets('a ripple decode that never calls back fails the bake after the '
      'timeout, and the next shared() bakes again', (tester) async {
    await tester.runAsync(() async {
      SceneSprites.debugReset();
      var decodes = 0;
      SceneSprites.debugDecodePixels = (pixels, width, height, format, _) {
        // Swallows the callback, as the web engine can.
        decodes++;
      };
      SceneSprites.rippleDecodeTimeout = const Duration(milliseconds: 50);
      addTearDown(() {
        SceneSprites.debugDecodePixels = null;
        SceneSprites.rippleDecodeTimeout = const Duration(seconds: 10);
      });
      await expectLater(
        SceneSprites.shared(),
        throwsA(isA<TimeoutException>()),
      );
      expect(decodes, 1);

      SceneSprites.debugDecodePixels = null;
      final sprites = await SceneSprites.shared();
      expect(sprites.rippleTile.width, 256);
      expect(identical(await SceneSprites.shared(), sprites), isTrue);
    });
  });

  testWidgets('moon is opaque at the center and transparent in the corners', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final s = await SceneSprites.shared();
      final data = await _rgba(s.moon);
      expect(_alpha(data, 256, 128, 128), greaterThan(200));
      expect(_alpha(data, 256, 2, 2), 0);
      expect(_alpha(data, 256, 253, 253), 0);
    });
  });

  testWidgets('glow alpha falls monotonically from center to edge', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final s = await SceneSprites.shared();
      final data = await _rgba(s.glow);
      var previous = 256;
      for (var x = 32; x < 64; x++) {
        final a = _alpha(data, 64, x, 32);
        expect(a, lessThanOrEqualTo(previous));
        previous = a;
      }
      expect(_alpha(data, 64, 32, 32), greaterThan(200));
      expect(_alpha(data, 64, 63, 32), lessThan(8));
    });
  });

  testWidgets('rippleTile wraps without a seam', (tester) async {
    await tester.runAsync(() async {
      final s = await SceneSprites.shared();
      final data = await _rgba(s.rippleTile);
      var adjacentCols = 0.0;
      for (var x = 0; x < 255; x++) {
        adjacentCols += _columnDiff(data, 256, 128, x, x + 1);
      }
      adjacentCols /= 255;
      var adjacentRows = 0.0;
      for (var y = 0; y < 127; y++) {
        adjacentRows += _rowDiff(data, 256, y, y + 1);
      }
      adjacentRows /= 127;
      expect(
        _columnDiff(data, 256, 128, 0, 255),
        lessThanOrEqualTo(adjacentCols * 2),
      );
      expect(_rowDiff(data, 256, 0, 127), lessThanOrEqualTo(adjacentRows * 2));
    });
  });

  test('leafCell(i) rects are 64x64 at x = 0, 64, 128', () {
    for (var i = 0; i < 3; i++) {
      final r = SceneSprites.leafCell(i);
      expect(r.left, i * 64.0);
      expect(r.top, 0);
      expect(r.width, 64);
      expect(r.height, 64);
    }
  });

  test('flip stages stack below the shapes, ending nearly edge-on', () {
    expect(SceneSprites.leafFlipStages, 7);
    for (var stage = 0; stage < SceneSprites.leafFlipStages; stage++) {
      final r = SceneSprites.leafCell(2, stage);
      expect(r, ui.Rect.fromLTWH(128, stage * 64.0, 64, 64));
    }
    expect(SceneSprites.leafFlipStage(1), 0);
    expect(SceneSprites.leafFlipStage(-1), 0);
    expect(SceneSprites.leafFlipStage(.09), SceneSprites.leafFlipStages - 1);
    expect(SceneSprites.leafFlipStage(0), SceneSprites.leafFlipStages - 1);
    // Stages are even steps of the turn angle, so a tumble steps evenly.
    expect(SceneSprites.leafFlipStage(math.cos(math.pi / 4)), 3);
    // The stem sits at the bottom of the upright leaf, centred.
    for (var i = 0; i < 3; i++) {
      final stem = SceneSprites.leafStem(i);
      expect(stem.dx, 32);
      expect(stem.dy, inInclusiveRange(56, 62));
    }
  });

  test('SceneNoise.seeds is a deterministic 640 x 8 table in 0..1', () {
    final seeds = SceneNoise.seeds;
    expect(seeds, hasLength(640));
    for (final row in seeds) {
      expect(row, hasLength(8));
      for (final v in row) {
        expect(v, inInclusiveRange(0.0, 1.0));
      }
    }
    expect(identical(SceneNoise.seeds, seeds), isTrue);
    expect(seeds.first.first, math.Random(7189).nextDouble());
    expect(seeds[5][3], isNotNull);
  });
}
