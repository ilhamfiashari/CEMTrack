import 'package:fpdart/fpdart.dart';
import 'package:image_picker/image_picker.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';

import '../../../core/error/failures.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  });

  Future<Either<Failure, AboutAppData>> getAbout();

  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  });
}
