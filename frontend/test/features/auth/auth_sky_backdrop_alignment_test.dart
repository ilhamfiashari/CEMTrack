import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

void main() {
  testWidgets('illustrated backdrop aligns ambience with its plate', (
    tester,
  ) async {
    const alignment = Alignment(-.4, .2);
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox(
          width: 800,
          height: 600,
          child: AuthSkyBackdrop(
            alignment: alignment,
            conditions: AtmosphereConditions(now: DateTime(2026, 10, 29, 12)),
          ),
        ),
      ),
    );
    final plate = tester.widget<Image>(find.byType(Image).first);
    final ambience = tester.widget<SkyAmbience>(find.byType(SkyAmbience));
    expect(plate.alignment, alignment);
    expect(ambience.landscapeAlignment, alignment);
    await tester.pumpWidget(const SizedBox());
  });

  AtmosphereConditions at(int hour, int minute, {int code = 2}) {
    final now = DateTime(2026, 10, 29, hour, minute);
    return AtmosphereConditions(
      now: now,
      weather: AtmosphereWeather(
        code: code,
        observedAt: now,
        isDay: hour >= 6 && hour < 18,
        cloudCover: .4,
        windSpeed: 9,
        windGusts: 16,
        sunrise: [DateTime(2026, 10, 29, 6)],
        sunset: [DateTime(2026, 10, 29, 18)],
      ),
    );
  }

  for (final photographic in [false, true]) {
    testWidgets('a tint change keeps the same SkyAmbience and adds no '
        'offscreen layer (photographic: $photographic)', (tester) async {
      Future<void> show(AtmosphereConditions conditions) async {
        await tester.pumpWidget(
          MaterialApp(
            home: AuthSkyBackdrop(
              photographic: photographic,
              conditions: conditions,
            ),
          ),
        );
        // Run the whole tint transition.
        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 400));
        }
      }

      await show(at(12, 0));
      final state = tester.state(find.byType(SkyAmbience));
      for (final (name, conditions) in [
        ('sunset', at(17, 45)),
        ('storm', at(13, 0, code: 95)),
        ('day', at(12, 0)),
        ('sunrise', at(6, 15)),
      ]) {
        await show(conditions);
        expect(
          identical(tester.state(find.byType(SkyAmbience)), state),
          isTrue,
          reason: 'SkyAmbience remounted at $name',
        );
        // A ColorFiltered is a saveLayer on every animated frame.
        expect(find.byType(ColorFiltered), findsNothing, reason: name);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }
}
