# CEMTrack Frontend

Aplikasi Flutter **CEMTrack (Carbon Emission Track)** — melacak emisi kendaraan (CO₂, CH₄, N₂O) secara real-time lewat GPS, dengan panel admin terintegrasi. Satu codebase untuk **Android** dan **Web**.

Produksi: **https://cemtrack.id** (web) — build Android didistribusikan sebagai APK (belum dipublikasikan ke Play Store).

Backend API: [`../backend`](../backend) (Laravel, lihat README di sana untuk endpoint & setup server).

## Tech Stack

- **Flutter** (SDK `>=3.3.4 <4.0.0`), Dart
- **flutter_bloc** — state management (BLoC untuk alur multi-event, Cubit untuk state sederhana)
- **go_router** — routing deklaratif
- **get_it** — dependency injection (`lib/injections.dart`)
- **dio** — HTTP client (+ `pretty_dio_logger` untuk debug)
- **freezed** / **json_serializable** — model immutable & (de)serialisasi JSON (jalankan build_runner setelah mengubah model, lihat di bawah)
- **firebase_core** / **firebase_auth** / **google_sign_in** — login sosial Google
- **geolocator** + **flutter_foreground_task** — pelacakan GPS trip berjalan sebagai foreground service Android (notifikasi persisten, tetap berjalan saat layar mati)
- **url_launcher** — buka Google Maps eksternal dari popup detail rute

## Arsitektur

Setiap fitur di `lib/features/<nama_fitur>/` mengikuti Clean Architecture dengan lapisan yang sama:

```
domain/        entity, repository interface, usecase
data/          model (freezed+json), datasource (remote/local), repository impl
presentation/  bloc/cubit, screen, widgets
```

- **DI**: semua bloc/cubit, repository, usecase, dan datasource didaftarkan di [`lib/injections.dart`](lib/injections.dart) lewat `get_it` (`sl<T>()`).
- **Routing**: [`lib/routes.dart`](lib/routes.dart) — semua rute dibungkus helper `_themed()` yang men-subscribe tiap layar ke `ThemeCubit` secara independen. Ini **wajib** karena `GoRouter` memasang setiap layar di `Navigator`-nya sendiri, sehingga perubahan tema di root (`BlocBuilder<ThemeCubit,...>` di `main.dart`) tidak otomatis menembus batas Navigator itu ke layar yang sudah aktif.
- **Tema**: `ThemeCubit.isDarkActive` adalah getter statis (bukan reactive) yang dipakai luas untuk pilihan warna manual. Konsekuensinya: widget mana pun yang di-instansiasi sebagai `const` di dalam subtree yang seharusnya rebuild saat tema berganti justru **di-skip** oleh Flutter (widget `const` selalu identik antar-build). Kalau menambah bagian UI baru yang baca `ThemeCubit.isDarkActive`, pastikan widget tersebut (dan seluruh leluhurnya sampai titik rebuild terdekat) **tidak** dipasang `const`.

## Struktur Fitur

| Folder (`lib/features/`) | Isi |
|---|---|
| `splash`, `landing`, `auth` | Splash screen, landing, login/register/lupa password (OTP)/verifikasi email |
| `choose_vehicle`, `input_vehicle_data`, `add_vehicle` | Alur wajib pilih/tambah kendaraan pertama kali |
| `home/dashboard` | Layar utama: mulai/hentikan tracking trip (GPS live, foreground service), kirim hasil ke `chem-track` |
| `home/history` | "Rekap Emisi Kendaraan" — ringkasan Bensin/Diesel, tren mingguan, insight, daftar trip terbaru |
| `home/profile`, `home/notification` | Profil user, notifikasi (berbasis riwayat trip) |
| `trip_detail` | Popup "Rute Perjalanan" per-trip: statistik + **preview gambar statis** rute (Geoapify Static Maps API) + tombol buka di Google Maps eksternal (lihat catatan di bawah) |
| `vehicle_history` | Detail kendaraan: ringkasan + tabel riwayat trip berpaginasi dengan filter tanggal |
| `weekly_report`, `emission_insight`, `faq` | Laporan mingguan, insight edukasi, FAQ |
| `admin/*` | Panel admin: dashboard metrik, manajemen user & kendaraan, laporan AI, kelola FAQ/about/insight — hanya untuk `role: admin`/`superadmin` |

