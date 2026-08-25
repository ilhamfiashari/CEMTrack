# CEMTrack Backend

API Laravel untuk **CEMTrack (Carbon Emission Track)** — aplikasi pelacak emisi kendaraan (CO₂, CH₄, N₂O) berbasis GPS. Backend ini melayani aplikasi mobile/web Flutter di [`../frontend`](../frontend) dan panel admin di dalamnya.

Produksi: **https://cemtrack.id** (API di `https://cemtrack.id/api`)

## Tech Stack

- **Laravel 13** (PHP ^8.3)
- **Laravel Sanctum** — autentikasi token (Bearer) untuk API, dipakai mobile & web
- **MySQL** (produksi) / **SQLite** (default lokal via `.env.example`)
- **Nominatim/OpenStreetMap** — reverse geocoding gratis (nama lokasi dari lat/lng)
- **FastAPI AI service** — inference LSTM/N-BEATS melalui koneksi internal dan token bersama

## Struktur Fitur

Seluruh endpoint didefinisikan di [`routes/api.php`](routes/api.php) dan diimplementasikan di `app/Http/Controllers/Api/`:

| Controller | Tanggung jawab |
|---|---|
| `AuthController` | Register, login (manual & social Google/Facebook), verifikasi email, lupa password via OTP, ganti password |
| `ChemTrackingController` | Simpan hasil tracking trip (`chem-track`), detail rute per-trip, riwayat harian/mingguan/bulanan/tahunan, rekap emisi & tren |
| `VehicleController` | CRUD kendaraan milik user |
| `NotificationController` | Notifikasi berbasis riwayat trip (list, unread count, tandai dibaca) |
| `GeocodingController` | Reverse-geocode satu titik koordinat |
| `QuestionController` / `AboutController` / `EmissionInsightController` | Konten FAQ, tentang aplikasi, dan insight edukasi emisi |
| `AdminController` | Dashboard metrik, manajemen user (aktif/nonaktif, promosi/demosi role, riwayat login & trip) |
| `AdminVehicleController` | Manajemen kendaraan sisi admin |
| `PredictionController` | Data mentah dan laporan prediksi melalui AI inference service |

Middleware kustom: `admin` dan `superadmin` (lihat `app/Http/Middleware/`) menjaga seluruh grup route `/admin/*`, plus beberapa endpoint publik (`register`, `login`, OTP, dst.) dibatasi `throttle` per-IP untuk mencegah brute force.

## Model Data Inti

- `User` — punya `role` (`user` / `admin` / `superadmin`, di-set lewat assignment atribut langsung, **bukan** mass-assignment) dan `is_active`
- `Vehicle` — kendaraan milik user (`fuel_type`: Bensin/Solar, `plate_number`, `status`)
- `ChemTracking` — satu baris per trip: jarak, durasi, CO₂/CH₄/N₂O, `traffic_condition`, opsional `start_lat/lng`, `end_lat/lng`, `route_points` (array titik GPS penuh, untuk preview rute), `avg_speed`, `max_speed`
- `Question` / `About` / `EmissionInsight` — konten statis yang dikelola admin
- `LoginLog` — riwayat login per user (IP, user agent, waktu)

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

Hasil verifikasi terakhir: **186 test lulus, 445 assertions**, mencakup unit test dan feature/API test. Dari 50 operasi route API, 33 sudah tersentuh automated test dan 17 masih menjadi gap.

Untuk menghasilkan line coverage backend, pasang PCOV atau Xdebug terlebih dahulu; environment saat laporan terakhir dibuat belum menyediakan driver coverage tersebut.

## Deploy ke Produksi

Server: `103.247.10.78` (akses SSH `root@103.247.10.78`, kunci sudah terpasang di mesin dev).

```bash
ssh root@103.247.10.78 "bash /var/www/CEMTrack/backend/deploy-backend.sh"
```

Script ini (`deploy-backend.sh`) melakukan: `git pull` → `composer install --no-dev` → `php artisan migrate --force` → bersihkan cache config/route → perbaiki ownership file ke user `nginx`. Jalankan **setelah** commit+push perubahan backend ke `main`.

## Keamanan (ringkasan)

- Semua endpoint publik autentikasi (`register`, `login`, `forgot-password`, dst.) dibatasi `throttle` per-IP.
- `role` user **tidak pernah** mass-assignable — selalu di-set eksplisit di controller untuk mencegah privilege escalation lewat request body.
- Endpoint FAQ (`POST`/`DELETE /question`) dan seluruh grup `/admin/*` dijaga middleware `admin`/`superadmin`.
- Kepemilikan resource (`Vehicle`, `ChemTracking`) selalu divalidasi terhadap `user_id` yang login sebelum baca/ubah/hapus — bukan sekadar lookup ID.
- Endpoint reverse-geocode dibatasi `throttle:20,1` untuk menjaga kuota gratis Nominatim/OSM.
