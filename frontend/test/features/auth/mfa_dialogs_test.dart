import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/email_otp_login_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/routes.dart' show rootNavigatorKey;

import '../../helpers/widget_test_helper.dart';

class _FakeDio extends DioClient {
  _FakeDio(this.status);

  final Map<String, dynamic> status;
  final Map<String, Map<String, dynamic>> calls = {};

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async =>
      status;

  @override
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    calls[endpoint] = body;
    return switch (endpoint) {
      '/mfa/code' => {'resend_after_seconds': 30},
      '/mfa/method' => {'method': body['method'], 'message': 'Tersimpan.'},
      '/mfa/email/verify' => {'access_token': 'tok', 'user': {}},
      _ => {},
    };
  }
}

_FakeDio _register(Map<String, dynamic> status) {
  if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  final fake = _FakeDio(status);
  sl.registerSingleton<DioClient>(fake);
  return fake;
}

Future<void> _pump(WidgetTester tester, Widget body) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1400);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(
    navigatorKey: rootNavigatorKey,
    home: Scaffold(body: body),
  ));
}

void main() {
  setUp(registerThemeCubit);

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  });

  Future<void> openSettings(WidgetTester tester) async {
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => MfaSettingsDialog.show(context),
          child: const Text('Buka MFA'),
        ),
      ),
    );
    await tester.tap(find.text('Buka MFA'));
    await tester.pumpAndSettle();
  }

  testWidgets('mengaktifkan OTP email butuh kode dari email', (tester) async {
    final fake = _register({
      'method': 'off',
      'passkey_count': 0,
      'has_password': true,
      'email_hint': 'il**@example.com',
    });
    await openSettings(tester);

    // Belum ada perubahan pilihan: tombol Simpan mati, tidak ada kolom kode.
    expect(find.text('Kode 6 digit'), findsNothing);
    expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull);

    await tester.tap(find.text('OTP via Email'));
    await tester.pumpAndSettle();
    expect(find.text('Kode 6 digit'), findsOneWidget);

    await tester.tap(find.text('Kirim kode'));
    await tester.pumpAndSettle();
    expect(fake.calls.containsKey('/mfa/code'), isTrue);
    expect(find.text('Kode dikirim ke il**@example.com.'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextField, 'Kode 6 digit'), '123456');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(
        fake.calls['/mfa/method'], {'method': 'email_otp', 'code': '123456'});
    expect(find.text('Tersimpan.'), findsOneWidget);
  });

  testWidgets('menonaktifkan MFA di akun ber-password meminta password',
      (tester) async {
    final fake = _register({
      'method': 'email_otp',
      'passkey_count': 0,
      'has_password': true,
      'email_hint': 'il**@example.com',
    });
    await openSettings(tester);

    await tester.tap(find.text('Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('Password saat ini'), findsOneWidget);

    // Tanpa password: ditolak di klien, tidak ada request.
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan password saat ini.'), findsOneWidget);
    expect(fake.calls.containsKey('/mfa/method'), isFalse);

    await tester.enterText(
        find.widgetWithText(TextField, 'Password saat ini'), 'Password123');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(fake.calls['/mfa/method'],
        {'method': 'off', 'current_password': 'Password123'});
  });

  testWidgets('menonaktifkan MFA di akun Google memakai kode email',
      (tester) async {
    _register({
      'method': 'email_otp',
      'passkey_count': 0,
      'has_password': false,
      'email_hint': 'go**@gmail.com',
    });
    await openSettings(tester);

    await tester.tap(find.text('Nonaktif'));
    await tester.pumpAndSettle();
    expect(find.text('Password saat ini'), findsNothing);
    expect(find.text('Kode 6 digit'), findsOneWidget);
  });

  testWidgets('dialog login OTP email mengembalikan respons login',
      (tester) async {
    final fake = _register({});
    Map<String, dynamic>? result;
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await EmailOtpLoginDialog.show(
              mfaToken: 'token-mfa',
              emailHint: 'il**@example.com',
            );
          },
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.textContaining('il**@example.com'), findsOneWidget);

    // Kode kurang dari 6 digit tidak dikirim.
    await tester.enterText(find.byType(TextField), '12');
    await tester.tap(find.text('Verifikasi'));
    await tester.pump();
    expect(find.text('Masukkan 6 digit kode verifikasi.'), findsOneWidget);
    expect(fake.calls.containsKey('/mfa/email/verify'), isFalse);

    await tester.enterText(find.byType(TextField), '654321');
    await tester.tap(find.text('Verifikasi'));
    await tester.pumpAndSettle();

    expect(fake.calls['/mfa/email/verify'],
        {'mfa_token': 'token-mfa', 'code': '654321'});
    expect(result?['access_token'], 'tok');
  });

  testWidgets('membatalkan dialog login OTP email mengembalikan null',
      (tester) async {
    _register({});
    Map<String, dynamic>? result = {'belum': 'selesai'};
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await EmailOtpLoginDialog.show(
              mfaToken: 'token-mfa',
              emailHint: 'x',
            );
          },
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });
}
