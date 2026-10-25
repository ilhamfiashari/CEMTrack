import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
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
import 'package:smart_emission_tracker/features/admin/maintenance/presentation/admin_maintenance_screen.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

class _MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

Map<String, dynamic> _data({
  bool enabled = false,
  bool active = false,
  DateTime? startsAt,
  DateTime? endsAt,
  String? message,
}) =>
    {
      'is_enabled': enabled,
      'active': active,
      'starts_at': startsAt?.toUtc().toIso8601String(),
      'ends_at': endsAt?.toUtc().toIso8601String(),
      'message': message,
      'server_time': DateTime.now().toUtc().toIso8601String(),
      'updated_by': enabled ? 'Superadmin Test' : null,
      'constraints': {'message_max_length': 300, 'max_duration_days': 14},
    };

class _FakeDio extends DioClient {
  _FakeDio(this.current);

  Map<String, dynamic> current;
  bool failLoad = false;
  final List<Map<String, dynamic>> putBodies = [];
  final List<String> postEndpoints = [];

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (failLoad) throw Exception('offline');
    return {'data': current};
  }

  @override
  Future<dynamic> put({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    putBodies.add(body);
    current = _data(
      enabled: true,
      active: body['starts_at'] == null,
      startsAt: body['starts_at'] == null
          ? null
          : DateTime.parse(body['starts_at'] as String),
      endsAt: DateTime.parse(body['ends_at'] as String),
      message: (body['message'] as String).isEmpty
          ? null
          : body['message'] as String,
    );
    return {'message': 'ok', 'data': current};
  }

  @override
  Future<dynamic> post({
    required String endpoint,
    required Map<String, dynamic> body,
    Function? onError,
  }) async {
    postEndpoints.add(endpoint);
    current = _data();
    return {'message': 'ok', 'data': current};
  }
}

