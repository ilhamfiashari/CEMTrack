import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/charts/column_chart.dart';
import 'package:smart_emission_tracker/core/widgets/charts/small_charts.dart';
import 'package:smart_emission_tracker/core/widgets/metric_tile.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/dashboard_dummy.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/emission_chart_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/gas_breakdown_widget.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/summary_widget.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

final _data = DashboardDummyData.getDummyData().copyWith(
  totalEmissionsKg: const {
    'co2': TotalEmissionsKg(total: 100, diesel: 25, bensin: 75),
    'ch4': TotalEmissionsKg(total: 4, diesel: 2, bensin: 2),
    'n2o': TotalEmissionsKg(total: 2, diesel: 1, bensin: 1),
  },
  summarySeries: const {
    'avg_co2_kg': [1.9, null, 1.7, 1.8],
    'total_user': [1, 0, 2],
    'total_vehicle': [0, 1, 0],
    'total_trips': [31, 44, 38],
    'total_distance_km': [214.2, 330.1, 280.4],
  },
);

Future<void> _pump(WidgetTester tester, Widget child, Size size) async {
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
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);

  testWidgets('sampul memakai satu lebar dengan atau tanpa data', (
    tester,
  ) async {
    for (final size in const [Size(1200, 900), Size(390, 844)]) {
      for (final data in <AdminDashboardResponse?>[_data, null]) {
        await _pump(tester, AdminHero(data: data), size);
        expect(
          tester
              .getSize(
                find
                    .descendant(
                      of: find.byType(AdminHero),
                      matching: find.byType(ClipRRect),
                    )
                    .first,
              )
              .width,
          size.width,
        );
        expectNoOverflow(tester);
      }
    }
  });

  testWidgets('empat angka, sama tinggi dalam satu baris', (tester) async {
    for (final width in [1200.0, 700.0, 340.0]) {
      await _pump(tester, SummarySection(data: _data), Size(width, 900));
      final tiles = find.byType(MetricTile);
      expect(tiles, findsNWidgets(4));
      expect(
        tester.getSize(tiles.at(0)).height,
        tester.getSize(tiles.at(1)).height,
      );
      expect(find.byType(Sparkline), findsNWidgets(4));
      expectNoOverflow(tester);
    }
  });

  testWidgets('cincin mengikuti gas yang dipilih', (tester) async {
    await _pump(tester, GasBreakdownSection(data: _data), const Size(600, 900));
    RingChart ring() => tester.widget<RingChart>(find.byType(RingChart));
    expect(ring().parts.map((part) => part.value), [75, 25]);
    expect(find.text('75%'), findsOneWidget);

    await tester.tap(find.text('CH₄'));
    await tester.pump(const Duration(seconds: 1));
    expect(ring().parts.map((part) => part.value), [2, 2]);
    expect(find.text('50%'), findsNWidgets(2));
  });

  testWidgets('bensin dan diesel ditumpuk dalam satu kolom', (tester) async {
    await _pump(
      tester,
      EmissionsChartSection(data: _data.emissionsChart),
      const Size(700, 900),
    );
    final chart = tester.widget<ColumnChart>(find.byType(ColumnChart));
    expect(chart.stacked, isTrue);
    expect(chart.series, hasLength(2));
    expectNoOverflow(tester);
  });
}
