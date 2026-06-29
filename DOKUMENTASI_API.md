# Dokumentasi API Backend ChemTack

Dokumen ini berisi spesifikasi lengkap API backend untuk proyek **ChemTack**. Dokumentasi ini ditujukan bagi pengembang (backend/frontend/mobile) yang ingin melakukan integrasi atau berkontribusi pada codebase.

---

## 1. Stack Teknologi & Persyaratan Sistem

- **Framework**: Laravel 11/13
- **Autentikasi**: Laravel Sanctum (Bearer Token)
- **Database**: SQLite / MySQL
- **Timezone**: `Asia/Jakarta` (WIB)
- **Base URL**: `http://localhost:8000` (atau sesuai konfigurasi host Anda)

---

## 2. Setup & Instalasi Lokal

1. **Clone repository & masuk ke direktori**:
   ```bash
   git clone <repository_url>
   cd chem_track
   ```
2. **Instal dependensi PHP**:
   ```bash
   composer install
   ```
3. **Salin file lingkungan (.env)**:
   ```bash
   cp .env.example .env
   ```
4. **Generate App Key**:
   ```bash
   php artisan key:generate
   ```
5. **Jalankan Migrasi Database & Seeder**:
   ```bash
   php artisan migrate --seed
   ```
6. **Hubungkan storage (untuk berkas foto)**:
   ```bash
   php artisan storage:link
   ```
7. **Jalankan local development server**:
   ```bash
   php artisan serve
   ```

---

## 3. Mekanisme Autentikasi

Autentikasi menggunakan **Laravel Sanctum**. Endpoint yang membutuhkan login harus menyertakan header berikut pada setiap request:

```http
Authorization: Bearer <access_token>
Accept: application/json
Content-Type: application/json
```

---

## 4. Format Angka & Logika K-Notation

Pada API Admin dan statistik tertentu, nilai angka diformat menggunakan aturan **K-Notation**:
- Jika nilai `< 1000`: Ditampilkan dengan 1 desimal. Contoh: `12.5`, `999.0`
- Jika nilai `≥ 1000`: Dibagi 1000, 1 desimal, ditambah akhiran "K". Contoh: `1.2K`, `12.8K`

**Skor Ramah Lingkungan (Eco Score)** dihitung dengan rumus:
$$EcoScore = 100 \times \left(1 - \frac{E_{total}}{E_{baseline}}\right)$$
*Dimana:*
- $E_{total} = (CH_4 \times 27.2) + (N_2O \times 273) + (CO_2 \times 0.1)$
- $E_{baseline} = Jarak \times (5.83\text{ jika Diesel, }2.11\text{ jika Bensin})$

---

## 5. Ringkasan Endpoint API

### A. Endpoint Publik (Tanpa Login)

| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `POST` | `/api/register` | Mendaftarkan akun pengguna baru |
| `POST` | `/api/login` | Login dengan email/password biasa ATAU social login |
| `POST` | `/api/forgot-password` | Meminta kode OTP untuk reset password via email |
| `POST` | `/api/verify-otp` | Memverifikasi kode OTP yang dikirim ke email |
| `POST` | `/api/reset-password-otp` | Mengganti password baru menggunakan OTP terverifikasi |

---

### B. Endpoint Terproteksi (Memerlukan Bearer Token)

#### 1. Pengguna (Me & Profile)
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/user` | Mendapatkan informasi profil user yang sedang login |
| `POST` | `/api/user` | Memperbarui profil (nama & foto profil) |
| `POST` | `/api/logout` | Logout dan menghapus access token saat ini |

#### 2. Pelacakan Emisi (Chem Tracking)
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `POST` | `/api/chem-track` | Menyimpan data pelacakan emisi perjalanan baru |
| `GET` | `/api/history` | Mengambil riwayat emisi (harian/mingguan/bulanan/tahunan) |
| `GET` | `/api/daily-recap` | Mengambil rekapitulasi harian & tren emisi modular |
| `POST` | `/api/vehicle-history-summary` | Mengambil rangkuman statistik untuk satu kendaraan tertentu |

#### 3. Manajemen Kendaraan (User Vehicles)
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/vehicles` | Mengambil daftar kendaraan aktif milik user |
| `GET` | `/api/vehicles/{vehicle}` | Detail satu kendaraan berdasarkan ID |
| `POST` | `/api/vehicles` | Menambahkan kendaraan baru (mendukung upload foto) |
| `POST` | `/api/vehicles/{vehicle}` | Memperbarui data kendaraan (menggunakan method POST karena upload file) |
| `DELETE` | `/api/vehicles/{id}` | Menghapus kendaraan berdasarkan ID |

