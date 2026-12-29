# CEMTrack

**CEMTrack (Carbon Emission Track)** — aplikasi pelacak emisi kendaraan (CO₂, CH₄, N₂O) berbasis GPS, dengan panel admin dan laporan prediksi emisi. Monorepo berisi frontend **Flutter** (Android, iOS, dan Web), backend API **Laravel**, serta inference service **FastAPI**.

🌐 Produksi: **https://cemtrack.id** · Versi aplikasi: **1.7.1**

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
| [`SECURITY.md`](SECURITY.md) | Status terhadap OWASP Top 10:2025 dan CWE Top 25 2026, temuan audit, risiko yang tersisa |

## Cara Kerja Singkat

1. Pengguna login (email/password atau Google) dan memilih/menambah kendaraan (Bensin/Solar). Akun boleh mengaktifkan **autentikasi dua faktor** (passkey, OTP email, atau aplikasi autentikator TOTP); bagi yang tidak memilih, login berjalan seperti biasa. Login dari IP yang belum pernah dipakai akun itu otomatis ditandai dan diminta konfirmasi ("ini saya" atau amankan akun dengan mencabut sesi lain).
2. Pengguna menekan mulai perjalanan. Aplikasi melacak lokasi GPS (foreground service di Android), menghitung jarak, kecepatan, dan estimasi emisi CO₂/CH₄/N₂O selama perjalanan berlangsung.
3. Saat perjalanan dihentikan, hasilnya (jarak, durasi, emisi, titik GPS penuh, lokasi awal/akhir) dikirim ke API dan disimpan.
4. Pengguna melihat rekap emisi (harian/mingguan/bulanan), riwayat per-trip dengan preview rute, statistik per kendaraan, serta insight edukasi. Ringkasan statistik dan riwayat perjalanan dapat **diekspor ke PDF**. Riwayat Aktivitas pribadi (login, ubah password/MFA, ubah profil, dsb.) bisa dilihat di Pengaturan.
5. Admin/superadmin memantau seluruh aktivitas lewat panel terpisah: dashboard metrik agregat (termasuk grafik kunjungan/login harian), manajemen user (aktif/nonaktif, promosi role), manajemen kendaraan, konten (About, FAQ, tips, insight, kebijakan privasi), laporan berbasis prediksi, dan halaman Keamanan & Akses (kebijakan password/lockout, sesi aktif lintas pengguna, pemantauan percobaan login, log aktivitas keamanan).

## Yang Baru di 1.7.1

- **Anti GPS palsu.** Lokasi tiruan yang ditandai Android/iOS ditolak: pengukuran tidak bisa dimulai dengannya, dan titik palsu di tengah perjalanan tidak dihitung. Loncatan yang mustahil tidak menambah jarak, dan server menolak perjalanan yang tidak mungkin ditempuh kendaraan. Percobaannya terlihat admin di Keamanan & Akses.
- **Menu lebih jelas.** Halaman kerja ada di menu bawah atau sidebar; Profil, Pengaturan, dan Keluar ada di foto akun (di desktop, Profil dan Pengaturan ada di sidebar). Setiap fungsi hanya punya satu tempat.
- **Kode OTP bisa langsung diketik lagi** setelah kode yang salah.

## Yang Baru di 1.7.0

- **Ukur otomatis (Android).** Setelah diaktifkan, pengukuran mulai sendiri saat mobil atau motor melaju dan berakhir setelah parkir, juga dengan layar mati. Berjalan kaki dan bersepeda tidak dihitung. Bila aplikasi ditutup total, muncul notifikasi yang memulai pengukuran sekali ketuk.
- **Tampilan setelah masuk yang baru.** Satu set ikon di seluruh aplikasi, menu bawah melayang dengan tombol ukur di tengah, peta penuh dengan spidometer di layar pengukuran, dan rute dari mana ke mana di riwayat. Berlaku untuk pengguna dan admin.
- **Rute dan kecepatan tertinggi tersimpan.** Keduanya sebelumnya hilang sebelum terkirim, sehingga pratinjau rute memakai perkiraan jalan.

## Yang Baru di 1.6.0

