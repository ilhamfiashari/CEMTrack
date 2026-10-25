# Mode maintenance - panduan operasional

Fitur ini menutup aplikasi untuk pengguna biasa selama pemeliharaan. Admin tetap bisa masuk. Seluruh penegakan ada di
server; layar maintenance di aplikasi hanyalah cerminannya.

## Menyalakan
1. Login sebagai **superadmin** -> Pengaturan -> Data Aplikasi -> **Mode Maintenance**.
2. Pilih mulai sekarang atau jadwalkan, isi perkiraan selesai (atau pakai durasi cepat), tulis pesan singkat (opsional).
3. Konfirmasi. Maintenance berakhir **sendiri** begitu waktu selesai lewat; tombol "Akhiri Sekarang" mengakhirinya lebih awal.

Waktu selesai wajib diisi dan maksimal 14 hari ke depan, supaya maintenance tidak pernah lupa dimatikan.

## Yang terjadi selama aktif
| Hal | Perilaku |
| :--- | :--- |
| API (`/api/*`) untuk non-admin | 503 + `Retry-After`, badan `{"maintenance": true, ...}` |
| Login pengguna biasa | Ditolak 503 **sebelum** token dibuat (tidak ada sesi, tidak ada catatan login) |
| Login admin / superadmin | Normal |
| Unduhan APK (`/storage/downloads/cemtrack.apk`) | 503 untuk siapa pun; tombol APK juga disembunyikan di aplikasi |
| Token tidak valid/kedaluwarsa | 401 (bukan 503), supaya aplikasi mengarahkan ke login |
| Pemulihan password, logout | Tetap terbuka |

## Deploy saat maintenance
Urutan yang aman untuk perubahan besar: nyalakan maintenance -> deploy (`Deploy production`, target sesuai) -> uji sebagai
admin -> akhiri maintenance. Layar maintenance memuat ulang halaman web sendiri saat maintenance berakhir, sehingga versi
web terbaru ikut terpakai.

## Pengujian cepat setelah deploy fitur ini
1. Nyalakan maintenance 5 menit.
2. Jendela penyamaran: `cemtrack.id` harus menampilkan layar maintenance tanpa tombol APK.
3. `curl -skI https://cemtrack.id/storage/downloads/cemtrack.apk` -> `503`.
4. Login pengguna biasa -> ditolak; login admin -> berhasil.
5. "Akhiri Sekarang" -> layar maintenance hilang sendiri dalam <= 15 detik; APK kembali `200`.

## Memulihkan bila terkunci
Superadmin tetap bisa masuk, jadi biasanya cukup "Akhiri Sekarang". Bila panel tidak bisa dibuka, matikan lewat server:

```bash
cd /opt/cemtrack-docker
sudo docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env exec -T app \
  php artisan tinker --execute='App\Models\MaintenanceSetting::current()->update(["is_enabled" => false]); App\Models\MaintenanceSetting::forgetCache();'
```

## Konfigurasi nginx
`/storage/downloads/cemtrack.apk` diteruskan ke Laravel (`/api/downloads/cemtrack.apk`) yang membalas 503 atau
`X-Accel-Redirect: /_protected_downloads/cemtrack.apk`. `cemtrack.conf` tidak ikut deploy CI: salin manual, jalankan
`nginx -t` di container, lalu `restart nginx`. Lihat juga `HARDENING.md`.
