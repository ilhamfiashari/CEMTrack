# CEMTrack

**CEMTrack (Carbon Emission Track)** — aplikasi pelacak emisi kendaraan (CO₂, CH₄, N₂O) berbasis GPS, dengan panel admin untuk memantau seluruh pengguna & kendaraan. Monorepo berisi backend **Laravel** dan frontend **Flutter** (Android + Web).

🌐 Produksi: **https://cemtrack.id**

## Struktur Repo

```
CEMTrack/
├── backend/    Laravel API (Sanctum, MySQL) - lihat backend/README.md
└── frontend/   Flutter app - Android & Web - lihat frontend/README.md
```

Dokumentasi setup, arsitektur, dan cara deploy masing-masing ada di README di dalam tiap folder:

- [`backend/README.md`](backend/README.md)
- [`frontend/README.md`](frontend/README.md)

## Cara Kerja Singkat

1. Pengguna memilih/menambah kendaraan (Bensin/Solar), lalu menekan mulai perjalanan di aplikasi.
2. Aplikasi melacak lokasi GPS sebagai foreground service Android, menghitung jarak, kecepatan, dan estimasi emisi CO₂/CH₄/N₂O selama perjalanan berlangsung.
3. Saat perjalanan dihentikan, hasilnya (jarak, durasi, emisi, titik GPS penuh, lokasi awal/akhir) dikirim ke API dan disimpan.
4. Pengguna bisa melihat rekap emisi (harian/mingguan/bulanan), riwayat per-trip lengkap dengan preview rute, serta insight edukasi seputar emisi.
5. Admin/superadmin memantau seluruh aktivitas lewat panel terpisah: dashboard metrik agregat, manajemen user (aktif/nonaktif, promosi role), manajemen kendaraan, dan laporan berbasis prediksi.

## Tech Stack

| Layer | Teknologi |
|---|---|
| Backend | Laravel 13, PHP 8.3, Laravel Sanctum, MySQL |
| Frontend | Flutter, BLoC/Cubit, GoRouter, GetIt, Dio, Freezed |
| Auth | Sanctum token (email/password + OTP reset) & Google Sign-In (Firebase) |
| Peta | Geoapify Static Maps (preview rute), Nominatim/OSM (reverse geocoding), Google Maps (navigasi eksternal) |
| Infrastruktur | VPS tunggal (`103.247.10.78`) menjalankan backend + web build di belakang nginx |

## Development Cepat

```bash
# Backend
cd backend
composer install && cp .env.example .env && php artisan key:generate
touch database/database.sqlite   # atau konfigurasi MySQL di .env
php artisan migrate --seed
php artisan serve

# Frontend (di terminal terpisah)
cd frontend
flutter pub get
flutter run -d web-server --web-port 8765 --web-hostname 0.0.0.0
```

Lihat README masing-masing folder untuk detail konfigurasi (API key Geoapify, Firebase, dsb.), build release, dan skrip deploy ke server produksi.

## Testing API

Koleksi Postman lengkap (seluruh endpoint, contoh body & query param) tersedia di [`backend/postman/`](backend/postman/) — import `chem_tack_full_api_collection.json` beserta `chem_tack_environment.json`.
