import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene/scene_sprites.dart';
import 'package:smart_emission_tracker/features/maintenance/presentation/widgets/maintenance_scene.dart';

import '../auth/scene/scene_audit.dart';

void main() {
  final boundaryKey = GlobalKey();
  // Bake before any widget test: the scene asks for the shared sprites in
  // initState, and a bake started inside a fake-async zone never completes.
  late SceneSprites sprites;
  setUpAll(() async => sprites = await SceneSprites.shared());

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

  group('lightweight painting', () {
    for (final dark in [false, true]) {
      test(
        'maintenance scene paints without blur or saveLayer (dark: $dark)',
        () {
          final painter = debugMaintenancePainter(
            shadow: sprites.shadow,
            isDark: dark,
            time: 3,
          );
          final audit = auditFrame(painter, const Size(480, 620));
          expect(audit.blurredPaints, 0, reason: '$audit');
          expect(audit.saveLayers, 0, reason: '$audit');
        },
      );
    }

    test('shadows are skipped while the sprite is loading', () {
      final withShadow = auditFrame(
        debugMaintenancePainter(shadow: sprites.shadow),
        const Size(480, 620),
      );
      final without = auditFrame(
        debugMaintenancePainter(),
        const Size(480, 620),
      );
      expect(without.totalCalls, lessThan(withShadow.totalCalls));
      expect(without.blurredPaints, 0);
    });

    test('airflow moves left to right and only jumps back on wrap', () {
      for (var lane = 0; lane < 3; lane++) {
        var previous = debugMaintenanceAirflowX(0, lane);
        var wraps = 0;
        for (var travel = 5.0; travel < 2000; travel += 5) {
          final x = debugMaintenanceAirflowX(travel, lane);
          if (x < previous) {
            wraps++;
          }
          previous = x;
        }
        expect(wraps, inInclusiveRange(1, 4));
        expect(
          debugMaintenanceAirflowX(101, lane),
          greaterThan(debugMaintenanceAirflowX(100, lane)),
        );
      }
    });

    test('airflow opacity has no seam at the 24 s loop: the gust follows '
        'unwrapped time', () {
      List<double> airflowAlphas(double time, double elapsed) {
        final canvas = TestRecordingCanvas();
        debugMaintenancePainter(
          time: time,
          elapsed: elapsed,
          travel: 200,
        ).paint(canvas, const Size(480, 620));
        return [
          for (final recorded in canvas.invocations)
            if (recorded.invocation.memberName == #drawPath &&
                (recorded.invocation.positionalArguments[1] as Paint)
                        .strokeCap ==
                    StrokeCap.round)
              (recorded.invocation.positionalArguments[1] as Paint).color.a,
        ];
      }

      for (final loop in [1, 2, 5]) {
        // Just before and just after the loop wraps the 24 s pose clock.
        final before = airflowAlphas(23.99, loop * 24 - .01);
        final after = airflowAlphas(.01, loop * 24 + .01);
        expect(before, isNotEmpty);
        expect(after.length, before.length);
        for (var i = 0; i < before.length; i++) {
          expect(after[i], closeTo(before[i], .003), reason: 'loop $loop');
        }
      }
    });

    test('wind travel per second follows the shared wind and is positive', () {
      final slow = debugMaintenanceTravel(elapsed: 0, dt: 1);
      expect(slow, greaterThan(0));
      for (var t = 0.0; t < 30; t += 1) {
        expect(debugMaintenanceTravel(elapsed: t, dt: 1), greaterThan(30));
      }
    });
  });
}
