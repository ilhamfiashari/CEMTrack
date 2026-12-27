import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/auth/presentation/mfa/mfa_login_verification_dialog.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_form.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_shell.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/auth_stage.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

/// Halaman masuk, daftar dan lupa password berbagi satu panggung.
void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });
  tearDown(unregisterThemeCubit);

  Future<NavigatorState> pumpStage(WidgetTester tester, Size size) async {
    final atmosphere = AtmosphereController(
      automaticallyRefresh: false,
      now: () => DateTime(2026, 10, 29, 12),
    );
    addTearDown(atmosphere.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      BlocProvider<LocaleCubit>.value(
        value: sl<LocaleCubit>(),
        child: AtmosphereScope(
          controller: atmosphere,
          child: MaterialApp(
            locale: const Locale('id'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AuthStage(
              child: Navigator(
                key: navigator,
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) => const _Form('Masuk', height: 300),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    return navigator.currentState!;
  }

  double cardHeight(WidgetTester tester) =>
      tester.getSize(find.byKey(const ValueKey('auth-card'))).height;

  testWidgets('pindah halaman: pemandangan dan kartu tetap, isinya berganti', (
    tester,
  ) async {
    await pumpStage(tester, const Size(1440, 900));
    final scene = tester.state(find.byType(SkyAmbience));
    final card = tester.element(find.byKey(const ValueKey('auth-card')));
    final before = cardHeight(tester);
    expect(find.text('Judul Masuk'), findsOneWidget);

    AuthStage.push<void>(const _Form('Daftar', height: 500));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final between = cardHeight(tester);
    expect(between, greaterThan(before));
    expect(between, lessThan(before + 200));

    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(cardHeight(tester), before + 200);
    expect(find.text('Judul Daftar'), findsOneWidget);
    expect(find.text('Judul Masuk'), findsNothing);
    expect(tester.state(find.byType(SkyAmbience)), same(scene));
    expect(tester.element(find.byKey(const ValueKey('auth-card'))), same(card));
  });

  testWidgets('kembali memulihkan judul dan tinggi kartu', (tester) async {
    final navigator = await pumpStage(tester, const Size(1440, 900));
    final before = cardHeight(tester);
    AuthStage.push<void>(const _Form('Daftar', height: 500));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    navigator.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('Judul Masuk'), findsOneWidget);
    expect(find.text('Judul Daftar'), findsNothing);
    expect(cardHeight(tester), before);
  });

  testWidgets('HP: formulir panjang bergulir di lembarnya, pemandangan tetap', (
    tester,
  ) async {
    await pumpStage(tester, const Size(390, 700));
    AuthStage.push<void>(const _Form('Daftar', height: 900));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final title = tester.getTopLeft(find.text('Judul Daftar'));
    final form = tester.getTopLeft(find.text('Isi Daftar')).dy;

    await tester.dragFrom(const Offset(195, 500), const Offset(0, -150));
    await tester.pump();
    expect(
      form - tester.getTopLeft(find.text('Isi Daftar')).dy,
      greaterThan(100),
    );
    expect(tester.getTopLeft(find.text('Judul Daftar')), title);
    expectNoOverflow(tester);
  });

  testWidgets('HP: papan ketik menggeser lembar, bukan menutupinya', (
    tester,
  ) async {
    await pumpStage(tester, const Size(390, 700));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final form = tester.getRect(find.byType(_Form));
    expect(form.bottom, lessThanOrEqualTo(400));
    expect(tester.getRect(find.text('Isi Masuk')).top, lessThan(400));
    expectNoOverflow(tester);
  });

  testWidgets('HP: tombol verifikasi dua langkah ada di atas papan ketik', (
    tester,
  ) async {
    // Safari di iPhone: 406 piksel tersisa di atas papan ketik angka.
    await pumpStage(tester, const Size(402, 710));
    AuthStage.push<void>(const _MfaPage());
    await tester.pump();
    tester.view.viewInsets = const FakeViewPadding(bottom: 304);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();

    final field = tester.getRect(find.byType(AuthOtpInput));
    final button = tester.getRect(find.byType(FilledButton));
    expect(field.top, greaterThan(0));
    expect(button.bottom, lessThan(406));
    expectNoOverflow(tester);
  });
}

class _MfaPage extends StatelessWidget {
  const _MfaPage();

  @override
  Widget build(BuildContext context) => const MfaLoginVerificationDialog(
    mfaToken: 'token',
    verificationEndpoint: '/mfa/email/verify',
    isAuthenticator: false,
    emailHint: 'n***@contoh.id',
  );
}

class _Form extends StatelessWidget {
  const _Form(this.name, {required this.height});

  final String name;
  final double height;

  @override
  Widget build(BuildContext context) => AuthShell(
    title: 'Judul $name',
    lead: 'Pengantar $name',
    child: SizedBox(height: height, child: Text('Isi $name')),
  );
}
