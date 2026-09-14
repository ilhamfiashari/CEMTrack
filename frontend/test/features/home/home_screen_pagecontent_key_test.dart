import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Reproduksi minimal dari bug "GPS hilang saat resize melewati breakpoint
/// desktop" di HomeScreen: begitu lebar layar melewati breakpoint, widget
/// yang membungkus IndexedStack (yang menyimpan semua tab, termasuk
/// Pengukuran Emisi/Beranda dengan state GPS-nya) berubah tipe dari `Row`
/// (shell desktop) ke `IndexedStack` polos (mobile) di slot yang sama -
/// tanpa GlobalKey, Flutter tidak bisa mencocokkan keduanya sehingga seluruh
/// subtree (dan State GPS di dalamnya) dibongkar & dibuat ulang dari nol.
///
/// Test ini mensimulasikan pola yang sama persis (State counter yang naik di
/// initState, dibungkus IndexedStack, lalu ancestor-nya berubah dari Row ke
/// bentuk polos) - TANPA GlobalKey counter harus reset (state hilang,
/// membuktikan bug), DENGAN GlobalKey counter harus tetap (state selamat,
/// membuktikan fix-nya berhasil) - sama seperti perbaikan `_pageContentKey`
/// di HomeScreen.
class _CountingWidget extends StatefulWidget {
  const _CountingWidget();
  @override
  State<_CountingWidget> createState() => _CountingWidgetState();
}

class _CountingWidgetState extends State<_CountingWidget> {
  static int liveInstances = 0;

  @override
  void initState() {
    super.initState();
    liveInstances++;
  }

  @override
  void dispose() {
    liveInstances--;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

class _HarnessWidget extends StatelessWidget {
  final bool isDesktop;
  final GlobalKey? pageContentKey;
  const _HarnessWidget({required this.isDesktop, this.pageContentKey});

  @override
  Widget build(BuildContext context) {
    const indexedStack =
        IndexedStack(index: 0, children: [_CountingWidget(), SizedBox()]);
    final pageContent = pageContentKey != null
        ? KeyedSubtree(key: pageContentKey, child: indexedStack)
        : indexedStack;

    return MaterialApp(
      home: Scaffold(
        // Sama seperti HomeScreen.build(): isDesktop membungkus pageContent
        // dengan Row (widget tipe BERBEDA), bukan sekadar mengubah
        // properti/anak dari widget yang sama.
        body: isDesktop
            ? Row(children: [Expanded(child: pageContent)])
            : pageContent,
      ),
    );
  }
}

void main() {
  setUp(() => _CountingWidgetState.liveInstances = 0);

  testWidgets(
      'TANPA GlobalKey: State hilang (dibuat ulang) saat ancestor berubah '
      'tipe widget (Row <-> polos) melewati breakpoint', (tester) async {
    await tester.pumpWidget(const _HarnessWidget(isDesktop: false));
    final stateBefore = tester.state(find.byType(_CountingWidget));

    // Simulasi resize melewati breakpoint desktop - ancestor pageContent
    // berubah dari IndexedStack polos jadi dibungkus Row.
    await tester.pumpWidget(const _HarnessWidget(isDesktop: true));
    final stateAfter = tester.state(find.byType(_CountingWidget));

    // Reproduksi bug: tanpa GlobalKey, instance State lama dibuang dan
    // instance baru dibuat - persis penyebab GPS "hilang" saat resize.
    expect(identical(stateBefore, stateAfter), isFalse);
  });

  testWidgets(
      'DENGAN GlobalKey (_pageContentKey): State tetap sama (tidak dibuat '
      'ulang) saat ancestor berubah tipe widget melewati breakpoint',
      (tester) async {
    final key = GlobalKey();
    await tester
        .pumpWidget(_HarnessWidget(isDesktop: false, pageContentKey: key));
    expect(_CountingWidgetState.liveInstances, 1);
    final stateBefore = tester.state(find.byType(_CountingWidget));

    await tester
        .pumpWidget(_HarnessWidget(isDesktop: true, pageContentKey: key));

    expect(_CountingWidgetState.liveInstances, 1);
    final stateAfter = tester.state(find.byType(_CountingWidget));
    // Fix-nya terbukti: object State PERSIS sama (bukan cuma tipe sama) -
    // dipindahkan, bukan dibongkar & dibuat ulang. Ini yang menjaga
    // MapController/posisi GPS/stream tracking tetap hidup saat resize.
    expect(identical(stateBefore, stateAfter), isTrue);
  });
}
