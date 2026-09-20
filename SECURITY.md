# Keamanan CEMTrack

Ringkasan audit terhadap daftar CWE utama (diperbarui 2026-09-20) dan langkah
pengerasan yang masih harus dijalankan di server.

## Status per CWE

| CWE | Risiko | Status | Bukti / catatan |
|---|---|---|---|
| 79 XSS | Aman | Blade selalu `{{ }}` (tidak ada `{!! !!}`); aplikasi Flutter menggambar di canvas; halaman HTML memakai CSP berbasis nonce | `SecurityHeadersTest` |
| 89 SQL Injection | Aman | Eloquent + parameter terikat; `selectRaw/whereRaw` hanya teks tetap atau `?` | tinjauan kode, fuzz `EndpointRobustnessTest` |
| 352 CSRF | Aman | API memakai Bearer token (bukan cookie); form web memakai `@csrf`; callback Google memakai double-submit cookie | `googleRedirect`, `reset-password.blade.php` |
| 862 / 863 / 284 / 639 Otorisasi | Aman | `auth:sanctum` di semua route non-publik; `AdminMiddleware` dijalankan SEBELUM route-model binding; kepemilikan objek diperiksa | `RouteSecurityInventoryTest`, `DataOwnershipTest`, `ObjectAuthorizationTest` |
| 306 Missing Authentication | Aman | 20 route publik didaftar eksplisit; route baru tanpa auth membuat test gagal | `RouteSecurityInventoryTest` |
| 434 File Upload | Aman | Hanya JPG/PNG, < 1 MB, dicek isi dengan `getimagesize`, nama acak, disajikan lewat route dengan daftar putih | `PhotoUpload`, `PhotoUploadTest` |
| 22 Path Traversal | Aman | `/api/media` hanya menerima direktori dari daftar putih dan `[A-Za-z0-9_-]+\.(jpg\|jpeg\|png)` | `SecurityHeadersTest` |
| 78 / 77 / 94 Injeksi perintah/kode | Aman | Tidak ada `exec/system/eval/proc_open` di kode aplikasi | grep kode |
| 502 Deserialisasi | Diperketat | Token email/reset dibaca tanpa objek (`allowed_classes: false`) dan wajib berbentuk `{user_id, expires}` | `SignedTokenHardeningTest` |
| 918 SSRF | Aman | Hanya dua tujuan tetap: `ipapi.co` (IP publik tervalidasi) dan Nominatim (koordinat numerik) | `LoginActivityLocationService`, `GeocodingService` |
| 20 Validasi input | Diperbaiki | Batas panjang ditambahkan (nama, email, password, OTP, token, FAQ, About, tracking); `per_page` dibatasi | `EndpointRobustnessTest` (2300+ permintaan, 0 respons 5xx) |
| 476 NULL dereference | Diperbaiki | `logout` tidak lagi memanggil `delete()` pada token `null` | `EndpointRobustnessTest` |
| 770 Tanpa batas | Diperbaiki | `per_page` maks. 100; `/api/media` dibatasi 300/menit/IP; login dibatasi per akun (10 kegagalan / 15 menit) selain per IP | `PaginationLimitsTest`, `LoginAccountThrottleTest` |
| 200 Kebocoran informasi | Diperbaiki sebagian | `APP_DEBUG=false`; `password`/`remember_token` disembunyikan; 404/403 seragam; `X-Powered-By` dihapus. Sisa: header `Server: nginx/1.14.1` (lihat langkah server) | `SecurityHeadersTest` |
| 787 / 125 / 120 / 121 / 122 / 416 Memori | Bukan kode aplikasi | PHP dan Dart aman-memori; risikonya ada di komponen native (nginx, PHP, OpenSSL, kernel) dan ditutup dengan **patch OS** | lihat "Langkah di server" |

Dependensi: `composer audit` dan `npm audit --omit=dev` bersih.

## Langkah di server (perlu dijalankan pemilik server)

1. **Patch OS** (temuan terbesar): AlmaLinux 8.10 punya sekitar 241 advisory keamanan
   yang belum ter-patch. Jalankan di jendela pemeliharaan:
   `dnf update --security -y` lalu reboot terjadwal jika kernel/openssl ikut berubah.
   Pertimbangkan `dnf module switch-to nginx:1.24` (paket 1.14 sudah lama).
2. **Pengerasan nginx/PHP**: `backend/harden-server.sh` (cadangan + rollback otomatis):
   menyembunyikan versi nginx, menambah `always` dan `Permissions-Policy`, mematikan
   `expose_php`. Opsi `BIND_IP_BLOCK_TO_LOOPBACK=1` menutup akses API lewat IP
   publik `http://103.247.10.78` (HTTP polos) sehingga hanya proxy internal yang bisa
   menjangkaunya.
3. **Kunci API Google**: `MAP_API_KEY` pernah ter-commit (file dihapus, tetapi masih
   ada di riwayat git). Cabut/rotasi di Google Cloud Console dan batasi kunci Firebase
   dan Maps berdasarkan referrer HTTP + API yang diizinkan.
4. **CSP untuk aplikasi web (Flutter)**: belum dipasang karena aplikasi memakai banyak
   origin eksternal (Google Identity, tile peta, Firebase). Pasang dulu sebagai
   `Content-Security-Policy-Report-Only`, kumpulkan pelanggaran, baru diberlakukan.

## Regresi

`RouteSecurityInventoryTest` menggagalkan build bila ada route baru tanpa
autentikasi, tanpa throttle (untuk route publik), atau route admin yang tidak
menolak pengunjung/user biasa.
