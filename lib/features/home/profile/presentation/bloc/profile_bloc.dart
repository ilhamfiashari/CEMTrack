import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_about_usecase.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_state.dart';
import 'package:smart_emission_tracker/imports.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final UpdateProfileUsecase updateProfileUsecase;
  final GetAboutUsecase getAboutUsecase;

  ProfileBloc({
    required this.updateProfileUsecase,
    required this.getAboutUsecase,
  }) : super(ProfileState.initial()) {
    on<ProfileEvent>(
      (event, emit) async {
        await event.map(getProfileData: (value) async {
          final savedData = await CommonUtils.readFromSecureStorage(
              key: CommonConstants.userData);
          final model = UserModel.fromJson(jsonDecode(savedData));

          emit(
            state.copyWith(userData: model.toEntity()),
          );
        }, updateProfile: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));

          final result = await updateProfileUsecase.call(UpdateProfileParam(
            name: value.name,
            photoPath: value.photoPath,
          ));

          result.fold(
            (l) {
              emit(
                state.copyWith(isLoading: false, errorMessage: l.message),
              );
            },
            (r) {
              emit(
                state.copyWith(
                    isLoading: false, isprofileUpdated: true, userData: r),
              );
            },
          );
        }, getAbout: (value) async {
          emit(state.copyWith(isLoading: true, errorMessage: null));

          final response = await getAboutUsecase.call(null);
          response.fold(
            (l) {
              emit(state.copyWith(isLoading: false, errorMessage: l.message));
            },
            (r) {
              emit(state.copyWith(isLoading: false, aboutApp: r));
            },
          );
        });
      },
    );
  }
}
