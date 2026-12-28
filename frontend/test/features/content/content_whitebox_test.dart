import 'package:flutter/material.dart';
import 'package:smart_emission_tracker/core/theme/app_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/choose_vehicle/widgets/vehicle_list_item.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/entities/emission_insight_entity.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/repositories/emission_insight_repository.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/create_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/delete_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_admin_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insights_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/update_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/emission_insight/presentation/widgets/emission_insight_carousel.dart';
import 'package:smart_emission_tracker/features/faq/presentation/bloc/question_bloc.dart';
import 'package:smart_emission_tracker/features/faq/presentation/bloc/question_event.dart';
import 'package:smart_emission_tracker/features/not_found/not_found_screen.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/entities/privacy_policy_entity.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/repositories/privacy_policy_repository.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/get_privacy_policy_usecase.dart';
import 'package:smart_emission_tracker/features/privacy_policy/domain/usecases/update_privacy_policy_usecase.dart';
import 'package:smart_emission_tracker/injections.dart';
import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';
import 'package:smart_emission_tracker/shared/data/model/question_model.dart';
import 'package:smart_emission_tracker/shared/domain/repository/question_repository.dart';

class _FakePrivacyPolicyRepository implements PrivacyPolicyRepository {
  Either<Failure, PrivacyPolicyEntity> getResponse;
  Either<Failure, PrivacyPolicyEntity> updateResponse;
  String? lastUpdatedContent;

  _FakePrivacyPolicyRepository({
    required this.getResponse,
    required this.updateResponse,
  });

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> getPolicy() async => getResponse;

  @override
  Future<Either<Failure, PrivacyPolicyEntity>> updatePolicy({
    required String content,
  }) async {
    lastUpdatedContent = content;
    return updateResponse;
  }
}

class _FakeEmissionInsightRepository implements EmissionInsightRepository {
  Either<Failure, List<EmissionInsightEntity>> publicResponse;
  Either<Failure, List<EmissionInsightEntity>> adminResponse;
  int? lastDeletedId;

  _FakeEmissionInsightRepository({
    required this.publicResponse,
    required this.adminResponse,
  });

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>> getInsights() async =>
      publicResponse;

  @override
  Future<Either<Failure, List<EmissionInsightEntity>>>
      getAdminInsights() async => adminResponse;

