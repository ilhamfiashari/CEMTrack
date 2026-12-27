import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../helpers/widget_test_helper.dart';

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);

  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Size size = const Size(390, 844),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme(isDark: false),
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)),
      ),
    );
  }

  test('massa ditulis dalam satuan yang enak dibaca', () {
    expect(formatMass(1466.5), '1.47 kg');
    expect(formatMass(886.7), '886.70 g');
    expect(formatMass(0), '0.00 g');
    expect(formatMass(.0042), '0.0042 g', reason: 'bukan dibulatkan jadi nol');
  });

  testWidgets('menu bawah menulis nama setiap tujuan dan bisa dipilih', (
    tester,
  ) async {
    int? chosen;
    await pump(
      tester,
      Builder(
        builder: (context) => AppBottomBar(
          destinations: userDestinations(
            AppLocalizations.of(context)!,
            short: true,
          ),
          selectedIndex: 0,
          onSelected: (index) => chosen = index,
        ),
      ),
    );

    for (final label in [
      'Beranda',
      'Ukur Emisi',
      'Riwayat',
      'Statistik',
      'Kendaraan',
      'Profil',
    ]) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Statistik'));
    expect(chosen, 3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pilihan yang tidak muat digulir, teksnya tidak dipotong', (
    tester,
  ) async {
    await pump(
      tester,
      SizedBox(
        width: 200,
        child: AppSegmented<int>(
          options: const {0: 'Empat hari ke depan', 1: 'Empat bulan ke depan'},
          selected: 0,
          onChanged: (_) {},
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    final text = tester.renderObject<RenderParagraph>(
      find.text('Empat bulan ke depan'),
    );
    expect(text.didExceedMaxLines, isFalse);
    expect(
      text.size.width,
      greaterThanOrEqualTo(text.getMaxIntrinsicWidth(double.infinity)),
    );
  });

  testWidgets('tiga angka di HP: yang ketiga mengisi satu baris penuh', (
    tester,
  ) async {
    await pump(
      tester,
      const MiniStatCardGrid(
        cards: [
          MiniStatCard(label: 'A', value: '1'),
          MiniStatCard(label: 'B', value: '2'),
          MiniStatCard(label: 'C', value: '3'),
        ],
      ),
    );

    double width(int i) => tester.getSize(find.byType(MiniStatCard).at(i)).width;
    expect(width(0), closeTo(195, 2));
    expect(width(2), closeTo(390, 4));
  });

  testWidgets('daftar yang gagal dimuat menawarkan coba lagi', (tester) async {
    var retries = 0;
    await pump(
      tester,
      AppListBody(
        isLoading: false,
        hasError: true,
        isEmpty: false,
        onRetry: () => retries++,
        child: const SizedBox.shrink(),
      ),
    );

    expect(find.text('Data gagal dimuat.'), findsOneWidget);
    await tester.tap(find.byType(OutlinedButton));
    expect(retries, 1);
  });
}
