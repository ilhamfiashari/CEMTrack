# Dokumentasi API Backend CEMTrack

Spesifikasi API backend **CEMTrack (Carbon Emission Track)** untuk pengembang yang mengintegrasikan atau berkontribusi pada codebase. Tabel endpoint di bagian 5 dibangkitkan dari daftar route sebenarnya (`php artisan route:list`, 87 route), jadi selalu sinkron dengan kode.

- Produksi: **https://cemtrack.id/api**
- Ringkasan keamanan dan hasil audit: [`../SECURITY.md`](../SECURITY.md)

---

## 1. Stack Teknologi & Persyaratan Sistem

- **Framework**: Laravel 13, PHP ^8.3
- **Autentikasi**: Laravel Sanctum (Bearer token) + MFA opsional (passkey WebAuthn atau OTP email)
- **Database**: MySQL (produksi dan test) / SQLite (bawaan lokal)
- **Timezone**: `Asia/Jakarta` (WIB)
- **Base URL lokal**: `http://127.0.0.1:8000` (produksi `https://cemtrack.id`)

---

## 2. Setup & Instalasi Lokal

1. Masuk ke direktori backend: `cd backend`
2. `composer install`
3. `cp .env.example .env && php artisan key:generate`
4. `php artisan migrate --seed` (SQLite: `touch database/database.sqlite` dulu)
5. `php artisan storage:link` (berkas foto)
6. `php artisan serve`

Variabel lingkungan penting (lihat `.env.example`): `SANCTUM_EXPIRATION_MINUTES` (umur token, bawaan 30 hari), `SANCTUM_IDLE_TIMEOUT_MINUTES` (batas menganggur, bawaan 120), `GOOGLE_CLIENT_ID`, `WEBAUTHN_RP_ID` / `WEBAUTHN_ORIGINS`, `AI_INFERENCE_URL` / `AI_INFERENCE_TOKEN`, dan `MAIL_*`.

---

## 3. Mekanisme Autentikasi

Endpoint terproteksi menerima header:

```http
Authorization: Bearer <access_token>
Accept: application/json
Content-Type: application/json
```

Token berlaku 30 hari dan dicabut otomatis setelah menganggur melebihi batas idle (klien menjaga sesi dengan `POST /api/session/heartbeat`).

### 3.1 Login

- **Email/password**: `auth_type: normal` (bawaan).
- **Google**: `auth_type: google` dengan `id_token` Google. Server memverifikasi tanda tangan, audience, issuer, dan kedaluwarsa; email dan identitas TIDAK dipercaya dari body.
- **Web browser HP**: tombol Google memakai mode redirect. Google memanggil `POST /api/google/redirect` (dilindungi double-submit cookie `g_csrf_token`), lalu browser diarahkan ke `/login?google_redirect_code=<kode 64 karakter>`. Kode hanya berlaku 2 menit dan sekali pakai; klien menukarnya lewat `POST /api/login` dengan `id_token: "redirect.<kode>"`.

### 3.2 MFA opsional (langkah kedua login)

MFA hanya berlaku bagi akun yang memilihnya (`mfa_method` di tabel `users`; kosong = tidak ada MFA). Bila akun memakai MFA, `POST /api/login` (dan penukaran kode redirect Google) membalas **HTTP 202**, bukan token:

```json
{
  "mfa_required": true,
  "mfa_method": "email_otp",
  "mfa_token": "<43 karakter, berlaku sesuai WEBAUTHN_CHALLENGE_TTL_SECONDS>",
  "email_hint": "il**@gmail.com",
  "resend_after_seconds": 60,
  "message": "Masukkan kode verifikasi yang dikirim ke email Anda."
}
```

- `mfa_method: "email_otp"`: `POST /api/mfa/email/verify` `{"mfa_token", "code"}` (kode 6 digit, berlaku 10 menit, 5 kali salah menghanguskan kode); kirim ulang lewat `POST /api/mfa/email/resend` `{"mfa_token"}` (jeda 60 detik). Sukses membalas objek login biasa (`access_token`, `user`).
- `mfa_method: "passkey"`: `POST /api/passkeys/login/options` `{"mfa_token"}` lalu `POST /api/passkeys/login/verify` `{"mfa_token", "credential"}` (WebAuthn, user verification wajib).

### 3.3 Mengatur MFA (akun sudah login)

