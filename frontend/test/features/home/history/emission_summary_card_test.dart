import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/widgets/emission_summary_card.dart';

import '../../../helpers/widget_test_helper.dart';

/// Kartu ringkasan "Bensin"/"Diesel" di layar Rekap Emisi.
///
/// Kartu inilah yang teksnya pernah tumpang tindih: angka rata-rata harian
/// ditampilkan apa adanya dari double (mis. "268.3481929...") sehingga
/// meluber sampai menabrak kolom CO2/CH4/N2O di sebelahnya.
void main() {
  setUp(() => registerThemeCubit());
  tearDown(unregisterThemeCubit);

  Widget card({String totalEmission = '268.3'}) => EmissionSummaryCard(
        isDiesel: false,
        title: 'Bensin',
        totalEmission: totalEmission,
        co2: '262.7',
        ch4: '4.8',
        n2o: '0.9',
        iconColor: Colors.green,
        textColor: Colors.green.shade700,
      );

  group('Tampilan normal', () {
    testWidgets('menampilkan judul dan seluruh nilai gas', (tester) async {
      await tester.pumpWidget(wrapForTest(card()));

      expect(find.text('Bensin'), findsOneWidget);
      expect(find.text('Rata-rata Harian'), findsOneWidget);
      expect(find.text('268.3'), findsOneWidget);
      expect(find.text('262.7'), findsOneWidget);
      expect(find.text('4.8'), findsOneWidget);
      expect(find.text('0.9'), findsOneWidget);
    });

    testWidgets('menampilkan ketiga label gas', (tester) async {
      await tester.pumpWidget(wrapForTest(card()));

      expect(find.text('CO₂'), findsOneWidget);
      expect(find.text('CH₄'), findsOneWidget);
      expect(find.text('N₂O'), findsOneWidget);
    });
  });

  group('Ketahanan terhadap angka panjang', () {
    testWidgets('tidak overflow di layar sempit dengan angka presisi penuh',
        (tester) async {
      // Persis bentuk angka yang dulu dikirim ke widget ini sebelum
      // diformat: double mentah dengan belasan digit.
      await tester.pumpWidget(wrapForTest(
        card(totalEmission: '268.34819291831'),
        width: 320,
      ));

      expectNoOverflow(tester);
    });

    testWidgets('tidak overflow di layar sangat sempit', (tester) async {
      await tester.pumpWidget(wrapForTest(
        card(totalEmission: '999999.9999'),
        width: 280,
      ));

      expectNoOverflow(tester);
    });

    testWidgets('angka yang kepanjangan dipotong dengan elipsis, bukan meluber',
        (tester) async {
      await tester.pumpWidget(wrapForTest(
        card(totalEmission: '268.34819291831'),
        width: 300,
      ));

      final teksAngka = tester.widget<Text>(
        find.text('268.34819291831'),
      );

      expect(teksAngka.maxLines, 1);
      expect(teksAngka.overflow, TextOverflow.ellipsis);
    });
  });

  group('Mengikuti tema', () {
    testWidgets('memakai warna teks terang saat mode gelap', (tester) async {
      registerThemeCubit(mode: ThemeMode.dark);
      await tester.pumpWidget(wrapForTest(card()));

      final teksAngka = tester.widget<Text>(find.text('268.3'));
      expect(teksAngka.style?.color, Colors.white);
    });

    testWidgets('memakai warna teks gelap saat mode terang', (tester) async {
      registerThemeCubit(mode: ThemeMode.light);
      await tester.pumpWidget(wrapForTest(card()));

      final teksAngka = tester.widget<Text>(find.text('268.3'));
      expect(teksAngka.style?.color, Colors.black);
    });
  });
}
