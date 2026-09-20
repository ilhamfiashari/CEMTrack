import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/constants/network_conts.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_language_button.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

Future<void> _pump(WidgetTester tester, {Locale locale = const Locale('id')}) {
  return tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: Center(child: AuthApkDownloadButton())),
  ));
}

void main() {
  group('shouldShowApkDownload', () {
    test('tampil di web Android, desktop, dan tablet', () {
      for (final p in [
        TargetPlatform.android,
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      ]) {
        expect(shouldShowApkDownload(isWeb: true, platform: p), isTrue);
      }
    });

    test('disembunyikan di iOS dan di aplikasi native', () {
      expect(
        shouldShowApkDownload(isWeb: true, platform: TargetPlatform.iOS),
        isFalse,
      );
      expect(
        shouldShowApkDownload(isWeb: false, platform: TargetPlatform.android),
        isFalse,
      );
    });
  });

  test('URL APK memakai HTTPS di domain produksi', () {
    final uri = Uri.parse(NetworkConsts.androidApkUrl);
    expect(uri.scheme, 'https');
    expect(uri.host, 'cemtrack.id');
    expect(uri.path.endsWith('.apk'), isTrue);
  });

  testWidgets('tombol membuka dialog petunjuk dan bisa dibatalkan',
      (tester) async {
    await _pump(tester);
    expect(find.text('Aplikasi Android'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('auth-apk-button')));
    await tester.pumpAndSettle();
    expect(find.text('Unduh CEMTrack untuk Android'), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-apk-confirm')), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Unduh CEMTrack untuk Android'), findsNothing);
  });

  testWidgets('dialog mengikuti bahasa Inggris', (tester) async {
    await _pump(tester, locale: const Locale('en'));
    expect(find.text('Android App'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('auth-apk-button')));
    await tester.pumpAndSettle();
    expect(find.text('Download CEMTrack for Android'), findsOneWidget);
    expect(find.text('Download APK'), findsOneWidget);
  });

  testWidgets('mode compact hanya menampilkan ikon', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(child: AuthApkDownloadButton(compact: true)),
      ),
    ));
    expect(find.byIcon(Icons.android), findsOneWidget);
    expect(find.text('Aplikasi Android'), findsNothing);
  });
}
