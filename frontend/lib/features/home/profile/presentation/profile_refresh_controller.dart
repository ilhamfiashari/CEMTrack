import 'package:smart_emission_tracker/imports.dart';

/// Sinyal global "data profil baru saja berubah" - didaftarkan sebagai
/// singleton di GetIt (pola yang sama seperti [NotificationBadgeController])
/// supaya SEMUA widget yang menampilkan data profil (avatar+nama di header
/// tiap tab, halaman Profil itu sendiri) langsung tahu untuk menarik ulang
/// data terbaru dari secure storage, dari mana pun update-nya dipicu.
///
/// Sebelumnya nama/foto profil bisa diedit lewat DUA jalur [ProfileBloc]
/// yang berbeda instance-nya (dialog dari halaman Profil, vs dialog dari
/// dropdown avatar header) - keduanya sama-sama berhasil menulis data baru
/// ke secure storage, tapi tidak pernah saling memberi tahu widget lain
/// yang sedang menampilkan versi lama (mis. avatar header masih pakai nama/
/// foto lama, atau sebaliknya halaman Profil tidak ikut ter-update kalau
/// yang diedit lewat dropdown header) - baru terlihat benar setelah hard
/// refresh (seluruh widget tree dibuat ulang dari nol). Increment [value]
/// ini setiap update profil berhasil, dan dengarkan di widget mana pun yang
/// menampilkan data profil untuk menarik ulang dari secure storage.
class ProfileRefreshController extends ValueNotifier<int> {
  ProfileRefreshController() : super(0);

  void bump() => value++;
}
