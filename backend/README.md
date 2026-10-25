# CEMTrack Backend

API Laravel untuk **CEMTrack (Carbon Emission Track)** — aplikasi pelacak emisi kendaraan (CO₂, CH₄, N₂O) berbasis GPS. Backend ini melayani aplikasi mobile/web Flutter di [`../frontend`](../frontend) dan panel admin di dalamnya.

Produksi: **https://cemtrack.id** (API di `https://cemtrack.id/api`)

## Tech Stack

- **Laravel 13** (PHP ^8.3)
- **Laravel Sanctum** — autentikasi token (Bearer) untuk API, dipakai mobile & web
- **web-auth/webauthn-lib** — passkey (WebAuthn) sebagai faktor kedua; **google/auth** — verifikasi ID token Google di server
- **MySQL** (produksi) / **SQLite** (default lokal via `.env.example`)
- **Nominatim/OpenStreetMap** — reverse geocoding gratis (nama lokasi dari lat/lng)
- **FastAPI AI service** — inference LSTM/N-BEATS melalui koneksi internal dan token bersama
- **Versi aplikasi**: 1.4.3 (data "Tentang Aplikasi" di tabel `abouts`, lihat catatan migrasi di bawah)

## Struktur Fitur

Seluruh endpoint didefinisikan di [`routes/api.php`](routes/api.php) dan diimplementasikan di `app/Http/Controllers/Api/`:

| Controller | Tanggung jawab |
|---|---|
| `AuthController` | Register, login (email/password dan Google ID token), callback redirect Google, verifikasi email, lupa password via OTP, ganti password/profil, riwayat login sendiri. Login dibatasi per IP **dan per akun**; setiap login dinilai `LoginAnomalyService` dan ditandai kalau IP-nya belum pernah dipakai akun itu |
| `MfaController` | MFA opsional: status, pilih metode (`off` / `passkey` / `email_otp` / `totp`), kode konfirmasi email, dan langkah kedua login lewat OTP email |
| `PasskeyController` | Pendaftaran, daftar, hapus, dan verifikasi passkey (WebAuthn) |
| `SecurityAlertController` | Peringatan "login tidak lazim" milik akun sendiri: lihat login yang ditandai dan belum direspons, konfirmasi (`confirm`) atau amankan akun dengan mencabut semua sesi lain (`secure`) |
| `SessionController` | Heartbeat sesi (menahan batas idle) |
| `ActivityLogController` | Riwayat Aktivitas milik akun sendiri (login/logout, ubah password/MFA, ubah profil, kelola kendaraan, dsb.), plus endpoint untuk klien melaporkan aktivitas lokal (tema/bahasa/satuan, ekspor PDF) |
| `AdminSecurityController` | Halaman admin "Keamanan & Akses": ringkasan jumlah user per role, sesi aktif lintas pengguna (+ cabut sesi), riwayat percobaan login (berhasil/gagal), kebijakan keamanan dinamis (panjang password, lockout, idle timeout, anjuran 2FA admin), dan feed aktivitas keamanan |
| `AdminDashboardVisitsController` | Grafik jumlah kunjungan (total login & user unik per hari/bulan) untuk dashboard admin, dihitung dari `login_logs` |
| `ChemTrackingController` | Simpan hasil tracking trip (`chem-track`), detail rute, daftar trip (`trips`), riwayat harian/mingguan/bulanan/tahunan, rekap emisi, ringkasan per kendaraan |
| `VehicleController` | CRUD kendaraan milik user (foto JPG/PNG < 1 MB) |
| `NotificationController` | Notifikasi berbasis riwayat trip (list, unread count, tandai dibaca) |
| `MediaController` | Menyajikan foto publik (`/api/media/{directory}/{filename}`) dengan daftar putih direktori dan nama file |
| `GeocodingController` | Reverse-geocode satu titik koordinat |
| `QuestionController` / `AboutController` / `EmissionInsightController` / `EcoTipController` / `PrivacyPolicyController` | Konten FAQ, tentang aplikasi, insight, tips ramah lingkungan, dan kebijakan privasi |
| `AdminController` | Dashboard metrik, manajemen user (aktif/nonaktif, promosi/demosi role, riwayat login & trip) |
| `AdminVehicleController` | Manajemen kendaraan sisi admin |
| `PredictionController` | Data mentah dan laporan prediksi melalui AI inference service |

