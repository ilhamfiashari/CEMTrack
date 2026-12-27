import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/charts/chart_parts.dart';
import 'package:smart_emission_tracker/core/widgets/charts/column_chart.dart';
import 'package:smart_emission_tracker/core/widgets/charts/trend_chart.dart';

import '../../../helpers/widget_test_helper.dart';

const _days = ['Sen', 'Sel', 'Rab', 'Kam'];

Future<void> _pump(WidgetTester tester, Widget chart, {bool still = false}) =>
    tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Scaffold(
            body: Center(child: SizedBox(width: 480, child: chart)),
          ),
        ),
      ),
    );

Future<TestGesture> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  return mouse;
}

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);

  group('ChartScale', () {
    test('ends on a round number at or just above the highest value', () {
      for (final high in [.0004, .37, 1.0, 9.9, 42.0, 100.0, 987.0, 61234.0]) {
        final scale = ChartScale.of(high);
        expect(scale.max, greaterThanOrEqualTo(high), reason: '$high');
        expect(scale.max - scale.step, lessThan(high), reason: '$high');
        expect(scale.lines, inInclusiveRange(2, 5), reason: '$high');
      }
    });

    test('labels carry just the decimals of a step', () {
      expect(ChartScale.of(1).label(1), '0.25');
      expect(ChartScale.of(400).label(2), '200');
      expect(ChartScale.of(.004).label(1), '0.001');
      expect(ChartScale.of(400).label(0), '0');
    });

    test(
      'counts are never cut into fractions; nothing at all still scales',
      () {
        expect(ChartScale.of(2, whole: true).step, 1);
        expect(ChartScale.of(0).max, 1);
        expect(ChartScale.of(double.nan).max, 1);
      },
    );
  });

  test('chartNumber never shows a small amount as zero', () {
    expect(chartNumber(0), '0');
    expect(chartNumber(1234.5), '1235');
    expect(chartNumber(.0123), '0.012');
    expect(chartNumber(.0004), '0.0004');
  });

  test('the line never leaves the range of its points', () {
    final path = monotonePath(const [
      Offset(0, 100),
      Offset(50, 10),
      Offset(100, 10),
      Offset(150, 90),
    ]);
    final bounds = path.getBounds();
    expect(bounds.top, greaterThanOrEqualTo(10 - .01));
    expect(bounds.bottom, lessThanOrEqualTo(100 + .01));
  });

  group('TrendChart', () {
    Widget chart() => TrendChart(
      labels: _days,
      titles: const ['Senin', 'Selasa', 'Rabu', 'Kamis'],
      series: const [
        ChartSeries(
          label: 'CO2',
          values: [10, 30, null, null],
          color: Colors.green,
        ),
      ],
      height: 200,
      format: (v) => '${v.round()} g',
    );

    testWidgets('names the nearest day under the pointer and lets go again', (
      tester,
    ) async {
      await _pump(tester, chart());
      await tester.pumpAndSettle();
      expect(find.byType(ChartTooltip), findsNothing);

      final box = tester.getRect(find.byType(TrendChart));
      final mouse = await _hover(tester, box.centerLeft + const Offset(60, 0));
      expect(find.text('Senin'), findsOneWidget);
      expect(find.text('10 g'), findsOneWidget);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(find.byType(ChartTooltip), findsNothing);
    });

    testWidgets('days to come have no figure of zero', (tester) async {
      await _pump(tester, chart());
      await tester.pumpAndSettle();
      final box = tester.getRect(find.byType(TrendChart));
      await _hover(tester, box.centerRight - const Offset(12, 0));
      expect(find.text('0 g'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('stands finished at once without motion', (tester) async {
      await _pump(tester, chart(), still: true);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });
  });

  group('ColumnChart', () {
    Widget chart() => ColumnChart(
      id: 'c',
      labels: const ['A', 'B'],
      series: const [
        ChartSeries(label: 'Bensin', values: [2, 4], color: Colors.green),
        ChartSeries(label: 'Diesel', values: [1, 3], color: Colors.amber),
      ],
      totals: const ['3 kg', '7 kg'],
      stacked: true,
      height: 200,
      format: (v) => '${v.round()} kg',
    );

    testWidgets('a column tells its parts when hovered', (tester) async {
      await _pump(tester, chart());
      await tester.pumpAndSettle();
      expect(find.text('7 kg'), findsOneWidget);
      await _hover(tester, tester.getCenter(find.byKey(const ValueKey('c-1'))));
      expect(find.byType(ChartTooltip), findsOneWidget);
      expect(find.text('Diesel'), findsOneWidget);
      expect(find.text('3 kg'), findsWidgets);
    });

    testWidgets('screen readers hear the figures of a column', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, chart());
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsLabel(RegExp(r'B.*4 kg.*3 kg', dotAll: true)),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
