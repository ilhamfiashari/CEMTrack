import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

void main() {
  test('phone redraws about 24 times per second while motion keeps time', () {
    final budget = SceneFrameBudget()..setViewport(const Size(390, 844));
    var paints = 0;
    var seconds = 0.0;
    for (var tick = 1; tick <= 60; tick++) {
      final dt = budget.take(
        Duration(microseconds: (tick * 1000000 / 60).round()),
      );
      if (dt != null) {
        paints++;
        seconds += dt;
      }
    }
    expect(paints, inInclusiveRange(23, 25));
    expect(seconds, closeTo(1, .05));
  });

  test('wide screen accepts each display frame', () {
    final budget = SceneFrameBudget()..setViewport(const Size(1200, 800));
    final frames = [
      budget.take(const Duration(milliseconds: 16)),
      budget.take(const Duration(milliseconds: 33)),
      budget.take(const Duration(milliseconds: 50)),
    ];
    expect(frames.every((frame) => frame != null), isTrue);
  });
}
