import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../core/error/failures.dart';
import '../../domain/repository/profile_repository.dart';
import '../datasource/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    String? photoPath,
  }) async {
    try {
      final response = await remoteDataSource.updateProfile(
          name: name, photoPath: photoPath);
      final model = UserModel.fromJson(response['data']);

      CommonUtils.writeToSecureStorage(
        key: CommonConstants.userData,
        value: jsonEncode(
          model.toJson(),
        ),
      );

      return Right(model.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, AboutAppData>> getAbout() async {
    try {
      final response = await remoteDataSource.getAbout();
      final model = AboutAppModelResponse.fromJson(response);

      return Right(model.data);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
