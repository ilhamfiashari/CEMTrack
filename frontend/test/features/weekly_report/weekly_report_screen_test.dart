import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_bloc.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_event.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/bloc/weekly_state.dart';
import 'package:smart_emission_tracker/features/weekly_report/presentation/weekly_report_screen.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/widget_test_helper.dart';

class _Bloc extends MockBloc<WeeklyEvent, WeeklyState> implements WeeklyBloc {}

void main() {
  setUp(registerThemeCubit);
  tearDown(unregisterThemeCubit);
  setUpAll(() => registerFallbackValue(const WeeklyEvent.getReport()));

  Future<_Bloc> pump(WidgetTester tester, WeeklyState state) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1200);
    addTearDown(tester.view.reset);
    final bloc = _Bloc();
    whenListen(bloc, const Stream<WeeklyState>.empty(), initialState: state);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<WeeklyBloc>.value(
          value: bloc,
          child: const WeeklyReportScreen(),
        ),
      ),
    );
    return bloc;
  }

  testWidgets('angka ditulis dengan satuan yang benar', (tester) async {
    await pump(
      tester,
      WeeklyState(
        history: HistoryEntity(
          period: 'weekly',
          totalCo2: 14917,
          avgCo2PerDay: 2131,
          activeVehicles: 1,
          trendEmisiCo2: [TrendDataEntity(label: 'Minggu 1', value: 14917)],
          emisiPerKendaraan: [
            VehicleEmissionEntity(
              namaKendaraan: 'Avanza',
              jarak: 92.4,
              totalPerjalanan: 11,
              totalCo2: 14917,
              persentase: '100%',
            ),
          ],
        ),
      ),
    );

    expect(find.text('Tren emisi CO₂ (kg)'), findsOneWidget);
    expect(find.text('14.9'), findsOneWidget);
    expect(find.text('14.92 kg'), findsNWidgets(2));
    expect(find.text('Avanza'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('gagal memuat: pesan dan tombol coba lagi, bukan angka nol', (
    tester,
  ) async {
    final bloc = await pump(tester, const WeeklyState(errorMessage: 'x'));

    expect(find.text('Data gagal dimuat.'), findsOneWidget);
    expect(find.textContaining('0.00'), findsNothing);
    await tester.tap(find.byType(OutlinedButton));
    verify(() => bloc.add(any())).called(2);
  });
}
