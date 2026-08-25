import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/domain/models/admin_dashboard_response_model.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/summary_card_widget.dart';

import '../../helpers/widget_test_helper.dart';

/// Kartu ringkasan di dashboard admin ("Total User", "Total Jarak", dst.)
/// beserta baris tren di bawahnya.
///
/// Baris tren inilah yang teksnya sempat kepotong jadi "+257.9 km diban..."
/// Penyebabnya bukan sekadar elipsis, tapi kombinasi
/// Row(mainAxisSize: min) + Flexible: karena Row diminta sekecil mungkin,
/// tidak ada sisa ruang yang dibagikan ke Flexible sehingga teksnya
/// terhimpit ke lebar hampir nol.
void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  Widget kartu({
    String title = 'Total Jarak',
    String value = '865.2 km',
    SummaryTrend? trend,
  }) =>
      SummaryCardWidget(
        title: title,
        value: value,
        iconData: Icons.route_outlined,
        iconColor: Colors.orange,
        trend: trend,
      );

  group('Tampilan dasar', () {
    testWidgets('menampilkan judul dan nilai', (tester) async {
      await tester.pumpWidget(wrapForTest(kartu(), width: 180, height: 184));

      expect(find.text('Total Jarak'), findsOneWidget);
      expect(find.text('865.2 km'), findsOneWidget);
    });

    testWidgets('tanpa data tren, baris tren tidak dirender', (tester) async {
      await tester.pumpWidget(wrapForTest(kartu(), width: 180, height: 184));

      expect(find.byIcon(Icons.arrow_upward), findsNothing);
      expect(find.byIcon(Icons.arrow_downward), findsNothing);
      expect(find.byIcon(Icons.remove), findsNothing);
    });
  });

  group('Baris tren tidak terpotong', () {
    testWidgets('teks tren panjang tetap muat di kartu sempit', (tester) async {
      // Lebar 180 meniru kartu di grid 2 kolom pada layar HP 360px -
      // kondisi persis saat teksnya dulu terpotong.
      await tester.pumpWidget(wrapForTest(
        kartu(
          trend: const SummaryTrend(
            change: 257.9,
            label: 'dibanding 7 hari lalu',
            isDirectDiff: true,
          ),
        ),
        width: 180,
        height: 196,
      ));

      expectNoOverflow(tester);
    });

    testWidgets('teks tren boleh memakai dua baris, bukan dipotong elipsis',
        (tester) async {
      await tester.pumpWidget(wrapForTest(
        kartu(
          trend: const SummaryTrend(
            change: 257.9,
            label: 'dibanding 7 hari lalu',
            isDirectDiff: true,
          ),
        ),
        width: 180,
        height: 196,
      ));

      final teksTren = tester.widget<Text>(
        find.textContaining('dibanding 7 hari lalu'),
      );

      expect(teksTren.maxLines, 2,
          reason: 'Satu baris tidak cukup untuk label tren yang panjang.');
    });

    testWidgets('judul dua baris seperti "Rata-rata Eco Score" tetap muat',
        (tester) async {
      await tester.pumpWidget(wrapForTest(
        kartu(
          title: 'Rata-rata Eco Score',
          value: '0%',
          trend: const SummaryTrend(change: 0, label: 'dibanding 7 hari lalu'),
        ),
        width: 180,
        height: 196,
      ));

      expectNoOverflow(tester);
    });
  });

  group('Arah dan warna tren', () {
    testWidgets('kenaikan ditandai panah ke atas', (tester) async {
      await tester.pumpWidget(wrapForTest(
        kartu(trend: const SummaryTrend(change: 5, label: 'minggu ini')),
        width: 180,
        height: 196,
      ));

      expect(find.byIcon(Icons.arrow_upward), findsOneWidget);
    });

    testWidgets('penurunan ditandai panah ke bawah', (tester) async {
      await tester.pumpWidget(wrapForTest(
        kartu(trend: const SummaryTrend(change: -6, label: 'minggu ini')),
        width: 180,
        height: 196,
      ));

      expect(find.byIcon(Icons.arrow_downward), findsOneWidget);
    });

    testWidgets('tidak ada perubahan ditandai garis datar', (tester) async {
      await tester.pumpWidget(wrapForTest(
        kartu(trend: const SummaryTrend(change: 0, label: 'minggu ini')),
        width: 180,
        height: 196,
      ));

      expect(find.byIcon(Icons.remove), findsOneWidget);
    });

    testWidgets('untuk emisi, naik berarti buruk sehingga diberi warna merah',
        (tester) async {
      // favorableWhenUp: false dipakai kartu gas - emisi naik itu kabar
      // buruk, jadi warnanya tidak boleh hijau seperti kartu lain.
      await tester.pumpWidget(wrapForTest(
        const SummaryCardWidget(
          title: 'CO₂',
          value: '124.55 kg',
          iconData: Icons.cloud_outlined,
          iconColor: Colors.green,
          favorableWhenUp: false,
          trend: SummaryTrend(change: 66.6, label: 'dibanding 7 hari lalu'),
        ),
        width: 180,
        height: 196,
      ));

      final teksTren = tester.widget<Text>(
        find.textContaining('dibanding 7 hari lalu'),
      );

      expect(teksTren.style?.color, Colors.redAccent);
    });
  });
}
