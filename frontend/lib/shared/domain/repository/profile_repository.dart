import 'package:fpdart/fpdart.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';

import '../../../core/error/failures.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? photoPath,
  });
  
  Future<Either<Failure, AboutAppData>> getAbout();
}
