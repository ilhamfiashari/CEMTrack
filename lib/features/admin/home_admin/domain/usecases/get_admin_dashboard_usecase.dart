import 'package:smart_emission_tracker/imports.dart';
import '../../../../../core/error/failures.dart';
import '../models/admin_dashboard_response_model.dart';
import '../repositories/admin_repository.dart';

class GetAdminDashboardUseCase {
  final AdminRepository _repository;

  GetAdminDashboardUseCase(this._repository);

  Future<Either<Failure, AdminDashboardResponse>> call({
    String? period,
    int? vehicleId,
  }) {
    return _repository.getDashboardData(
      period: period,
      vehicleId: vehicleId,
    );
  }
}
