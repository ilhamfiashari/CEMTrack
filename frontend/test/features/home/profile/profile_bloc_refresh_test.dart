import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_emission_tracker/core/error/failures.dart';
import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/entities/login_history_entity.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_bloc.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_state.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/features/home/data/models/about_app_model_response.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/domain/repository/profile_repository.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_about_usecase.dart';

class _SuccessProfileRepository implements ProfileRepository {
  final UserEntity updatedUser;
  _SuccessProfileRepository(this.updatedUser);

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async =>
      Right(updatedUser);

  @override
  Future<Either<Failure, AboutAppData>> getAbout() async =>
      throw UnimplementedError();

  @override
  Future<Either<Failure, LoginHistoryPageEntity>> getMyLoginHistory({
    int? page,
  }) async =>
      Right(LoginHistoryPageEntity.empty());
}

class _FailedProfileRepository extends _SuccessProfileRepository {
  _FailedProfileRepository(super.updatedUser);

  @override
  Future<Either<Failure, UserEntity>> updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) async =>
      Left(ServerFailure('Foto gagal diunggah'));
}

void main() {
  setUp(() {
    if (sl.isRegistered<ProfileRefreshController>()) {
      sl.unregister<ProfileRefreshController>();
    }
    sl.registerLazySingleton(() => ProfileRefreshController());
  });

  tearDown(() {
    if (sl.isRegistered<ProfileRefreshController>()) {
      sl.unregister<ProfileRefreshController>();
    }
  });

  final updatedUser = UserEntity(
    id: 1,
    name: 'Nama Baru',
    userName: 'namabaru',
    email: 'baru@example.com',
    imageUrl: 'http://127.0.0.1:8000/storage/users/new-photo.png',
  );

  blocTest<ProfileBloc, dynamic>(
    'updateProfile berhasil membunyikan sinyal ProfileRefreshController '
    'global - supaya avatar header di tab lain (dan halaman Profil yang '
    'dibuka lewat instance ProfileBloc lain) ikut tahu ada data baru tanpa '
    'perlu hard refresh',
    build: () => ProfileBloc(
      updateProfileUsecase:
          UpdateProfileUsecase(_SuccessProfileRepository(updatedUser)),
      getAboutUsecase:
          GetAboutUsecase(repository: _SuccessProfileRepository(updatedUser)),
    ),
    act: (bloc) => bloc.add(const ProfileEvent.updateProfile(
      name: 'Nama Baru',
    )),
    verify: (_) {
      expect(sl<ProfileRefreshController>().value, 1);
    },
  );

  blocTest<ProfileBloc, ProfileState>(
    'a failed subsequent save resets the previous success flag and keeps the old photo',
    build: () => ProfileBloc(
      updateProfileUsecase:
          UpdateProfileUsecase(_FailedProfileRepository(updatedUser)),
      getAboutUsecase:
          GetAboutUsecase(repository: _FailedProfileRepository(updatedUser)),
    ),
    seed: () => ProfileState(userData: updatedUser, isprofileUpdated: true),
    act: (bloc) =>
        bloc.add(const ProfileEvent.updateProfile(name: 'Nama Baru')),
    expect: () => [
      isA<ProfileState>()
          .having((state) => state.isLoading, 'loading', true)
          .having((state) => state.isprofileUpdated, 'updated', false),
      isA<ProfileState>()
          .having((state) => state.errorMessage, 'error', 'Foto gagal diunggah')
          .having((state) => state.isprofileUpdated, 'updated', false)
          .having((state) => state.userData?.imageUrl, 'photo',
              updatedUser.imageUrl),
    ],
    verify: (_) => expect(sl<ProfileRefreshController>().value, 0),
  );
}
