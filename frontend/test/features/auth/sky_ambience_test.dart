import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_sky_backdrop.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_conditions.dart';

Widget _host({
  required bool isDark,
  bool reduceMotion = false,
  AtmosphereConditions? conditions,
}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: SizedBox(
        width: 900,
        height: 600,
        child: SkyAmbience(isDark: isDark, conditions: conditions),
      ),
    ),
  );
}

void main() {
  testWidgets('sustained browser lag eventually stops decorative tickers', (
    tester,
  ) async {
    await tester.pumpWidget(_host(isDark: true));
    for (var i = 0; i < 100; i++) {
      await tester.pump(const Duration(milliseconds: 120));
    }
    expect(find.byKey(const ValueKey('sky-still')), findsOneWidget);
    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening a modal pauses scenery and closing it resumes', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              const Positioned.fill(child: SkyAmbience(isDark: true)),
              Builder(
                builder: (context) => TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    builder: (context) => TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.tap(find.text('Close'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.binding.transientCallbackCount, greaterThan(0));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  for (final code in [0, 3, 45, 51, 65, 71, 75, 95, 96, 99]) {
    testWidgets('renders weather $code in motion and with reduced motion', (
      tester,
    ) async {
      final now = DateTime(2026, 10, 29, 22);
      final conditions = AtmosphereConditions(
        now: now,
        weather: AtmosphereWeather(
          code: code,
          observedAt: now,
          isDay: false,
          cloudCover: .9,
          precipitation: 12,
          windSpeed: 18,
          windGusts: 28,
        ),
      );
      await tester.pumpWidget(_host(isDark: true, conditions: conditions));
      await tester.pump(const Duration(milliseconds: 220));
      await tester.pump(const Duration(milliseconds: 220));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(
        _host(isDark: true, conditions: conditions, reduceMotion: true),
      );
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    });
  }
  for (final dark in [false, true]) {
    testWidgets('menggambar frame demi frame tanpa galat (dark=$dark)', (
      tester,
    ) async {
      await tester.pumpWidget(_host(isDark: dark));
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tidak menangkap sentuhan dan tidak masuk semantics', (
    tester,
  ) async {
    await tester.pumpWidget(_host(isDark: false));
    expect(
      find.descendant(
        of: find.byType(SkyAmbience),
        matching: find.byType(IgnorePointer),
      ),
      findsWidgets,
    );
    expect(
      find.descendant(
        of: find.byType(SkyAmbience),
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });

  testWidgets('berhenti bergerak saat sistem meminta animasi dikurangi', (
    tester,
  ) async {
    await tester.pumpWidget(_host(isDark: false, reduceMotion: true));
    // Tanpa ticker aktif, pumpAndSettle selesai seketika (tidak timeout).
    await tester.pumpAndSettle();
  });

  testWidgets('ganti tema menggambar ulang tanpa galat', (tester) async {
    await tester.pumpWidget(_host(isDark: false));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(_host(isDark: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'mobile viewport renders crisp static photographic backdrop with zero tickers',
    (tester) async {
      final conditions = AtmosphereConditions(now: DateTime(2026, 12, 6, 12));
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(size: Size(390, 844), devicePixelRatio: 2),
            child: AuthSkyBackdrop(
              photographic: true,
              conditions: conditions,
            ),
          ),
        ),
      );
      await tester.pump();
      expect(find.byKey(const ValueKey('atmosphere-day')), findsOneWidget);
      final sky = tester.widget<SkyAmbience>(find.byType(SkyAmbience));
      expect(sky.staticOnly, isTrue);
      expect(
        find.descendant(
          of: find.byType(AuthSkyBackdrop),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
      expect(tester.binding.transientCallbackCount, 0);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'inactive lifecycle (e.g. clicking URL bar) keeps desktop animation running while hidden pauses it',
    (tester) async {
      await tester.pumpWidget(_host(isDark: false));
      await tester.pump(const Duration(milliseconds: 34));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump(const Duration(milliseconds: 34));
      expect(tester.binding.transientCallbackCount, greaterThan(0));

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      expect(tester.binding.transientCallbackCount, 0);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump(const Duration(milliseconds: 34));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpWidget(const SizedBox());
    },
  );
}
