import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/home_admin_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';

import '../../../helpers/widget_test_helper.dart';

class MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Map<String, dynamic> _listJson() {
  return {
    'data': [
      {
        'key': 'profile_photo',
        'label': 'Foto Profil',
        'description': 'Foto profil akun.',
        'role_access': 'admin_user',
        'allowed_extensions': ['jpg', 'jpeg', 'png'],
        'max_bytes': 1 * 1024 * 1024,
        'is_active': true,
        'updated_at': '2026-10-17T08:00:00Z',
      },
      {
        'key': 'vehicle_photo_admin',
        'label': 'Foto Kendaraan (Admin)',
        'description': 'Foto kendaraan sisi admin.',
        'role_access': 'admin',
        'allowed_extensions': ['jpg', 'jpeg', 'png'],
        'max_bytes': 1 * 1024 * 1024,
        'is_active': false,
        'updated_at': '2026-10-17T08:00:00Z',
      },
      {
        'key': 'bug_report_screenshot',
        'label': 'Lampiran Laporan Bug',
        'description': 'Screenshot lapor bug.',
        'role_access': 'user',
        'allowed_extensions': ['jpg', 'jpeg', 'png', 'webp'],
        'max_bytes': 5 * 1024 * 1024,
        'is_active': true,
        'updated_at': '2026-10-17T08:00:00Z',
      },
    ],
    'summary': {'total': 3, 'admin': 2, 'user': 2, 'active_rules': 2},
    'constraints': {
      'supported_extensions': ['jpg', 'jpeg', 'png', 'webp'],
      'global_max_bytes': 10 * 1024 * 1024,
      'global_min_bytes': 10 * 1024,
    },
  };
}

class _FakeDio extends DioClient {
  final List<Map<String, dynamic>> patchCalls = [];

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (endpoint == '/admin/upload-settings') return _listJson();
    return {'data': []};
  }

  @override
  Future<dynamic> patch({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
    CancelToken? cancelToken,
  }) async {
    patchCalls.add({'endpoint': endpoint, 'body': body});
    return {'message': 'ok', 'data': {}};
  }
}

void main() {
  late MockHomeAdminBloc homeBloc;
  late MockAuthBloc authBloc;
  late _FakeDio fakeDio;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    registerProfileUseCaseStubs();
    registerSecurityUseCaseStubs();
    fakeDio = _FakeDio();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    sl.registerSingleton<DioClient>(fakeDio);
    if (!sl.isRegistered<AdminNotificationDismissController>()) {
      sl.registerLazySingleton(() => AdminNotificationDismissController());
    }
    homeBloc = MockHomeAdminBloc();
    whenListen(homeBloc, const Stream<HomeAdminState>.empty(),
        initialState: HomeAdminState.initial());
    authBloc = MockAuthBloc();
    whenListen(authBloc, const Stream<AuthState>.empty(),
        initialState: AuthState.initial());
  });

  tearDown(() {
    unregisterThemeCubit();
    unregisterNotificationPrefsCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterProfileUseCaseStubs();
    unregisterSecurityUseCaseStubs();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    if (sl.isRegistered<AdminNotificationDismissController>()) {
      sl.unregister<AdminNotificationDismissController>();
    }
    homeBloc.close();
    authBloc.close();
  });

  // fl_chart (dipakai tab Dashboard, yang TETAP di-build oleh IndexedStack
  // shell walau tidak aktif) punya animasi implisit yang tidak pernah
  // benar-benar "settle" di widget test - pumpAndSettle() pada shell ini
  // selalu time out menunggunya. Pump dengan durasi tetap sebagai gantinya.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> pumpSettingsAndOpen(
    WidgetTester tester,
    Size size, {
    Locale locale = const Locale('id'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MultiBlocProvider(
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
          child: const HomeAdminScreen(initialIndex: 6),
        ),
      ),
    );
    await tester.pump();

    final menuTile =
        find.byKey(const ValueKey('admin-upload-settings-menu-tile'));
    // Kartu "Data Aplikasi" sekarang punya 3 baris (Hapus Cache, Rekap
    // Laporan Bug & Fitur, Pengaturan Upload File) - pada beberapa ukuran
    // layar uji baris terakhir ini berada di luar area yang langsung
    // terlihat tanpa scroll.
    await tester.ensureVisible(menuTile);
    await tester.tap(menuTile);
    await settle(tester);
  }

  testWidgets('tap menu Pengaturan membuka daftar endpoint dengan KPI',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    expect(find.text('Total Endpoint'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Foto Profil'), findsOneWidget);
    expect(find.text('Foto Kendaraan (Admin)'), findsOneWidget);
    expect(find.text('Lampiran Laporan Bug'), findsOneWidget);
    expect(find.text('Nonaktif'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP sempit', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(390, 2600));

    expect(find.text('Pengaturan Upload File'), findsWidgets);
    expectNoOverflow(tester);
  });

  testWidgets('tab Admin hanya menampilkan endpoint sisi admin', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.byKey(const ValueKey('upload-settings-tab-1')));
    await tester.pump();

    expect(find.text('Foto Profil'), findsOneWidget);
    expect(find.text('Foto Kendaraan (Admin)'), findsOneWidget);
    expect(find.text('Lampiran Laporan Bug'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('tab Aturan Umum menampilkan batas global, bukan tabel',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.byKey(const ValueKey('upload-settings-tab-3')));
    await tester.pump();

    expect(find.text('Aturan Umum Upload'), findsOneWidget);
    expect(find.textContaining('10 MB'), findsWidgets);
    expect(find.text('Foto Profil'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets(
      'edit endpoint: ubah tipe file & ukuran mengirim PATCH yang benar',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.text('Foto Profil'));
    await settle(tester);

    // Hapus PNG dari pilihan, tambah WEBP.
    await tester.tap(find.widgetWithText(FilterChip, 'PNG'));
    await tester.tap(find.widgetWithText(FilterChip, 'WEBP'));
    await tester.pump();

    final sizeField = find.widgetWithText(TextField, '1.00');
    await tester.enterText(sizeField, '3');
    await tester.tap(find.text('Simpan'));
    await settle(tester);

    expect(fakeDio.patchCalls, hasLength(1));
    expect(fakeDio.patchCalls.first['endpoint'], '/admin/upload-settings/profile_photo');
    final body = fakeDio.patchCalls.first['body'] as Map;
    expect((body['allowed_extensions'] as List)..sort(), ['jpeg', 'jpg', 'webp']);
    expect(body['max_bytes'], 3 * 1024 * 1024);
    expect(body['is_active'], true);
  });

  testWidgets('menonaktifkan endpoint mengirim is_active=false', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.text('Lampiran Laporan Bug'));
    await settle(tester);

    await tester.tap(find.byType(SwitchListTile));
    await tester.tap(find.text('Simpan'));
    await settle(tester);

    expect(fakeDio.patchCalls, hasLength(1));
    expect(fakeDio.patchCalls.first['body']['is_active'], false);
  });

  testWidgets('mengikuti bahasa Inggris', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000), locale: const Locale('en'));

    expect(find.text('File Upload Settings'), findsWidgets);
    expect(find.text('Total Endpoints'), findsOneWidget);
    expect(find.text('All Endpoints'), findsOneWidget);
    expect(find.text('Inactive'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