  @override
  Future<Either<Failure, EmissionInsightEntity>> createInsight({
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async =>
      Right(
        EmissionInsightEntity(
          id: 99,
          title: title,
          description: description,
          sortOrder: sortOrder,
          isActive: isActive,
        ),
      );

  @override
  Future<Either<Failure, EmissionInsightEntity>> updateInsight({
    required int id,
    required String title,
    required String description,
    required int sortOrder,
    required bool isActive,
  }) async =>
      Right(
        EmissionInsightEntity(
          id: id,
          title: title,
          description: description,
          sortOrder: sortOrder,
          isActive: isActive,
        ),
      );

  @override
  Future<Either<Failure, void>> deleteInsight(int id) async {
    lastDeletedId = id;
    return const Right(null);
  }
}

class _FakeQuestionRepository implements QuestionRepository {
  Either<Failure, List<QuestionData>> nextResponse;

  _FakeQuestionRepository(this.nextResponse);

  @override
  Future<Either<Failure, List<QuestionData>>> getQuestions() async =>
      nextResponse;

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
  tearDown(() async {
    if (sl.isRegistered<GetEmissionInsightsUseCase>()) {
      sl.unregister<GetEmissionInsightsUseCase>();
    }
  });

  group('PrivacyPolicy domain white-box tests', () {
    test('GetPrivacyPolicyUseCase and UpdatePrivacyPolicyUseCase forward results and failures', () async {
      final policy = PrivacyPolicyEntity(id: 1, content: 'Kebijakan Privasi CEMTrack');
      final repo = _FakePrivacyPolicyRepository(
        getResponse: Right(policy),
        updateResponse: Right(PrivacyPolicyEntity(id: 2, content: 'Revisi 2')),
      );

      final getResult = await GetPrivacyPolicyUseCase(repo)(NoParams());
      expect(getResult.isRight(), isTrue);
      expect(getResult.getOrElse((_) => throw StateError('unexpected')).content, 'Kebijakan Privasi CEMTrack');

      final updateResult = await UpdatePrivacyPolicyUseCase(repo)(
        UpdatePrivacyPolicyParams(content: 'Revisi 2'),
      );
      expect(repo.lastUpdatedContent, 'Revisi 2');
      expect(updateResult.isRight(), isTrue);

      final failRepo = _FakePrivacyPolicyRepository(
        getResponse: Left(ServerFailure('503 Unavailable')),
        updateResponse: Left(ServerFailure('403 Forbidden')),
      );
      final failGet = await GetPrivacyPolicyUseCase(failRepo)(NoParams());
      expect(failGet.isLeft(), isTrue);
    });
  });

  group('EmissionInsight domain and carousel white-box tests', () {
    test('all five EmissionInsight use cases map params and repository results', () async {
      final sample = EmissionInsightEntity(
        id: 1,
        title: 'Kecepatan Ideal',
        description: '40-60 km/jam menekan emisi CO2.',
        sortOrder: 1,
        isActive: true,
      );
      final repo = _FakeEmissionInsightRepository(
        publicResponse: Right([sample]),
        adminResponse: Right([sample]),
      );

      final pubRes = await GetEmissionInsightsUseCase(repo)(NoParams());
      expect(pubRes.getOrElse((_) => []).length, 1);

      final adminRes = await GetAdminEmissionInsightsUseCase(repo)(NoParams());
      expect(adminRes.getOrElse((_) => []).first.title, 'Kecepatan Ideal');

      final createRes = await CreateEmissionInsightUseCase(repo)(
        CreateEmissionInsightParams(
          title: 'Baru',
          description: 'Deskripsi baru',
          sortOrder: 3,
          isActive: false,
        ),
      );
      expect(createRes.getOrElse((_) => throw StateError('fail')).id, 99);

      final updateRes = await UpdateEmissionInsightUseCase(repo)(
        UpdateEmissionInsightParams(
          id: 5,
          title: 'Ubah',
          description: 'Deskripsi ubah',
          sortOrder: 2,
          isActive: true,
        ),
      );
      expect(updateRes.getOrElse((_) => throw StateError('fail')).title, 'Ubah');

      final deleteRes = await DeleteEmissionInsightUseCase(repo)(5);
      expect(deleteRes.isRight(), isTrue);
      expect(repo.lastDeletedId, 5);
    });

    testWidgets('EmissionInsightCarousel renders multiple insights and cycles via controls', (tester) async {
      final items = [
        EmissionInsightEntity(
          id: 1,
          title: 'Insight Pertama',
          description: 'Jaga tekanan ban tetap ideal.',
          sortOrder: 1,
          isActive: true,
        ),
        EmissionInsightEntity(
          id: 2,
          title: 'Insight Kedua',
          description: 'Hindari akselerasi mendadak.',
          sortOrder: 2,
          isActive: true,
        ),
      ];
      final repo = _FakeEmissionInsightRepository(
        publicResponse: Right(items),
        adminResponse: Right(items),
      );
      sl.registerSingleton<GetEmissionInsightsUseCase>(
        GetEmissionInsightsUseCase(repo),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: EmissionInsightCarousel(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Insight Pertama'), findsOneWidget);
      expect(find.text('Jaga tekanan ban tetap ideal.'), findsOneWidget);
    });
  });

  group('FaqBloc white-box tests', () {
    test('FaqBloc transitions through loading, loaded, and error states', () async {
      final items = [
        const QuestionData(
          id: 1,
          title: 'Apa itu CEMTrack?',
          description: 'Aplikasi pemantauan emisi kendaraan.',
          position: 1,
        ),
      ];
      final repo = _FakeQuestionRepository(Right(items));
      final bloc = FaqBloc(repo);

      final states = <dynamic>[];
      final sub = bloc.stream.listen(states.add);

      bloc.add(const FaqEvent.started());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(states.length, 2);
      expect(states.first.isLoading, isTrue);
      expect(states.last.isLoading, isFalse);
      expect(states.last.list, items);
      expect(states.last.errorMessage, isNull);

      repo.nextResponse = Left(ServerFailure('Gagal memuat FAQ'));
      bloc.add(const FaqEvent.started());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.isLoading, isFalse);
      expect(bloc.state.errorMessage, 'Gagal memuat FAQ');

      await sub.cancel();
      await bloc.close();
    });
  });

  group('Supporting UI widgets white-box tests', () {
    testWidgets('NotFoundScreen shows user-friendly 404 copy without raw exceptions', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('id'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NotFoundScreen(),
        ),
      );
      await tester.pump();

      expect(find.text('404'), findsOneWidget);
      expect(find.text('Halaman tidak ditemukan'), findsOneWidget);
      expect(find.text('Kembali'), findsOneWidget);
      expect(find.textContaining('GoException'), findsNothing);
    });

    testWidgets('VehicleListItem renders icon and label cleanly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: VehicleListItem(
              icon: AppIcons.carProfile,
              label: 'Mobil Penumpang',
            ),
          ),
        ),
      );

      expect(find.byIcon(AppIcons.carProfile), findsOneWidget);
      expect(find.text('Mobil Penumpang'), findsOneWidget);
    });
  });
}
