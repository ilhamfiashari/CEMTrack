import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';

import '../../../../../imports.dart';

class GetAboutUsecase implements UseCase<AboutAppData, dynamic> {
  final ProfileRepository repository;

  const GetAboutUsecase({required this.repository});

  @override
  Future<Either<Failure, AboutAppData>> call(params) async {
    return await repository.getAbout();
  }
}
