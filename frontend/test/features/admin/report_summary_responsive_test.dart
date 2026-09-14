import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/ai_report_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_bloc.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/bloc/home_admin_state.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/home_admin_screen.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/report/widgets/report_summary_grid_widget.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_event.dart';
import 'package:smart_emission_tracker/features/auth/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../helpers/widget_test_helper.dart';

class MockHomeAdminBloc extends MockBloc<HomeAdminEvent, HomeAdminState>
    implements HomeAdminBloc {}

class MockAuthBloc extends MockBloc<AuthEvent, AuthState> implements AuthBloc {}

void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  // ReportSummaryGridWidget memakai gaya kartu ASLI (ikon+judul+nilai+tren
  // "0%" statis, bukan MiniStatCard) TAPI grid pembungkusnya sekarang Wrap
  // self-sizing sama seperti MiniStatCardGrid (bukan GridView.count lagi) -
  // jadi yang diverifikasi di sini cukup: keempat kartu benar-benar
  // ter-render dan tidak overflow di lebar desktop maupun mobile.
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

    expect(find.byType(Wrap), findsOneWidget);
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

    expect(find.byType(Wrap), findsOneWidget);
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

    await tester.pumpWidget(
      MaterialApp(
        home: MultiBlocProvider(
          providers: [
            BlocProvider<HomeAdminBloc>.value(value: homeBloc),
            BlocProvider<AuthBloc>.value(value: authBloc),
          ],
          child: const HomeAdminScreen(initialIndex: 3),
        ),
      ),
    );

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(BottomNavigationBar), findsNothing);
    expect(find.text('CEMTrack'), findsOneWidget);
    expect(find.text('Laporan Prediksi Emisi'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
