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
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async {
    try {
      final response = await remoteDataSource.updateProfile(
        name: name,
        photo: photo,
        phone: phone,
        dateOfBirth: dateOfBirth,
        gender: gender,
        address: address,
      );
      final model = UserModel.fromJson(response['data']);

      // AWAIT ini penting - sebelumnya tidak di-await, jadi ProfileBloc
      // bisa saja sudah membunyikan ProfileRefreshController (lihat
      // profile_bloc.dart) SEBELUM tulisan ke secure storage ini benar-
      // benar selesai. Widget lain yang mendengarkan sinyal itu (avatar
      // header, ProfileWidget di tab lain) langsung membaca ulang secure
      // storage begitu sinyal diterima - kalau tulisan di atas belum
      // selesai, mereka membaca data LAMA (race condition), sehingga
      // perubahan baru terlihat setelah hard refresh browser (yang
      // membaca storage jauh setelah tulisan ini pasti sudah selesai).
      await CommonUtils.writeToSecureStorage(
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
