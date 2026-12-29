import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/widgets/app_navigation.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/header_panels.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/settings/admin_settings_widget.dart';
import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/home_admin_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/admin/security/presentation/security_access_screen.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/routes.dart';
import 'package:smart_emission_tracker/shared/domain/entities/activity_log_entity.dart';
import 'package:smart_emission_tracker/shared/domain/usecases/get_my_activity_log_usecase.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';

import '../../../helpers/widget_test_helper.dart';

/// Merender tab "Keamanan & Akses" LEWAT shell admin sungguhan
/// (HomeAdminScreen) dengan pola provider yang sama persis dengan
/// report_summary_responsive_test.dart - bukan dibungkus ulang secara
/// manual - karena AdminPageHeader/AdminHeaderTrailing yang dipakai layar
/// ini (period dropdown, lonceng notifikasi, chip profil) punya banyak
/// dependency Provider/GetIt yang gampang kelewat kalau dibangun sendiri,
/// dan jalur produksi yang sesungguhnya (tab ini SELALU anak dari shell)
/// yang justru paling relevan diuji.
class MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _NoActivity extends Mock implements GetMyActivityLogUseCase {
  @override
  Future<Either<Failure, ActivityLogPageEntity>> call({
    int? page,
    String? type,
    String? device,
    int? days,
    String? q,
  }) async => Right(ActivityLogPageEntity.empty());
}

