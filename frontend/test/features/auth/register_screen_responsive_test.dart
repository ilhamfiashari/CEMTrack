import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/register/register_screen.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc authBloc;

  setUpAll(() {
    registerFallbackValue(const AuthEvent.logout());
  });

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    authBloc = MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthState.initial(),
    );
  });

  tearDown(() async {
    await authBloc.close();
    unregisterThemeCubit();
  });

  Future<void> pumpScreen(
    WidgetTester tester,
    Size size, {
    bool dark = false,
    int hour = 12,
  }) async {
    final atmosphere = AtmosphereController(
      automaticallyRefresh: false,
      now: () => DateTime(2026, 10, 29, hour),
    );
    addTearDown(atmosphere.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        themeMode: dark ? ThemeMode.dark : ThemeMode.light,
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>.value(value: authBloc),
            BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
          ],
          child: AtmosphereScope(
            controller: atmosphere,
            child: const RegisterScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('desktop menampilkan form daftar satu layar', (tester) async {
    await pumpScreen(tester, const Size(1440, 900));

    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('desktop pendek tetap satu layar tanpa overflow', (tester) async {
    await pumpScreen(tester, const Size(1366, 768));

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Sudah punya akun? '), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap responsif dan seluruh field tersedia', (
    tester,
  ) async {
    await pumpScreen(tester, const Size(390, 844));

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(find.text('Daftar Akun'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(5));
    expect(find.text('Daftar dengan Google'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('mode gelap tetap memakai langit siang pada pukul 12', (
    tester,
  ) async {
    await pumpScreen(tester, const Size(390, 844), dark: true);

    final sky = tester.widget<SkyAmbience>(find.byType(SkyAmbience));
    expect(sky.conditions!.night, isFalse);
    expect(
      sky.landscapeImage != null ||
          find.byKey(const ValueKey('atmosphere-day')).evaluate().isNotEmpty,
      isTrue,
    );
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
    'username dengan spasi/simbol ditolak, password lemah (cuma huruf '
    'kecil) juga ditolak',
    (tester) async {
      await pumpScreen(tester, const Size(390, 844));

      final fields = find.byType(TextFormField);
      // Urutan field: Nama Lengkap, Email, Username, Password, Konfirmasi
      // Password (lihat susunan _RegisterField di register_screen.dart).
      await tester.enterText(fields.at(0), 'Budi Santoso');
      await tester.enterText(fields.at(1), 'budi@example.com');
      await tester.enterText(fields.at(2), 'budi santoso!'); // spasi & simbol
      await tester.enterText(
        fields.at(3),
        'lemahsaja',
      ); // tanpa huruf besar/angka
      await tester.enterText(fields.at(4), 'lemahsaja');

      await tester.ensureVisible(find.text('Daftar').last);
      await tester.tap(find.text('Daftar').last);
      await tester.pump();

      expect(
        find.text('Username hanya boleh huruf, angka, titik, dan garis bawah'),
        findsOneWidget,
      );
      expect(
        find.text('Password harus mengandung huruf besar dan kecil'),
        findsOneWidget,
      );
      // Bloc TIDAK boleh dipanggil sama sekali - validasi harus menahan
      // submit sebelum sempat mengirim data.
      verifyNever(() => authBloc.add(any()));
    },
  );
}