Service: `MfaService` (OTP email & TOTP, kode email di-HMAC, batas percobaan), `PasskeyService` (ceremony WebAuthn), `GoogleIdTokenVerifier`, `GeocodingService`, `LoginActivityLocationService` (IP → kota/negara via ipapi.co, cache 30 hari), `LoginAnomalyService` (bandingkan IP login baru dengan riwayat akun), `ActivityLogService` (satu titik tulis Riwayat Aktivitas). Helper: `App\Support\Pagination` (ukuran halaman selalu 1-100) dan `App\Support\PhotoUpload`.

Middleware kustom (`app/Http/Middleware/`): `admin` dan `superadmin` menjaga seluruh grup route `/admin/*` dan **dijalankan sebelum route-model binding**; `SecurityHeaders` menambah header keamanan (CSP, `nosniff`, `no-store` untuk API) ke semua respons. Endpoint publik (`register`, `login`, OTP, MFA, passkey, media, dst.) dibatasi `throttle` per-IP untuk mencegah brute force. Daftar lengkap endpoint: [`DOKUMENTASI_API.md`](DOKUMENTASI_API.md).

## Model Data Inti

- `User` — punya `role` (`user` / `admin` / `superadmin`, di-set lewat assignment atribut langsung, **bukan** mass-assignment), `is_active`, dan `mfa_method` (`null` = MFA nonaktif, `passkey`, `email_otp`, atau `totp`; juga di-set langsung, bukan mass-assignment). `totp_secret` disimpan terenkripsi (cast `encrypted`) dan baru terisi setelah kode pertama dikonfirmasi
- `Passkey` — kredensial WebAuthn milik user (hanya kunci publik dan counter)
- `Vehicle` — kendaraan milik user (`fuel_type`: Bensin/Solar, `plate_number`, `status`); `year` dan `engine_capacity` di-cast ke integer
- `ChemTracking` — satu baris per trip: jarak, durasi, CO₂/CH₄/N₂O, `traffic_condition`, opsional `start_lat/lng`, `end_lat/lng`, `route_points` (array titik GPS penuh, untuk preview rute), `avg_speed`, `max_speed`
- `Question` / `About` / `EmissionInsight` / `EcoTip` / `PrivacyPolicy` — konten yang dikelola admin. `About` menyimpan riwayat: setiap simpan menambah baris baru dan yang **terbaru** dipakai aplikasi
- `LoginLog` — riwayat login BERHASIL per user (IP, lokasi, user agent, `token_id` sesi Sanctum, waktu), plus `is_unusual`/`risk_level`/`reviewed_at`/`reviewed_action` dari `LoginAnomalyService`
- `LoginAttempt` — SEMUA percobaan login (berhasil & gagal, termasuk ke email tak terdaftar) untuk pemantauan brute force
- `ActivityLog` — Riwayat Aktivitas lintas jenis (login/logout, ubah password/MFA/profil, kelola kendaraan/user, dan aktivitas yang dilaporkan klien seperti ganti tema/bahasa)
- `SecurityPolicy` — kebijakan keamanan dinamis (panjang password minimum, batas & lockout percobaan login, idle timeout sesi, anjuran 2FA admin); pola *append-only* sama seperti `About`, baris terbaru yang berlaku

## Setup Lokal

```bash
composer install
cp .env.example .env
php artisan key:generate

# Default .env.example pakai SQLite - cukup buat filenya:
touch database/database.sqlite
# Atau ganti DB_CONNECTION=mysql + isi DB_HOST/DB_DATABASE/DB_USERNAME/DB_PASSWORD di .env

php artisan migrate --seed
php artisan serve
```

`php artisan migrate --seed` menjalankan seeder di `database/seeders/` (`AdminSeeder`, `VehicleSeeder`) yang membuat akun admin awal — cek isi seeder untuk kredensial default sebelum dipakai.

### Konfigurasi email (opsional, untuk verifikasi email & OTP lupa password)

