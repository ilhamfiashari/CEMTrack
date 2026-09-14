import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';

import '../../helpers/widget_test_helper.dart';

/// [MiniStatCard] dipakai bersama oleh dashboard User maupun Admin -
/// [trendChangeValue]/[trendFormatChange] ditambahkan supaya admin bisa
/// menampilkan tren selisih mentah ("+2 minggu ini", bukan persen) tanpa
/// mengubah perilaku [trendChangePct] yang sudah dipakai sisi User.
void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  testWidgets('menampilkan label, nilai, dan satuan', (tester) async {
    await tester.pumpWidget(wrapForTest(
      const MiniStatCard(
        icon: Icons.route_outlined,
        iconColor: Colors.orange,
        label: 'Total Jarak',
        value: '865.2',
        unit: 'km',
      ),
      width: 240,
    ));

    expect(find.text('Total Jarak'), findsOneWidget);
    expect(find.textContaining('865.2'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('trendChangePct diformat sebagai persen', (tester) async {
    await tester.pumpWidget(wrapForTest(
      const MiniStatCard(
        icon: Icons.eco_outlined,
        iconColor: Colors.green,
        label: 'Total Emisi CO₂e',
        value: '12.3',
        unit: 'kg',
        trendChangePct: -7.5,
        trendGoodWhenUp: false,
      ),
      width: 240,
    ));

    expect(find.textContaining('7.5%'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
      'trendChangeValue+trendFormatChange menggantikan trendChangePct (bukan persen)',
      (tester) async {
    await tester.pumpWidget(wrapForTest(
      MiniStatCard(
        icon: Icons.people_alt_outlined,
        iconColor: Colors.blue,
        label: 'Total User',
        value: '32',
        trendChangeValue: 2,
        trendFormatChange: (c) => '${c > 0 ? '+' : ''}${c.toInt()}',
        trendLabel: 'minggu ini',
      ),
      width: 240,
    ));

    // Selisih mentah "+2", BUKAN "+2.0%" - trendChangeValue menang atas
    // format persen bawaan.
    expect(find.text('+2 '), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.text('minggu ini'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets(
      'kartu tetap muat tanpa overflow di lebar tablet 2 kolom (~270px)',
      (tester) async {
    await tester.pumpWidget(wrapForTest(
      MiniStatCard(
        icon: Icons.route_rounded,
        iconColor: Colors.orange,
        label: 'Total Jarak',
        value: '2847.3',
        unit: 'km',
        trendChangeValue: -7.9,
        trendFormatChange: (c) =>
            '${c > 0 ? '+' : c < 0 ? '-' : ''}${c.abs().toStringAsFixed(1)} km',
        trendLabel: 'dibanding 7 hari lalu',
      ),
      width: 270,
    ));

    expectNoOverflow(tester);
  });
}
