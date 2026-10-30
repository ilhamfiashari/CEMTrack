# Keamanan CEMTrack

Ringkasan audit terhadap daftar CWE utama (diperbarui 2026-10-30) dan
langkah pengerasan yang tersisa. Kondisi server dan container ada di
[`deploy/docker/HARDENING.md`](deploy/docker/HARDENING.md); kerangka prosesnya di
`docs/Laporan-Microsoft-SDL-CEMTrack.pdf`.

## Status per CWE

| CWE | Risiko | Status | Bukti / catatan |
|---|---|---|---|
| 79 XSS | Aman | Blade selalu `{{ }}` (tidak ada `{!! !!}`); aplikasi Flutter menggambar di canvas; halaman HTML memakai CSP berbasis nonce | `SecurityHeadersTest` |
| 89 SQL Injection | Aman | Eloquent + parameter terikat; `selectRaw/whereRaw` hanya teks tetap atau `?` | tinjauan kode, fuzz `EndpointRobustnessTest` |
| 352 CSRF | Aman | API memakai Bearer token (bukan cookie); form web memakai `@csrf`; callback Google memakai double-submit cookie | `googleRedirect`, `reset-password.blade.php` |
| 862 / 863 / 284 / 639 Otorisasi | Aman | `auth:sanctum` di semua route non-publik; `AdminMiddleware` dijalankan SEBELUM route-model binding; kepemilikan objek diperiksa | `RouteSecurityInventoryTest`, `DataOwnershipTest`, `ObjectAuthorizationTest` |
| 306 Missing Authentication | Aman | Route publik didaftar eksplisit (`PUBLIC_ROUTES`); route baru tanpa auth membuat test gagal | `RouteSecurityInventoryTest` |
| 434 File Upload | Aman | JPG/PNG (WEBP bila diaktifkan admin), < 1 MB, dicek `getimagesize` dan magic number, nama acak, disajikan lewat route dengan daftar putih | `PhotoUpload`, `PhotoUploadTest`, `UploadFuzzTest` |
| 22 Path Traversal | Aman | `/api/media` hanya menerima direktori dari daftar putih dan `[A-Za-z0-9_-]+\.(jpg\|jpeg\|png)` | `SecurityHeadersTest` |
| 78 / 77 / 94 Injeksi perintah/kode | Aman | Tidak ada `exec/system/eval/proc_open` di kode aplikasi | grep kode |
| 502 Deserialisasi | Diperketat | Token email/reset dibaca tanpa objek (`allowed_classes: false`) dan wajib berbentuk `{user_id, expires}` | `SignedTokenHardeningTest` |
| 918 SSRF | Aman | Hanya dua tujuan tetap: `ipapi.co` (IP publik tervalidasi) dan Nominatim (koordinat numerik) | `LoginActivityLocationService`, `GeocodingService` |
| 20 Validasi input | Diperbaiki | Batas panjang ditambahkan (nama, email, password, OTP, token, FAQ, About, tracking); `per_page` dibatasi | `EndpointRobustnessTest` (2300+ permintaan, 0 respons 5xx), fuzz acak `backend/tests/Fuzz` |
| 476 NULL dereference | Diperbaiki | `logout` tidak lagi memanggil `delete()` pada token `null` | `EndpointRobustnessTest` |
| 770 Tanpa batas | Diperbaiki | `per_page` maks. 100; `/api/media` dibatasi 300/menit/IP; login dibatasi per akun (10 kegagalan / 15 menit) selain per IP | `PaginationLimitsTest`, `LoginAccountThrottleTest` |
| 200 Kebocoran informasi | Diperbaiki | `APP_DEBUG=false`; `password`/`remember_token` disembunyikan; 404/403 seragam; `X-Powered-By` dihapus. `server_tokens off` di nginx; fuzz memeriksa tidak ada stack trace atau path server di respons | `SecurityHeadersTest` |
| 787 / 125 / 120 / 121 / 122 / 416 Memori | Bukan kode aplikasi | PHP dan Dart aman-memori; risikonya ada di komponen native (nginx, PHP, OpenSSL, kernel) dan ditutup dengan **patch OS** | lihat "Yang masih terbuka" dan `deploy/docker/HARDENING.md` |

Dependensi: `composer audit` dan `npm audit --omit=dev` bersih; Dependabot, OSV-Scanner, Trivy, dan pemeriksa EOL
(`security/check_eol.py`) berjalan di CI.

## Pemindaian otomatis (`.github/workflows/security.yml`)

SAST (Semgrep dengan aturan Flutter buatan sendiri di `security/semgrep-flutter.yml`, Veracode bila secret diisi),
pemindaian rahasia (gitleaks), dependensi (pip-audit, OSV), image dan repo (Trivy), keamanan workflow (zizmor),
Dockerfile (hadolint), SBOM, fuzz testing, DAST pasif (ZAP baseline) dan TLS (sslyze) ke produksi, serta pemeriksa
EOL. Semua non-blocking sampai temuan awal bersih. Aksi GitHub dikunci ke SHA.

**Fuzz testing** (30 Okt 2026) menemukan dan menutup enam cacat: 500 pada `POST /api/login` bila `id_token` berupa array,
500 pada `/notifications/{id}/read` dengan ID non-angka, offset meluap pada `?page=` raksasa, 500 pada aturan `exists`
dengan input array, AI service membalas `null` (NaN) untuk angka ekstrem, dan AI service 500 untuk `Infinity` karena
respons 422 menyalin input.

## Yang masih terbuka

1. **Kunci Google Cloud lama**: `MAP_API_KEY` pernah ter-commit (`lib/core/constants/private_consts.dart`, commit awal
   `1ef6d11`). Berkas dihapus tetapi kunci masih terbaca di riwayat git. Cabut/rotasi atau batasi di Google Cloud
   Console (referrer/aplikasi + API), lalu abaikan sidik jarinya di `.gitleaksignore` (sudah disiapkan, dikomentari).
2. **CSP aplikasi web (Flutter)**: masih `Content-Security-Policy-Report-Only` di nginx. Kumpulkan pelanggaran lalu
   ganti ke mode memblokir (lihat `deploy/docker/HARDENING.md`).
3. **Veracode** menunggu secret `VERACODE_API_ID` dan `VERACODE_API_KEY`; DAST terautentikasi belum ada.
4. Belum ada fitur hapus akun dan ekspor data oleh pengguna; cakupan tes frontend masih rendah.

Yang sudah selesai dan tidak lagi perlu dijalankan manual: patch OS (`dnf-automatic`, kernel terbaru), nginx non-root
1.30 dengan `server_tokens off`, SSH hanya kunci, firewalld, dan container `read_only` + `cap_drop: ALL`.

## Regresi

`RouteSecurityInventoryTest` menggagalkan build bila ada route baru tanpa
autentikasi, tanpa throttle (untuk route publik), atau route admin yang tidak
menolak pengunjung/user biasa. `backend/tests/Fuzz` menggagalkan build bila input acak menghasilkan 5xx,
kebocoran internal, atau akses terlarang.
