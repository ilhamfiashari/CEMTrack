import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _asset(String path) async {
  final data = await rootBundle.load(path);
  final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
  return (await codec.getNextFrame()).image;
}

Future<ui.Image> _white() {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFFFFFFFF), ui.BlendMode.src);
  return recorder.endRecording().toImage(1, 1);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // The big banks show only a part of the photograph, so their rectangle cuts
  // through the cloud. It must fade out before the cut, or a straight edge
  // stands in the sky.
  test('a cloud bank has no straight edge on any side', () async {
    const width = 400, height = 200;
    final program = await ui.FragmentProgram.fromAsset(
      'shaders/scene_cloud.frag',
    );
    final cloud = await _asset('assets/images/auth_cloud.webp');
    final noise = await _asset('assets/images/scene_noise.webp');
    final sky = await _white();
    // The parts SkyLayer cuts, with several seeds for different noise.
    const parts = [
      [0.0, 0.0, 1.0, 1.0],
      [.44, 0.0, .56, 1.0],
      [0.0, .12, .56, .88],
      [.20, 0.0, .60, 1.0],
    ];
    var solid = 0;
    for (final part in parts) {
      for (final seed in [0.3, 2.9, 5.6]) {
        final shader = program.fragmentShader();
        final values = <double>[
          0, 0, 400, 200, // bank
          0, 0, 400, 200, // plate
          ...part,
          12, seed, 0, 1, // seconds, seed, evaporation, opacity
          .030, -.055, .7, 0,
          1, 1, 1, // lit
          .7, .75, .85, // shade
        ];
        for (var i = 0; i < values.length; i++) {
          shader.setFloat(i, values[i]);
        }
        shader
          ..setImageSampler(0, cloud)
          ..setImageSampler(1, noise)
          ..setImageSampler(2, sky);
        final recorder = ui.PictureRecorder();
        ui.Canvas(recorder).drawRect(
          const ui.Rect.fromLTWH(0, 0, 400, 200),
          ui.Paint()..shader = shader,
        );
        final image = await recorder.endRecording().toImage(width, height);
        final bytes = (await image.toByteData())!;
        int alpha(int x, int y) => bytes.getUint8((y * width + x) * 4 + 3);

        var edge = 0;
        for (var y = 0; y < height; y++) {
          for (final x in [0, width - 1]) {
            if (alpha(x, y) > edge) edge = alpha(x, y);
          }
        }
        for (var x = 0; x < width; x++) {
          for (final y in [0, height - 1]) {
            if (alpha(x, y) > edge) edge = alpha(x, y);
          }
        }
        expect(edge, lessThan(8), reason: 'part $part seed $seed');
        solid += alpha(width ~/ 2, height * 3 ~/ 5) > 200 ? 1 : 0;
      }
    }
    // Fading the sides must not thin the body away.
    expect(solid, greaterThan(8));
  });
}