Isi `MAIL_*` di `.env` (SMTP) — tanpa ini, endpoint `register`/`forgot-password` tetap sukses menyimpan data tapi pengiriman email akan gagal secara silent (dicatat ke log, tidak menggagalkan request).

### Konfigurasi autentikasi

```dotenv
GOOGLE_CLIENT_ID=...                 # audience ID token Google
SANCTUM_EXPIRATION_MINUTES=43200     # umur token (30 hari)
SANCTUM_IDLE_TIMEOUT_MINUTES=120     # token menganggur > 2 jam dicabut
WEBAUTHN_RP_ID=cemtrack.id           # domain passkey
WEBAUTHN_ORIGINS=https://cemtrack.id
```

Login MFA memakai `mfa_token` sekali pakai; OTP email berlaku 10 menit dengan jeda kirim ulang 60 detik. Rincian alur ada di [`DOKUMENTASI_API.md`](DOKUMENTASI_API.md) bagian 3.

### Konfigurasi AI service

```dotenv
AI_INFERENCE_URL=http://127.0.0.1:8100
AI_INFERENCE_TOKEN=token-yang-sama-dengan-ai-service
```

Port AI service tidak boleh diekspos ke internet. Nilai `AI_INFERENCE_TOKEN` harus sama dengan `AI_INTERNAL_TOKEN` pada service FastAPI. Lihat [`../ai-service/README.md`](../ai-service/README.md).

## Testing API

Import koleksi Postman yang sudah lengkap (semua endpoint di `routes/api.php`, termasuk contoh body & query param):

- `postman/chem_tack_full_api_collection.json`
- `postman/chem_tack_environment.json` (variable `base_url` default ke `http://127.0.0.1:8000`, `token` diisi manual setelah login)

Dokumentasi naratif tambahan ada di [`DOKUMENTASI_API.md`](DOKUMENTASI_API.md).

Test suite PHPUnit:

```bash
php artisan test
```

Test otomatis menggunakan **MySQL**, bukan SQLite, karena migration dan beberapa query agregasi memakai fitur MySQL. Persiapan satu kali:

```bash
brew services start mysql
mysql -u root -e "CREATE DATABASE cemtrack_test"
php artisan test
```

Hasil verifikasi terakhir: **354 test lulus, 1.269 assertions** (unit + feature/API). Beberapa suite keamanan menjaga regresi secara otomatis:

- `RouteSecurityInventoryTest` — setiap route non-publik wajib `auth:sanctum`, route publik wajib di-throttle, route admin menolak pengunjung (401) dan user biasa (403).
- `EndpointRobustnessTest` — seluruh endpoint dipukul dengan ID aneh, payload rusak, tipe data salah, dan string raksasa (2.300+ permintaan): tidak boleh ada respons 5xx.
- `ObjectAuthorizationTest`, `DataOwnershipTest`, `AccessControlTest` — akses lintas pengguna (IDOR) dan hak akses admin.
- `LoginAccountThrottleTest`, `PaginationLimitsTest`, `SecurityHeadersTest`, `SignedTokenHardeningTest` — pembatasan percobaan login per akun, batas `per_page`, header keamanan/path traversal, dan token email/reset.

Untuk menghasilkan line coverage backend, pasang PCOV atau Xdebug terlebih dahulu; environment saat laporan terakhir dibuat belum menyediakan driver coverage tersebut.

## Deploy ke Produksi

Server: `CEMTrack@103.250.11.63` (IDCloudHost, AlmaLinux 10.2, SELinux enforcing). Login sebagai user non-root `CEMTrack` dengan sudo tanpa password — **bukan** `root@` langsung seperti host lama. Backend berkepemilikan `root:nginx` (kecuali `storage`/`bootstrap/cache` yang `nginx:nginx` supaya PHP-FPM bisa menulis), jadi `git pull`/`composer install` butuh ganti kepemilikan sementara ke `CEMTrack`:

