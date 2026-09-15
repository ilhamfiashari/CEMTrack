import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/auth/presentation/forgot_password/forgot_password_screen.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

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

  Future<void> pumpScreen(
    WidgetTester tester,
    Size size, {
    bool dark = false,
  }) async {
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
          child: const ForgotPasswordScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('desktop menampilkan panel reset dan tidak overflow',
      (tester) async {
    await pumpScreen(tester, const Size(1440, 900));

    expect(find.text('Lupa Password'), findsOneWidget);
    expect(find.text('Verifikasi OTP'), findsOneWidget);
    expect(find.text('Kirim kode OTP'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);

    for (final step in ['1', '2', '3']) {
      final circleCenter = tester.getCenter(
        find.byKey(ValueKey('reset-step-$step-circle')),
      );
      final labelCenter = tester.getCenter(
        find.byKey(ValueKey('reset-step-$step-label')),
      );
      expect((circleCenter.dx - labelCenter.dx).abs(), lessThan(.5));
    }
    expectNoOverflow(tester);
  });

  testWidgets('desktop pendek tetap satu layar tanpa scroll', (tester) async {
    await pumpScreen(tester, const Size(1366, 768));

    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.text('Kembali ke login'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('mobile menampilkan alur reset tanpa overflow', (tester) async {
    await pumpScreen(tester, const Size(390, 844));

    expect(find.text('Lupa Password'), findsOneWidget);
    expect(find.text('Email'), findsNWidgets(2));
    expect(find.text('Kembali ke login'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('dark mode memakai ilustrasi reset malam', (tester) async {
    await pumpScreen(tester, const Size(390, 844), dark: true);

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/forgot_password_hero_dark.webp',
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);
    expectNoOverflow(tester);
  });
}
