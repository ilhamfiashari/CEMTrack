import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/scene_frame_budget.dart';

void main() {
  test('a phone moves at 30 fps without the full desktop detail', () {
    for (final (mobile, size) in const [
      (false, Size(390, 844)),
      (true, Size(390, 844)),
      (true, Size(820, 1180)),
    ]) {
      final budget = SceneFrameBudget(
        conservative: false,
        preferStatic: false,
        mobile: mobile,
      )..setViewport(size);
      expect(budget.quality, SceneQuality.balanced);
      var paints = 0;
      for (var tick = 1; tick <= 60; tick++) {
        if (budget.take(Duration(microseconds: tick * 16667)) != null) paints++;
      }
      expect(paints, inInclusiveRange(29, 31));
    }
  });

  test('a phone that cannot keep up ends on a still picture', () {
    final budget = SceneFrameBudget(
      conservative: true,
      preferStatic: false,
      mobile: true,
    )..setViewport(const Size(390, 844));
    expect(budget.quality, SceneQuality.lite);
    for (var tick = 1; tick <= 60; tick++) {
      budget.take(Duration(milliseconds: tick * 120));
    }
    expect(budget.isStill, isTrue);
  });

  test('reduced motion, data saver or a tiny device paints no frame at all', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: true)
      ..setViewport(const Size(1280, 800));
    expect(budget.quality, SceneQuality.still);
    expect(budget.isStill, isTrue);
    expect(budget.take(const Duration(seconds: 5)), isNull);
  });

  test('desktop decoration caps at 60 fps even on high-refresh displays', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: false)
      ..setViewport(const Size(1440, 900));
    var paints = 0;
    for (var tick = 1; tick <= 120; tick++) {
      if (budget.take(Duration(microseconds: (tick * 1000000 / 120).round())) !=
          null) {
        paints++;
      }
    }
    expect(paints, inInclusiveRange(59, 61));
  });

  test('a constrained device starts at low detail, whatever its size', () {
    final desktop = SceneFrameBudget(conservative: true, preferStatic: false)
      ..setViewport(const Size(1440, 900));
    expect(desktop.quality, SceneQuality.lite);
    expect(desktop.interval.inMicroseconds, closeTo(1000000 / 30, 1));

    final phone = SceneFrameBudget(conservative: true, preferStatic: false)
      ..setViewport(const Size(390, 844));
    expect(phone.quality, SceneQuality.lite);
  });

  test('sustained GPU cost lowers detail swiftly through to a still scene', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: false)
      ..setViewport(const Size(1440, 900));
    for (var i = 1; i <= 140; i++) {
      budget.take(Duration(microseconds: i * 16667));
    }
    for (final expected in [
      SceneQuality.balanced,
      SceneQuality.lite,
      SceneQuality.still,
    ]) {
      for (var i = 0; i < 20; i++) {
        budget.recordFrameCost(const Duration(milliseconds: 100));
      }
      expect(budget.quality, expected);
    }
    expect(budget.take(const Duration(seconds: 20)), isNull);
    budget.reset();
    budget.setViewport(const Size(1600, 1000));
    expect(budget.quality, SceneQuality.still);
  });

  test('unfocused idle browser cadence does not degrade animation quality', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: false)
      ..setViewport(const Size(1440, 900));
    for (var i = 1; i <= 120; i++) {
      budget.take(Duration(milliseconds: i * 50), allowDegrade: false);
    }
    expect(budget.quality, SceneQuality.rich);
    expect(budget.isStill, isFalse);
  });

  test('slow desktop browser cadence adapts quickly without GPU timing support', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: false)
      ..setViewport(const Size(1440, 900));
    for (var i = 1; i <= 80; i++) {
      budget.take(Duration(milliseconds: i * 120));
    }
    expect(budget.isStill, isTrue);
  });

  test('one long frame does not downgrade and resuming preserves quality', () {
    final budget = SceneFrameBudget(conservative: false, preferStatic: false)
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
