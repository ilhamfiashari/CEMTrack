# CEMTrack Frontend

Aplikasi Flutter **CEMTrack (Carbon Emission Track)** — melacak emisi kendaraan (CO₂, CH₄, N₂O) secara real-time lewat GPS, dengan panel admin terintegrasi. Satu codebase untuk **Android, iOS, dan Web**.

Versi: **1.7.0** (`pubspec.yaml`: `1.7.0+10`). Produksi: **https://cemtrack.id** (web). Build Android didistribusikan sebagai APK dan build iOS dipasang melalui Xcode/provisioning developer; aplikasi belum dipublikasikan ke Play Store atau App Store.

Backend API: [`../backend`](../backend) (Laravel, lihat README di sana untuk endpoint & setup server).

## Tech Stack

- **Flutter** (SDK `>=3.3.4 <4.0.0`), Dart
- **flutter_bloc** — state management (BLoC untuk alur multi-event, Cubit untuk state sederhana)
- **go_router** — routing deklaratif
- **get_it** — dependency injection (`lib/injections.dart`)
- **dio** — HTTP client (+ `pretty_dio_logger` untuk debug)
- **freezed** / **json_serializable** — model immutable & (de)serialisasi JSON (jalankan build_runner setelah mengubah model, lihat di bawah)
- **firebase_core** / **firebase_auth** / **google_sign_in** — login sosial Google
- **Passkey (WebAuthn)** — jembatan JS di `web/passkey.js` dipanggil lewat `dart:js_interop` (`lib/core/security/passkey_platform_*.dart`); hanya tersedia di web pada browser modern
- **pdf** + **printing** — ekspor PDF (statistik dan riwayat perjalanan)
- **flutter_localizations** / **intl** — dua bahasa (Indonesia `app_id.arb` sebagai template, Inggris `app_en.arb`); hasil generate ada di `lib/l10n/generated/` dan ikut di-commit
- **geolocator** + **flutter_foreground_task** — pelacakan GPS dan komunikasi task; foreground service persisten terutama digunakan di Android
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
| `splash`, `landing`, `auth` | Splash, onboarding, login/register/lupa password (OTP)/verifikasi email. `auth/presentation/mfa` = pengaturan MFA dan dialog kode OTP email saat login; `auth/presentation/passkey` = pendaftaran passkey |
| `choose_vehicle`, `input_vehicle_data`, `add_vehicle` | Alur wajib pilih/tambah kendaraan pertama kali |
| `home/auto_drive` | Pengukuran otomatis saat berkendara (Android): sensor gerak (`DriveDetection.kt`) dan kecepatan GPS mengenali awal perjalanan, parkir mengakhirinya |
| `home/dashboard`, `home/overview` | Layar utama: mulai/hentikan tracking trip (GPS live, foreground service), kirim hasil ke `chem-track`; ringkasan beranda |
| `home/history` | "Riwayat Perjalanan": daftar berpaginasi dengan filter, pager ringkas, dan **Export PDF** perjalanan sesuai filter aktif |
| `home/statistics` | Statistik per kendaraan dan **Export PDF** ringkasan |
| `home/vehicles`, `vehicle_history` | Kendaraan Saya dan detail histori per kendaraan |
| `home/profile`, `home/notification` | Profil user (termasuk riwayat aktivitas login), notifikasi |
| `settings` | Pengaturan (akun, MFA, preferensi, ekspor riwayat, tentang) |
| `trip_detail` | Popup "Rute Perjalanan": statistik + **preview gambar statis** rute (Geoapify) + tombol buka di Google Maps |
| `weekly_report`, `emission_insight`, `eco_tips`, `faq`, `privacy_policy` | Laporan mingguan, insight, tips ramah lingkungan, FAQ, kebijakan privasi |
| `admin/*` | Panel admin: dashboard, manajemen user & kendaraan, laporan AI, kelola FAQ/about/insight/tips/kebijakan privasi, pengaturan — hanya untuk `role: admin`/`superadmin` |

Komponen bersama ada di `lib/core/widgets` (mis. `MiniStatCard` + `StatCardGrid`, `CopyrightOverlay`).

## Catatan Desain Penting

