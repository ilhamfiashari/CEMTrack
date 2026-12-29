import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/gps/fake_gps_notice.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool measuring}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 64, 12),
            child: Align(
              alignment: Alignment.topCenter,
              child: FakeGpsNotice(measuring: measuring),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('sebelum mengukur: menjelaskan cara memulai', (tester) async {
    await pump(tester, measuring: false);
    expect(find.text('GPS palsu terdeteksi'), findsOneWidget);
    expect(find.textContaining('Mulai Pengukuran'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('saat mengukur: titik palsu tidak dihitung', (tester) async {
    await pump(tester, measuring: true);
    expect(find.textContaining('tidak dihitung'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
