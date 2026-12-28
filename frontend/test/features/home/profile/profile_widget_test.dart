import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  late MockAuthBloc authBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerNotificationPrefsCubit();
    registerProfileUseCaseStubs();
    registerHeaderWidgetUseCaseStubs();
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
    unregisterProfileUseCaseStubs();
    unregisterHeaderWidgetUseCaseStubs();
  });

  Future<void> pumpProfile(WidgetTester tester, Size size) async {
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
              child: BlocProvider<ProfileBloc>(
                create: (_) => ProfileBloc(
                  updateProfileUsecase: sl(),
                  getAboutUsecase: sl(),
                ),
                child: Scaffold(
                  body: ProfileWidget(
                    onHistoryTap: () {},
                    onSettingsTap: () {},
                    onVehiclesTap: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('mobile menampilkan Informasi Pribadi tanpa overflow',
      (tester) async {
    await pumpProfile(tester, const Size(390, 1400));

    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Nomor Telepon'), findsOneWidget);
    expect(find.text('Tanggal Lahir'), findsOneWidget);
    expect(find.text('Jenis Kelamin'), findsOneWidget);
    expect(find.text('Alamat'), findsOneWidget);
    // Belum ada data tersimpan (secure storage kosong di test) - field
    // harus jatuh ke placeholder, bukan crash/kosong-tanpa-teks.
    expect(find.text('Belum diisi'), findsWidgets);
    // Header bersama (AppHeaderBar) - sebelumnya cuma judul polos "Profile"
    // tanpa lonceng/avatar/pencarian, beda sendiri dari menu lain.
    expect(find.text('Profil'), findsOneWidget);
    expect(find.byIcon(AppIcons.bell), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('desktop (>=1024px) mendelegasikan ke DesktopProfileDashboard',
      (tester) async {
    await pumpProfile(tester, const Size(1440, 1400));

    // Keamanan Akun/Preferensi TIDAK ADA lagi di Profil desktop - sudah
    // dipindah ke Pengaturan supaya tidak duplikat (lihat
    // desktop_profile_dashboard.dart).
    expect(find.text('Informasi Pribadi'), findsOneWidget);
    expect(find.text('Aktivitas Akun'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
