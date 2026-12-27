import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_bloc.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_event.dart';
import 'package:smart_emission_tracker/features/splash/bloc/splash_state.dart';
import 'package:smart_emission_tracker/features/splash/splash_screen.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart';

import '../../helpers/widget_test_helper.dart';

class _MockSplashBloc extends MockBloc<SplashEvent, SplashState>
    implements SplashBloc {}

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);

  Future<void> pumpSplash(
    WidgetTester tester,
    SplashState answer, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final bloc = _MockSplashBloc();
    whenListen(
      bloc,
      Stream.value(answer),
      initialState: const SplashState.initial(),
    );
    Widget page(String name) => Scaffold(body: Text(name));
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: GoRouter(
          routes: [
            GoRoute(
              path: Routes.splash,
              builder: (_, _) => BlocProvider<SplashBloc>.value(
                value: bloc,
                child: const SplashScreen(),
              ),
            ),
            for (final route in [
              Routes.landing,
              Routes.login,
              Routes.home,
              Routes.adminHome,
            ])
              GoRoute(path: route, builder: (_, _) => page(route)),
          ],
        ),
      ),
    );
    await tester.pump();
  }

  for (final (state, route) in [
    (const SplashState.firstOpenApp(), Routes.landing),
    (const SplashState.notLoggedIn(), Routes.login),
    (const SplashState.loggedIn(role: 'user'), Routes.home),
    (const SplashState.loggedIn(role: 'superadmin'), Routes.adminHome),
  ]) {
    testWidgets('leads to $route', (tester) async {
      await pumpSplash(tester, state);
      expect(find.text(route), findsNothing);
      // The stay is measured on the wall clock; wait it out for real.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(SplashScreen.minimumStay);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(route), findsOneWidget);
    });
  }

  for (final size in const [
    Size(320, 568),
    Size(390, 844),
    Size(844, 390),
    Size(1440, 900),
  ]) {
    testWidgets('fits ${size.width.toInt()}x${size.height.toInt()}', (
      tester,
    ) async {
      await pumpSplash(tester, const SplashState.initial(), size: size);
      await tester.pump(const Duration(seconds: 3));
      expectNoOverflow(tester);
      expect(find.textContaining('CEMTrack', findRichText: true), findsWidgets);
      final brand = tester.getRect(
        find.textContaining('CEMTrack', findRichText: true).first,
      );
      expect(brand.bottom, lessThan(size.height));
      await tester.pumpWidget(const SizedBox());
    });
  }

  test('every picture of the web splash exists and stays light', () {
    final html = File('web/index.html').readAsStringSync();
    final files = RegExp(
      r'splash/[a-z-]+\.webp',
    ).allMatches(html).map((m) => 'web/${m[0]}').toSet();
    expect(files, hasLength(7));
    for (final path in files) {
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: path);
      expect(file.lengthSync(), lessThan(130 * 1024), reason: path);
    }
    for (final asset in RegExp(
      r"assets/(assets/images/[a-z_]+\.webp)",
    ).allMatches(html)) {
      expect(File(asset[1]!).existsSync(), isTrue, reason: asset[1]);
    }
  });
}
