import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/stacked_vehicle_bar_chart.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
  });
  tearDown(() {
    unregisterThemeCubit();
  });

  Future<void> pumpChart(WidgetTester tester, double width) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 500);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: SizedBox(
              width: width,
              child: const StackedVehicleBarChart(
                chartId: 'test',
                vehicleNames: ['Avanza (Solar)', 'Xpander (Bensin)'],
                unit: 'km',
                label: ['Mgg 1', 'Mgg 2', 'Mgg 3', 'Mgg 4'],
                weeksData: [
                  [420.5, 380.2, '800.7'],
                  [512.0, 290.4, '802.4'],
                  [1050.9, 640.1, '1691.0'],
                  [10.0, 5.0, '15.0'],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'font label chart (sumbu Y/label total/label periode) tidak overflow '
    'walau angkanya besar (ribuan)',
    (tester) async {
      await pumpChart(tester, 360);
      expectNoOverflow(tester);
    },
  );

  testWidgets('tetap aman tanpa overflow di kartu lebih lebar (desktop)', (
    tester,
  ) async {
    await pumpChart(tester, 600);
    expectNoOverflow(tester);
  });

  testWidgets('detail tersentuh (tap bar) tetap aman tanpa overflow', (
    tester,
  ) async {
    await pumpChart(tester, 360);

    await tester.tap(find.text('801'));
    await tester.pump();

    expect(find.text('Avanza (Solar)'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
