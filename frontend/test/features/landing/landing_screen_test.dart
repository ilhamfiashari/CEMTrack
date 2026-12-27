import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/landing/landing_screen.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart';

import '../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });
  tearDown(unregisterThemeCubit);

  for (final size in const [Size(390, 844), Size(320, 640), Size(1440, 900)]) {
    testWidgets('halaman pembuka muat dan menuju login di $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final atmosphere = AtmosphereController(
        automaticallyRefresh: false,
        now: () => DateTime(2026, 12, 27, 12),
      );
      final router = GoRouter(
        initialLocation: Routes.landing,
        routes: [
          GoRoute(
            path: Routes.landing,
            builder: (_, _) => const LandingScreen(),
          ),
          GoRoute(
            path: Routes.login,
            builder: (_, _) => const Text('HALAMAN LOGIN'),
          ),
        ],
      );
      addTearDown(atmosphere.dispose);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: AtmosphereScope(
            controller: atmosphere,
            child: MaterialApp.router(
              locale: const Locale('id'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              routerConfig: router,
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Ukur emisi saat berkendara'), findsOneWidget);
      expect(find.text('Simpan riwayat dan laporan'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final start = find.byKey(const ValueKey('landing-start'));
      await tester.ensureVisible(start);
      await tester.tap(start);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('HALAMAN LOGIN'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
