import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

Widget _host({required bool isDark, bool reduceMotion = false}) {
  return MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduceMotion),
      child: SizedBox(
        width: 900,
        height: 600,
        child: SkyAmbience(isDark: isDark),
      ),
    ),
  );
}

void main() {
  for (final dark in [false, true]) {
    testWidgets('menggambar frame demi frame tanpa galat (dark=$dark)',
        (tester) async {
      await tester.pumpWidget(_host(isDark: dark));
      for (var i = 0; i < 120; i++) {
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('tidak menangkap sentuhan dan tidak masuk semantics',
      (tester) async {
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

  testWidgets('berhenti bergerak saat sistem meminta animasi dikurangi',
      (tester) async {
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
}
