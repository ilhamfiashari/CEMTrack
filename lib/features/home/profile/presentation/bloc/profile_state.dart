import 'package:smart_emission_tracker/imports.dart';

import '../../../../auth/domain/entities/user_entity.dart';
import '../../../data/models/about_app_model_response.dart';

part 'profile_state.freezed.dart';

@freezed
abstract class ProfileState with _$ProfileState {
  const ProfileState._();

  const factory ProfileState({
    @Default(false) bool isLoading,
    @Default(false) bool isprofileUpdated,
    String? errorMessage,
    UserEntity? userData,
    AboutAppData? aboutApp,
  }) = _ProfileState;

  static ProfileState initial() => const ProfileState();
}