| Aksi | Request |
| :--- | :--- |
| Lihat status | `GET /api/mfa` -> `{method: off|passkey|email_otp, passkey_count, email_hint, has_password}` |
| Kirim kode konfirmasi | `POST /api/mfa/code` (batas 5/menit; jeda 60 detik antar kode) |
| Aktifkan OTP email | `POST /api/mfa/method` `{"method": "email_otp", "code": "123456"}` |
| Pilih passkey | daftarkan passkey dulu (`/api/passkeys/registration/options` lalu `POST /api/passkeys`), kemudian `{"method": "passkey"}` |
| Nonaktifkan | `{"method": "off", "current_password": "..."}` atau `{"method": "off", "code": "..."}` (akun Google memakai kode email) |

Mendaftarkan atau menghapus passkey membutuhkan re-autentikasi: `current_password` (akun password) atau `oauth_id_token` Google yang baru (akun Google).

### 3.4 Pembatasan percobaan

Selain `throttle` per IP di tiap route publik (kolom "Batas"), login juga dibatasi **per akun**: 10 kegagalan dalam 15 menit membuat login akun itu dijawab `429` (`message`, `retry_after` detik, header `Retry-After`) dari IP mana pun, dan hitungan direset saat login berhasil.

---

## 4. Format Angka & Logika K-Notation

Pada API Admin dan statistik tertentu, angka diformat dengan **K-Notation**:
- `< 1000`: 1 desimal. Contoh: `12.5`, `999.0`
- `>= 1000`: dibagi 1000, 1 desimal, akhiran "K". Contoh: `1.2K`, `12.8K`

**Skor Ramah Lingkungan (Eco Score)**:
$$EcoScore = 100 \times \left(1 - \frac{E_{total}}{E_{baseline}}\right)$$
- $E_{total} = (CH_4 \times 27.2) + (N_2O \times 273) + (CO_2 \times 0.1)$
- $E_{baseline} = Jarak \times (5.83\text{ jika Diesel, }2.11\text{ jika Bensin})$

---

## 5. Ringkasan Endpoint API

Kolom **Batas** adalah `throttle` khusus route itu (per IP untuk publik, per pengguna untuk terproteksi). Seluruh grup terproteksi juga dibatasi 120 permintaan/menit/pengguna.

### A. Publik (tanpa login)

| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/forgot-password` | Meminta OTP reset password via email. Jawabannya sama untuk email yang tidak terdaftar | 10/jam |
| `POST` | `/api/google/redirect` | Callback Google Identity Services (mode redirect untuk browser HP); mengalihkan ke `/login?google_redirect_code=...` | 10/mnt |
| `POST` | `/api/login` | Login email/password (`auth_type: normal`) atau Google (`auth_type: google`); dapat membalas 202 bila akun memakai MFA | 5/mnt |
| `GET` | `/api/media/{directory}/{filename}` | Foto publik JPG/PNG dari direktori `users`, `vehicles`, `branding` | 300/mnt |
| `POST` | `/api/mfa/email/resend` | Kirim ulang kode OTP email pada langkah kedua login | 10/mnt |
| `POST` | `/api/mfa/email/verify` | Verifikasi kode OTP email; sukses = token akses diterbitkan | 10/mnt |
| `POST` | `/api/passkeys/login/options` | Opsi verifikasi passkey pada login (butuh `mfa_token`) | 10/mnt |
| `POST` | `/api/passkeys/login/verify` | Verifikasi passkey pada login; sukses = token akses diterbitkan | 10/mnt |
| `POST` | `/api/register` | Mendaftarkan akun baru; email verifikasi dikirim (tidak ada token sebelum email diverifikasi) | 5/mnt |
| `POST` | `/api/resend-verification` | Kirim ulang email verifikasi. Jawabannya sama untuk email yang tidak terdaftar; maks. 5/jam/akun | 3/mnt |
| `POST` | `/api/reset-password-otp` | Mengganti password; wajib menyertakan `reset_token` dari `/api/verify-otp` (sekali pakai) | 5/mnt |
| `POST` | `/api/verify-otp` | Memverifikasi OTP reset password; sukses membalas `reset_token` (64 karakter) | 10/mnt |

### B. Terproteksi (Bearer token)

#### Akun & sesi
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/login-logs/me/history` | Riwayat login akun sendiri (dipaginasi) | - |
| `POST` | `/api/logout` | Mencabut token akses saat ini | - |
| `POST` | `/api/session/heartbeat` | Penanda sesi masih aktif (menahan batas idle) | 60/mnt |
| `POST` | `/api/update-password` | Ganti password (butuh password saat ini) | 5/mnt |
| `GET` | `/api/user` | Profil akun yang sedang login | - |
| `POST` | `/api/user` | Memperbarui profil (nama, foto, telepon, tanggal lahir, gender, alamat) | 20/mnt |

