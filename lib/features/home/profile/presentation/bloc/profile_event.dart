import 'package:smart_emission_tracker/imports.dart';

part 'profile_event.freezed.dart';

@freezed
class ProfileEvent with _$ProfileEvent {
  const factory ProfileEvent.getProfileData() = _GetProfileData;

  const factory ProfileEvent.updateProfile(
      {required String name, String? photoPath}) = _UpdateProfile;

  const factory ProfileEvent.getAbout() = _FetchAbout;
}
