import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/network/dio_client.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/dashboard/visits_chart_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../../helpers/widget_test_helper.dart';

class _FakeDio extends DioClient {
  final Map<String, dynamic> Function(Map<String, dynamic>? query) onGet;
  final List<Map<String, dynamic>?> calls = [];

  _FakeDio(this.onGet);

  @override
  Future<dynamic> get({
    required String endpoint,
    Map<String, dynamic>? queryParameters,
    CancelToken? cancelToken,
  }) async {
    calls.add(queryParameters);
    return onGet(queryParameters);
  }
}

Map<String, dynamic> _payload({
  required String period,
  required List<String> labels,
  required List<int> totals,
  required List<int> unique,
  String? peakLabel,
  int peakValue = 0,
  double average = 0,
}) {
  return {
    'data': {
      'period': period,
      'labels': labels,
      'total_visits': totals,
      'unique_users': unique,
      'summary': {
        'peak_label': peakLabel,
        'peak_value': peakValue,
        'average': average,
        'trend_pct': null,
      },
    },
  };
}

_FakeDio _register(Map<String, dynamic> Function(Map<String, dynamic>? query) onGet) {
  if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  final fake = _FakeDio(onGet);
  sl.registerSingleton<DioClient>(fake);
  return fake;
}

Future<void> _pump(WidgetTester tester, {Locale locale = const Locale('id')}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1200, 900);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  await tester.pumpWidget(MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: const Scaffold(body: SingleChildScrollView(child: VisitsChartSection())),
  ));
  await tester.pumpAndSettle();
}

void main() {
  setUp(registerThemeCubit);

  tearDown(() {
    unregisterThemeCubit();
    if (sl.isRegistered<DioClient>()) sl.unregister<DioClient>();
  });

  testWidgets('memuat data minggu ini secara default dan menampilkan judul',
      (tester) async {
    final fake = _register((query) => _payload(
          period: 'weekly',
          labels: ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'],
          totals: [1, 2, 3, 4, 5, 6, 7],
          unique: [1, 1, 2, 2, 3, 3, 4],
          peakLabel: 'Min',
          peakValue: 7,
          average: 4,
        ));

    await _pump(tester);

    expect(find.text('Grafik Jumlah Kunjungan User'), findsOneWidget);
    expect(fake.calls.single?['period'], 'weekly');
    expect(find.text('Total Kunjungan'), findsOneWidget);
    expect(find.text('User Unik'), findsOneWidget);
    expect(find.textContaining('Min, 7'), findsOneWidget);
  });

  testWidgets('menampilkan pesan kosong kalau belum ada data login',
      (tester) async {
    _register((query) => _payload(
          period: 'weekly',
          labels: List.generate(7, (i) => 'D$i'),
          totals: List.filled(7, 0),
          unique: List.filled(7, 0),
        ));

    await _pump(tester);

    expect(find.text('Belum ada data login pada periode ini.'), findsOneWidget);
  });

  testWidgets('menekan toggle periode memanggil ulang dengan period baru',
      (tester) async {
    final fake = _register((query) => _payload(
          period: query?['period'] as String? ?? 'weekly',
          labels: List.generate(7, (i) => 'D$i'),
          totals: List.generate(7, (i) => i),
          unique: List.generate(7, (i) => i),
        ));

    await _pump(tester);
    expect(fake.calls.last?['period'], 'weekly');

    await tester.tap(find.text('30 Hari'));
    await tester.pumpAndSettle();
    expect(fake.calls.last?['period'], 'monthly');

    await tester.tap(find.text('Bulanan'));
    await tester.pumpAndSettle();
    expect(fake.calls.last?['period'], 'yearly');
  });

  testWidgets('menampilkan pesan error kalau permintaan gagal', (tester) async {
    _register((query) => throw Exception('network down'));

    await _pump(tester);

    expect(find.text('Gagal memuat grafik kunjungan.'), findsOneWidget);
  });

  testWidgets('tampil dalam bahasa Inggris', (tester) async {
    _register((query) => _payload(
          period: 'weekly',
          labels: List.generate(7, (i) => 'D$i'),
          totals: [1, 2, 3, 4, 5, 6, 7],
          unique: [1, 1, 2, 2, 3, 3, 4],
          peakLabel: 'D6',
          peakValue: 7,
          average: 4,
        ));

    await _pump(tester, locale: const Locale('en'));

    expect(find.text('User Visits Chart'), findsOneWidget);
    expect(find.text('Total Visits'), findsOneWidget);
    expect(find.text('Unique Users'), findsOneWidget);
  });
}
