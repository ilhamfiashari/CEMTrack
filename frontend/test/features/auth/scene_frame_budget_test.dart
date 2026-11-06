import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

void main() {
  test('phone caps at 24 fps while motion keeps elapsed time', () {
    final budget = SceneFrameBudget(conservative: false)
      ..setViewport(const Size(390, 844));
    var paints = 0;
    var seconds = 0.0;
    for (var tick = 1; tick <= 120; tick++) {
      final dt = budget.take(
        Duration(microseconds: (tick * 1000000 / 120).round()),
      );
      if (dt != null) {
        paints++;
        seconds += dt;
      }
    }
    expect(paints, inInclusiveRange(23, 25));
    expect(seconds, closeTo(1, .05));
    expect(budget.quality, SceneQuality.balanced);
  });

  test('desktop decoration caps at 30 fps even on high-refresh displays', () {
    final budget = SceneFrameBudget(conservative: false)
      ..setViewport(const Size(1440, 900));
    var paints = 0;
    for (var tick = 1; tick <= 120; tick++) {
      if (budget.take(Duration(microseconds: (tick * 1000000 / 120).round())) !=
          null) {
        paints++;
      }
    }
    expect(paints, inInclusiveRange(29, 31));
  });

  test('constrained browser starts at low detail on every viewport', () {
    for (final size in [const Size(390, 844), const Size(1440, 900)]) {
      final budget = SceneFrameBudget(conservative: true)..setViewport(size);
      expect(budget.quality, SceneQuality.lite);
      expect(budget.interval.inMicroseconds, closeTo(1000000 / 12, 1));
    }
  });

  test('sustained GPU cost lowers detail through to a still scene', () {
    final budget = SceneFrameBudget(conservative: false)
      ..setViewport(const Size(1440, 900));
    for (var i = 1; i <= 140; i++) {
      budget.take(Duration(microseconds: i * 16667));
    }
    for (final expected in [
      SceneQuality.balanced,
      SceneQuality.lite,
      SceneQuality.still,
    ]) {
      for (var i = 0; i < 30; i++) {
        budget.recordFrameCost(const Duration(milliseconds: 100));
      }
      expect(budget.quality, expected);
    }
    expect(budget.take(const Duration(seconds: 20)), isNull);
    budget.reset();
    budget.setViewport(const Size(1600, 1000));
    expect(budget.quality, SceneQuality.still);
  });

  test('slow browser cadence adapts without GPU timing support', () {
    final budget = SceneFrameBudget(conservative: false)
      ..setViewport(const Size(390, 844));
    for (var i = 1; i <= 100; i++) {
      budget.take(Duration(milliseconds: i * 120));
    }
    expect(budget.isStill, isTrue);
  });

  test('one long frame does not downgrade and resuming preserves quality', () {
    final budget = SceneFrameBudget(conservative: false)
      ..setViewport(const Size(1440, 900));
    for (var i = 1; i <= 180; i++) {
      budget.take(Duration(microseconds: i * 16667));
    }
    budget.recordFrameCost(const Duration(milliseconds: 200));
    budget.take(const Duration(milliseconds: 3200));
    expect(budget.quality, SceneQuality.rich);
    budget.reset();
    expect(budget.quality, SceneQuality.rich);
    expect(budget.take(const Duration(milliseconds: 34)), closeTo(.034, .001));
  });
}
