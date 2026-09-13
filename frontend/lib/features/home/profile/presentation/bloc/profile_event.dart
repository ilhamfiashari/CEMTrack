import 'package:smart_emission_tracker/imports.dart';

part 'profile_event.freezed.dart';

@freezed
class ProfileEvent with _$ProfileEvent {
  const factory ProfileEvent.getProfileData() = _GetProfileData;

  const factory ProfileEvent.updateProfile({
    required String name,
    // XFile OBJEK langsung, bukan cuma String path - di web, XFile.path
    // adalah blob: URL yang cuma valid sementara di sesi picker itu
    // sendiri; membangun XFile baru dari path string saja lewat rantai
    // Bloc->UseCase->Repository->DataSource (seperti sebelumnya) berisiko
    // gagal diam-diam (nama file hilang, jadi validasi backend bisa
    // menolak tanpa pesan error yang jelas terlihat). Meneruskan XFile asli
    // apa adanya (sama seperti alur unggah foto kendaraan yang sudah
    // terbukti berhasil) menghindari masalah ini sama sekali.
    XFile? photo,
    String? phone,
    String? dateOfBirth,
    String? gender,
    String? address,
  }) = _UpdateProfile;

  const factory ProfileEvent.getAbout() = _FetchAbout;
}