## Catatan Desain Penting

- **Preview rute BUKAN peta interaktif.** Percobaan menanam `flutter_osm_plugin` gagal konsisten (blank/crash) baik di web maupun APK release Android. Solusinya: gambar PNG statis dari Geoapify (polyline + marker digambar server-side), plus tombol "Buka di Google Maps" untuk navigasi sungguhan. Kalau suatu saat ingin coba peta interaktif lagi, uji dulu secara menyeluruh di **release mode** APK asli (bukan cuma debug/web), karena masalahnya sebelumnya tidak muncul di semua target build.
- **Base URL API berbeda per platform** (`lib/core/constants/network_conts.dart`): web memakai `https://cemtrack.id/api`, sedangkan Android native memakai `http://103.247.10.78/api` (IP server langsung, HTTP polos) — bukan salah ketik, ini kondisi yang sudah ada; perhatikan saat mengubah konfigurasi jaringan.
- Field baru dari API yang sifatnya tambahan sebaiknya dideklarasikan `@Default([])`/nullable di model Freezed, bukan `required` — riwayat proyek ini pernah crash karena frontend sudah expect field baru sebelum backend selesai deploy.

## Setup Lokal

```bash
flutter pub get

# Setelah mengubah file yang pakai @freezed / @JsonSerializable:
dart run build_runner build --delete-conflicting-outputs
```

Jalankan sebagai web (dipakai untuk testing cepat tanpa build APK):

```bash
flutter run -d web-server --web-port 8765 --web-hostname 0.0.0.0
# buka http://localhost:8765
```

Jalankan di device/emulator Android:

```bash
flutter run -d <device_id>
```

### Konfigurasi yang perlu diisi sendiri

- **Firebase**: `lib/firebase_options.dart` di-generate lewat `flutterfire configure` — perlu project Firebase sendiri untuk login Google berfungsi.
- **Geoapify API key**: `CommonConstants.geoapifyApiKey` (`lib/core/constants/common_constants.dart`) — free tier 3.000 kredit/hari, dipakai render preview rute statis.
- **Google Sign-In server client ID**: `CommonConstants.googleServerClientId`.

## Build Release

```bash
# Android (APK terpisah per arsitektur - lebih kecil daripada satu APK universal)
flutter build apk --release --split-per-abi
# hasil: build/app/outputs/flutter-apk/app-{armeabi-v7a,arm64-v8a,x86_64}-release.apk
# arm64-v8a untuk mayoritas HP modern

# Web
flutter build web --release
```

## Deploy Web ke Produksi

```bash
./deploy-web.sh
```

Script ini menjalankan `flutter build web --release`, mengirim hasilnya lewat SSH ke server (`root@103.247.10.78`), memasangnya menggantikan `/var/www/CEMTrack/frontend/build/web` (dengan backup otomatis ke `/root/cemtrack_web_backup_<timestamp>.tar.gz`), lalu verifikasi `https://cemtrack.id/` merespons 200.

> Setelah deploy web, lakukan **hard refresh** (Cmd+Shift+R) di browser — Flutter web memasang service worker yang cache aset lama secara agresif.

APK release didistribusikan manual (sideload) — tidak ada langkah "deploy" otomatis untuk Android; cukup bagikan file APK hasil build di atas. Saat menguji APK baru di HP yang sudah pernah pasang versi sebelumnya, **tutup penuh aplikasi lama dari recent-apps** sebelum membuka yang baru, supaya tidak menguji proses lama yang masih tersisa di memori.

## Testing

```bash
flutter analyze
flutter test
```
