import 'package:smart_emission_tracker/imports.dart';

part 'admin_profile_event.freezed.dart';

@freezed
class AdminProfileEvent with _$AdminProfileEvent {
  const factory AdminProfileEvent.getUserData() = _GetUserData;

  const factory AdminProfileEvent.updateProfile(
      {required String name, String? photoPath}) = _UpdateProfile;
}