- **Preview rute BUKAN peta interaktif.** Percobaan menanam `flutter_osm_plugin` gagal konsisten (blank/crash) baik di web maupun APK release Android. Solusinya: gambar PNG statis dari Geoapify (polyline + marker digambar server-side), plus tombol "Buka di Google Maps" untuk navigasi sungguhan. Kalau suatu saat ingin coba peta interaktif lagi, uji dulu secara menyeluruh di **release mode** APK asli (bukan cuma debug/web), karena masalahnya sebelumnya tidak muncul di semua target build.
- **Base URL API dan foto** dikonfigurasikan di `lib/core/constants/network_conts.dart`. Alamatnya `https://cemtrack.id`, kecuali halaman dibuka dari `localhost`: web memakai asalnya sendiri dan server lokal (`web_dev_config.yaml` atau `tool/local_server.dart`) meneruskan `/api` dan `/storage`. Backend lokal dipilih di server itu, bukan di kode.
- **Login Google di web** menyesuaikan perangkat (`buildGoogleWebButton`): di **desktop** tombol Google resmi tampil langsung di halaman (satu klik, pilih akun di popup Google); di **browser HP** (Android/iOS) memakai tombol Flutter yang membuka popup berisi tombol Google resmi dalam mode *redirect*, karena popup Google gagal di Chrome Android ("document is not focused") dan sering diblokir di Safari. Setelah memilih akun, Google mengarahkan ke `/login?google_redirect_code=...`; router (`guardRedirect`) mengirim splash/landing langsung ke login bila kode itu ada, lalu `LoginScreen` menukarnya menjadi sesi dan menghapus kode dari URL.
- **MFA opsional**: akun yang tidak memilih MFA login seperti biasa. Bila memilih OTP email, repository login menampilkan `EmailOtpLoginDialog` (lewat `rootNavigatorKey`) sebelum menyimpan token; pilihan diatur di Pengaturan → Autentikasi Dua Faktor (`MfaSettingsDialog`).
- **Teks tidak boleh terpotong**: kartu statistik (`MiniStatCard`), ubin ringkasan, dan tabel membungkus teks alih-alih memakai `maxLines: 1` + ellipsis; `StatCardGrid` menyamakan tinggi kartu dalam satu baris. Jangan menambah pembatasan satu baris pada teks yang informatif (label, nilai, alamat). Item dropdown boleh tetap satu baris.
- **Label hak cipta** "© <tahun> CEMTrack" dipasang sekali lewat `CopyrightOverlay` di `MaterialApp.router(builder:)` (pojok kiri bawah semua layar). Di layout HP ia menyisihkan pita 22 px lewat `MediaQuery.padding`, jadi layar baru otomatis ikut naik tanpa perubahan apa pun.
- **Ekspor PDF** memakai `Printing.sharePdf` (unduh file di web, lembar bagikan di native). Jangan memakai `Printing.layoutPdf`: dialog cetaknya mudah diblokir browser HP.
- **Plugin web terdaftar**: cache registrant di `.dart_tool/flutter_build/<hash>/web_plugin_registrant.dart` pernah usang dan tidak memuat plugin `printing`, sehingga Export PDF gagal (`MissingPluginException`) di semua browser web. `deploy-web.sh` sekarang berhenti bila jumlah plugin terdaftar tidak sama dengan yang dikenali Flutter; perbaikannya: hapus folder `.dart_tool/flutter_build/<hash>` yang dimaksud lalu build ulang.
- **Foto profil dan kendaraan** menerima JPG/JPEG/PNG dengan ukuran kurang dari 1 MiB (1.048.576 byte). Path foto `/storage/...` dari API dinormalisasi ke `/api/media/...` agar respons gambar mendapat CORS, termasuk saat frontend dan backend lokal memakai port berbeda. Foto pengganti mendapat nama file baru dan memicu pembaruan data profil/kendaraan setelah disimpan.
- Field baru dari API yang sifatnya tambahan sebaiknya dideklarasikan `@Default([])`/nullable di model Freezed, bukan `required` — riwayat proyek ini pernah crash karena frontend sudah expect field baru sebelum backend selesai deploy.

## Setup Lokal