```bash
ssh CEMTrack@103.250.11.63 '
  sudo chown -R CEMTrack:CEMTrack /var/www/CEMTrack
  cd /var/www/CEMTrack && git pull
  cd backend && composer install --no-dev --optimize-autoloader --no-interaction
  php artisan migrate --force

  sudo chown -R root:nginx /var/www/CEMTrack/backend
  sudo chown -R nginx:nginx /var/www/CEMTrack/backend/storage /var/www/CEMTrack/backend/bootstrap/cache
  sudo chmod 640 /var/www/CEMTrack/backend/.env
  sudo chown -R nginx:nginx /var/www/CEMTrack/frontend
  # SELinux: label harus dipulihkan setelah operasi file mentah di atas,
  # kalau tidak PHP-FPM (domain nginx) ditolak baca/tulis storage/cache.
  sudo restorecon -R /var/www/CEMTrack/backend/storage /var/www/CEMTrack/backend/bootstrap/cache

  php artisan config:clear
  php artisan route:clear
'
```

`deploy-backend.sh` di folder ini masih ditulis untuk pola `root@` lama (tidak ada langkah ganti kepemilikan/`restorecon` di atas) — **jangan dipakai langsung** di server baru sampai diperbarui; jalankan urutan manual di atas, atau sesuaikan skripnya dulu.

Catatan: berkas di `storage/app/public` diabaikan git (`.gitignore` berisi `*`). Berkas baru di sana (mis. `branding/cemtrack-logo-email.png`) harus ditambahkan dengan `git add -f`.

**Mode maintenance**: migrasi `2026_10_25_010000_create_maintenance_settings_table` (satu baris pengaturan). Ditegakkan di server oleh middleware `EnforceMaintenance` dan `AuthController::completeLogin`; dikontrol superadmin dari panel admin (Pengaturan > Data Aplikasi). Lihat `DOKUMENTASI_API.md` bagian "Mode maintenance".

**Migrasi versi aplikasi**: `2026_09_20_130000_set_about_version_to_1_3_0`, `2026_10_18_030000_set_about_version_to_1_4_1`, `2026_10_22_010000_set_about_version_to_1_4_2`, dan `2026_10_24_010000_set_about_version_to_1_4_3` menambahkan baris `abouts` terbaru (menyalin nama dan deskripsi terbaru) tiap kali versi aplikasi naik, sama seperti yang dilakukan CMS admin saat menyimpan. Keduanya aman diulang dan tidak melakukan apa pun bila tabel kosong.

### Pengerasan server

`harden-server.sh` juga masih ditulis untuk `root@103.247.10.78` (host lama) — perlu disesuaikan ke pola sudo di atas sebelum dipakai di server baru. Isinya: menyembunyikan versi nginx, menambah header `always`/`Permissions-Policy`, dan mematikan `expose_php`, dengan cadangan dan rollback otomatis. Opsi `BIND_IP_BLOCK_TO_LOOPBACK=1` menutup akses API lewat IP publik. Patch OS dan langkah lain ada di [`../SECURITY.md`](../SECURITY.md).

## Keamanan (ringkasan)

Hasil audit lengkap (status per CWE, bukti test, temuan) ada di [`../SECURITY.md`](../SECURITY.md). Inti yang perlu dipertahankan saat menambah kode:

- **Setiap route baru** harus berada di grup `auth:sanctum` (atau didaftarkan eksplisit sebagai publik di `RouteSecurityInventoryTest`) dan, bila publik, diberi `throttle`.
- Login dibatasi per IP **dan per akun** (10 kegagalan / 15 menit). `role`, `is_active`, dan `mfa_method` **tidak pernah** mass-assignable — selalu di-set eksplisit.
- Kepemilikan resource (`Vehicle`, `ChemTracking`, `Passkey`) selalu divalidasi terhadap `user_id` yang login; ID orang lain dijawab 403/404.
- Setiap field teks divalidasi dengan batas panjang, dan `per_page` lewat `Pagination::perPage()` (maks. 100).
- Foto: hanya JPG/PNG < 1 MB, isi berkas dicek; disajikan lewat `/api/media` dengan daftar putih nama file.
- Token email/reset dibaca tanpa deserialisasi objek; kode OTP disimpan sebagai HMAC dengan batas percobaan.
- Endpoint reverse-geocode dibatasi `throttle:20,1` untuk menjaga kuota gratis Nominatim/OSM.
