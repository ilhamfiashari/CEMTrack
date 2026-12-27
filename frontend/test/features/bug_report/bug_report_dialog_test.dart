import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_cubit.dart';
import 'package:smart_emission_tracker/features/bug_report/presentation/bug_report_dialog.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

Map<String, dynamic> _myReportsJson(List<Map<String, dynamic>> items,
    {int total = 0, int inProgress = 0, int done = 0}) {
  return {
    'data': items,
    'pagination': {'current_page': 1, 'per_page': 10, 'total': items.length, 'last_page': 1},
    'summary': {'total': total, 'in_progress': inProgress, 'done': done},
  };
}

Map<String, dynamic> _myReportJson({
  int id = 1,
  String reportCode = 'BUG-261017-01',
  String type = 'bug',
  String title = 'Tombol simpan tidak berfungsi',
  String status = 'in_review',
  String? adminNote,
}) {
  return {
    'id': id,
    'report_code': reportCode,
    'type': type,
    'category': 'display',
    'page': 'home',
    'title': title,
    'description': 'Deskripsi laporan.',
    'screenshot': null,
    'status': status,
    'admin_note': adminNote,
    'admin_note_at': adminNote != null ? '2026-10-17T09:00:00Z' : null,
    'created_at': '2026-10-17T08:00:00Z',
  };
}

class _FakeDio extends DioClient {
  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    if (endpoint == '/bug-reports/me') {
      final q = queryParameters?['q'] as String?;
      final status = queryParameters?['status'] as String?;
      var items = [
        _myReportJson(),
        _myReportJson(
            id: 2,
            reportCode: 'FIT-261016-01',
            type: 'feature',
            title: 'Tambahkan mode offline',
            status: 'done',
            adminNote: 'Sudah dirilis di versi terbaru.'),
      ];
      if (status != null) {
        items = items.where((e) => e['status'] == status).toList();
      }
      if (q != null && q.isNotEmpty) {
        items = items
            .where((e) => (e['title'] as String).toLowerCase().contains(q.toLowerCase()))
            .toList();
      }
      return _myReportsJson(items, total: 2, inProgress: 0, done: 1);
    }
    throw Exception('Unexpected endpoint: $endpoint');
  }
}

void main() {
  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
    sl.registerFactory<BugReportCubit>(() => BugReportCubit());
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
    sl.registerSingleton<DioClient>(_FakeDio());
  });

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<BugReportCubit>()) sl.unregister<BugReportCubit>();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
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

  group('tab Tracking Laporan', () {
    testWidgets(
        'menampilkan ringkasan, daftar, dan detail laporan di layar lebar',
        (tester) async {
      await pumpAndOpen(tester, const Size(1200, 900));

      await tester.tap(find.text('Tracking Laporan'));
      await tester.pumpAndSettle();

      expect(find.text('Total Laporan'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Tombol simpan tidak berfungsi'), findsOneWidget);
      expect(find.text('Tambahkan mode offline'), findsOneWidget);
      expect(find.text('BUG-261017-01'), findsOneWidget);
      // Layar lebar: panel detail sudah terisi tanpa perlu tap (laporan
      // pertama otomatis dipilih lewat urutan render pertama kali tidak -
      // jadi pastikan prompt "pilih laporan" muncul duluan).
      expect(find.text('Pilih laporan untuk melihat detail.'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('tap kartu laporan mengisi panel detail dan catatan admin',
        (tester) async {
      await pumpAndOpen(tester, const Size(1200, 900));
      await tester.tap(find.text('Tracking Laporan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tambahkan mode offline'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Laporan'), findsOneWidget);
      expect(find.text('Catatan dari Tim CEMTrack'), findsOneWidget);
      expect(find.text('Sudah dirilis di versi terbaru.'), findsOneWidget);
      expectNoOverflow(tester);
    });

    testWidgets('filter status menyaring daftar laporan', (tester) async {
      await pumpAndOpen(tester, const Size(1200, 900));
      await tester.tap(find.text('Tracking Laporan'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Semua Status'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Selesai').last);
      await tester.pumpAndSettle();

      expect(find.text('Tambahkan mode offline'), findsOneWidget);
      expect(find.text('Tombol simpan tidak berfungsi'), findsNothing);
      expectNoOverflow(tester);
    });

    testWidgets('layar sempit menampilkan daftar lalu detail dengan tombol kembali',
        (tester) async {
      await pumpAndOpen(tester, const Size(390, 900));
      await tester.ensureVisible(find.text('Tracking Laporan'));
      await tester.tap(find.text('Tracking Laporan'));
      await tester.pumpAndSettle();

      expect(find.text('Tombol simpan tidak berfungsi'), findsOneWidget);
      expect(find.text('Detail Laporan'), findsNothing);

      await tester.tap(find.text('Tombol simpan tidak berfungsi'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Laporan'), findsOneWidget);
      expect(find.text('Kembali ke Daftar'), findsOneWidget);
      expectNoOverflow(tester);

      await tester.tap(find.text('Kembali ke Daftar'));
      await tester.pumpAndSettle();
      expect(find.text('Detail Laporan'), findsNothing);
      expect(find.text('Tombol simpan tidak berfungsi'), findsOneWidget);
    });
  });
}
