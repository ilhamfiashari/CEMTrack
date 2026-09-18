import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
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

  @override
  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  }) async {
    try {
      final response = await remoteDataSource.getMyLoginHistory(page: page);
      final items = (response['data'] as List? ?? [])
          .map((raw) {
            final row = raw as Map<String, dynamic>;
            return LoginHistoryEntryEntity(
              id: row['id'] as int,
              ipAddress: row['ip_address'] as String?,
              userAgent: row['user_agent'] as String?,
              loggedInAt: row['logged_in_at'] != null
                  ? DateTime.tryParse(row['logged_in_at'] as String)
                  : null,
              location: row['location'] as String?,
              isCurrentSession: row['is_current_session'] as bool? ?? false,
            );
          })
          .toList();

      final pagination = response['pagination'] as Map<String, dynamic>?;
      return Right(LoginHistoryPageEntity(
        items: items,
        currentPage: pagination?['current_page'] as int? ?? 1,
        lastPage: pagination?['last_page'] as int? ?? 1,
        total: pagination?['total'] as int? ?? items.length,
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
