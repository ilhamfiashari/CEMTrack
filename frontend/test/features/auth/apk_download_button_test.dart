import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/constants/network_conts.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_language_button.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

const _hash =
    '6691361c99f2c019def77d67ea4d0a8fb2e7333cf75ed32ac0635bb2dd995065';

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('id'),
  Future<String?> Function()? hashLoader,
}) {
  return tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: Center(
        child: AuthApkDownloadButton(
          hashLoader: hashLoader ?? () async => null,
        ),
      ),
    ),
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

    test('disembunyikan selama maintenance (unduhan juga ditutup server)', () {
      expect(
        shouldShowApkDownload(
          isWeb: true,
          platform: TargetPlatform.android,
          maintenanceActive: true,
        ),
        isFalse,
      );
      expect(
        shouldShowApkDownload(
          isWeb: true,
          platform: TargetPlatform.android,
          maintenanceActive: false,
        ),
        isTrue,
      );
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

  testWidgets('dialog menampilkan hash SHA-256 dari server', (tester) async {
    await _pump(tester, hashLoader: () async => _hash);
    await tester.tap(find.byKey(const ValueKey('auth-apk-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-apk-hash')), findsOneWidget);
    expect(find.text('Verifikasi keaslian file (SHA-256)'), findsOneWidget);
    expect(find.text(_hash), findsNothing);

    await tester.tap(find.byKey(const ValueKey('auth-apk-hash-toggle')));
    await tester.pumpAndSettle();
    expect(find.text(_hash), findsOneWidget);
  });

  testWidgets('dialog tidak melebar di layar besar dan muat di ponsel', (
    tester,
  ) async {
    for (final size in const [Size(1920, 1080), Size(320, 568)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pump(tester, hashLoader: () async => _hash);
      await tester.tap(find.byKey(const ValueKey('auth-apk-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('auth-apk-hash-toggle')));
      await tester.pumpAndSettle();
      final dialog = tester.getSize(
        find
            .descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(Material),
            )
            .first,
      );
      expect(dialog.width, lessThanOrEqualTo(420));
      expect(dialog.height, lessThan(size.height));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();
    }
  });

  testWidgets('dialog tetap jalan tanpa hash bila gagal dimuat',
      (tester) async {
    await _pump(tester, hashLoader: () async => null);
    await tester.tap(find.byKey(const ValueKey('auth-apk-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-apk-hash')), findsNothing);
    expect(find.byKey(const ValueKey('auth-apk-confirm')), findsOneWidget);
  });
}
