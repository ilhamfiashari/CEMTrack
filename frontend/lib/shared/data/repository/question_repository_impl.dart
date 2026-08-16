import 'package:smart_emission_tracker/shared/data/datasource/question_remote_data_source.dart';

import '../../../core/error/failures.dart';
import '../../../imports.dart';
import '../../domain/repository/question_repository.dart';
import '../model/question_model.dart';

class QuestionRepositoryImpl implements QuestionRepository {
  final QuestionRemoteDataSource _remote;

  QuestionRepositoryImpl(this._remote);

  @override
  Future<Either<Failure, List<QuestionData>>> getQuestions() async {
    try {
      final response = await _remote.getQuestionData();
      return Right(
        QuestionResponse.fromJson(response).data,
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> changeOrder({required List<int> ids}) async {
    try {
      await _remote.changeOrder(ids: ids);
      return const Right(
        true,
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> addQuestion(
      {required String title, required String description}) async {
    try {
      await _remote.addQuestion(title: title, description: description);
      return const Right(
        true,
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> editQuestion({
    required int id,
    required String title,
    required String description,
  }) async {
    try {
      await _remote.editQuestion(
          id: id, title: title, description: description);
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> deleteQuestion({required int id}) async {
    try {
      await _remote.deleteQuestion(id: id);
      return const Right(true);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