```bash
flutter pub get

# Setelah mengubah file yang pakai @freezed / @JsonSerializable:
dart run build_runner build --delete-conflicting-outputs
```

> **Native assets**: pada mesin dev ini `flutter config --enable-native-assets` **harus aktif** untuk `flutter run` web/desktop dan `flutter test` (paket `objective_c` mewajibkannya). Untuk build/signing **iOS**, matikan dengan `flutter config --no-enable-native-assets`, jika tidak framework stub bertanda tangan ad-hoc membuat aplikasi langsung crash di iPhone. Ini pengaturan global mesin, jadi periksa sebelum berpindah target.

Setelah mengubah teks di `lib/l10n/*.arb`, regenerasi terjemahan dengan `flutter gen-l10n`.

Jalankan sebagai web (dipakai untuk testing cepat tanpa build APK):

```bash
flutter run -d chrome --web-port=5001
```

Untuk preview build rilis pada `http://localhost:5001` (jauh lebih andal daripada server debug DDC yang kadang tidak menampilkan apa pun setelah koneksi pertama), hentikan server development sebelum membangun ulang agar berkas debug dan rilis tidak tercampur:

```bash
flutter build web --release
dart run tool/local_server.dart            # --port=5001 --api=https://cemtrack.id
```

Backend lokal dijalankan dari direktori `backend` pada terminal terpisah:

```bash
php artisan serve --host=127.0.0.1 --port=8000
```

Jalankan di device/emulator Android:

```bash
flutter run -d <device_id>
```

Jalankan di iPhone yang terhubung:

```bash
flutter devices
flutter run -d <ios_device_id>

# Build yang lebih representatif untuk pemakaian tanpa debugger
flutter run --release -d <ios_device_id>
```

### Konfigurasi yang perlu diisi sendiri

- **Firebase**: `lib/firebase_options.dart`, `ios/Runner/GoogleService-Info.plist`, dan konfigurasi Android harus berasal dari project Firebase yang sama.
- **Google Sign-In iOS**: nilai `REVERSED_CLIENT_ID` dari `GoogleService-Info.plist` harus terdaftar pada `CFBundleURLSchemes` di `ios/Runner/Info.plist`.
- **Geoapify API key**: `CommonConstants.geoapifyApiKey` (`lib/core/constants/common_constants.dart`) — free tier 3.000 kredit/hari, dipakai render preview rute statis.
- **Google Sign-In server client ID**: `CommonConstants.googleServerClientId`.

Untuk physical iPhone, aktifkan **Developer Mode** dan percayai developer profile di **Settings → General → VPN & Device Management**. Instalasi development mempunyai masa berlaku mengikuti provisioning profile.

## Build Release

```bash
# Android (APK terpisah per arsitektur - lebih kecil daripada satu APK universal)
flutter build apk --release --split-per-abi
# hasil: build/app/outputs/flutter-apk/app-{armeabi-v7a,arm64-v8a,x86_64}-release.apk
# arm64-v8a untuk mayoritas HP modern

# Web
flutter build web --release

# iOS (memerlukan macOS + Xcode dan signing team yang valid)
flutter build ios --release
```

### Unduh APK dari Halaman Login

Halaman login (khusus web, disembunyikan di iOS dan di aplikasi native) memiliki tombol **Aplikasi Android** yang membuka dialog petunjuk lalu mengunduh `https://cemtrack.id/storage/downloads/cemtrack.apk` (`NetworkConsts.androidApkUrl`).

```bash
./scripts/publish_apk.sh               # build rilis (obfuscated) + unggah ke server
./scripts/publish_apk.sh --skip-build  # unggah APK yang sudah dibuat
```

Skrip mengunggah `cemtrack.apk` dan `cemtrack.apk.sha256` ke `backend/storage/app/public/downloads/` di server (tidak lewat git). Folder `build/debug-symbols/` tidak pernah diunggah. Catatan: build rilis saat ini masih ditandatangani dengan debug keystore (`android/app/build.gradle.kts`); pengguna hanya bisa memperbarui APK di atas instalasi lama jika keystore yang sama dipakai, dan APK ini belum layak untuk Google Play sebelum keystore rilis dibuat.

## Deploy Web ke Produksi

