import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/statistics/presentation/desktop_statistics_dashboard.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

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
      initialState: const HistoryState(),
    );
  });
  tearDown(() async {
    await historyBloc.close();
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterNotificationPrefsCubit();
  });

  Future<void> pumpDashboard(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<LocaleCubit>.value(
        value: sl<LocaleCubit>(),
        child: Scaffold(
          body: BlocProvider<HistoryBloc>.value(
            value: historyBloc,
            // TravelStatsSection (dipakai di dalam dashboard ini) butuh
            // HistoryBloc dari ancestor - sama seperti dipasang HistoryWidget/
            // home_screen.dart di app sungguhan.
            child: DesktopStatisticsDashboard(
              recap: null,
              onProfileTap: () {},
              onHistoryTap: () {},
              onVehiclesTap: () {},
            ),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('gagal memuat grafik menampilkan pesan dan tombol coba lagi', (
    tester,
  ) async {
    whenListen(
      historyBloc,
      const Stream<HistoryState>.empty(),
      initialState: const HistoryState(errorMessage: 'offline'),
    );
    await pumpDashboard(tester, const Size(1440, 900));
    expect(find.text('Data gagal dimuat.'), findsWidgets);
    expect(find.text('Tidak ada data'), findsNothing);
  });

  testWidgets('lebar desktop (1440px) tanpa overflow', (tester) async {
    await pumpDashboard(tester, const Size(1440, 900));
    expect(find.text('Statistik'), findsOneWidget);
    expect(find.text('Total Perjalanan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
      // Widget ini dipakai TANPA cabang mobile terpisah - lebar sempit
      // harus tetap aman meski sekarang font-nya lebih besar dari
      // sebelumnya.
      'lebar mobile (390px) tanpa overflow', (tester) async {
    await pumpDashboard(tester, const Size(390, 1800));
    expect(find.text('Statistik'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
