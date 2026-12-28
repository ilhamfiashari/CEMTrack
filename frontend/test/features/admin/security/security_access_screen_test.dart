import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_emission_tracker/core/widgets/app_navigation.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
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
              HomeAdminScreen(initialIndex: state.extra as int? ?? 5),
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
    expect(find.text('Pengguna Sistem'), findsOneWidget);
    expect(find.text('Peran & Hak Akses'), findsOneWidget);
    expect(find.text('Kebijakan Keamanan'), findsOneWidget);
    expect(find.text('Sesi Aktif'), findsWidgets);
    expect(find.text('Login Attempt'), findsOneWidget);
    expect(find.text('Pengaturan Cepat'), findsOneWidget);
    expect(find.text('Aktivitas Keamanan Terbaru'), findsOneWidget);
    expect(find.byType(AppSidebar), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets(
      'locale Inggris tidak melempar assertion DropdownButton di filter '
      'Pengguna Sistem - value filter sempat hardcode string Indonesia yang '
      'tidak cocok dengan item hasil terjemahan Inggris', (tester) async {
    await pumpShell(tester, const Size(1600, 1000), locale: const Locale('en'));

    // Tab default (Pengguna Sistem/"System Users") langsung merender
    // dropdown filter Role/Status - ini yang sebelumnya melempar
    // "There should be exactly one item with [DropdownButton]'s value"
    // karena _roleFilter/_statusFilter diinisialisasi dengan literal
    // Indonesia ('Semua Role'/'Semua Status') padahal item dropdownnya
    // dibangun dari l10n (jadi berbunyi "All Roles"/"All Status" di sini).
    expect(tester.takeException(), isNull);
    expect(find.text('Security & Access'), findsWidgets);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap menampilkan konten tanpa overflow',
      (tester) async {
    await pumpShell(tester, const Size(390, 2600));

    expect(find.text('Keamanan & Akses'), findsWidgets);
    // Tab ini (seperti Pengaturan) sengaja tidak ada di bottom nav mobile -
    // hanya bisa dicapai lewat Profil > Lainnya.
    expect(find.byType(AppBottomBar), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('tap tab Sesi Aktif menampilkan kartu Sesi Aktif',
      (tester) async {
    await pumpShell(tester, const Size(1600, 1000));

    expect(
        find.text(
            'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.'),
        findsNothing);

    await tester.tap(find.byKey(const ValueKey('security-access-tab-3')));
    await tester.pump();

    expect(
        find.text(
            'Sesi login yang masih berlangsung di seluruh pengguna yang dapat Anda kelola.'),
        findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('di HP tombol kembali membawa ke Profil', (tester) async {
    await pumpShell(tester, const Size(390, 2600));

    await tester.tap(find.byIcon(AppIcons.arrowLeft));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(SecurityAccessScreen), findsNothing);
    expect(find.byType(AppBottomBar), findsOneWidget);
  });

  testWidgets('di desktop tidak ada tombol kembali', (tester) async {
    await pumpShell(tester, const Size(1600, 1000));

    expect(find.byIcon(AppIcons.arrowLeft), findsNothing);
  });
}
