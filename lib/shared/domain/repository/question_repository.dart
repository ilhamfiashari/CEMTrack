import 'package:fpdart/fpdart.dart';

import '../../../core/error/failures.dart';
import '../../data/model/question_model.dart';

abstract class QuestionRepository {
  Future<Either<Failure, List<QuestionData>>> getQuestions();
  Future<Either<Failure, bool>> changeOrder({required List<int> ids});
  Future<Either<Failure, bool>> addQuestion({
    required String title,
    required String description,
  });
  Future<Either<Failure, bool>> editQuestion({
    required int id,
    required String title,
    required String description,
  });
  Future<Either<Failure, bool>> deleteQuestion({required int id});
}
