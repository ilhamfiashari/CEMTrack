import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/fit_title.dart';

Widget _host(double width, String text) => MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: FitTitle(
              text,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );

void main() {
  testWidgets('judul pendek tetap memakai ukuran asli', (tester) async {
    await tester.pumpWidget(_host(300, 'Dashboard'));
    final text = tester.widget<Text>(find.text('Dashboard'));
    expect(text.style!.fontSize, 22);
  });

  testWidgets('kata terpanjang dikecilkan agar tidak patah di tengah kata',
      (tester) async {
    await tester.pumpWidget(_host(90, 'Manajemen Kendaraan'));
    final text = tester.widget<Text>(find.text('Manajemen Kendaraan'));
    expect(text.style!.fontSize, lessThan(22));
    expect(text.style!.fontSize, greaterThanOrEqualTo(14));
    expect(tester.takeException(), isNull);
  });
}
