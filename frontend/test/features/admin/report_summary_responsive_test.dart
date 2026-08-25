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

  testWidgets('desktop memakai empat kartu ringkas dengan teks lebih besar',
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

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    final title = tester.widget<Text>(find.text('Prediksi CO₂'));

    expect(delegate.crossAxisCount, 4);
    expect(delegate.mainAxisExtent, 176);
    expect(title.style?.fontSize, 15);
    expectNoOverflow(tester);
  });

  testWidgets('mobile tetap dua kolom dan tidak overflow', (tester) async {
    await tester.pumpWidget(
      wrapForTest(
        ReportSummaryGridWidget(data: AiReportModel.dummy()),
        width: 390,
        height: 320,
      ),
    );

    final grid = tester.widget<GridView>(find.byType(GridView));
    final delegate =
        grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
    final title = tester.widget<Text>(find.text('Prediksi CO₂'));

    expect(delegate.crossAxisCount, 2);
    expect(delegate.mainAxisExtent, 148);
    expect(title.style?.fontSize, 12);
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
