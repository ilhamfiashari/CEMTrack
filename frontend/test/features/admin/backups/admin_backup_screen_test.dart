import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/auth/auth_session.dart';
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
        'id': 1,
        'filename': 'cemtrack_backup_20261018_1432.zip',
        'size_bytes': 256 * 1024 * 1024,
        'includes': ['database', 'uploads'],
        'type': 'manual',
        'status': 'success',
        'created_by': 'Superadmin',
        'created_at': '2026-10-18T14:32:00Z',
      },
      {
        'id': 2,
        'filename': 'cemtrack_backup_20261017_0800.zip',
        'size_bytes': 10 * 1024 * 1024,
        'includes': ['database'],
        'type': 'auto_before_restore',
        'status': 'failed',
        'failure_reason': 'mysqldump exited 1',
        'created_by': 'Superadmin',
        'created_at': '2026-10-17T08:00:00Z',
      },
    ],
    'meta': {'current_page': 1, 'last_page': 1, 'total': 2},
    'summary': {
      'total': 2,
      'last_backup_at': '2026-10-18T14:32:00Z',
      'last_backup_size_bytes': 256 * 1024 * 1024,
    },
  };
}

class _FakeDio extends DioClient {
  final List<Map<String, dynamic>> postCalls = [];
  final List<String> deleteCalls = [];

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (endpoint == '/admin/backups') return _listJson();
    return {'data': []};
  }

  @override
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
    CancelToken? cancelToken,
  }) async {
    postCalls.add({'endpoint': endpoint, 'body': body});

    if (endpoint.endsWith('/download/token')) {
      return {'download_url': 'https://cemtrack.id/api/backups/1/download?token=abc'};
    }
    if (endpoint.endsWith('/restore/prepare')) {
      return {'confirmation_code': '123456', 'expires_in_seconds': 120};
    }
    if (endpoint.endsWith('/restore')) {
      return {'message': 'ok'};
    }
    if (endpoint == '/admin/backups') {
      return {
        'message': 'ok',
        'data': {
          'id': 3,
          'filename': 'new.zip',
          'size_bytes': 1024,
          'includes': body['includes'],
          'type': 'manual',
          'status': 'success',
          'created_at': '2026-10-18T15:00:00Z',
        },
      };
    }
    return {'message': 'ok'};
  }

  @override
  Future<dynamic> delete({
    required String endpoint,
    Function? onError,
    Map<String, dynamic>? body,
    Map<String, dynamic>? queryParameters,
  }) async {
    deleteCalls.add(endpoint);
    return {'message': 'ok'};
  }
}