#### MFA & passkey
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/mfa` | Status MFA akun: metode aktif, jumlah passkey, email tersamar | - |
| `POST` | `/api/mfa/code` | Kirim kode konfirmasi ke email untuk mengubah pengaturan MFA | 5/mnt |
| `POST` | `/api/mfa/method` | Pilih metode MFA: `off`, `passkey`, atau `email_otp` | 10/mnt |
| `GET` | `/api/passkeys` | Daftar passkey milik akun | - |
| `POST` | `/api/passkeys` | Simpan passkey hasil pendaftaran | 5/mnt |
| `POST` | `/api/passkeys/registration/options` | Opsi pendaftaran WebAuthn (butuh re-autentikasi) | 5/mnt |
| `DELETE` | `/api/passkeys/{passkey}` | Hapus passkey (butuh re-autentikasi) | 5/mnt |

#### Pelacakan emisi
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/chem-track` | Menyimpan hasil pelacakan satu perjalanan | 20/mnt |
| `GET` | `/api/chem-track/{id}` | Detail satu perjalanan milik sendiri (termasuk titik rute) | - |
| `GET` | `/api/daily-recap` | Rekap harian dan tren emisi | - |
| `GET` | `/api/history` | Riwayat emisi (harian/mingguan/bulanan/tahunan) | - |
| `GET` | `/api/trips` | Daftar perjalanan berpaginasi (filter kendaraan, tanggal, pencarian, urutan; `per_page` maks. 50) | - |
| `GET` | `/api/vehicle-emission-summary` | Ringkasan emisi per kendaraan | - |
| `GET` | `/api/vehicle-history-detail` | Tabel riwayat perjalanan satu kendaraan (dipaginasi) | - |
| `POST` | `/api/vehicle-history-summary` | Rangkuman statistik satu kendaraan | - |

#### Kendaraan
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/vehicles` | Daftar kendaraan milik sendiri (dipaginasi) | - |
| `POST` | `/api/vehicles` | Menambah kendaraan (multipart; foto JPG/PNG < 1 MB) | 20/mnt |
| `DELETE` | `/api/vehicles/{id}` | Menghapus kendaraan milik sendiri | 20/mnt |
| `GET` | `/api/vehicles/{vehicle}` | Detail satu kendaraan milik sendiri | - |
| `POST` | `/api/vehicles/{vehicle}` | Mengubah kendaraan (POST karena multipart) | 20/mnt |

#### Notifikasi
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/notifications` | Daftar notifikasi (berbasis riwayat perjalanan) | - |
| `POST` | `/api/notifications/mark-all-read` | Tandai semua dibaca | - |
| `GET` | `/api/notifications/unread-count` | Jumlah notifikasi belum dibaca | - |
| `POST` | `/api/notifications/{id}/read` | Tandai satu notifikasi dibaca | - |

#### Konten & utilitas
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/about` | Informasi aplikasi; baris `abouts` TERBARU dipakai (versi saat ini 1.6.0) | - |
| `GET` | `/api/eco-tips` | Tips ramah lingkungan (aktif) | - |
| `GET` | `/api/emission-insight` | Insight emisi (aktif) | - |
| `GET` | `/api/geocode/reverse` | Reverse-geocode satu koordinat (throttle ketat, kuota Nominatim) | 20/mnt |
| `GET` | `/api/privacy-policy` | Kebijakan privasi | - |
| `GET` | `/api/question` | Daftar FAQ | - |
| `POST` | `/api/question` | Mengubah FAQ (khusus peran admin) | - |
| `DELETE` | `/api/question` | Menghapus FAQ (khusus peran admin) | - |

### C. Admin (Bearer token + peran `admin`/`superadmin`)

Pengguna biasa dan pengunjung selalu ditolak (403/401) SEBELUM parameter route diproses, sehingga ID tidak bisa ditebak lewat perbedaan 404/403.

#### Dashboard, laporan AI, dan detail perjalanan
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/admin/ai-report` | Laporan prediksi emisi (LSTM/N-BEATS via AI service) | 10/mnt |
| `GET` | `/api/admin/ai-report/raw` | Data mentah 24 bin + penjelasan XAI | 10/mnt |
| `GET` | `/api/admin/chem-track/{id}` | Detail perjalanan siapa pun | - |
| `GET` | `/api/admin/dashboard` | Dashboard admin: ringkasan, statistik, grafik, top kendaraan | - |

