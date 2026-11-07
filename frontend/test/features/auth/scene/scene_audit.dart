import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/canopy_layer.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_layers.dart';

/// Lets real asynchronous work (an image bake) run, pumping a frame after
/// each slice, until [ready] holds. Fails clearly after [timeout] instead of
/// guessing how long the work takes.
Future<void> pumpUntil(
  WidgetTester tester,
  bool Function() ready, {
  required String what,
  Duration timeout = const Duration(seconds: 10),
}) async {
  final watch = Stopwatch()..start();
  while (true) {
    await tester.pump();
    if (ready()) return;
    if (watch.elapsed > timeout) {
      fail('$what was not ready after ${timeout.inSeconds} s');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
  }
}

/// Whether the canopy layer on screen has its baked cutout.
bool canopyBaked(WidgetTester tester) {
  final paint = find.descendant(
    of: find.byKey(const ValueKey(SceneLayerKeys.canopy)),
    matching: find.byType(CustomPaint),
  );
  if (paint.evaluate().isEmpty) return false;
  final painter = tester.widget<CustomPaint>(paint).painter;
  return painter is CanopyLayerPainter && painter.cutout != null;
}

/// Pumps until the canopy cutout on screen is baked.
Future<void> pumpUntilCanopyBaked(WidgetTester tester) =>
    pumpUntil(tester, () => canopyBaked(tester), what: 'canopy cutout');

/// What one frame of a [CustomPainter] asks the canvas to do.
class FrameAudit {
  const FrameAudit({
    required this.saveLayers,
    required this.blurredPaints,
    required this.drawAtlasCalls,
    required this.drawVerticesCalls,
    required this.totalCalls,
  });

  final int saveLayers;
  final int blurredPaints;
  final int drawAtlasCalls;
  final int drawVerticesCalls;
  final int totalCalls;

  @override
  String toString() =>
      'FrameAudit(saveLayers: $saveLayers, blurredPaints: $blurredPaints, '
      'drawAtlas: $drawAtlasCalls, drawVertices: $drawVerticesCalls, '
      'total: $totalCalls)';
}

/// Paints [painter] once into a [TestRecordingCanvas] and counts the calls
/// that are expensive per frame.
FrameAudit auditFrame(CustomPainter painter, Size size) {
  final canvas = TestRecordingCanvas();
  painter.paint(canvas, size);
  var saveLayers = 0;
  var blurredPaints = 0;
  var drawAtlasCalls = 0;
  var drawVerticesCalls = 0;
  for (final recorded in canvas.invocations) {
    final call = recorded.invocation;
    final name = call.memberName;
    if (name == #saveLayer) saveLayers++;
    if (name == #drawAtlas || name == #drawRawAtlas) drawAtlasCalls++;
    if (name == #drawVertices) drawVerticesCalls++;
    for (final argument in call.positionalArguments) {
      if (argument is Paint &&
          (argument.maskFilter != null || argument.imageFilter != null)) {
        blurredPaints++;
      }
    }
  }
  return FrameAudit(
    saveLayers: saveLayers,
    blurredPaints: blurredPaints,
    drawAtlasCalls: drawAtlasCalls,
    drawVerticesCalls: drawVerticesCalls,
    totalCalls: canvas.invocations.length,
  );
}
