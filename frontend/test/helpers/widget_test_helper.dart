import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/theme/theme_cubit.dart';
import 'package:smart_emission_tracker/injections.dart';

/// Banyak widget di aplikasi ini membaca warna lewat
/// `ThemeCubit.isDarkActive`, sebuah getter statis yang mengambil state
/// dari GetIt. Tanpa registrasi ini, widget test-nya langsung gagal saat
/// build. Panggil di setUp() tiap berkas pengujian widget.
TestThemeCubit registerThemeCubit({ThemeMode mode = ThemeMode.light}) {
  if (sl.isRegistered<ThemeCubit>()) {
    sl.unregister<ThemeCubit>();
  }
  final cubit = TestThemeCubit(mode);
  sl.registerSingleton<ThemeCubit>(cubit);
  return cubit;
}

/// ThemeCubit.changeTheme() menulis ke secure storage lebih dulu - plugin
/// yang tidak tersedia di widget test. Subclass ini membuka jalur emit
/// langsung supaya pengujian bisa mengganti tema tanpa menyentuh plugin.
class TestThemeCubit extends ThemeCubit {
  TestThemeCubit(super.initial);

  void setForTest(ThemeMode mode) => emit(mode);
}

void unregisterThemeCubit() {
  if (sl.isRegistered<ThemeCubit>()) {
    sl.unregister<ThemeCubit>();
  }
}

/// Membungkus widget yang diuji dengan MaterialApp + batas lebar tertentu.
///
/// [width] sengaja bisa diatur karena hampir semua bug tampilan yang pernah
/// terjadi di aplikasi ini hanya muncul di layar sempit - teks yang aman di
/// tablet justru tumpang tindih di HP 360px.
Widget wrapForTest(
  Widget child, {
  double width = 360,
  double? height,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          height: height,
          child: child,
        ),
      ),
    ),
  );
}

/// Memastikan tidak ada RenderFlex overflow (garis kuning-hitam "OVERFLOWED
/// BY ... PIXELS") saat widget dirender.
///
/// Di mode debug, overflow melempar FlutterError yang ditangkap
/// tester.takeException(). Jadi kalau nilainya null, artinya layout-nya
/// benar-benar muat.
void expectNoOverflow(WidgetTester tester, {String? reason}) {
  final exception = tester.takeException();
  expect(
    exception,
    isNull,
    reason: reason ?? 'Widget seharusnya muat tanpa overflow, tapi melempar: $exception',
  );
}
