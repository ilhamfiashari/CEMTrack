import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/entities/emission_insight_entity.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/repositories/emission_insight_repository.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/presentation/widgets/emission_insight_carousel.dart';
import 'package:smart_emission_tracker/features/faq/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/faq/presentation/bloc/question_event.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/shared/data/model/question_model.dart';
import 'package:smart_emission_tracker/shared/domain/repository/question_repository.dart';

class _FailingInsightRepo implements EmissionInsightRepository {
  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> getInsights() async =>
      Left(ServerFailure('Timeout'));

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> getAdminInsights() async =>
      const Right([]);

  @override
  Future<Either<Failure, EmissionInsightEntity>> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, void>> deleteInsight(int id) =>
      throw UnimplementedError();
}

class _RecoveryQuestionRepo implements QuestionRepository {
  bool shouldFail = true;

  @override
  Future<Either<Failure, List<QuestionData>>> getQuestions() async {
    if (shouldFail) {
      return Left(ServerFailure('Koneksi terputus'));
    }
    return const Right([
      QuestionData(
        id: 10,
        title: 'Cara mencatat emisi?',
        description: 'Mulai perjalanan dari menu Pengukuran.',
        position: 1,
      ),
    ]);
  }

  @override
  Future<Either<Failure, bool>> addQuestion({
    required String title,
    required String description,
  }) async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> changeOrder({required List<int> ids}) async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> deleteQuestion({required int id}) async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> editQuestion({
    required int id,
    required String title,
    required String description,
  }) async =>
      const Right(true);
}

void main() {
  tearDown(() {
    if (sl.isRegistered<GetEmissionInsightsUseCase>()) {
      sl.unregister<GetEmissionInsightsUseCase>();
    }
  });

  testWidgets('RG-16 EmissionInsightCarousel falls back to default insight when API fails', (tester) async {
    sl.registerSingleton<GetEmissionInsightsUseCase>(
      GetEmissionInsightsUseCase(_FailingInsightRepo()),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: EmissionInsightCarousel()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tahukah Anda?'), findsOneWidget);
    expect(find.textContaining('40-60 km/jam'), findsOneWidget);
  });

  test('RG-17 FaqBloc clears stale errorMessage when retry succeeds', () async {
    final repo = _RecoveryQuestionRepo();
    final bloc = FaqBloc(repo);

    bloc.add(const FaqEvent.started());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(bloc.state.isLoading, isFalse);
    expect(bloc.state.errorMessage, 'Koneksi terputus');
    expect(bloc.state.list, isEmpty);

    repo.shouldFail = false;
    bloc.add(const FaqEvent.started());
    await Future<void>.delayed(const Duration(milliseconds: 30));
    expect(bloc.state.isLoading, isFalse);
    expect(bloc.state.errorMessage, isNull);
    expect(bloc.state.list.length, 1);
    expect(bloc.state.list.first.title, 'Cara mencatat emisi?');

    await bloc.close();
  });
}
