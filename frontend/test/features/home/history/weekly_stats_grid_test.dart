import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/weekly_stats_grid.dart';

import '../../../helpers/widget_test_helper.dart';

/// Grid 2x2 statistik mingguan di layar Rekap Emisi (Total Emisi, Total
/// Perjalanan, Total Jarak, Rata-rata Emisi/km).
///
/// Kartu-kartu ini punya tinggi seragam lewat IntrinsicHeight, dan baris
/// "x% dari minggu lalu" di bawahnya pernah terpotong jadi
/// "25.1% dari minggu la...".
void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  StatMetricEntity metric(double value, double changePct) =>
      StatMetricEntity(value: value, changePct: changePct);

  WeeklyStatsEntity stats({double changePct = 25.1}) => WeeklyStatsEntity(
        totalEmission: metric(6282.1, changePct),
        totalEmissionCo2Gram: 3339.3,
        totalEmissionCh4Gram: 87.2,
        totalEmissionN2oGram: 13.1,
        totalTrips: metric(20, 0),
        totalDistance: metric(769, 2.2),
        avgEmissionPerKm: metric(8.2, 22.4),
        avgSpeed: metric(50.5, 7.3),
        efficiencyScore: metric(5, 0),
      );

  group('Tampilan', () {
    testWidgets('menampilkan keempat kartu statistik', (tester) async {
      await tester.pumpWidget(wrapForTest(WeeklyStatsGrid(stats: stats())));

      expect(find.text('Total Emisi'), findsOneWidget);
      expect(find.text('Total Perjalanan'), findsOneWidget);
      expect(find.text('Total Jarak'), findsOneWidget);
      expect(find.text('Rata-rata Emisi/km'), findsOneWidget);
    });

    testWidgets('menampilkan rincian gas di kartu Total Emisi', (tester) async {
      await tester.pumpWidget(wrapForTest(WeeklyStatsGrid(stats: stats())));

      expect(find.textContaining('CO₂ 3339.3g'), findsOneWidget);
    });

    testWidgets('tanpa data, kartu menampilkan tanda strip', (tester) async {
      await tester.pumpWidget(wrapForTest(const WeeklyStatsGrid()));

      expect(find.text('-'), findsNWidgets(4));
    });
  });

  group('Teks tren tidak terpotong', () {
    testWidgets('muat di layar HP 360px', (tester) async {
      await tester.pumpWidget(wrapForTest(
        WeeklyStatsGrid(stats: stats()),
        width: 360,
      ));

      expectNoOverflow(tester);
    });

    testWidgets('muat di layar sempit 320px', (tester) async {
      await tester.pumpWidget(wrapForTest(
        WeeklyStatsGrid(stats: stats()),
        width: 320,
      ));

      expectNoOverflow(tester);
    });

    testWidgets('teks tren dibiarkan wrap, bukan dipotong elipsis',
        (tester) async {
      await tester.pumpWidget(wrapForTest(WeeklyStatsGrid(stats: stats())));

      final teksTren = tester.widget<Text>(
        find.textContaining('dari minggu lalu').first,
      );

      expect(teksTren.overflow, isNot(TextOverflow.ellipsis),
          reason: 'Elipsis membuat "dari minggu lalu" terpotong di tengah.');
    });
  });

  group('Arah tren', () {
    testWidgets('kenaikan emisi ditandai panah ke atas', (tester) async {
      await tester.pumpWidget(wrapForTest(WeeklyStatsGrid(stats: stats(changePct: 25.1))));

      expect(find.byIcon(Icons.arrow_upward_rounded), findsWidgets);
    });

    testWidgets('penurunan emisi ditandai panah ke bawah', (tester) async {
      await tester.pumpWidget(wrapForTest(WeeklyStatsGrid(stats: stats(changePct: -12.0))));

      expect(find.byIcon(Icons.arrow_downward_rounded), findsWidgets);
    });
  });
}