void main() {
  late MockHomeAdminBloc homeBloc;
  late MockAuthBloc authBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    registerProfileUseCaseStubs();
    registerSecurityUseCaseStubs();
    if (!sl.isRegistered<AdminNotificationDismissController>()) {
      sl.registerLazySingleton(() => AdminNotificationDismissController());
    }
    homeBloc = MockHomeAdminBloc();
    whenListen(
      homeBloc,
      const Stream<HomeAdminState>.empty(),
      initialState: HomeAdminState.initial(),
    );
    authBloc = MockAuthBloc();
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthState.initial(),
    );
  });

  tearDown(() {
    unregisterThemeCubit();
    unregisterNotificationPrefsCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterProfileUseCaseStubs();
    unregisterSecurityUseCaseStubs();
    if (sl.isRegistered<AdminNotificationDismissController>()) {
      sl.unregister<AdminNotificationDismissController>();
    }
    homeBloc.close();
    authBloc.close();
  });

  Future<void> pumpShell(
    WidgetTester tester,
    Size size, {
    Locale locale = const Locale('id'),
  }) async {
    // Tombol kembali berpindah tab lewat GoRouter, jadi rutenya harus ada.
    final router = GoRouter(
      initialLocation: Routes.adminHome,
      routes: [
        GoRoute(
          path: Routes.adminHome,
          builder: (_, state) =>
              HomeAdminScreen(initialIndex: state.extra as int? ?? 4),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>.value(value: sl<LocaleCubit>()),
          BlocProvider<ThemeCubit>.value(value: sl<ThemeCubit>()),
          BlocProvider<NotificationPrefsCubit>.value(
              value: sl<NotificationPrefsCubit>()),
          BlocProvider<HomeAdminBloc>.value(value: homeBloc),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<AdminProfileBloc>(
            create: (_) => AdminProfileBloc(
              updateProfileUsecase: sl<UpdateProfileUsecase>(),
            ),
          ),
        ],
        child: MaterialApp.router(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => withStillAtmosphere(child!),
          routerConfig: router,
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('desktop menampilkan kartu ringkasan dan tab tanpa overflow',
      (tester) async {
    await pumpShell(tester, const Size(1600, 1000));

    expect(find.text('Keamanan & Akses'), findsWidgets);
    // Daftar pengguna ada di Manajemen User.
    expect(find.text('Pengguna Sistem'), findsNothing);
    expect(find.text('Peran & Hak Akses'), findsWidgets);
    expect(find.text('Kebijakan Keamanan'), findsOneWidget);
    expect(find.text('Sesi Aktif'), findsWidgets);
    expect(find.text('Percobaan Login'), findsOneWidget);
    expect(find.text('Pengaturan Cepat'), findsNothing);
    expect(find.text('Aktivitas Keamanan Terbaru'), findsOneWidget);
    expect(find.byType(AppSidebar), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap menampilkan konten tanpa overflow',
      (tester) async {
    await pumpShell(tester, const Size(390, 2600));

    expect(find.text('Keamanan & Akses'), findsWidgets);
    expect(find.byType(AppBottomBar), findsOneWidget);
    expect(find.text('Keamanan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tap tab Sesi Aktif menampilkan kartu Sesi Aktif',
      (tester) async {
    await pumpShell(tester, const Size(1600, 1000));

    expect(
        find.text(
            'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.'),
        findsNothing);

    await tester.tap(find.byKey(const ValueKey('security-access-tab-2')));
    await tester.pump();

    expect(
        find.text(
            'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.'),
        findsOneWidget);
    expectNoOverflow(tester);
  });

  Finder inDock(String label) =>
      find.descendant(of: find.byType(AppBottomBar), matching: find.text(label));

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('di HP Profil dan Pengaturan dibuka dari foto akun, dan tombol '
      'kembali membawa ke tab asalnya', (tester) async {
    await pumpShell(tester, const Size(390, 900));

    for (final label in ['Dashboard', 'User', 'Kendaraan', 'Keamanan']) {
      expect(inDock(label), findsOneWidget);
    }
    expect(inDock('Profil'), findsNothing);

    for (final (entry, page) in [
      ('Profil', AdminProfileWidget),
      ('Pengaturan', AdminSettingsWidget),
    ]) {
      await tester.tap(find.byType(AccountButton).hitTestable());
      await settle(tester);
      expect(find.text('Keluar Akun'), findsOneWidget);
      await tester.tap(find.text(entry));
      await settle(tester);
      expect(find.byType(page).hitTestable(), findsOneWidget);
      expect(find.byType(AppBottomBar), findsOneWidget);

      await tester.tap(find.byIcon(AppIcons.arrowLeft).hitTestable());
      await settle(tester);
      expect(find.byType(SecurityAccessScreen).hitTestable(), findsOneWidget);
    }
    expectNoOverflow(tester);
  });

  testWidgets('di desktop sidebar memuat semuanya, menu akun hanya untuk keluar',
      (tester) async {
    await pumpShell(tester, const Size(1600, 1000));

    expect(find.byIcon(AppIcons.arrowLeft), findsNothing);
    for (final label in ['Keamanan & Akses', 'Profil', 'Pengaturan']) {
      expect(
        find.descendant(
          of: find.byType(AppSidebar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
    await tester.tap(find.byType(AccountButton).hitTestable());
    await settle(tester);
    expect(find.text('Keluar Akun'), findsOneWidget);
    // Hanya yang di sidebar; menu akun tidak mengulangnya.
    expect(find.text('Profil'), findsOneWidget);
    expect(find.text('Pengaturan'), findsOneWidget);

    await tester.tap(find.text('Keluar Akun'));
    verify(() => authBloc.add(const AuthEvent.logout())).called(1);
  });

  testWidgets('halaman di dalam Pengaturan bisa ditutup di desktop: lewat '
      'tombol kembali dan lewat sidebar', (tester) async {
    sl.registerFactory<GetMyActivityLogUseCase>(_NoActivity.new);
    addTearDown(() => sl.unregister<GetMyActivityLogUseCase>());
    await pumpShell(tester, const Size(1600, 1400));
    final settings = find.descendant(
      of: find.byType(AppSidebar),
      matching: find.text('Pengaturan'),
    );
    await tester.tap(settings);
    await settle(tester);

    for (final leave in [find.byIcon(AppIcons.arrowLeft), settings]) {
      await tester.tap(find.text('Riwayat Aktivitas'));
      await settle(tester);
      expect(find.text('Akun & Keamanan'), findsNothing);
      await tester.tap(leave);
      await settle(tester);
      expect(find.text('Akun & Keamanan'), findsOneWidget);
    }
  });
}
