import 'package:smart_emission_tracker/imports.dart';

part 'admin_profile_event.freezed.dart';

@freezed
class AdminProfileEvent with _$AdminProfileEvent {
  const factory AdminProfileEvent.getUserData() = _GetUserData;

  // XFile objek langsung, bukan String path - lihat komentar serupa di
  // ProfileEvent.updateProfile (shared/user-facing) untuk alasannya.
  const factory AdminProfileEvent.updateProfile(
      {required String name, XFile? photo}) = _UpdateProfile;
}
