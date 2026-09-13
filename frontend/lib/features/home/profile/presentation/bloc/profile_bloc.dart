import 'dart:convert';

import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/profile/domain/usecases/get_about_usecase.dart';
import 'package:smart_emission_tracker/shared/domain/usecase/update_profile_usecase.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_event.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/bloc/profile_state.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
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
          emit(state.copyWith(
              isLoading: true, errorMessage: null, isprofileUpdated: false));

          final result = await updateProfileUsecase.call(UpdateProfileParam(
            name: value.name,
            photo: value.photo,
            phone: value.phone,
            dateOfBirth: value.dateOfBirth,
            gender: value.gender,
            address: value.address,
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
              // Update ini boleh datang dari instance ProfileBloc MANAPUN
              // (halaman Profil sendiri, atau dropdown avatar header yang
              // membuat bloc barunya sendiri) - sinyal global ini yang
              // memberi tahu SEMUA widget lain yang menampilkan data
              // profil (avatar header di tab lain, dst.) untuk menarik
              // ulang dari secure storage, supaya tidak perlu hard refresh.
              sl<ProfileRefreshController>().bump();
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
