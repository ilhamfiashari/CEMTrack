# CEMTrack

**CEMTrack (Carbon Emission Track)** — aplikasi pelacak emisi kendaraan (CO₂, CH₄, N₂O) berbasis GPS, dengan panel admin dan laporan prediksi emisi. Monorepo berisi frontend **Flutter** (Android, iOS, dan Web), backend API **Laravel**, serta inference service **FastAPI**.

🌐 Produksi: **https://cemtrack.id** · Versi aplikasi: **1.3.0**

## Struktur Repo

```
CEMTrack/
├── frontend/    Flutter app (Android, iOS, Web)
├── backend/     Laravel API (Sanctum, MySQL)
├── ai-service/  FastAPI inference (LSTM dan N-BEATS)
└── SECURITY.md  Hasil audit keamanan dan langkah pengerasan server
```

Dokumentasi setup, arsitektur, dan cara deploy masing-masing ada di dalam tiap folder:

| Dokumen | Isi |
|---|---|
| [`backend/README.md`](backend/README.md) | Setup, fitur, model data, test, deploy backend |
| [`backend/DOKUMENTASI_API.md`](backend/DOKUMENTASI_API.md) | Daftar seluruh endpoint (dibangkitkan dari route), alur login/MFA, payload |
| [`frontend/README.md`](frontend/README.md) | Setup, arsitektur, catatan desain, build dan deploy web |
| [`frontend/DOKUMENTASI_PENGEMBANGAN.md`](frontend/DOKUMENTASI_PENGEMBANGAN.md) | Panduan teknis pengembangan Flutter |
| [`ai-service/README.md`](ai-service/README.md) | Inference LSTM/N-BEATS, autentikasi internal, deploy |
| [`SECURITY.md`](SECURITY.md) | Status per CWE, temuan audit, langkah pengerasan server |

## Cara Kerja Singkat

1. Pengguna login (email/password atau Google) dan memilih/menambah kendaraan (Bensin/Solar). Akun boleh mengaktifkan **autentikasi dua faktor** (passkey atau OTP email); bagi yang tidak memilih, login berjalan seperti biasa.
2. Pengguna menekan mulai perjalanan. Aplikasi melacak lokasi GPS (foreground service di Android), menghitung jarak, kecepatan, dan estimasi emisi CO₂/CH₄/N₂O selama perjalanan berlangsung.
3. Saat perjalanan dihentikan, hasilnya (jarak, durasi, emisi, titik GPS penuh, lokasi awal/akhir) dikirim ke API dan disimpan.
4. Pengguna melihat rekap emisi (harian/mingguan/bulanan), riwayat per-trip dengan preview rute, statistik per kendaraan, serta insight edukasi. Ringkasan statistik dan riwayat perjalanan dapat **diekspor ke PDF**.
5. Admin/superadmin memantau seluruh aktivitas lewat panel terpisah: dashboard metrik agregat, manajemen user (aktif/nonaktif, promosi role), manajemen kendaraan, konten (About, FAQ, tips, insight, kebijakan privasi), dan laporan berbasis prediksi.

## Tech Stack

| Layer | Teknologi |
|---|---|
| Backend | Laravel 13, PHP 8.3, Laravel Sanctum, MySQL |
| Frontend | Flutter (Android, iOS, Web), BLoC/Cubit, GoRouter, GetIt, Dio, Freezed; dua bahasa (Indonesia dan Inggris) lewat `flutter gen-l10n` |
| Auth | Sanctum token; email/password, Google Sign-In (mode redirect di browser HP, tombol resmi inline di desktop); MFA opsional: passkey (WebAuthn) atau OTP email; OTP reset password |
| Peta | Geoapify Static Maps (preview rute), Nominatim/OSM (reverse geocoding), Google Maps (navigasi eksternal) |
| AI | FastAPI, NumPy, LSTM, N-BEATS; hanya dapat diakses internal oleh Laravel |
| Infrastruktur | VPS tunggal (`103.247.10.78`, AlmaLinux 8) menjalankan backend + web build di belakang nginx (TLS 1.2/1.3, HSTS) |

## Development Cepat

```bash
# Backend
cd backend
composer install && cp .env.example .env && php artisan key:generate
touch database/database.sqlite   # atau konfigurasi MySQL di .env
php artisan migrate --seed
php artisan serve

# Frontend (terminal terpisah, dari root repo)
cd frontend
flutter pub get
flutter run -d web-server --web-port 8765 --web-hostname 0.0.0.0

# AI service (terminal terpisah, dari root repo; opsional untuk laporan prediksi)
cd ai-service
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
AI_INTERNAL_TOKEN=development-token .venv/bin/uvicorn app.main:app --port 8100
```

Frontend memakai `https://cemtrack.id/api` secara bawaan. Untuk menguji terhadap backend lokal, arahkan `baseUrl` di `frontend/lib/core/constants/network_conts.dart` ke `http://127.0.0.1:8000/api` sementara, dan **kembalikan sebelum commit atau deploy**.

Lihat README masing-masing folder untuk detail konfigurasi (API key Geoapify, Firebase, dsb.), build release, dan skrip deploy ke server produksi.

## Testing

Hasil verifikasi terakhir: **491 test lulus** (171 Flutter, 307 Laravel dengan 1.125 assertion, dan 13 AI service).

```bash
# Frontend
(cd frontend && flutter analyze && flutter test --coverage)

# Backend + feature/API test (membutuhkan MySQL cemtrack_test)
(cd backend && php artisan test)

# AI service
(cd ai-service && python3 -m unittest discover -s tests -v)
```

Test backend juga menjaga keamanan secara otomatis: setiap route diperiksa harus terautentikasi (atau terdaftar sebagai publik dan di-throttle), route admin harus menolak pengunjung dan user biasa, dan seluruh endpoint dipukul dengan input rusak untuk memastikan tidak ada respons 5xx. Lihat [`SECURITY.md`](SECURITY.md).

## Deploy

```bash
# Setelah commit + push ke main
ssh root@103.247.10.78 "bash /var/www/CEMTrack/backend/deploy-backend.sh"   # git pull, composer, migrate
(cd frontend && ./deploy-web.sh)                                              # build web + pasang ke server
```

Detail, termasuk cara mengirim web saat koneksi ke VPS lambat, ada di `frontend/README.md`. Pengerasan nginx/PHP: `backend/harden-server.sh` (lihat `SECURITY.md`).

## Koleksi API

Daftar endpoint yang selalu sinkron dengan kode ada di [`backend/DOKUMENTASI_API.md`](backend/DOKUMENTASI_API.md). Koleksi Postman di [`backend/postman/`](backend/postman/) (`chem_tack_full_api_collection.json` + `chem_tack_environment.json`) baru mencakup sebagian endpoint dan belum memuat MFA, passkey, atau endpoint baru lainnya.