```bash
./deploy-web.sh
```

Script ini menjalankan `flutter build web --release`, memeriksa bahwa semua plugin web terdaftar, mengirim hasilnya lewat SSH ke server (`CEMTrack@<IP-SERVER>`, lewat `sudo bash` karena user login bukan root), memasangnya menggantikan `/var/www/CEMTrack/frontend/build/web` (dengan backup otomatis ke `/root/cemtrack_web_backup_<timestamp>.tar.gz` dan pemulihan label SELinux otomatis), lalu verifikasi `https://cemtrack.id/` merespons 200.

Sebelum deploy, pastikan `network_conts.dart` menunjuk ke `https://cemtrack.id/api` dan `git status` bersih (build web memakai isi working tree, bukan commit).

> Setelah deploy web, lakukan **hard refresh** (Cmd+Shift+R) di browser — Flutter web memasang service worker yang cache aset lama secara agresif.

**Jaringan ke VPS lambat/putus-putus**: `deploy-web.sh` mengirim seluruh build (±20 MB terkompres) dan bisa menggantung. Alternatifnya kirim hanya selisih file lewat staging (pasang HANYA bila `rsync` sukses penuh):

```bash
H=CEMTrack@<IP-SERVER>
SSHO="ssh -o ServerAliveInterval=5 -o ServerAliveCountMax=6 -o ConnectTimeout=30 -o IPQoS=none -o KexAlgorithms=curve25519-sha256"
$SSHO $H 'rm -rf ~/web-stage && sudo cp -a /var/www/CEMTrack/frontend/build/web ~/web-stage && sudo chown -R CEMTrack:CEMTrack ~/web-stage'
rsync -e "$SSHO" -rz --checksum --delete --exclude=.DS_Store --exclude='._*' --partial --timeout=60 build/web/ $H:~/web-stage/   # ulangi sampai sukses
$SSHO $H 'tar -C ~/web-stage -czf - . | sudo bash /var/www/CEMTrack/frontend/deploy-frontend-apply.sh && rm -rf ~/web-stage'
```

> Dipindah dari `/root/web-stage` (host lama, akses `root@` langsung) ke `~/web-stage` milik `CEMTrack` (host baru, non-root + sudo) — urutan ini belum benar-benar diuji ulang sejak migrasi server, jadi coba dulu di momen santai sebelum diandalkan saat jaringan darurat.

APK release didistribusikan manual (sideload) — tidak ada langkah "deploy" otomatis untuk Android; cukup bagikan file APK hasil build di atas. Saat menguji APK baru di HP yang sudah pernah pasang versi sebelumnya, **tutup penuh aplikasi lama dari recent-apps** sebelum membuka yang baru, supaya tidak menguji proses lama yang masih tersisa di memori.

## Testing

```bash
flutter analyze
flutter test --coverage --reporter expanded
```

Hasil verifikasi terakhir (27 Des 2026): **546 test lulus**, `flutter analyze` bersih. Ada test untuk kartu statistik (dua bahasa, enam lebar layar), pager, dialog MFA/TOTP/peringatan login tidak lazim, guard router, label hak cipta, parser entity, grafik dashboard admin, dan layar riwayat/Pengaturan/admin; `test/fuzz/` memberi JSON acak ke parser respons server (seed tetap; ulangi dengan `flutter test test/fuzz --dart-define=FUZZ_SEED=123`); alur tracking GPS dan sebagian BLoC/datasource masih minim. (Angka line coverage terakhir yang tercatat: 35,63% dari 23.004 baris yang dimuat test — perlu dihitung ulang kalau butuh angka terbaru, `flutter test --coverage` tidak dijalankan ulang di tiap sesi.)

Catatan menulis test widget: layar yang punya animasi berulang (indikator muat, carousel) tidak pernah "settle", jadi pakai beberapa `tester.pump(...)` alih-alih `pumpAndSettle()`; dan daftarkan stub yang dibutuhkan di GetIt (lihat `test/helpers/widget_test_helper.dart`).

Jika ikon iOS masih menampilkan versi lama setelah aset AppIcon berubah, hapus aplikasi dari iPhone sebelum memasang build baru karena SpringBoard menyimpan cache ikon.
