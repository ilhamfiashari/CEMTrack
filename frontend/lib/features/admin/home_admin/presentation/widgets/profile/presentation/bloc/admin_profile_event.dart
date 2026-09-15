import 'package:smart_emission_tracker/imports.dart';

part 'admin_profile_event.freezed.dart';

@freezed
class AdminProfileEvent with _$AdminProfileEvent {
  const factory AdminProfileEvent.getUserData() = _GetUserData;

  // XFile objek langsung, bukan String path - lihat komentar serupa di
  // ProfileEvent.updateProfile (shared/user-facing) untuk alasannya.
  //
  // phone/dateOfBirth/gender/address ditambahkan supaya form ini punya
  // field yang sama persis dengan Edit Profile sisi User - sebelumnya
  // admin cuma bisa mengubah nama & foto, field lain di profilnya tidak
  // pernah bisa diisi sama sekali dari UI manapun.
  const factory AdminProfileEvent.updateProfile({
    required String name,
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) = _UpdateProfile;
}
