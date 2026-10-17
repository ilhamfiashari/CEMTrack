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

/// Merender lewat shell admin sungguhan (HomeAdminScreen), bukan dibungkus
/// ulang manual - sama persis alasannya dengan security_access_screen_test:
/// AdminPageHeader/AdminHeaderTrailing (period dropdown, lonceng notifikasi,
/// chip profil) punya banyak dependency Provider/GetIt yang gampang kelewat
/// kalau dibangun sendiri.
class MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

Map<String, dynamic> _statsJson({
  int total = 3,
  int bug = 2,
  int feature = 1,
  int completed = 1,
}) {
  return {
    'data': {
      'total': {'count': total, 'change_pct': 12.0},
      'bug': {'count': bug, 'change_pct': 8.0},
      'feature': {'count': feature, 'change_pct': 20.0},
      'completed_this_week': {'count': completed, 'change_pct': 50.0},
      'type_breakdown': [
        {'type': 'bug', 'count': bug, 'pct': 58.0},
        {'type': 'feature', 'count': feature, 'pct': 42.0},
      ],
      'status_breakdown': [
        {'status': 'new', 'count': 1, 'pct': 33.0},
        {'status': 'in_review', 'count': 0, 'pct': 0.0},
        {'status': 'in_progress', 'count': 1, 'pct': 33.0},
        {'status': 'done', 'count': 1, 'pct': 33.0},
        {'status': 'backlog', 'count': 0, 'pct': 0.0},
      ],
      'recent': [
        {
          'id': 1,
          'title': 'Tombol simpan tidak berfungsi',
          'type': 'bug',
          'reporter_name': 'Andi Saputra',
          'created_at': '2026-10-17T08:00:00Z',
        },
      ],
    },
  };
}

Map<String, dynamic> _listJson(List<Map<String, dynamic>> items) {
  return {
    'data': items,
    'pagination': {
      'current_page': 1,
      'per_page': 10,
      'total': items.length,
      'last_page': 1,
    },
  };
}

Map<String, dynamic> _reportJson({
  int id = 1,
  String type = 'bug',
  String title = 'Tombol simpan tidak berfungsi',
  String status = 'new',
  String priority = 'high',
  String reporter = 'Andi Saputra',
}) {
  return {
    'id': id,
    'type': type,
    'category': 'display',
    'page': 'home',
    'title': title,
    'description': 'Deskripsi laporan.',
    'screenshot': null,
    'allow_contact': true,
    'status': status,
    'priority': priority,
    'reporter': {'id': 9, 'name': reporter, 'email': 'andi@example.com'},
    'created_at': '2026-10-17T08:00:00Z',
    'updated_at': '2026-10-17T08:00:00Z',
  };
}

