import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/trip_history_explorer.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    // GetTripListUseCase distub lewat ini (lihat _StubHistoryRepository di
    // widget_test_helper.dart) - selalu mengembalikan TripHistoryPageEntity
    // kosong, cukup buat menguji state "tidak ada hasil" tanpa overflow.
    registerHeaderWidgetUseCaseStubs();
  });

  tearDown(() {
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
  });

  Future<void> pumpExplorer(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: const Scaffold(
            body: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: TripHistoryExplorer(vehicles: []),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  testWidgets(
      'mobile menampilkan search, filter, dan state kosong tanpa overflow',
      (tester) async {
    await pumpExplorer(tester, const Size(390, 844));

    expect(find.text('Semua periode'), findsOneWidget);
    expect(find.text('Semua Kendaraan'), findsOneWidget);
    expect(find.text('Terbaru'), findsOneWidget);
    expect(find.text('Tidak ada perjalanan yang cocok.'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('toggle urutan berganti label Terbaru/Terlama', (tester) async {
    await pumpExplorer(tester, const Size(390, 844));

    await tester.ensureVisible(find.text('Terbaru'));
    await tester.tap(find.text('Terbaru'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Terlama'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar sangat sempit (320px)',
      (tester) async {
    await pumpExplorer(tester, const Size(320, 700));

    expect(find.text('Tidak ada perjalanan yang cocok.'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