- **Beranda dan grafik baru.** Beranda pengguna dan admin dibuka dengan pemandangan danau yang hidup, angka utama minggu ini, dan target. Grafik menampilkan data per hari; arahkan kursor, sentuh, atau pakai tombol panah untuk melihat nilainya.
- **Cuaca dan waktu yang nyata.** Cahaya berubah menurut jam dan cuaca. Saat hujan, kabut dan badai lampu mobil, gedung dan kapal menyala; badai mengencangkan dahan dan membesarkan ombak; bebek menepi saat malam dan hujan.
- **Masuk lebih nyaman di HP.** Halaman masuk muat satu layar, kode OTP diisi di satu kolom, dan tombol verifikasi tetap terlihat saat papan ketik terbuka.
- **Email bisa diuji.** `php artisan mail:test` menampilkan penyebab bila pengiriman gagal.

## Yang Baru di 1.5.0

- **Satu identitas.** Emblem dan tulisan CEMTrack (hijau `#148A2E` dan biru tua `#0B2347`, versi terangnya untuk latar gelap) memakai komponen yang sama di splash, header, sidebar, verifikasi, Tentang, PDF, dan email.
- **Pemandangan danau bergerak di HP.** Perahu, bebek, awan, dan daun digambar 30 fps. HP yang tidak kuat otomatis diturunkan sampai gambar diam. Gerakan berhenti saat keyboard terbuka, aplikasi di latar belakang, mode hemat data, atau "kurangi gerakan" aktif.
- **Login Google bisa dicoba di localhost** lewat server lokal yang meneruskan API (lihat [Development Cepat](#development-cepat)).
- **Pengerasan keamanan** setelah audit OWASP Top 10:2025 dan CWE Top 25 2026: reset password memakai token sekali pakai, kunci percobaan MFA, metadata lokasi dibuang dari foto, CSP web memblokir (lihat [`SECURITY.md`](SECURITY.md)).

> Reset password kini membutuhkan `reset_token`. APK di bawah 1.5.0 tidak bisa menyelesaikan "Lupa password" setelah backend ini terpasang; pengguna perlu memasang APK baru atau memakai web.

## Tech Stack

| Layer | Teknologi |
|---|---|
| Backend | Laravel 13, PHP 8.5 (image produksi), Laravel Sanctum, MariaDB 10.11 |
| Frontend | Flutter (Android, iOS, Web), BLoC/Cubit, GoRouter, GetIt, Dio, Freezed; dua bahasa (Indonesia dan Inggris) lewat `flutter gen-l10n` |
| Auth | Sanctum token; email/password, Google Sign-In (mode redirect di browser HP, tombol resmi inline di desktop); MFA opsional: passkey (WebAuthn), OTP email, atau aplikasi autentikator (TOTP via `spomky-labs/otphp`); OTP reset password; deteksi login tidak lazim berbasis riwayat IP |
| Peta | Geoapify Static Maps (preview rute), Nominatim/OSM (reverse geocoding), Google Maps (navigasi eksternal) |
| AI | FastAPI, NumPy, LSTM, N-BEATS; hanya dapat diakses internal oleh Laravel |
| Infrastruktur | VPS tunggal (IDCloudHost, AlmaLinux 10.2) menjalankan empat container Docker (nginx non-root 1.30, app php-fpm, MariaDB, AI service) dengan rootfs read-only dan `cap_drop: ALL`; SELinux enforcing di host, TLS 1.2/1.3 via Let's Encrypt (certbot di host), HSTS. Detail di [`deploy/docker/HARDENING.md`](deploy/docker/HARDENING.md) |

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
flutter run -d chrome --web-port=5001     # /api diteruskan ke produksi oleh web_dev_config.yaml

# Atau build rilis di alamat yang sama (paling mulus untuk menilai animasi)
flutter build web --release
dart run tool/local_server.dart            # http://localhost:5001

# AI service (terminal terpisah, dari root repo; opsional untuk laporan prediksi)
cd ai-service
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt
AI_INTERNAL_TOKEN=development-token .venv/bin/uvicorn app.main:app --port 8100
```

Frontend memakai `https://cemtrack.id/api`. Saat dibuka dari `localhost`, web memanggil `/api` di alamatnya sendiri dan server lokal meneruskannya, karena CORS produksi hanya mengizinkan domainnya sendiri. **Datanya tetap data produksi.** Untuk backend lokal:

- `flutter run`: ganti `target` di `frontend/web_dev_config.yaml` menjadi `http://127.0.0.1:8000/`
- build rilis: `dart run tool/local_server.dart --api=http://127.0.0.1:8000`

`network_conts.dart` tidak perlu diubah.

Lihat README masing-masing folder untuk detail konfigurasi (API key Geoapify, Firebase, dsb.), build release, dan skrip deploy ke server produksi.

## Testing

Hasil verifikasi terakhir (27 Desember 2026): **1.068 test lulus** (556 Flutter, 492 Laravel dengan 5.523 assertion, dan 30 AI service). `flutter analyze` bersih, Semgrep 0 temuan.

```bash
# Frontend
(cd frontend && flutter analyze && flutter test --coverage)

# Backend + feature/API test (membutuhkan MySQL/MariaDB cemtrack_test)
(cd backend && php artisan test)

# AI service (fuzz test butuh hypothesis: pip install -r requirements-dev.txt)
(cd ai-service && python3 -m unittest discover -s tests -v)
```

Test backend juga menjaga keamanan secara otomatis: setiap route diperiksa harus terautentikasi (atau terdaftar sebagai publik dan di-throttle), route admin harus menolak pengunjung dan user biasa, dan seluruh endpoint dipukul dengan input rusak untuk memastikan tidak ada respons 5xx.

**Fuzz testing** (input acak dan termutasi, seed tetap sehingga hasilnya bisa diulang): `backend/tests/Fuzz/` (API dan unggahan foto), `ai-service/tests/test_fuzz.py` (Hypothesis), dan `frontend/test/fuzz/` (parser JSON). Ulangi dengan seed lain: `FUZZ_SEED=123 FUZZ_ITER=10 php artisan test --testsuite=Fuzz`. Lihat [`SECURITY.md`](SECURITY.md).

## Keamanan di CI

- `.github/workflows/ci.yml`: gerbang deploy (test, `composer audit`, `npm audit`, `flutter analyze`, build image).
- `.github/workflows/security.yml` (non-blocking, tiap push, PR, dan Senin 03:00 WIB): Semgrep (PHP, Python, OWASP, aturan Flutter di `security/semgrep-flutter.yml`), gitleaks, pip-audit, OSV-Scanner, Trivy, zizmor, hadolint, SBOM CycloneDX, fuzz testing seed acak, pemeriksa EOL dan masa berlaku sertifikat, serta paket usang. Terjadwal/manual: OWASP ZAP baseline dan sslyze ke produksi.
- Semua aksi GitHub dikunci ke commit SHA, checkout memakai `persist-credentials: false`. Dependabot menjaga pembaruannya.
- Laporan proses: [`docs/Laporan-Microsoft-SDL-CEMTrack.pdf`](docs/Laporan-Microsoft-SDL-CEMTrack.pdf) (Microsoft SDL).

## Deploy

Produksi berjalan di Docker (`/opt/cemtrack-docker` di server `CEMTrack@<IP-SERVER>`), bukan lagi nginx/PHP-FPM langsung di host. Jalur utama: GitHub Actions, workflow **Deploy production** (manual, konfirmasi `DEPLOY`, hanya `main`, CI harus lulus, rollback otomatis); lihat [`deploy/docker/CICD.md`](deploy/docker/CICD.md). Cadangan dari Mac:

```bash
bash deploy/docker/deploy-backend.sh [ai]   # build image amd64, kirim, recreate app, migrate (ai = ikut layanan AI)
(cd frontend && ./deploy-web.sh)             # build web dan ganti frontend/build/web di server
(cd frontend && ./scripts/publish_apk.sh)    # APK (keystore hanya di Mac)
```

Jika `backend/.env` berubah, salin dulu ke `/opt/cemtrack-docker/backend/.env`. Skrip lama di `backend/` (`deploy-backend.sh`, `harden-server.sh`) hanya untuk rollback ke host lama dan butuh `LEGACY=1`. Detail deploy web ada di `frontend/README.md`; sejarah migrasi di [`deploy/docker/MIGRATION.md`](deploy/docker/MIGRATION.md).

## Koleksi API

Daftar endpoint yang selalu sinkron dengan kode ada di [`backend/DOKUMENTASI_API.md`](backend/DOKUMENTASI_API.md). Koleksi Postman di [`backend/postman/`](backend/postman/) (`chem_tack_full_api_collection.json` + `chem_tack_environment.json`) baru mencakup sebagian endpoint dan belum memuat MFA, passkey, atau endpoint baru lainnya.
