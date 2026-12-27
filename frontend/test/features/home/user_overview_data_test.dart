import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/locale/locale_cubit.dart';
import 'package:smart_emission_tracker/core/widgets/charts/trend_chart.dart';
import 'package:smart_emission_tracker/core/widgets/metric_tile.dart';
import 'package:smart_emission_tracker/core/widgets/scene_hero.dart';
import 'package:smart_emission_tracker/features/home/data/models/history_recap_response_model.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_state.dart';
import 'package:smart_emission_tracker/features/home/overview/presentation/user_overview_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

import '../../helpers/widget_test_helper.dart';

class _MockHistoryBloc extends MockBloc<HistoryEvent, HistoryState>
    implements HistoryBloc {}

Map<String, dynamic> _metric(double value) => {
  'value': value,
  'change_pct': 5.0,
};

/// A recap as the server sends it; [daily] as one that knows single days.
Map<String, dynamic> _recap({bool daily = true}) {
  final today = DateUtils.dateOnly(DateTime.now());
  final monday = DateTime(
    today.year,
    today.month,
    today.day - today.weekday + 1,
  );
  Map<String, dynamic> fuel(String name) => {
    'fuel_name': name,
    'rata_rata_harian': 0.0,
    'co2': 0.0,
    'ch4': 0.0,
    'n2o': 0.0,
  };
  List<Map<String, dynamic>> weeks(double value) => [
    for (var i = 1; i <= 3; i++)
      {'label': 'Minggu $i', 'total': value * i, 'breakdown': <dynamic>[]},
  ];
  return {
    'summary': {'bensin': fuel('Bensin'), 'diesel': fuel('Diesel')},
    'weekly_stats': {
      'total_emission': {
        'value': 7028.0,
        'change_pct': -12.4,
        'co2': 7000.0,
        'ch4': 20.0,
        'n2o': 8.0,
      },
      'total_trips': _metric(7),
      'total_distance': _metric(43.4),
      'avg_emission_per_km': _metric(162),
      'avg_speed': _metric(31),
      'efficiency_score': _metric(74),
      if (daily)
        'daily': [
          for (var i = 0; i < 7; i++)
            {
              'date': DateTime(
                monday.year,
                monday.month,
                monday.day + i,
              ).toIso8601String().substring(0, 10),
              'trips': 1,
              'distance': 6.2,
              'avg_speed': 31.0,
              'emission': 1004.0,
              'co2': 1000.0,
              'ch4': 3.0,
              'n2o': 1.0,
            },
        ],
    },
    'recent_trips': <dynamic>[],
    'vehicles': <dynamic>[],
    'trend': {
      'period': 'weekly',
      'vehicle_filter': 'all',
      'co2': weeks(900),
      'ch4': weeks(3),
      'n2o': weeks(1),
      'distance': weeks(5),
      'avg_speed': weeks(20),
      'efficiency_score': weeks(20),
    },
  };
}

void main() {
  late _MockHistoryBloc historyBloc;

  setUp(() {
    registerThemeCubit();
    ensureLocaleCubitRegistered();
    registerHeaderWidgetUseCaseStubs();
    registerNotificationPrefsCubit();
    historyBloc = _MockHistoryBloc();
  });

  tearDown(() async {
    await historyBloc.close();
    unregisterThemeCubit();
    unregisterHeaderWidgetUseCaseStubs();
    unregisterNotificationPrefsCubit();
  });

  Future<void> pumpHome(
    WidgetTester tester,
    Size size, {
    bool daily = true,
    VoidCallback? onStart,
  }) async {
    whenListen(
      historyBloc,
      const Stream<HistoryState>.empty(),
      initialState: HistoryState(
        recap: HistoryRecapResponseModel.fromJson(
          _recap(daily: daily),
        ).toEntity(),
      ),
    );
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => withStillAtmosphere(child!),
        home: BlocProvider<LocaleCubit>.value(
          value: sl<LocaleCubit>(),
          child: Scaffold(
            body: BlocProvider<HistoryBloc>.value(
              value: historyBloc,
              child: UserOverviewWidget(
                onStartMeasurement: onStart ?? () {},
                onHistoryTap: () {},
                onProfileTap: () {},
                onVehiclesTap: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  TrendChart chart(WidgetTester tester) =>
      tester.widget<TrendChart>(find.byType(TrendChart).first);

  testWidgets('sampul, empat angka dan satu tombol mulai', (tester) async {
    for (final size in const [
      Size(1440, 900),
      Size(820, 1180),
      Size(390, 844),
    ]) {
      var started = 0;
      await pumpHome(tester, size, onStart: () => started++);
      expect(find.byType(SceneHero), findsOneWidget, reason: '$size');
      expect(find.byType(MetricTile), findsNWidgets(4), reason: '$size');
      expectNoOverflow(tester);
      await tester.tap(find.text('Mulai Pengukuran'));
      expect(started, 1);
    }
  });

  testWidgets('hari yang belum datang tidak digambar sebagai nol', (
    tester,
  ) async {
    await pumpHome(tester, const Size(1440, 900));
    final values = chart(tester).series.single.values;
    expect(values, hasLength(7));
    final today = DateTime.now().weekday;
    for (var i = 0; i < 7; i++) {
      expect(values[i], i < today ? 1000 : null, reason: 'hari ${i + 1}');
    }
  });

  testWidgets('memilih gas mengganti garisnya', (tester) async {
    await pumpHome(tester, const Size(1440, 900));
    expect(chart(tester).series.single.label, 'CO₂');
    await tester.ensureVisible(find.text('CH₄').first);
    await tester.tap(find.text('CH₄').first);
    await tester.pump(const Duration(seconds: 1));
    expect(chart(tester).series.single.label, 'CH₄');
    expect(chart(tester).series.single.values.first, 3);
  });

  testWidgets('server lama tanpa data harian: minggu-minggu bulan ini', (
    tester,
  ) async {
    await pumpHome(tester, const Size(1440, 900), daily: false);
    expect(chart(tester).labels, ['Minggu 1', 'Minggu 2', 'Minggu 3']);
    expect(chart(tester).series.single.values, [900, 1800, 2700]);
    expectNoOverflow(tester);
  });
}
