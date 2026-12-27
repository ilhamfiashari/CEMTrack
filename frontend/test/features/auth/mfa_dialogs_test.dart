import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/email_otp_login_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_settings_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/totp_login_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart' show rootNavigatorKey;

import '../../helpers/widget_test_helper.dart';

class _FakeDio extends DioClient {
  _FakeDio(this.status);

  final Map<String, dynamic> status;
  final Map<String, Map<String, dynamic>> calls = {};
  bool rejectCodes = false;

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async => status;

  @override
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    calls[endpoint] = body;
    if (rejectCodes && endpoint.endsWith('/verify')) {
      throw Exception('Kode salah.');
    }
    return switch (endpoint) {
      '/mfa/code' => {'resend_after_seconds': 60},
      '/mfa/method' => {'method': body['method'], 'message': 'Tersimpan.'},
      '/mfa/email/verify' => {'access_token': 'tok', 'user': {}},
      '/mfa/totp/verify' => {'access_token': 'tok', 'user': {}},
      '/mfa/recovery/verify' => {'access_token': 'tok', 'user': {}},
      '/mfa/recovery/regenerate' => {
        'codes': ['AAAA-BBBB-CCCC-DDDD-EEEE'],
        'remaining': 1,
      },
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

Future<void> _pump(
  WidgetTester tester,
  Widget body, {
  Locale locale = const Locale('id'),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1400);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(
    BlocProvider<LocaleCubit>.value(
      value: sl<LocaleCubit>(),
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorKey: rootNavigatorKey,
        home: Scaffold(body: body),
      ),
    ),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
}

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  });

  Future<void> openSettings(
    WidgetTester tester, {
    Locale locale = const Locale('id'),
  }) async {
    await _pump(
      locale: locale,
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
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    await tester.tap(find.text('OTP via Email'));
    await tester.pumpAndSettle();
    expect(find.text('Kode 6 digit'), findsOneWidget);

    await tester.tap(find.text('Kirim kode'));
    await tester.pumpAndSettle();
    expect(fake.calls.containsKey('/mfa/code'), isTrue);
    expect(find.text('Kode dikirim ke il**@example.com.'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('mfa-code')), '123456');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(fake.calls['/mfa/method'], {
      'method': 'email_otp',
      'code': '123456',
    });
    expect(
      find.text('Autentikasi dua faktor memakai OTP email diaktifkan.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'memilih aplikasi autentikator yang sudah dikonfirmasi langsung aktif',
    (tester) async {
      final fake = _register({
        'method': 'off',
        'passkey_count': 0,
        'totp_enabled': true,
        'has_password': true,
        'email_hint': 'il**@example.com',
      });
      await openSettings(tester);

      // Secret sudah dikonfirmasi sebelumnya: memilih opsi ini tidak perlu
      // password/kode tambahan dan tidak membuka dialog penyiapan QR.
      await tester.tap(find.text('Aplikasi Autentikator'));
      await tester.pumpAndSettle();
      expect(find.text('Password saat ini'), findsNothing);
      expect(find.text('Kode 6 digit'), findsNothing);

      await tester.tap(find.text('Simpan'));
      await tester.pumpAndSettle();

      expect(fake.calls['/mfa/method'], {'method': 'totp'});
      expect(
        find.text(
          'Autentikasi dua faktor memakai aplikasi autentikator diaktifkan.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('menonaktifkan MFA di akun ber-password meminta password', (
    tester,
  ) async {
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
      find.byKey(const ValueKey('mfa-password')),
      'Password123',
    );
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(fake.calls['/mfa/method'], {
      'method': 'off',
      'current_password': 'Password123',
    });
  });

  testWidgets('menonaktifkan MFA di akun Google memakai kode email', (
    tester,
  ) async {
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

  testWidgets(
    'pengaturan MFA membuat kode pemulihan setelah konfirmasi password',
    (tester) async {
      final fake = _register({
        'method': 'email_otp',
        'passkey_count': 0,
        'has_password': true,
        'email_hint': 'il**@example.com',
        'recovery_codes_remaining': 0,
      });
      await openSettings(tester);
      await _tapVisible(tester, find.text('Kelola kode pemulihan'));
      await tester.pumpAndSettle();

      await _tapVisible(tester, find.text('Buat kode pemulihan baru'));
      await tester.pumpAndSettle();
      expect(fake.calls.containsKey('/mfa/recovery/regenerate'), isFalse);
      expect(find.text('Masukkan password saat ini.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const ValueKey('reauth-password')),
        'Password123',
      );
      await _tapVisible(tester, find.text('Buat kode pemulihan baru'));
      await tester.pumpAndSettle();
      expect(fake.calls['/mfa/recovery/regenerate'], {
        'current_password': 'Password123',
      });
      expect(find.text('AAAA-BBBB-CCCC-DDDD-EEEE'), findsOneWidget);
      expect(find.text('Salin semua kode'), findsOneWidget);
    },
  );

  testWidgets('dialog login OTP email mengembalikan respons login', (
    tester,
  ) async {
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
    await _enterCode(tester, '12');
    await _tapVisible(tester, find.text('Verifikasi'));
    await tester.pump();
    expect(find.text('Masukkan 6 digit kode verifikasi.'), findsOneWidget);
    expect(fake.calls.containsKey('/mfa/email/verify'), isFalse);

    // Digit ke-6 otomatis memverifikasi (tanpa menekan tombol).
    await _enterCode(tester, '654321');
    await tester.pumpAndSettle();

    expect(fake.calls['/mfa/email/verify'], {
      'mfa_token': 'token-mfa',
      'code': '654321',
    });
    expect(result?['access_token'], 'tok');
  });

  testWidgets('kode yang ditolak dikosongkan dan bisa diisi ulang', (
    tester,
  ) async {
    final fake = _register({})..rejectCodes = true;
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => TotpLoginDialog.show(mfaToken: 'token-mfa'),
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await _enterCode(tester, '000000');
    await tester.pumpAndSettle();

    expect(find.text('Kode salah.'), findsOneWidget);
    final field = tester.widget<EditableText>(find.byType(EditableText));
    expect(field.controller.text, isEmpty);
    expect(field.focusNode.hasFocus, isTrue);

    fake.rejectCodes = false;
    await _enterCode(tester, '123456');
    await tester.pumpAndSettle();
    expect(fake.calls['/mfa/totp/verify']?['code'], '123456');
  });

  testWidgets(
    'tempel enam digit langsung memverifikasi dan menutup halaman OTP',
    (tester) async {
      final fake = _register({});
      Map<String, dynamic>? result;
      await _pump(
        tester,
        Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async => result = await EmailOtpLoginDialog.show(
              mfaToken: 'token-mfa',
              emailHint: 'il**@example.com',
            ),
            child: const Text('Login'),
          ),
        ),
      );
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('mfa-otp-input')), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      await tester.enterText(
        find.byKey(const ValueKey('mfa-otp-input')),
        '123456',
      );
      await tester.pumpAndSettle();
      expect(fake.calls['/mfa/email/verify'], {
        'mfa_token': 'token-mfa',
        'code': '123456',
      });
      expect(result?['access_token'], 'tok');
    },
  );

  testWidgets('kode pemulihan memverifikasi melalui endpoint sekali pakai', (
    tester,
  ) async {
    final fake = _register({});
    Map<String, dynamic>? result;
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async =>
              result = await EmailOtpLoginDialog.show(mfaToken: 'token-mfa'),
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    await _tapVisible(tester, find.text('Gunakan kode pemulihan'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('mfa-recovery-input')),
      'AAAA-BBBB-CCCC-DDDD-EEEE',
    );
    await _tapVisible(tester, find.text('Verifikasi'));
    await tester.pumpAndSettle();
    expect(fake.calls['/mfa/recovery/verify'], {
      'mfa_token': 'token-mfa',
      'code': 'AAAA-BBBB-CCCC-DDDD-EEEE',
    });
    expect(result?['access_token'], 'tok');
  });

  testWidgets('membatalkan dialog login OTP email mengembalikan null', (
    tester,
  ) async {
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
    await _tapVisible(tester, find.text('Batal'));
    await tester.pumpAndSettle();

    expect(result, isNull);
  });

  testWidgets('dialog pengaturan MFA tampil dalam bahasa Inggris', (
    tester,
  ) async {
    _register({
      'method': 'off',
      'passkey_count': 0,
      'has_password': true,
      'email_hint': 'il**@example.com',
    });
    await openSettings(tester, locale: const Locale('en'));

    expect(find.text('Two-Factor Authentication'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
    expect(find.text('Email OTP'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
    // Tidak ada sisa teks Indonesia.
    expect(find.text('Nonaktif'), findsNothing);
    expect(find.text('Simpan'), findsNothing);
    expect(find.text('Tutup'), findsNothing);

    await tester.tap(find.text('Email OTP'));
    await tester.pumpAndSettle();
    expect(find.text('Send code'), findsOneWidget);
    expect(find.text('6-digit code'), findsOneWidget);

    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    expect(find.text('Code sent to il**@example.com.'), findsOneWidget);
    expect(find.text('60s'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter the 6-digit code from your email.'),
      findsOneWidget,
    );

    // Tutup dialog agar timer cooldown dibersihkan.
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
  });

  testWidgets('dialog login OTP email tampil dalam bahasa Inggris', (
    tester,
  ) async {
    _register({});
    await _pump(
      locale: const Locale('en'),
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () => EmailOtpLoginDialog.show(
            mfaToken: 'token-mfa',
            emailHint: 'il**@example.com',
          ),
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Two-Step Verification'), findsOneWidget);
    expect(
      find.text(
        'We sent a 6-digit code to il**@example.com. Enter it to finish signing in.',
      ),
      findsOneWidget,
    );
    expect(find.text('Verification code'), findsOneWidget);
    expect(find.textContaining('Resend code ('), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Verify'), findsOneWidget);

    await _tapVisible(tester, find.text('Verify'));
    await tester.pump();
    expect(find.text('Enter the 6-digit verification code.'), findsOneWidget);

    await _tapVisible(tester, find.text('Cancel'));
    await tester.pumpAndSettle();
  });

  // Regresi: tombol/gestur kembali Android dulu menutup kedua dialog login
  // MFA ini diam-diam (barrierDismissible:false cuma mencegah tap di luar
  // dialog, bukan tombol back sistem), melaporkan login "dibatalkan" padahal
  // pengguna belum sempat memasukkan kode. didPopRoute() di sini mensimulasi
  // event tombol back sistem yang sesungguhnya (bukan Navigator.pop() biasa
  // yang dipakai tombol Batal) - lihat PopScope(canPop: false) di kedua
  // dialog.
  testWidgets(
    'tombol kembali sistem Android TIDAK menutup dialog login OTP email',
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
                emailHint: 'il**@example.com',
              );
            },
            child: const Text('Login'),
          ),
        ),
      );
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();
      expect(find.text('Verifikasi'), findsOneWidget);

      final widgetsAppState = tester.state(find.byType(WidgetsApp));
      await (widgetsAppState as dynamic).didPopRoute();
      await tester.pumpAndSettle();

      expect(
        find.text('Verifikasi'),
        findsOneWidget,
        reason: 'Dialog harus tetap terbuka setelah tombol back sistem.',
      );
      expect(result, {'belum': 'selesai'});
    },
  );

  testWidgets('tombol kembali sistem Android TIDAK menutup dialog login TOTP', (
    tester,
  ) async {
    _register({});
    Map<String, dynamic>? result = {'belum': 'selesai'};
    await _pump(
      tester,
      Builder(
        builder: (context) => ElevatedButton(
          onPressed: () async {
            result = await TotpLoginDialog.show(mfaToken: 'token-mfa');
          },
          child: const Text('Login'),
        ),
      ),
    );
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Verifikasi'), findsOneWidget);

    final widgetsAppState = tester.state(find.byType(WidgetsApp));
    await (widgetsAppState as dynamic).didPopRoute();
    await tester.pumpAndSettle();

    expect(
      find.text('Verifikasi'),
      findsOneWidget,
      reason: 'Dialog harus tetap terbuka setelah tombol back sistem.',
    );
    expect(result, {'belum': 'selesai'});

    // Jalur normal (kode benar) tetap bekerja setelah back ditekan.
    // Digit ke-6 otomatis memverifikasi (tanpa menekan tombol).
    await _enterCode(tester, '111222');
    await tester.pumpAndSettle();
    expect(result?['access_token'], 'tok');
  });
}

/// Whatever is put in the first box fills the boxes after it.
Future<void> _enterCode(WidgetTester tester, String code) async {
  await tester.enterText(find.byKey(const ValueKey('mfa-otp-input')), code);
}