void main() {
  late _FakeDio dio;
  late _MockHomeAdminBloc homeBloc;
  late _MockAuthBloc authBloc;

  // 'userData' wajib terisi: AdminProfileChip di header men-jsonDecode kunci
  // ini tanpa guard (lihat admin_backup_screen_test.dart).
  Future<void> setRole(String role) async {
    FlutterSecureStorage.setMockInitialValues({
      'role': role,
      'token': 't',
      'userData':
          '{"id":1,"user_name":"admin","email":"admin@test.com","name":"Admin Test"}',
    });
    final session = AuthSession();
    await session.hydrate();
    if (sl.isRegistered<AuthSession>()) sl.unregister<AuthSession>();
    sl.registerSingleton<AuthSession>(session);
  }

  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() async {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    registerProfileUseCaseStubs();
    registerSecurityUseCaseStubs();
    dio = _FakeDio(_data());
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    sl.registerSingleton<DioClient>(dio);
    if (!sl.isRegistered<AdminNotificationDismissController>()) {
      sl.registerLazySingleton(() => AdminNotificationDismissController());
    }
    await setRole('superadmin');
    homeBloc = _MockHomeAdminBloc();
    whenListen(homeBloc, const Stream<HomeAdminState>.empty(),
        initialState: HomeAdminState.initial());
    authBloc = _MockAuthBloc();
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

  Widget app(Widget child) => MaterialApp(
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
          child: child,
        ),
      );

  void setSize(WidgetTester tester, Size size) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> pump(WidgetTester tester) async {
    setSize(tester, const Size(1280, 1800));
    await tester
        .pumpWidget(app(const Scaffold(body: AdminMaintenanceScreen())));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('keadaan nonaktif: status normal dan tombol Aktifkan',
      (tester) async {
    await pump(tester);

    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.text('Aplikasi berjalan normal untuk semua pengguna.'),
        findsOneWidget);
    expect(find.text('Aktifkan Maintenance'), findsOneWidget);
    expect(find.byKey(const ValueKey('maintenance-end-now')), findsNothing);

    await unmount(tester);
  });

  testWidgets(
      'mengaktifkan butuh konfirmasi lalu mengirim waktu selesai (UTC) dan pesan',
      (tester) async {
    await pump(tester);
    final before = DateTime.now();

    await tester.enterText(
        find.byKey(const ValueKey('maintenance-message-field')),
        '  Peningkatan kapasitas server  ');
    final activate = find.byKey(const ValueKey('maintenance-activate'));
    await tester.ensureVisible(activate);
    await tester.tap(activate);
    await tester.pump(const Duration(milliseconds: 300));

    // Belum terkirim sebelum dikonfirmasi.
    expect(find.text('Aktifkan maintenance?'), findsOneWidget);
    expect(dio.putBodies, isEmpty);

    await tester.tap(find.byKey(const ValueKey('maintenance-confirm-action')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(dio.putBodies, hasLength(1));
    final body = dio.putBodies.single;
    expect(body['is_enabled'], isTrue);
    expect(body.containsKey('starts_at'), isFalse, reason: 'mulai sekarang');
    final end = DateTime.parse(body['ends_at'] as String);
    expect((body['ends_at'] as String).endsWith('Z'), isTrue,
        reason: 'dikirim UTC');
    expect(end.difference(before).inMinutes, inInclusiveRange(58, 61));
    expect(body['message'], 'Peningkatan kapasitas server');

    expect(find.text('Sedang berlangsung'), findsOneWidget);
    expect(find.text('Simpan Perubahan'), findsOneWidget);
    expect(find.byKey(const ValueKey('maintenance-end-now')), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('durasi cepat mengisi waktu selesai', (tester) async {
    await pump(tester);
    final before = DateTime.now();

    final chip = find.byKey(const ValueKey('maintenance-duration-120'));
    await tester.ensureVisible(chip);
    await tester.tap(chip);
    await tester.pump();
    final activate = find.byKey(const ValueKey('maintenance-activate'));
    await tester.ensureVisible(activate);
    await tester.tap(activate);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('maintenance-confirm-action')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final end = DateTime.parse(dio.putBodies.single['ends_at'] as String);
    expect(end.difference(before).inMinutes, inInclusiveRange(118, 121));

    await unmount(tester);
  });

  testWidgets('batal di dialog konfirmasi tidak mengirim apa pun',
      (tester) async {
    await pump(tester);

    final activate = find.byKey(const ValueKey('maintenance-activate'));
    await tester.ensureVisible(activate);
    await tester.tap(activate);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Batal'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(dio.putBodies, isEmpty);
    expect(find.text('Nonaktif'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets(
      'saat aktif: tampil status berlangsung dan Akhiri Sekarang mematikannya',
      (tester) async {
    dio.current = _data(
      enabled: true,
      active: true,
      startsAt: DateTime.now().subtract(const Duration(minutes: 20)),
      endsAt: DateTime.now().add(const Duration(minutes: 40)),
      message: 'Upgrade DB',
    );
    await pump(tester);

    expect(find.text('Sedang berlangsung'), findsOneWidget);
    expect(find.text('Terakhir diubah oleh Superadmin Test'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Upgrade DB'), findsOneWidget);

    final end = find.byKey(const ValueKey('maintenance-end-now'));
    await tester.ensureVisible(end);
    await tester.tap(end);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Akhiri maintenance sekarang?'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('maintenance-confirm-action')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(dio.postEndpoints, ['/admin/maintenance/end']);
    expect(find.text('Nonaktif'), findsOneWidget);
    expect(find.byKey(const ValueKey('maintenance-end-now')), findsNothing);

    await unmount(tester);
  });

  testWidgets('terjadwal: status menyebut waktu mulai', (tester) async {
    dio.current = _data(
      enabled: true,
      active: false,
      startsAt: DateTime.now().add(const Duration(hours: 3)),
      endsAt: DateTime.now().add(const Duration(hours: 5)),
    );
    await pump(tester);

    expect(find.text('Terjadwal'), findsOneWidget);
    expect(find.textContaining('Dimulai'), findsOneWidget);

    await unmount(tester);
  });

  testWidgets('admin biasa tidak bisa mengubah (kontrol mati dan ada catatan)',
      (tester) async {
    await setRole('admin');
    await pump(tester);

    expect(find.text('Hanya superadmin yang dapat mengubah pengaturan ini.'),
        findsOneWidget);
    final button = tester.widget<FilledButton>(
        find.byKey(const ValueKey('maintenance-activate')));
    expect(button.onPressed, isNull);
    final field = tester.widget<TextField>(
        find.byKey(const ValueKey('maintenance-message-field')));
    expect(field.enabled, isFalse);

    await unmount(tester);
  });

  testWidgets('gagal memuat menampilkan galat dan bisa dicoba lagi',
      (tester) async {
    dio.failLoad = true;
    await pump(tester);

    expect(find.text('Gagal memuat status maintenance.'), findsOneWidget);

    dio.failLoad = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Nonaktif'), findsOneWidget);

    await unmount(tester);
  });

  group('menu di Pengaturan', () {
    Future<void> openSettings(WidgetTester tester) async {
      setSize(tester, const Size(1600, 1000));
      await tester.pumpWidget(app(const HomeAdminScreen(initialIndex: 6)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }

    testWidgets('superadmin melihat menu dan bisa membuka panel kontrol',
        (tester) async {
      await openSettings(tester);

      final tile = find.byKey(const ValueKey('admin-maintenance-menu-tile'));
      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Aktifkan Maintenance'), findsOneWidget);
    });

    testWidgets('admin biasa tidak melihat menu maintenance', (tester) async {
      await setRole('admin');
      await openSettings(tester);

      expect(find.byKey(const ValueKey('admin-maintenance-menu-tile')),
          findsNothing);
      // Menu data lain tetap ada (kartu Data Aplikasi tidak rusak).
      expect(find.byKey(const ValueKey('admin-upload-settings-menu-tile')),
          findsOneWidget);
    });
  });
}
