import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/auth/presentation/security/unusual_login_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart' show rootNavigatorKey;

import '../../helpers/widget_test_helper.dart';

class _FakeDio extends DioClient {
  final Map<String, dynamic> alert;
  final Map<String, Map<String, dynamic>> calls = {};

  _FakeDio(this.alert);

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (endpoint == '/security/login-alert') {
      return {'data': alert};
    }
    return {};
  }

  @override
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    calls[endpoint] = body;
    return {'data': {}};
  }
}

_FakeDio _register(Map<String, dynamic> alert) {
  if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  final fake = _FakeDio(alert);
  sl.registerSingleton<DioClient>(fake);
  return fake;
}

const _sampleAlert = {
  'id': 7,
  'logged_in_at': '2026-10-14T08:12:00+00:00',
  'ip_address': '103.211.5.245',
  'location': 'Jakarta, DKI Jakarta, Indonesia',
  'user_agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0',
  'risk_level': 'high',
};

Future<void> _pumpAndShow(WidgetTester tester, Map<String, dynamic> alert,
    {Locale locale = const Locale('id')}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1400);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    navigatorKey: rootNavigatorKey,
    home: const Scaffold(body: SizedBox()),
  ));
  await tester.pumpAndSettle();
  // Sama seperti EmailOtpLoginDialog/TotpLoginDialog - dibuka lewat
  // navigator root, bukan BuildContext layar, jadi dipanggil langsung
  // tanpa tombol pemicu di pohon widget.
  unawaited(UnusualLoginDialog.show(alert));
  await tester.pumpAndSettle();
}

void main() {
  setUp(registerThemeCubit);

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  });

  testWidgets('menampilkan detail login tidak lazim', (tester) async {
    _register(_sampleAlert);
    await _pumpAndShow(tester, _sampleAlert);

    expect(find.text('Login Tidak Lazim Terdeteksi'), findsOneWidget);
    expect(find.text('Jakarta, DKI Jakarta, Indonesia'), findsOneWidget);
    expect(find.text('103.211.5.245'), findsOneWidget);
    expect(find.text('Tinggi'), findsOneWidget);
    expect(find.text('Chrome di Windows'), findsOneWidget);
  });

  testWidgets('risiko sedang menampilkan label Sedang', (tester) async {
    final alert = {..._sampleAlert, 'risk_level': 'medium'};
    _register(alert);
    await _pumpAndShow(tester, alert);

    expect(find.text('Sedang'), findsOneWidget);
    expect(find.text('Tinggi'), findsNothing);
  });

  testWidgets('"Ya, Ini Saya" mengirim action confirm lalu menutup dialog',
      (tester) async {
    final fake = _register(_sampleAlert);
    await _pumpAndShow(tester, _sampleAlert);

    await tester.tap(find.text('Ya, Ini Saya'));
    await tester.pumpAndSettle();

    expect(fake.calls['/security/login-alert/7/acknowledge'], {'action': 'confirm'});
    expect(find.text('Login Tidak Lazim Terdeteksi'), findsNothing);
  });

  testWidgets('"Amankan Akun" mengirim action secure lalu menutup dialog',
      (tester) async {
    final fake = _register(_sampleAlert);
    await _pumpAndShow(tester, _sampleAlert);

    await tester.tap(find.text('Amankan Akun'));
    await tester.pumpAndSettle();

    expect(fake.calls['/security/login-alert/7/acknowledge'], {'action': 'secure'});
    expect(find.text('Login Tidak Lazim Terdeteksi'), findsNothing);
  });

  testWidgets('tampil dalam bahasa Inggris', (tester) async {
    _register(_sampleAlert);
    await _pumpAndShow(tester, _sampleAlert, locale: const Locale('en'));

    expect(find.text('Unusual Login Detected'), findsOneWidget);
    expect(find.text('Secure Account'), findsOneWidget);
    expect(find.text("Yes, It's Me"), findsOneWidget);
  });
}
