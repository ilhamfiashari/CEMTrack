import 'package:smart_emission_tracker/features/auth/domain/entities/user_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

part 'admin_profile_state.freezed.dart';

@freezed
abstract class AdminProfileState with _$AdminProfileState {
  const factory AdminProfileState({
    @Default(false) bool isLoading,
    @Default(false) bool isProfileUpdated,
    UserEntity? userData,
    String? errorMessasge,
  }) = _AdminProfileState;

  static AdminProfileState initial() => const AdminProfileState();
}