#### 4. Informasi Tambahan
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/about` | Mengambil informasi tentang aplikasi |
| `GET` | `/api/question` | Mengambil daftar Frequently Asked Questions (FAQ) |

---

### C. Endpoint Admin (Memerlukan Bearer Token & Role Admin)

Semua endpoint berikut berawalan `/api/admin/...`

#### 1. Dashboard & Statistik
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/admin/dashboard` | Mengambil data dashboard admin (ringkasan, stats, grafik, & top vehicles) |
| `GET` | `/api/admin/ai-report/raw` | Mengambil data mentah (24 bin) & penjelasan XAI untuk prediksi AI emisi |

#### 2. Manajemen Pengguna (User Management)
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/admin/users` | Mengambil daftar semua pengguna terdaftar |
| `GET` | `/api/admin/users/search` | Mencari pengguna berdasarkan nama atau email |
| `PATCH` | `/api/admin/users/{id}/status` | Mengaktifkan atau menonaktifkan pengguna |
| `DELETE` | `/api/admin/users` | Menghapus pengguna berdasarkan ID (body parameter: `id`) |

#### 3. Manajemen Kendaraan Seluruh Pengguna
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `GET` | `/api/admin/vehicles` | Mengambil daftar semua kendaraan dengan ringkasan status |
| `GET` | `/api/admin/vehicles/{id}` | Mengambil detail kendaraan berdasarkan ID |
| `POST` | `/api/admin/vehicles/{vehicle}` | Memperbarui kendaraan dari sisi admin |
| `PATCH` | `/api/admin/vehicles/{id}/status` | Mengaktifkan/menonaktifkan kendaraan |
| `DELETE` | `/api/admin/vehicles/{id}` | Menghapus kendaraan dari database |

#### 4. Konfigurasi Konten & FAQ
| Method | Endpoint | Deskripsi |
| :--- | :--- | :--- |
| `POST` | `/api/admin/about` | Membuat atau memperbarui informasi aplikasi |
| `POST` | `/api/admin/question` | Membuat FAQ baru |
| `POST` | `/api/admin/question/edit-position` | Mengubah susunan/urutan posisi FAQ |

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
**Response (201 Created):**
```json
{
  "message": "Registrasi behasil! Silahkan login.",
  "access_token": "1|PlaintextTokenHere...",
  "token_type": "Bearer",
  "user": {
    "id": 2,
    "name": "Budi Santoso",
    "user_name": "budi_s",
    "email": "budi@test.com",
    "role": "user",
    "created_at": "2026-06-29T22:00:00.000000Z",
    "updated_at": "2026-06-29T22:00:00.000000Z"
  }
}
```

### POST `/api/login`
Mendukung login biasa dan social login (Google/Facebook).
**Request Body (Normal - JSON):**
```json
{
  "email": "budi@test.com",
  "password": "Password123!"
}
```
**Request Body (Social Login - JSON):**
```json
{
  "email": "budi@test.com",
  "name": "Budi Santoso",
  "user_name": "budi_s",
  "provider": "google",
  "provider_id": "google_oauth_id_12345",
  "auth_type": "social"
}
```
**Response (200 OK):**
```json
{
  "access_token": "2|PlaintextTokenHere...",
  "token_type": "Bearer",
  "user": {
    "id": 2,
    "name": "Budi Santoso",
    "user_name": "budi_s",
    "email": "budi@test.com",
    "role": "user"
  }
}
```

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

---

## 7. Catatan Pengembang Mobile / Frontend

1. **Upload Gambar / Foto**: Saat menambahkan kendaraan (`POST /api/vehicles`) atau memperbarui profil (`POST /api/user`), gunakan format `multipart/form-data`.
2. **Error Validasi**: Jika ada kegagalan validasi form, API akan mengembalikan HTTP Code `422 Unprocessable Entity` dengan rincian pesan error pada key `errors`.
3. **Penanganan Token Expired**: Bila menerima response HTTP Code `401 Unauthenticated`, hapus token lokal di penyimpanan perangkat Anda dan arahkan pengguna kembali ke halaman Login.
