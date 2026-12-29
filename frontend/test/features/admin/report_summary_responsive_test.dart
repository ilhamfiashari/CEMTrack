import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/app_navigation.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/home_admin_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/report/widgets/report_summary_grid_widget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/settings/notification_prefs_cubit.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/header/admin_notification_dismiss_controller.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_bloc.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/widget_test_helper.dart';

class MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  setUp(() {
    registerThemeCubit();
    registerNotificationPrefsCubit();
    registerHeaderWidgetUseCaseStubs();
    registerProfileUseCaseStubs();
    registerSecurityUseCaseStubs();
    if (!sl.isRegistered<AdminNotificationDismissController>()) {
      sl.registerLazySingleton(() => AdminNotificationDismissController());
    }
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
  });

  testWidgets('desktop menampilkan empat kartu ringkas tanpa overflow',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 900);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      wrapForTest(
        ReportSummaryGridWidget(data: AiReportModel.dummy()),
        width: 1400,
        height: 200,
      ),
    );

    expect(find.byType(StatCardGrid), findsOneWidget);
    expect(find.text('Prediksi CO₂'), findsOneWidget);
    expect(find.text('Total Emisi Prediksi'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap menampilkan empat kartu tanpa overflow',
      (tester) async {
    await tester.pumpWidget(
      wrapForTest(
        ReportSummaryGridWidget(data: AiReportModel.dummy()),
        width: 390,
        height: 700,
      ),
    );

    expect(find.byType(StatCardGrid), findsOneWidget);
    expect(find.text('Prediksi CO₂'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('shell admin desktop memakai sidebar dan tanpa bottom navigation',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1600, 1000);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    final homeBloc = MockHomeAdminBloc();
    final authBloc = MockAuthBloc();
    whenListen(
      homeBloc,
      const Stream<HomeAdminState>.empty(),
      initialState: HomeAdminState.initial(),
    );
    whenListen(
      authBloc,
      const Stream<AuthState>.empty(),
      initialState: AuthState.initial(),
    );
    addTearDown(homeBloc.close);
    addTearDown(authBloc.close);

    ensureLocaleCubitRegistered();

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => withStillAtmosphere(child!),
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
          child: const HomeAdminScreen(initialIndex: 3),
        ),
      ),
    );

    expect(find.byType(AppSidebar), findsOneWidget);
    expect(find.byType(AppBottomBar), findsNothing);
    expect(find.text('CEMTrack'), findsOneWidget);
    // Judul halaman sama dengan nama menunya di sidebar.
    expect(find.text('Laporan AI'), findsNWidgets(2));
    expectNoOverflow(tester);
  });
}