#### Pengguna
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/admin/users` | Daftar pengguna (dipaginasi) | - |
| `DELETE` | `/api/admin/users` | Menghapus pengguna (body `id`; throttle ketat) | 10/mnt |
| `GET` | `/api/admin/users/search` | Cari pengguna (nama/email) | - |
| `GET` | `/api/admin/users/{id}/login-logs` | Riwayat login satu pengguna | - |
| `PATCH` | `/api/admin/users/{id}/role` | Ubah peran user/admin (khusus superadmin) | - |
| `PATCH` | `/api/admin/users/{id}/status` | Aktif/nonaktifkan pengguna | - |
| `GET` | `/api/admin/users/{id}/trips` | Perjalanan satu pengguna | - |

#### Kendaraan
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/admin/vehicles` | Semua kendaraan | - |
| `GET` | `/api/admin/vehicles/{id}` | Detail kendaraan | - |
| `DELETE` | `/api/admin/vehicles/{id}` | Hapus kendaraan | - |
| `PATCH` | `/api/admin/vehicles/{id}/status` | Aktif/nonaktifkan kendaraan | - |
| `GET` | `/api/admin/vehicles/{id}/trips` | Perjalanan satu kendaraan | - |
| `POST` | `/api/admin/vehicles/{vehicle}` | Ubah kendaraan | - |

#### Konten (About, FAQ, tips, insight, kebijakan privasi)
| Method | Endpoint | Deskripsi | Batas |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/admin/about` | Membuat baris informasi aplikasi baru (versi, deskripsi) | - |
| `GET` | `/api/admin/eco-tips` | Semua tips (termasuk nonaktif) | - |
| `POST` | `/api/admin/eco-tips` | Membuat tips | - |
| `PUT` | `/api/admin/eco-tips/{id}` | Mengubah tips | - |
| `DELETE` | `/api/admin/eco-tips/{id}` | Menghapus tips | - |
| `GET` | `/api/admin/emission-insight` | Semua insight (termasuk nonaktif) | - |
| `POST` | `/api/admin/emission-insight` | Membuat insight | - |
| `PUT` | `/api/admin/emission-insight/{id}` | Mengubah insight | - |
| `DELETE` | `/api/admin/emission-insight/{id}` | Menghapus insight | - |
| `POST` | `/api/admin/privacy-policy` | Menyimpan kebijakan privasi | - |
| `POST` | `/api/admin/question` | Membuat FAQ | - |
| `POST` | `/api/admin/question/edit-position` | Mengubah urutan FAQ | - |

Catatan: `POST/DELETE /api/question` (ubah/hapus FAQ) ada di tabel "Konten & utilitas" di atas, tetapi hanya menerima peran admin.

#### Mode maintenance

| Method | Path | Deskripsi | Akses |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/maintenance/status` | Status publik (`active`, `scheduled`, `starts_at`, `ends_at`, `message`, `server_time`). Dipoll layar maintenance | Publik, throttle 120/menit |
| `GET` | `/api/downloads/cemtrack.apk` | Unduhan APK (nginx merutekan `/storage/downloads/cemtrack.apk` ke sini). **503 untuk siapa pun saat maintenance** | Publik, throttle 30/menit |
| `GET` | `/api/admin/maintenance` | Pengaturan maintenance saat ini | Admin |
| `PUT` | `/api/admin/maintenance` | Mengatur: `is_enabled`, `starts_at` (opsional), `ends_at` (wajib bila aktif, maks. 14 hari ke depan), `message` (maks. 300 karakter, tag dibuang) | Superadmin, throttle 10/menit |
| `POST` | `/api/admin/maintenance/end` | Mengakhiri maintenance sekarang | Superadmin, throttle 10/menit |

