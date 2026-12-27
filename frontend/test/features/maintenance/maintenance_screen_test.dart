import 'package:smart_emission_tracker/core/atmosphere/atmosphere_controller.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/maintenance/presentation/maintenance_screen.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart';

import '../../helpers/widget_test_helper.dart';
import 'maintenance_test_support.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });
  tearDown(unregisterThemeCubit);

  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
  });

  void setSize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Widget host(
    Widget child, {
    Locale locale = const Locale('id'),
    ThemeMode mode = ThemeMode.light,
  }) {
    return MaterialApp(
      locale: locale,
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
      themeMode: mode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(), child: AtmosphereScope(
            controller: AtmosphereController(automaticallyRefresh: false,
              now: () => DateTime(2026, 10, 29, 12)), child: child)),
    );
  }

  Future<void> advance(WidgetTester tester) async {
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 30));
    }
  }

  Future<void> dispose(
      WidgetTester tester, FakeMaintenanceController controller) async {
    await tester.pumpWidget(const SizedBox());
    await advance(tester);
    controller.dispose();
  }

  Map<String, dynamic> ongoing({String? message}) => statusJson(
        startsAt: DateTime.now().subtract(const Duration(minutes: 45)),
        endsAt: DateTime.now().add(const Duration(minutes: 15)),
        message: message,
      );

  testWidgets(
      'menampilkan judul, sisa waktu, progres nyata, jadwal, dan catatan admin',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(
        ongoing(message: 'Peningkatan kapasitas server database.'));

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);

    expect(find.text('Sedang\nMaintenance'), findsOneWidget);
    expect(find.text('Pembaruan Sistem Berlangsung'), findsOneWidget);
    expect(find.textContaining('Estimasi selesai'), findsOneWidget);
    expect(find.textContaining('menit lagi'), findsOneWidget);
    // 45 dari 60 menit berlalu -> 75% (bukan angka karangan).
    expect(find.text('75%'), findsOneWidget);
    final progressFill = find.byKey(const ValueKey('maintenance-progress-fill'));
    final paintedFill = find.descendant(
      of: progressFill,
      matching: find.byType(DecoratedBox),
    );
    expect(tester.getSize(paintedFill).height, 8,
        reason: 'The visible progress fill must occupy the track height.');
    final trackWidth = tester.getSize(
        find.byKey(const ValueKey('maintenance-progress-track'))).width;
    expect(tester.getSize(paintedFill).width, closeTo(trackWidth * .75, 1));
    expect(find.text('Peningkatan kapasitas server database.'), findsOneWidget);
    expect(find.text('Catatan dari tim'), findsOneWidget);

    await dispose(tester, controller);
  });

  testWidgets(
      'tombol unduh APK tidak ada, tetapi mode tampilan dan bahasa tetap ada',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(ongoing());

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);

    expect(find.byKey(const ValueKey('auth-apk-button')), findsNothing);
    expect(find.textContaining('Android'), findsNothing);
    expect(find.byKey(const ValueKey('auth-theme-button')), findsOneWidget);
    expect(find.text('ID'), findsOneWidget);

    await dispose(tester, controller);
  });

  testWidgets(
      'tanpa waktu selesai: progres tak-tentu dan tidak mengarang persen',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(statusJson());

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);

    expect(find.textContaining('Segera kembali'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await dispose(tester, controller);
  });

  testWidgets('pesan admin ditampilkan sebagai teks polos, bukan HTML',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(
        ongoing(message: '<b>tebal</b> & <script>x</script>'));

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);

    expect(find.text('<b>tebal</b> & <script>x</script>'), findsOneWidget);

    await dispose(tester, controller);
  });

  testWidgets('layar memeriksa status saat dibuka dan Coba Lagi memeriksa lagi',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(ongoing());

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);
    expect(controller.refreshCalls, 1, reason: 'periksa segera saat dibuka');

    final retry = find.byKey(const ValueKey('maintenance-retry'));
    await tester.ensureVisible(retry);
    await tester.tap(retry);
    await advance(tester);

    expect(controller.refreshCalls, 2);

    await dispose(tester, controller);
  });

  testWidgets('mobile menampilkan seluruh bagian tanpa overflow',
      (tester) async {
    setSize(tester, const Size(390, 844));
    final controller = FakeMaintenanceController(statusJson(
      startsAt: DateTime.now().subtract(const Duration(minutes: 10)),
      endsAt: DateTime.now().add(const Duration(hours: 2, minutes: 5)),
      message: 'Peningkatan kapasitas server database.',
    ));

    await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
    await advance(tester);

    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('maintenance-retry')), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsWidgets);
    expect(find.textContaining('jam'), findsWidgets);

    await dispose(tester, controller);
  });

  for (final size in [
    const Size(320, 740),
    const Size(768, 1024),
    const Size(1200, 600),
  ]) {
    testWidgets('adegan maintenance muat pada layar $size', (tester) async {
      setSize(tester, size);
      final controller = FakeMaintenanceController(ongoing());
      await tester.pumpWidget(host(MaintenanceScreen(controller: controller)));
      await advance(tester);

      expect(tester.takeException(), isNull);
      final scene = find.byKey(const ValueKey('maintenance-scene'));
      expect(scene, findsOneWidget);
      expect(tester.getSize(scene).width, greaterThan(0));
      await dispose(tester, controller);
    });
  }

  testWidgets('bahasa Inggris dan mode gelap tampil tanpa galat',
      (tester) async {
    setSize(tester, const Size(1440, 900));
    final controller = FakeMaintenanceController(ongoing());

    await tester.pumpWidget(host(
      MaintenanceScreen(controller: controller),
      locale: const Locale('en'),
      mode: ThemeMode.dark,
    ));
    await advance(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('System Update in Progress'), findsOneWidget);
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Thank you for your patience.'), findsOneWidget);

    await dispose(tester, controller);
  });

  group('berakhir otomatis', () {
    GoRouter routerFor(FakeMaintenanceController controller) => GoRouter(
          initialLocation: Routes.maintenance,
          refreshListenable: controller,
          redirect: (context, state) => guardRedirect(
            isLoggedIn: false,
            isAdmin: false,
            path: state.uri.path,
            maintenanceActive: controller.isActive,
          ),
          routes: [
            GoRoute(
              path: Routes.maintenance,
              builder: (_, __) => BlocProvider<LocaleCubit>.value(
                value: sl<LocaleCubit>(),
                child: MaintenanceScreen(controller: controller),
              ),
            ),
            GoRoute(
                path: Routes.login,
                builder: (_, __) => const Text('HALAMAN LOGIN')),
          ],
        );

    Widget app(GoRouter router) => MaterialApp.router(
          locale: const Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        );

    testWidgets(
        'layar ditinggalkan sendiri begitu server melaporkan maintenance selesai',
        (tester) async {
      setSize(tester, const Size(1440, 900));
      final controller = FakeMaintenanceController(ongoing());
      final router = routerFor(controller);

      await tester.pumpWidget(app(router));
      await advance(tester);
      expect(find.text('HALAMAN LOGIN'), findsNothing);
      expect(find.byKey(const ValueKey('maintenance-retry')), findsOneWidget);

      // Admin mengakhiri maintenance -> poll berikutnya melihat active=false.
      controller.json = statusJson(active: false);
      unawaited(controller.refresh());
      await advance(tester);

      expect(find.text('HALAMAN LOGIN'), findsOneWidget);
      // Lewati animasi transisi halaman sebelum memastikan layar lama hilang.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const ValueKey('maintenance-retry')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await advance(tester);
      controller.dispose();
      router.dispose();
    });

    testWidgets('Masuk sebagai Admin membuka halaman login', (tester) async {
      setSize(tester, const Size(1440, 900));
      final controller = FakeMaintenanceController(ongoing());
      // Tanpa redirect: yang diuji hanya navigasi tombolnya.
      final router = GoRouter(
        initialLocation: Routes.maintenance,
        routes: [
          GoRoute(
            path: Routes.maintenance,
            builder: (_, __) => BlocProvider<LocaleCubit>.value(
              value: sl<LocaleCubit>(),
              child: MaintenanceScreen(controller: controller),
            ),
          ),
          GoRoute(
              path: Routes.login,
              builder: (_, __) => const Text('HALAMAN LOGIN')),
        ],
      );

      await tester.pumpWidget(app(router));
      await advance(tester);

      final button = find.byKey(const ValueKey('maintenance-admin-login'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await advance(tester);

      expect(find.text('HALAMAN LOGIN'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await advance(tester);
      controller.dispose();
      router.dispose();
    });
  });
}
