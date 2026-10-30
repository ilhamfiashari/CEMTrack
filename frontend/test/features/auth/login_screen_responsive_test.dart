import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/login/login_screen.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';
import 'package:smart_emission_tracker/features/auth/presentation/widgets/sky_ambience.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc authBloc;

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

  Future<void> pumpLogin(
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
            child: const LoginScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('desktop menampilkan dua kolom tanpa overflow', (tester) async {
    await pumpLogin(tester, const Size(1440, 900));

    expect(find.text('Pantau Perjalanan,\nKurangi Emisi'), findsOneWidget);
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('12.450+'), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);
    // Sama seperti register/forgot-password - desktop TIDAK BOLEH pernah
    // bisa di-scroll, kolom story menyusut (compact) untuk selalu muat.
    expect(find.byType(SingleChildScrollView), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('desktop pendek tetap satu layar tanpa scroll', (tester) async {
    await pumpLogin(tester, const Size(1366, 768));

    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('12.450+'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('mobile menampilkan hero dan form tanpa overflow', (
    tester,
  ) async {
    await pumpLogin(tester, const Size(390, 844));

    expect(
      find.text('Bersama menuju lingkungan\nyang lebih bersih'),
      findsOneWidget,
    );
    expect(find.text('Selamat Datang Kembali'), findsOneWidget);
    expect(find.text('Ukur Emisi'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
    'mode gelap tetap mengikuti waktu dan membuka pengaturan tampilan',
    (tester) async {
      await pumpLogin(tester, const Size(390, 844), dark: true);

      final sky = tester.widget<SkyAmbience>(find.byType(SkyAmbience));
      expect(sky.conditions!.night, isFalse);
      expect(
        sky.landscapeImage != null ||
            find.byKey(const ValueKey('atmosphere-day')).evaluate().isNotEmpty,
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('auth-theme-button')));
      // Bukan pumpAndSettle: animasi awan/daun di latar tidak pernah selesai.
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Mode Tampilan'), findsOneWidget);
      expect(find.text('Terang'), findsOneWidget);
      expect(find.text('Gelap'), findsOneWidget);
      expect(find.text('Ikuti Sistem'), findsOneWidget);
    },
  );

  testWidgets('tema terang tetap menampilkan langit malam pada pukul 22', (
    tester,
  ) async {
    await pumpLogin(tester, const Size(390, 844), hour: 22);
    final sky = tester.widget<SkyAmbience>(find.byType(SkyAmbience));
    expect(sky.conditions!.night, isTrue);
    expect(
      sky.landscapeImage != null ||
          find.byKey(const ValueKey('atmosphere-night')).evaluate().isNotEmpty,
      isTrue,
    );
    expectNoOverflow(tester);
  });
}