Selama maintenance aktif (saklar menyala **dan** sekarang berada di dalam `starts_at`..`ends_at`; lewat `ends_at` berakhir sendiri):
- Semua endpoint `/api` dijawab **503** `{"maintenance": true, "maintenance_status": {...}}` + header `Retry-After` untuk non-admin. Peran dibaca dari token Sanctum di server (`EnforceMaintenance`).
- Tetap terbuka: `GET /api/maintenance/status`, alur login (`login`, `google/redirect`, `mfa/*`, `passkeys/login/*`), pemulihan password, dan `logout`.
- Login pengguna biasa ditolak 503 **sebelum** token diterbitkan (`AuthController::completeLogin`), jadi tidak ada sesi dan tidak ada catatan login.
- Token tidak valid/kedaluwarsa tetap dijawab 401 (bukan 503) supaya aplikasi mengarahkan ke login.

### D. Halaman web (di luar `/api`)

| Method | Path | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `//` | Bawaan framework |
| `GET` | `/password/reset/{token}` | Form reset password (halaman web) |
| `POST` | `/password/update` | Kirim password baru dari form web |
| `GET` | `/up` | Health check |
| `GET` | `/verify-email/{token}` | Tautan verifikasi email (halaman web) |

---

## 6. Detail Payload & Response Spesifik

### POST `/api/register`
**Request Body (JSON):**
```json
{
  "name": "Budi Santoso",
  "user_name": "budi_s",
  "email": "budi@test.com",
  "password": "Password123!",
  "password_confirmation": "Password123!"
}
```
**Response (201 Created):** pesan yang meminta pengguna memeriksa email verifikasi. Token TIDAK diterbitkan sampai email diverifikasi.

### POST `/api/login`
**Email/password:**
```json
{ "email": "budi@test.com", "password": "Password123!" }
```
**Google:**
```json
{ "auth_type": "google", "id_token": "<ID token Google>" }
```
**Response (200 OK):**
```json
{
  "access_token": "2|PlaintextTokenHere...",
  "token_type": "Bearer",
  "user": { "id": 2, "name": "Budi Santoso", "user_name": "budi_s", "email": "budi@test.com", "role": "user", "mfa_method": null }
}
```
**202** = langkah kedua MFA diperlukan (lihat 3.2). **401** kredensial salah, **403** email belum diverifikasi atau akun nonaktif, **429** terlalu banyak percobaan.

### POST `/api/chem-track`
Menyimpan riwayat emisi perjalanan.
**Request Body (JSON):**
```json
{
  "vehicle_id": 1,
  "distance": 15.5,
  "duration": "00:45:00",
  "co2": 32.45,
  "ch4": 0.12,
  "n2o": 0.05,
  "traffic_condition": "lancar"
}
```
**Response (201 Created):**
```json
{
  "message": "Tracking data saved successfully",
  "data": {
    "id": 12,
    "user_id": 2,
    "vehicle_id": 1,
    "distance": 15.5,
    "duration": "00:45:00",
    "co2": 32.45,
    "ch4": 0.12,
    "n2o": 0.05,
    "traffic_condition": "lancar",
    "created_at": "2026-06-29T22:15:00.000000Z",
    "updated_at": "2026-06-29T22:15:00.000000Z"
  }
}
```

### GET `/api/history`
Mengambil data riwayat berdasarkan parameter filter.
**Query Parameters:**
- `period` (pilihan: `daily`, `weekly`, `monthly`, `yearly` - default: `daily`)
- `date` (format: `YYYY-MM-DD` - default: tanggal hari ini)

**Response untuk `period=daily` (200 OK):**
```json
{
  "period": "daily",
  "date": "2026-06-29",
  "totals": {
    "total_distance": 15.5,
    "total_time": "00:45:00",
    "total_co2_bensin": 32.45,
    "total_co2_diesel": 0,
    "total_ch4_bensin": 0.12,
    "total_ch4_diesel": 0,
    "total_n2o_bensin": 0.05,
    "total_n2o_diesel": 0
  },
  "history_list": [
    {
      "waktu_mulai": "2026-06-29 22:15:00",
      "waktu_berakhir": "2026-06-29 23:00:00",
      "duration": "00:45:00",
      "traffic_condition": "lancar",
      "distance": 15.5,
      "total_co2": 32.45
    }
  ]
}
```

