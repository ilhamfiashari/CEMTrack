import 'dart:convert';

import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_event.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/widgets/profile/presentation/bloc/admin_profile_state.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../../../../../../../../shared/domain/usecase/update_profile_usecase.dart';

class AdminProfileBloc extends Bloc<AdminProfileEvent, AdminProfileState> {
  final UpdateProfileUsecase updateProfileUsecase;

  AdminProfileBloc({required this.updateProfileUsecase})
      : super(AdminProfileState.initial()) {
    on<AdminProfileEvent>(
      (event, emit) async {
        await event.map(
          getUserData: (value) async {
            final savedUserData = await CommonUtils.readFromSecureStorage(
                key: CommonConstants.userData);
            final userData = UserModel.fromJson(
              jsonDecode(savedUserData),
            ).toEntity();

            emit(state.copyWith(userData: userData));
          },
          updateProfile: (value) async {
            emit(
              state.copyWith(
                  isLoading: true,
                  isProfileUpdated: false,
                  errorMessasge: null),
            );

            final response = await updateProfileUsecase.call(
              UpdateProfileParam(
                name: value.name,
                photo: value.photo,
                phone: value.phone,
                dateOfBirth: value.dateOfBirth,
                gender: value.gender,
                address: value.address,
              ),
            );

            response.fold(
              (l) {
                emit(
                    state.copyWith(isLoading: false, errorMessasge: l.message));
              },
              (r) {
                emit(
                  state.copyWith(
                    isLoading: false,
                    isProfileUpdated: true,
                    userData: r,
                  ),
                );
                sl<ProfileRefreshController>().bump();
              },
            );
          },
        );
      },
    );
  }
}
