import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_cubit.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
    sl.registerFactory<BugReportCubit>(() => BugReportCubit());
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
  });

  Future<void> pumpAndOpen(
    WidgetTester tester,
    Size size, {
    Locale locale = const Locale('id'),
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => BugReportDialog.show(context),
                child: const Text('Buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Buka'));
    await tester.pumpAndSettle();
  }

  testWidgets('tampil lengkap di layar desktop tanpa overflow',
      (tester) async {
    await pumpAndOpen(tester, const Size(1440, 900));

    expect(find.text('Lapor Bug & Saran Fitur'), findsOneWidget);
    expect(find.text('Lapor Bug'), findsOneWidget);
    expect(find.text('Saran Fitur'), findsOneWidget);
    expect(find.textContaining('Kategori'), findsWidgets);
    expect(find.textContaining('Halaman / Fitur Terkait'), findsOneWidget);
    expect(find.textContaining('Judul Laporan'), findsOneWidget);
    expect(find.textContaining('Deskripsi'), findsOneWidget);
    expect(find.text('Kirim Laporan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP sempit (360px)',
      (tester) async {
    await pumpAndOpen(tester, const Size(360, 740));

    expect(find.text('Kirim Laporan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('tetap aman tanpa overflow di layar HP pendek (375x560)',
      (tester) async {
    // Tinggi pendek (mis. HP dengan keyboard terbuka) - memastikan konten
    // bisa discroll (Flexible + SingleChildScrollView) alih-alih overflow.
    await pumpAndOpen(tester, const Size(375, 560));

    expect(find.text('Kirim Laporan'), findsOneWidget);
    expectNoOverflow(tester);
  });

  testWidgets('beralih ke tab Saran Fitur mengubah hint kategori dan judul',
      (tester) async {
    await pumpAndOpen(tester, const Size(390, 900));

    expect(find.text('Pilih kategori bug'), findsOneWidget);

    await tester.tap(find.text('Saran Fitur'));
    await tester.pump();

    expect(find.text('Pilih kategori saran'), findsOneWidget);
    expect(find.text('Pilih kategori bug'), findsNothing);
    expectNoOverflow(tester);
  });

  testWidgets('submit kosong menampilkan peringatan validasi', (tester) async {
    await pumpAndOpen(tester, const Size(390, 900));

    await tester.tap(find.text('Kirim Laporan'));
    await tester.pump();

    expect(find.text('Mohon lengkapi semua kolom wajib.'), findsOneWidget);
  });

  testWidgets('tombol Batal menutup dialog', (tester) async {
    await pumpAndOpen(tester, const Size(390, 900));
    expect(find.text('Lapor Bug & Saran Fitur'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(find.text('Lapor Bug & Saran Fitur'), findsNothing);
  });

  testWidgets('mengikuti bahasa Inggris', (tester) async {
    await pumpAndOpen(tester, const Size(1440, 900), locale: const Locale('en'));

    expect(find.text('Report Bug & Suggest Feature'), findsOneWidget);
    expect(find.text('Report Bug'), findsOneWidget);
    expect(find.text('Suggest Feature'), findsOneWidget);
    expect(find.textContaining('Category'), findsWidgets);
    expect(find.textContaining('Related Page / Feature'), findsOneWidget);
    expect(find.text('Send Report'), findsOneWidget);

    await tester.tap(find.text('Send Report'));
    await tester.pump();
    expect(find.text('Please fill in all required fields.'), findsOneWidget);
    expectNoOverflow(tester);
  });
}
