import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide State;
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/entities/emission_insight_entity.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/repositories/emission_insight_repository.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/domain/home_tracking_entity.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/widgets/tracking_widget.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

class _Insights implements EmissionInsightRepository {
  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> getInsights() async =>
      const Right([]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => sl.registerSingleton(GetEmissionInsightsUseCase(_Insights())));
  tearDown(() => sl.unregister<GetEmissionInsightsUseCase>());

  Future<void> pump(
    WidgetTester tester, {
    required String status,
    VoidCallback? onPrimary,
    VoidCallback? onDiscard,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('id'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: Scaffold(
            body: TrackingWidget(
              state: const DashboardState(
                trackingEntity: HomeTrackingEntity(
                  distance: 12.34,
                  duration: '00:21:09',
                  speed: 47.6,
                ),
              ),
              status: status,
              isReadyToTrack: true,
              onPrimaryAction: onPrimary ?? () {},
              onDiscard: onDiscard,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('selama mengukur: kecepatan, berhenti, dan buang', (
    tester,
  ) async {
    var stopped = 0;
    var discarded = 0;
    await pump(
      tester,
      status: 'tracking',
      onPrimary: () => stopped++,
      onDiscard: () => discarded++,
    );
    expect(find.text('48'), findsOneWidget);
    expect(find.text('00:21:09'), findsOneWidget);

    await tester.tap(find.text('Hentikan Pengukuran'));
    await tester.tap(find.text('Buang'));
    expect((stopped, discarded), (1, 1));
  });

  testWidgets('diam: kecepatan perjalanan terakhir tidak ditampilkan', (
    tester,
  ) async {
    await pump(tester, status: 'idle', onDiscard: () {});
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Mulai Pengukuran'), findsOneWidget);
    expect(find.text('Buang'), findsNothing);
  });

  testWidgets('selama menyimpan tombolnya tidak bisa ditekan', (tester) async {
    var taps = 0;
    await pump(tester, status: 'stopping', onPrimary: () => taps++);
    await tester.tap(find.text('Menyimpan data'), warnIfMissed: false);
    expect(taps, 0);
  });

  testWidgets('muat di layar 360 dengan teks yang diperbesar', (tester) async {
    await pump(tester, status: 'tracking', onDiscard: () {}, textScale: 1.6);
    expect(tester.takeException(), isNull);
  });
}
