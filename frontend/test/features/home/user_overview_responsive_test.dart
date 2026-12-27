import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/scene_hero.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/overview/presentation/user_overview_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

class MockHistoryBloc extends MockBloc<HistoryEvent, HistoryState>
    implements HistoryBloc {}

void main() {
  late MockHistoryBloc historyBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerHeaderWidgetUseCaseStubs();
    registerNotificationPrefsCubit();
    historyBloc = MockHistoryBloc();
    whenListen(
      historyBloc,
      const Stream<HistoryState>.empty(),
      initialState: HistoryState.initial(),
    );
  });

  tearDown(() async {
    await historyBloc.close();
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterNotificationPrefsCubit();
  });

  Future<void> pumpOverview(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => withStillAtmosphere(child!),
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: BlocProvider<HistoryBloc>.value(
              value: historyBloc,
              child: UserOverviewWidget(
                onStartMeasurement: () {},
                onHistoryTap: () {},
                onProfileTap: () {},
                onVehiclesTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('dashboard desktop menampilkan ringkasan dua kolom',
      (tester) async {
    await pumpOverview(tester, const Size(1440, 900));

    expect(find.text('Dashboard Pengguna'), findsOneWidget);
    expect(find.text('Peta Perjalanan Hari Ini'), findsOneWidget);
    expect(find.text('Target Pengurangan Emisi'), findsOneWidget);
    expect(find.text('Perjalanan Terakhir'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('dashboard mobile tetap rapi dan dapat digulir', (tester) async {
    await pumpOverview(tester, const Size(390, 844));

    expect(find.text('Dashboard Pengguna'), findsOneWidget);
    expect(find.text('Mulai Pengukuran'), findsOneWidget);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('gagal memuat tidak ditampilkan sebagai belum ada kendaraan', (
    tester,
  ) async {
    whenListen(
      historyBloc,
      const Stream<HistoryState>.empty(),
      initialState: const HistoryState(errorMessage: 'offline'),
    );
    await pumpOverview(tester, const Size(1440, 900));

    expect(find.text('Data gagal dimuat.'), findsOneWidget);
    expect(find.textContaining('Belum ada kendaraan'), findsNothing);
    // Without a figure the cover still spans the page.
    expect(
      tester.getSize(find.byType(SceneHero)).width,
      greaterThan(1100),
    );
    expect(
      tester
          .getSize(
            find
                .descendant(
                  of: find.byType(SceneHero),
                  matching: find.byType(ClipRRect),
                )
                .first,
          )
          .width,
      greaterThan(1100),
    );

    clearInteractions(historyBloc);
    await tester.tap(find.text('Coba lagi'));
    verify(
      () => historyBloc.add(const HistoryEvent.fetchRecap()),
    ).called(1);
  });
}