void main() {
  late MockHomeAdminBloc homeBloc;
  late MockAuthBloc authBloc;
  late _FakeDio fakeDio;

  // fl_chart (tab Dashboard, tetap di-build oleh IndexedStack shell walau
  // tidak aktif) punya animasi implisit yang tidak pernah "settle" - lihat
  // pola yang sama di admin_upload_settings_screen_test.dart.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  setUp(() async {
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

    // Menu "Backup Data" di Pengaturan admin HANYA tampil untuk superadmin
    // (lihat gating di admin_settings_widget.dart) - AuthSession tidak
    // didaftarkan di injections.dart (hanya di main.dart), jadi perlu
    // di-hydrate manual di sini dari secure storage yang di-mock.
    // 'userData' diisi juga - AdminProfileChip di header memicu
    // AdminProfileBloc.getUserData() yang men-jsonDecode kunci ini tanpa
    // guard; kosong (default FlutterSecureStorage mock) membuatnya melempar
    // FormatException.
    FlutterSecureStorage.setMockInitialValues({
      'role': 'superadmin',
      'token': 'test-token',
      'userData':
          '{"id":1,"user_name":"superadmin","email":"superadmin@test.com","name":"Superadmin Test"}',
    });
    final authSession = AuthSession();
    await authSession.hydrate();
    if (sl.isRegistered<AuthSession>()) sl.unregister<AuthSession>();
    sl.registerSingleton<AuthSession>(authSession);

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
    if (sl.isRegistered<AuthSession>()) sl.unregister<AuthSession>();
    if (sl.isRegistered<AdminNotificationDismissController>()) {
      sl.unregister<AdminNotificationDismissController>();
    }
    homeBloc.close();
    authBloc.close();
  });

  Future<void> pumpSettingsAndOpen(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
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

    final menuTile = find.byKey(const ValueKey('admin-backups-menu-tile'));
    await tester.ensureVisible(menuTile);
    await tester.tap(menuTile);
    await settle(tester);
  }

  testWidgets('menampilkan KPI dan riwayat backup dari server', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    expect(find.text('Total Backup'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('cemtrack_backup_20261018_1432.zip'), findsOneWidget);
    expect(find.text('cemtrack_backup_20261017_0800.zip'), findsOneWidget);
    expect(find.text('Berhasil'), findsOneWidget);
    expect(find.text('Gagal'), findsOneWidget);
  });

  testWidgets('buat backup mengirim POST dengan includes yang dipilih',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    // Default kedua checkbox tercentang (database + uploads).
    await tester.tap(find.byKey(const ValueKey('backup-create-button')));
    await settle(tester);

    final createCall = fakeDio.postCalls
        .firstWhere((c) => c['endpoint'] == '/admin/backups');
    expect((createCall['body']!['includes'] as List)..sort(),
        ['database', 'uploads']);
  });

  testWidgets('hapus backup menampilkan konfirmasi lalu memanggil DELETE',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.ensureVisible(find.byKey(const ValueKey("backup-actions-1")));
    await tester.tap(find.byKey(const ValueKey("backup-actions-1")));
    await settle(tester);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('backup-delete-1')));
    await settle(tester);

    expect(find.text('Hapus backup ini?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('backup-delete-confirm-button')));
    await settle(tester);

    expect(fakeDio.deleteCalls, contains('/admin/backups/1'));
  });

  testWidgets(
      'restore meminta kode konfirmasi dan menolak kode yang salah',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.ensureVisible(find.byKey(const ValueKey("backup-actions-1")));
    await tester.tap(find.byKey(const ValueKey("backup-actions-1")));
    await settle(tester);
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('backup-restore-1')));
    await settle(tester);

    // Dialog konfirmasi muncul dengan kode yang ditampilkan dari server.
    expect(find.byKey(const ValueKey('backup-restore-expected-code')),
        findsOneWidget);
    expect(find.text('123456'), findsOneWidget);

    // Kode salah ditolak - dialog TIDAK tertutup, request restore TIDAK terkirim.
    await tester.enterText(
        find.byKey(const ValueKey('backup-restore-code-input')), '000000');
    await tester.tap(find.byKey(const ValueKey('backup-restore-confirm-button')));
    await tester.pump();

    expect(find.text('Kode konfirmasi tidak cocok.'), findsOneWidget);
    expect(fakeDio.postCalls.any((c) => (c['endpoint'] as String).endsWith('/restore')),
        isFalse);

    // Kode benar diterima - dialog tertutup, request restore terkirim.
    await tester.enterText(
        find.byKey(const ValueKey('backup-restore-code-input')), '123456');
    await tester.tap(find.byKey(const ValueKey('backup-restore-confirm-button')));
    await settle(tester);

    expect(
        fakeDio.postCalls.any((c) =>
            (c['endpoint'] as String) == '/admin/backups/1/restore' &&
            c['body']!['confirmation_code'] == '123456'),
        isTrue);
  });

  testWidgets('tetap aman tanpa overflow di layar sempit', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(390, 2600));
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu Backup Data tersembunyi untuk admin biasa (bukan superadmin)',
      (tester) async {
    FlutterSecureStorage.setMockInitialValues({
      'role': 'admin',
      'token': 'test-token',
      'userData':
          '{"id":2,"user_name":"admin","email":"admin@test.com","name":"Admin Test"}',
    });
    final regularAdmin = AuthSession();
    await regularAdmin.hydrate();
    sl.unregister<AuthSession>();
    sl.registerSingleton<AuthSession>(regularAdmin);

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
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
    await settle(tester);

    expect(find.byKey(const ValueKey('admin-backups-menu-tile')), findsNothing);
  });
}
