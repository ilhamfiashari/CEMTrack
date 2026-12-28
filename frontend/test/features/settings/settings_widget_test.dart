import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/core/theme/app_palette.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_cubit.dart';
import 'package:smart_emission_tracker/features/settings/presentation/settings_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

class _StubMfaDioClient extends DioClient {
  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async =>
      {
        'method': 'off',
        'passkey_count': 0,
        'has_password': true,
        'email_hint': 'il**@example.com',
      };
}

void main() {
  late MockAuthBloc authBloc;
  late TestNotificationPrefsCubit notifCubit;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    notifCubit = registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
    sl.registerFactory<BugReportCubit>(() => BugReportCubit());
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
    unregisterNotificationPrefsCubit();
    unregisterHeaderWidgetUseCaseStubs();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
  });

  Future<void> pumpSettings(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ThemeCubit>.value(
          value: sl<ThemeCubit>(),
          child: BlocProvider<LocaleCubit>.value(
            value: sl<LocaleCubit>(),
            child: BlocProvider<AuthBloc>.value(
              value: authBloc,
              child: Scaffold(
                body: SettingsWidget(
                  onBack: () {},
                  onHistoryTap: () {},
                  onProfileTap: () {},
                  onVehiclesTap: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('mobile menampilkan seluruh section tanpa overflow',
      (tester) async {
    await pumpSettings(tester, const Size(390, 6000));

    expect(find.text('Pengaturan'), findsWidgets);
    expect(find.text('Akun & Keamanan'), findsOneWidget);
    expect(find.text('Preferensi Aplikasi'), findsOneWidget);
    expect(find.text('Riwayat & Data'), findsOneWidget);
    expect(find.text('Bantuan & Informasi'), findsOneWidget);
    expect(find.text('Zona Berbahaya'), findsOneWidget);
    expect(find.text('Ubah Password'), findsOneWidget);
    expect(find.text('Ekspor Data Perjalanan'), findsOneWidget);
    expect(find.text('Keluar Akun'), findsOneWidget);
    expect(find.text('Hapus Akun'), findsOneWidget);
    // Tombol back cuma tampil di layar sempit (rail desktop tidak butuh).
    expect(find.byIcon(AppIcons.arrowLeft), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('desktop menampilkan dua kolom tanpa overflow', (tester) async {
    await pumpSettings(tester, const Size(1440, 1400));

    expect(find.text('Akun & Keamanan'), findsOneWidget);
    expect(find.text('Preferensi Aplikasi'), findsOneWidget);
    // Rail desktop menggantikan tombol back manual.
    expect(find.byIcon(AppIcons.arrowLeft), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets(
      'desktop memakai warna kartu AppPalette yang sama dengan '
      'Riwayat/Kendaraan Saya, bukan skema warna mobile', (tester) async {
    await pumpSettings(tester, const Size(1440, 1400));

    // Kartu section (Akun & Keamanan) harus pakai AppPalette.
    // cardBackground - warna kartu terang standar (bukan Colors.white
    // polos lewat Card Material seperti versi mobile) yang dipakai semua
    // dashboard desktop lain.
    final accountCardContainer = tester.widget<Container>(
      find
          .ancestor(
            of: find.text('Ubah Password'),
            matching: find.byType(Container),
          )
          .last,
    );
    final decoration = accountCardContainer.decoration as BoxDecoration;
    expect(decoration.color, AppPalette.current.surface);
    expectNoOverflow(tester);
  });

  testWidgets('toggle Notifikasi Perjalanan mematikan notifikasi',
      (tester) async {
    await pumpSettings(tester, const Size(390, 6000));

    Switch toggle() => tester.widget<Switch>(find.byType(Switch).first);
    expect(toggle().value, isTrue);

    await tester.tap(find.byType(Switch).first);
    await tester.pump();

    expect(notifCubit.state, isFalse);
    expect(toggle().value, isFalse);
    expectNoOverflow(tester);
  });

  testWidgets('tap Autentikasi Dua Faktor membuka pilihan MFA', (tester) async {
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    sl.registerSingleton<DioClient>(_StubMfaDioClient());
    addTearDown(() {
      if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    });
    await pumpSettings(tester, const Size(390, 6000));

    await tester.tap(find.text('Autentikasi Dua Faktor'));
    await tester.pumpAndSettle();

    expect(find.text('OTP via Email'), findsOneWidget);
    expect(find.text('Passkey'), findsOneWidget);
  });

  testWidgets('tap Lapor Bug & Saran Fitur membuka dialog laporan',
      (tester) async {
    await pumpSettings(tester, const Size(390, 6000));

    expect(find.text('Lapor Bug & Saran Fitur'), findsOneWidget);

    await tester.tap(find.text('Lapor Bug & Saran Fitur'));
    await tester.pumpAndSettle();

    expect(find.text('Kirim Laporan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tap Keluar Akun memicu AuthEvent.logout', (tester) async {
    await pumpSettings(tester, const Size(390, 6000));

    await tester.tap(find.text('Keluar Akun'));
    await tester.pump();

    verify(() => authBloc.add(const AuthEvent.logout())).called(1);
  });
}
