import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/maintenance/presentation/widgets/maintenance_scene.dart';

void main() {
  final boundaryKey = GlobalKey();

  Widget scene({bool reduceMotion = false, bool tickerEnabled = true}) =>
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: TickerMode(
            enabled: tickerEnabled,
            child: Center(
              child: RepaintBoundary(
                key: boundaryKey,
                child: const SizedBox(
                  width: 480,
                  height: 620,
                  child: MaintenanceScene(isDark: false),
                ),
              ),
            ),
          ),
        ),
      );

  Future<Uint8List> pixels(WidgetTester tester) async {
    return (await tester.runAsync(() async {
      final boundary =
          boundaryKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: .5);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      image.dispose();
      return bytes!.buffer.asUint8List();
    }))!;
  }

  Future<void> loadScene(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/images/maintenance_technician.png'),
        boundaryKey.currentContext!,
      );
    });
    await tester.pump();
  }

  testWidgets(
    'gear and technician visibly advance without rebuilding the scene',
    (tester) async {
      await loadScene(tester, scene());
      final painterBefore = tester
          .widget<CustomPaint>(find.byKey(const ValueKey('maintenance-scene')))
          .painter;
      final before = await pixels(tester);
      await tester.pump(const Duration(milliseconds: 350));
      final after = await pixels(tester);
      expect(after, isNot(orderedEquals(before)));
      expect(
        tester
            .widget<CustomPaint>(
              find.byKey(const ValueKey('maintenance-scene')),
            )
            .painter,
        same(painterBefore),
        reason: 'Only the canvas should repaint on animation frames.',
      );
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final reduced in [true, false]) {
    testWidgets(
      reduced ? 'reduced motion preserves a still scene' : 'hidden scene stops',
      (tester) async {
        await loadScene(
          tester,
          scene(reduceMotion: reduced, tickerEnabled: reduced),
        );
        final before = await pixels(tester);
        await tester.pump(const Duration(seconds: 3));
        final after = await pixels(tester);
        expect(after, orderedEquals(before));
        expect(tester.binding.transientCallbackCount, 0);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}