/// Fallback aman untuk endpoint tab admin lain (Dashboard/Users/Vehicles/
/// Report) yang ikut ter-build oleh IndexedStack shell - sama seperti
/// security_access_screen_test, DioClient asli (bukan di-mock di sini)
/// biasanya cukup aman karena repository-nya menangkap error jadi state
/// error/empty, tapi di tes ini kita ganti dengan fake supaya tidak ada
/// percobaan network sungguhan maupun exception tak tertangkap.
class _FakeDio extends DioClient {
  final List<Map<String, dynamic>> patchCalls = [];

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (endpoint == '/admin/bug-reports/stats') {
      return _statsJson();
    }
    if (endpoint == '/admin/bug-reports') {
      final type = queryParameters?['type'];
      if (type == 'feature') {
        return _listJson(
            [_reportJson(id: 2, type: 'feature', title: 'Usulan filter emisi')]);
      }
      if (type == 'bug') {
        return _listJson([_reportJson(id: 1)]);
      }
      return _listJson([
        _reportJson(id: 1),
        _reportJson(id: 2, type: 'feature', title: 'Usulan filter emisi'),
      ]);
    }
    // Endpoint tab lain (Dashboard dkk) - balas kosong/aman, bukan throw,
    // supaya repository-nya jatuh ke state kosong alih-alih error berisik.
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
    return {
      'message': 'ok',
      'data': _reportJson(status: body['status'] as String? ?? 'new'),
    };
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
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    if (sl.isRegistered<AdminNotificationDismissController>()) {
      sl.unregister<AdminNotificationDismissController>();
    }
    homeBloc.close();
    authBloc.close();
  });

  // fl_chart's PieChart (dipakai _DonutSidebarCard, tampil di SEMUA tab
  // layar ini) punya animasi implisit yang tidak pernah benar-benar
  // "settle" di widget test - pumpAndSettle() pada layar ini selalu time
  // out menunggunya. Pump dengan durasi tetap sebagai gantinya.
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
          // index 6 = tab Pengaturan (lihat home_admin_screen.dart _widgets).
          child: const HomeAdminScreen(initialIndex: 6),
        ),
      ),
    );
    await tester.pump();

    await tester
        .tap(find.byKey(const ValueKey('admin-bug-reports-menu-tile')));
    await settle(tester);
  }

  testWidgets('tap menu Pengaturan membuka layar dengan KPI, tab, dan tabel',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    // "Total Laporan" muncul di kartu KPI DAN label tengah donut sidebar -
    // keduanya memang sengaja memakai teks yang sama.
    expect(find.text('Total Laporan'), findsWidgets);
    expect(find.text('Semua Laporan'), findsOneWidget);
    // Begitu juga judul laporan - tampil di tabel utama DAN kartu "Laporan
    // Terbaru" di sidebar.
    expect(find.text('Tombol simpan tidak berfungsi'), findsWidgets);
    expect(find.text('Usulan filter emisi'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP sempit', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(390, 6000));

    expect(find.text('Rekap Laporan Bug & Fitur'), findsWidgets);
    expectNoOverflow(tester);
  });

  testWidgets('tab Bug hanya menampilkan laporan bertipe bug', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.byKey(const ValueKey('admin-bug-reports-tab-1')));
    await settle(tester);

    // Tabel (1x) + kartu "Laporan Terbaru" di sidebar (1x) - "Usulan filter
    // emisi" (tipe feature) sama sekali tidak muncul karena difilter tab ini.
    expect(find.text('Tombol simpan tidak berfungsi'), findsNWidgets(2));
    expect(find.text('Usulan filter emisi'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('tab Statistik menampilkan ringkasan tanpa tabel laporan',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.byKey(const ValueKey('admin-bug-reports-tab-3')));
    await settle(tester);

    expect(find.text('Ringkasan Statistik'), findsWidgets);
    // Tidak ada tabel laporan di tab ini - header kolom "Judul" tidak
    // dirender sama sekali (judulnya sendiri tetap tampil di kartu
    // "Laporan Terbaru" sidebar, yang persisten lintas tab).
    expect(find.text('Judul'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets(
      'tap judul laporan membuka dialog detail dan menyimpan perubahan status',
      (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000));

    await tester.tap(find.text('Tombol simpan tidak berfungsi').first);
    await settle(tester);

    expect(find.text('Simpan'), findsOneWidget);
    expect(find.text('Catatan untuk Pelapor'), findsOneWidget);

    await tester.enterText(
        find.widgetWithText(TextField, 'Tulis catatan singkat untuk pelapor (opsional)...'),
        'Sedang ditinjau oleh tim pengembang.');
    await tester.tap(find.text('Simpan'));
    await settle(tester);

    expect(fakeDio.patchCalls, hasLength(1));
    expect(fakeDio.patchCalls.first['endpoint'], '/admin/bug-reports/1');
    expect(fakeDio.patchCalls.first['body']['admin_note'],
        'Sedang ditinjau oleh tim pengembang.');
  });

  testWidgets('mengikuti bahasa Inggris', (tester) async {
    await pumpSettingsAndOpen(tester, const Size(1600, 1000),
        locale: const Locale('en'));

    expect(find.text('Bug & Feature Report Recap'), findsWidgets);
    expect(find.text('All Reports'), findsOneWidget);
    expect(find.text('Total Reports'), findsWidgets);
    expectNoOverflow(tester);
  });
}
