import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/ai_report_model.dart';
import '../repositories/admin_repository.dart';

class GetAiReportUseCase {
  final AdminRepository repository;

  GetAiReportUseCase(this.repository);

  Future<Either<Failure, AiReportModel>> execute(
    String modelType,
    String period,
  ) {
    return repository.getAiReport(modelType, period: period);
  }
}