### GET `/api/daily-recap`
Selain total minggu ini, `weekly_stats.daily` memuat tujuh hari (Senin sampai Minggu). Hari yang belum datang dan hari tanpa perjalanan bernilai 0; emisi dalam gram, jarak dalam km.
```json
{
  "weekly_stats": {
    "daily": [
      { "date": "2026-12-21", "trips": 2, "distance": 13.3, "avg_speed": 28.0, "emission": 2148.6, "co2": 2140.0, "ch4": 6.2, "n2o": 2.4 }
    ]
  }
}
```

### GET `/api/admin/dashboard`
**Query Parameters:**
- `period` (pilihan: `weekly`, `monthly`, `yearly` - default: `weekly`)
- `vehicle_id` (opsional - filter ID kendaraan tertentu)

**Response (200 OK):**
```json
{
  "summary_cards": {
    "total_user": 24,
    "avg_co2_kg": 150.34,
    "avg_ch4_kg": 2.45,
    "avg_n2o_kg": 0.88,
    "avg_distance_km": 14.5,
    "total_trips": 180,
    "avg_eco_score_pct": 82.5
  },
  "summary_series": {
    "total_trips": [31, 44, 38, 52, 47, 66, 58],
    "total_distance_km": [214.2, 330.1, 280.4, 402.8, 351.0, 520.6, 468.2],
    "avg_co2_kg": [1.9, 2.1, null, 1.7, 1.95, 1.8, 1.72],
    "total_user": [1, 0, 2, 0, 1, 1, 1],
    "total_vehicle": [0, 1, 0, 0, 1, 0, 1]
  },
  "total_emissions_kg": {
    "co2": { "total": 150.34, "diesel": 80.20, "bensin": 70.14 },
    "ch4": { "total": 2.45, "diesel": 1.45, "bensin": 1.00 },
    "n2o": { "total": 0.88, "diesel": 0.48, "bensin": 0.40 }
  },
  "distribution_per_gas_kg": {
    "co2": 150.34,
    "ch4": 2.45,
    "n2o": 0.88
  },
  "emissions_chart": {
    "labels": ["Minggu 1", "Minggu 2", "Minggu 3"],
    "datasets": {
      "co2": {
        "diesel": [20.5, 30.2, 29.5],
        "bensin": [15.2, 25.8, 29.14]
      },
      "ch4": {
        "diesel": [0.4, 0.5, 0.55],
        "bensin": [0.3, 0.35, 0.35]
      },
      "n2o": {
        "diesel": [0.1, 0.2, 0.18],
        "bensin": [0.1, 0.15, 0.15]
      }
    }
  },
  "top_vehicles": [
    {
      "name": "Avanza",
      "photo": "/storage/vehicles/avanza.png",
      "total_emission_kg": 85.2,
      "co2e_avg_kg": 4.26
    }
  ]
}
```

`summary_series` adalah jalannya angka ringkasan: satu nilai per hari, atau per bulan untuk `yearly`. `avg_co2_kg` bernilai `null` pada hari tanpa perjalanan.

---

## 7. Catatan Pengembang Mobile / Frontend

1. **Upload gambar**: `POST /api/vehicles`, `POST /api/vehicles/{vehicle}`, dan `POST /api/user` memakai `multipart/form-data`. Foto JPG/PNG, kurang dari 1 MB, isi berkas dicek (bukan hanya ekstensi). Karena multipart mengirim semua nilai sebagai teks, respons selalu mengembalikan `year` dan `engine_capacity` sebagai **angka** (model men-cast keduanya ke integer).
2. **Error validasi**: HTTP `422` dengan rincian di key `errors` (atau `message`). Semua field teks punya batas panjang; input yang terlalu panjang ditolak 422, bukan 500.
3. **Token kedaluwarsa**: bila menerima `401`, hapus token lokal dan arahkan pengguna ke Login.
4. **Pagination**: parameter `per_page` selalu dijepit ke rentang 1-100 (daftar perjalanan `/api/trips` maksimal 50); nilai non-angka memakai bawaan.
5. **Foto publik**: gunakan `/api/media/{directory}/{filename}` (bukan `/storage/...`) agar respons gambar melewati middleware CORS. Nama file hanya `[A-Za-z0-9_-]+.(jpg|jpeg|png)`.
6. **Header respons**: semua respons API membawa `X-Content-Type-Options: nosniff` dan CSP `default-src 'none'`; data pengguna dikirim `Cache-Control: no-store`.
