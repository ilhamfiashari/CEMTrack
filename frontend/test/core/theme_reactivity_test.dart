import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';

import '../helpers/widget_test_helper.dart';

/// Perilaku pergantian tema terang/gelap.
///
/// Aplikasi ini memilih warna lewat `ThemeCubit.isDarkActive`, sebuah
/// getter STATIS. Getter statis tidak mendaftarkan ketergantungan apa pun
/// ke widget tree, jadi Flutter tidak punya cara tahu bahwa sebuah widget
/// perlu digambar ulang saat tema berubah. Satu-satunya yang membuatnya
/// ikut berubah adalah widget itu di-rebuild oleh sebab lain - biasanya
/// BlocBuilder<ThemeCubit> di atasnya.
///
/// Di situlah bug yang pernah terjadi: layar Rekap Emisi dipasang sebagai
/// widget `const`. Widget const selalu menghasilkan instance yang sama
/// persis di tiap build, dan Flutter melewatkan subtree yang instance-nya
/// identik - jadi sinyal rebuild dari BlocBuilder tidak pernah sampai, dan
/// warnanya tetap tema lama sampai aplikasi dimuat ulang.
///
/// Dua pengujian terakhir mengunci pemahaman itu supaya polanya tidak
/// terulang tanpa sadar.
void main() {
  tearDown(unregisterThemeCubit);

  /// Widget uji yang warnanya diambil dari getter statis, persis seperti
  /// widget-widget asli di aplikasi.
  Widget kotakBerwarna() => Builder(
        builder: (_) => Container(
          key: const Key('kotak'),
          color: ThemeCubit.isDarkActive ? Colors.black : Colors.white,
        ),
      );

  Color warnaKotak(WidgetTester tester) =>
      tester.widget<Container>(find.byKey(const Key('kotak'))).color!;

  group('ThemeCubit.isDarkActive', () {
    testWidgets('melaporkan gelap saat mode dark dipilih', (tester) async {
      registerThemeCubit(mode: ThemeMode.dark);
      expect(ThemeCubit.isDarkActive, isTrue);
    });

    testWidgets('melaporkan terang saat mode light dipilih', (tester) async {
      registerThemeCubit(mode: ThemeMode.light);
      expect(ThemeCubit.isDarkActive, isFalse);
    });
  });

  group('Rebuild saat tema berganti', () {
    testWidgets('widget di dalam BlocBuilder ikut berubah warnanya',
        (tester) async {
      final cubit = registerThemeCubit(mode: ThemeMode.light);

      await tester.pumpWidget(MaterialApp(
        home: BlocBuilder<ThemeCubit, ThemeMode>(
          bloc: cubit,
          builder: (_, __) => kotakBerwarna(),
        ),
      ));

      expect(warnaKotak(tester), Colors.white);

      cubit.setForTest(ThemeMode.dark);
      await tester.pump();

      expect(warnaKotak(tester), Colors.black,
          reason: 'Tanpa rebuild, warna lama akan bertahan.');
    });

    testWidgets('tanpa BlocBuilder, warna tidak ikut berubah', (tester) async {
      // Ini bukan bug pada widget-nya, melainkan konsekuensi memakai getter
      // statis: perubahan tema tidak punya jalur untuk sampai ke sini.
      final cubit = registerThemeCubit(mode: ThemeMode.light);

      await tester.pumpWidget(MaterialApp(home: kotakBerwarna()));
      expect(warnaKotak(tester), Colors.white);

      cubit.setForTest(ThemeMode.dark);
      await tester.pump();

      expect(warnaKotak(tester), Colors.white,
          reason:
              'Tanpa pemicu rebuild, getter statis tidak pernah dibaca ulang.');
    });
  });

  group('Jebakan widget const', () {
    // Meniru bentuk aslinya: sebuah build() yang mengembalikan widget anak.
    Widget anakConst() => const SizedBox(width: 10, height: 10);
    // ignore: prefer_const_constructors
    Widget anakNonConst() => SizedBox(width: 10, height: 10);

    testWidgets('build() yang mengembalikan widget const memberi instance sama',
        (tester) async {
      // Inti bug layar Rekap Emisi. Flutter melewatkan pembaruan subtree
      // kalau widget baru identik dengan yang lama (Element.updateChild),
      // jadi sinyal rebuild dari BlocBuilder tema tidak pernah sampai ke
      // dalam - warnanya tetap tema lama.
      expect(identical(anakConst(), anakConst()), isTrue,
          reason:
              'Ekspresi const dalam fungsi dikanonikalisasi jadi satu instance.');
    });

    testWidgets('build() tanpa const memberi instance baru tiap panggilan',
        (tester) async {
      // Inilah perbaikannya: instance baru membuat Flutter benar-benar
      // membangun ulang subtree, sehingga getter statis tema dibaca lagi.
      expect(identical(anakNonConst(), anakNonConst()), isFalse,
          reason: 'Instance baru memaksa Flutter membangun ulang subtree.');
    });

    testWidgets('Widget tidak menimpa == sehingga perbandingannya identitas',
        (tester) async {
      // Kenapa kanonikalisasi jadi penting: Flutter membandingkan widget
      // lama vs baru dengan ==, dan Widget memakai == bawaan Object yang
      // artinya perbandingan identitas.
      expect(anakNonConst() == anakNonConst(), isFalse);
    });
  });
}
