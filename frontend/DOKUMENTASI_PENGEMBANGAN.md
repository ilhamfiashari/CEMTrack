# 📚 Dokumentasi Pengembangan - CEMTrack (Carbon Emission Track)

Dokumen ini ditujukan sebagai panduan teknis bagi developer lain yang akan mengembangkan, merawat, atau mengintegrasikan aplikasi **CEMTrack** (versi 1.6.0; nama paket Dart `smart_emission_tracker`). Ringkasan cepat, setup, dan prosedur deploy ada di [README.md](README.md); daftar endpoint di [../backend/DOKUMENTASI_API.md](../backend/DOKUMENTASI_API.md).

---

## 1. Ringkasan Proyek

**CEMTrack** adalah aplikasi berbasis Flutter (Android, iOS, dan Web) yang dirancang untuk memantau, mencatat, dan menganalisis emisi gas buang kendaraan (CO2, CH4, N2O). Aplikasi ini menyediakan fitur pelaporan mingguan dengan visualisasi grafik, manajemen data kendaraan, integrasi model prediksi kecerdasan buatan (AI/ML), serta modul administrasi khusus untuk memantau status pengguna dan armada kendaraan secara keseluruhan.

### Fitur Utama:
- **Autentikasi & Otorisasi:** Registrasi, login email/password dan Google, reset sandi via OTP, **MFA opsional** (passkey WebAuthn atau OTP email), dan pemisahan peran (User, Admin, Superadmin) menggunakan Laravel Sanctum.
- **Ekspor PDF:** ringkasan statistik dan riwayat perjalanan (sesuai filter aktif).
- **Dua bahasa:** Indonesia dan Inggris (`lib/l10n/`, regenerasi dengan `flutter gen-l10n`).
- **Trip & Emission Input:** Fitur pelacakan emisi berdasarkan jenis kendaraan, kapasitas mesin, jarak tempuh, durasi perjalanan, serta kondisi lalu lintas.
- **Visualisasi Laporan:** Grafik mingguan menggunakan package `fl_chart` untuk melacak tren emisi CO2.
- **Admin Dashboard:** Ringkasan statistik emisi, manajemen user (aktif/nonaktif/hapus), manajemen kendaraan, serta laporan prediksi AI/ML raw data.
- **Kontrak AI/ML (TFLite):** Pengambilan dataset terstandarisasi untuk kebutuhan model prediksi LSTM & N-BEATS.

---

## 2. Arsitektur Kode & Desain Sistem

Proyek ini menerapkan prinsip **Clean Architecture** yang memisahkan kode ke dalam lapisan-lapisan yang memiliki tanggung jawab tunggal (separation of concerns).

```mermaid
graph TD
    subgraph Presentation Layer
        UI[Widgets/Screens] --> BLoC[State Management]
    end
    subgraph Domain Layer
        BLoC --> UC[Use Cases]
        UC --> Repo[Repositories Interface]
    end
    subgraph Data Layer
        RepoImpl[Repositories Implementation] -.->|Implements| Repo
        RepoImpl --> DS[Data Sources: Remote/Local]
        DS --> Client[Dio Client / Secure Storage]
    end
```

### Penjelasan Lapisan:

1. **Presentation Layer (`lib/features/.../presentation`):**
   - **Widgets & Screens:** Komponen UI yang dibangun menggunakan Flutter Material Design.
   - **BLoC (Business Logic Component):** Mengatur state UI berdasarkan *event* yang dikirimkan oleh user.
2. **Domain Layer (`lib/features/.../domain`):**
   - **Use Cases:** Logika bisnis spesifik dari aplikasi (misalnya: `LoginUseCase`, `StoreTrackingUseCase`).
   - **Repositories (Interface):** Kontrak yang mendefinisikan operasi data yang dibutuhkan oleh Use Case.
3. **Data Layer (`lib/features/.../data`):**
   - **Repositories Implementation:** Implementasi konkret dari repositori yang menjembatani data source dengan domain layer.
   - **Data Sources:** Kelas yang bertanggung jawab mengambil data dari sumber eksternal (API menggunakan `DioClient`) atau lokal (Secure Storage).

---

## 3. Struktur Direktori Proyek

Berikut adalah peta struktur folder utama di dalam direktori `lib/`:

*   **`lib/core/`**
    *   `network/`: Berisi [dio_client.dart](lib/core/network/dio_client.dart) sebagai wrapper HTTP client utama (Dilengkapi logging `pretty_dio_logger` dan auto-redirect 401 ke login screen).
    *   `constants/`: Nilai konstanta global seperti token key dan konfigurasi API.
    *   `utils/`: Utilitas umum seperti akses `flutter_secure_storage` untuk menyimpan data sensitif secara aman.
    *   `theme.dart` & `colors.dart`: Pengaturan palet warna dan tema aplikasi.
    *   `security/`: Jembatan platform untuk passkey (WebAuthn) dan kode redirect Google; implementasi web memakai `dart:js_interop` dengan stub untuk platform lain.
    *   `widgets/`: Komponen bersama, mis. `MiniStatCard`/`StatCardGrid` dan `CopyrightOverlay`.
    *   `utils/`: Utilitas umum, termasuk `paginationItems` (pager ringkas).
*   **`lib/features/`**
    *   `splash/`: Halaman awal (Splash screen) untuk inisialisasi session.
    *   `landing/`: Halaman onboarding/landing.
    *   `auth/`: Logika registrasi, login (termasuk Google dan langkah kedua MFA), pengiriman OTP, ganti password, pengaturan MFA (`presentation/mfa`), dan pendaftaran passkey (`presentation/passkey`).
    *   `home/`: Layar utama user (`dashboard`/`overview`, `history`, `statistics`, `vehicles`, `profile`, `notification`); layout HP memakai bar navigasi bawah, desktop memakai sidebar.
    *   `settings/`: Layar Pengaturan (akun, MFA, preferensi, ekspor riwayat, tentang aplikasi).
    *   `add_vehicle/`: Menambahkan atau mengedit profil kendaraan user.
    *   `choose_vehicle/` & `input_vehicle_data/`: Form input perjalanan & emisi kendaraan terpilih.
    *   `vehicle_history/`: Ringkasan histori performa per kendaraan.
    *   `weekly_report/`: Grafik mingguan visualisasi statistik emisi.
    *   `faq/`: Layar tanya-jawab/bantuan untuk pengguna.
    *   `admin/`: Fitur khusus Administrator:
        *   `home_admin/`: Dashboard admin, daftar pengguna, pencarian, status akun, dan laporan AI.
        *   `about/`: Pengaturan halaman informasi aplikasi.
        *   `question/`: Manajemen FAQ (tambah/hapus pertanyaan).
        *   `edit_vehicle/`: Perubahan data kendaraan dari sisi admin.
*   **`lib/shared/`**
    *   Komponen widget, data source, dan repository yang digunakan bersama di lebih dari satu fitur (seperti manajemen profile user & FAQ).
*   **`lib/routes.dart`**
    *   Menggunakan `GoRouter` untuk routing deklaratif. Mendaftarkan semua halaman dan memasang BLoC provider yang relevan pada level rute.
*   **`lib/injections.dart`**
    *   Inisialisasi dependency injection menggunakan `GetIt`. Semua BLoC, repository, data source, dan HTTP client didaftarkan di sini.

---

## 4. Manajemen State & Navigasi

### A. Dependency Injection ([injections.dart](lib/injections.dart))
Aplikasi menggunakan **GetIt** (`sl`) sebagai service locator. Pendaftaran dibagi menjadi beberapa kategori:
*   **Core:** Singleton untuk `DioClient`.
*   **Data Sources:** Kelas akses API jarak jauh (`LazySingleton`).
*   **Repositories:** Implementasi repositori (`LazySingleton`).
*   **Use Cases:** Kelas logika bisnis tunggal (`LazySingleton`).
*   **BLoCs:** Didaftarkan menggunakan `registerFactory` agar instance BLoC baru selalu dibuat setiap kali halaman dibuka (mencegah kebocoran state).

### B. Routing ([routes.dart](lib/routes.dart))
Navigasi dikelola oleh **GoRouter** dengan rute bernama (Named Routes). 
- **Root Navigator Key (`rootNavigatorKey`):** Memungkinkan navigasi di luar pohon widget (misalnya, redirect otomatis ke halaman login dari `DioClient` ketika token kedaluwarsa / error 401).
- **Passing Data:** Data kompleks antarhalaman dikirim menggunakan parameter `extra` pada GoRouter.

---

## 5. Integrasi Jaringan & API Client

Semua request jaringan wajib menggunakan kelas [DioClient](lib/core/network/dio_client.dart). Kelas ini mengotomatiskan:
1.  **Bearer Token Injection:** Membaca token autentikasi dari `flutter_secure_storage` secara otomatis pada header request `Authorization`.
2.  **Penanganan Error Sentral:** Jika server mengembalikan status code `401 Unauthorized` (kecuali pada endpoint `/login`), aplikasi akan otomatis:
    - Menghapus local secure storage.
    - Mengarahkan paksa user ke halaman Login.
3.  **Pretty Logging:** Di lingkungan *debug mode*, detail request dan response dicetak ke konsol secara rapi menggunakan `PrettyDioLogger`.

---

## 6. Kontrak Integrasi Backend & Model ML (AI)

Aplikasi memiliki integrasi dengan backend Laravel yang mengolah dataset mentah untuk kebutuhan model Machine Learning TFLite (LSTM & N-BEATS). Developer harus mematuhi struktur ini saat melakukan pemeliharaan:

### A. Endpoint AI Report Raw
- **Method:** `GET`
- **Endpoint:** `/admin/ai-report/raw`
- **Tanggung Jawab:** Menyediakan data histori aktivitas kendaraan yang dinormalisasi untuk diumpankan ke model prediksi.

### B. Format Data Input (23 Fitur)
Data yang dikirimkan wajib berupa array berisi **tepat 24 objek** (24 timestep/bin) dengan struktur indeks fitur sebagai berikut:

| Index Fitur | Nama Fitur | Sumber Kolom Backend | Deskripsi Preprocessing |
| :--- | :--- | :--- | :--- |
| **f1** | Distance | `chem_trackings.distance` | Sum per bin -> Dinormalisasi |
| **f2** | Duration | `chem_trackings.duration` | Durasi detik -> Sum per bin -> Dinormalisasi |
| **f3** | Fuel Type | `vehicles.fuel_type` | Encoded: 'Bensin' = 0.0, 'Diesel' = 1.0 |
| **f4** | Year | `vehicles.year` | Normalisasi Min-Max (Range: 2000 - 2030) |
| **f5** | Engine Cap | `vehicles.engine_capacity` | Kapasitas mesin -> Dinormalisasi |
| **f6** | Fuel Cons | `vehicles.fuel_consumption` | Rata-rata konsumsi BBM -> Dinormalisasi |
| **f7** | Traffic | `chem_trackings.traffic_condition` | Lancar = 0.0, Padat = 0.5, Macet = 1.0 |
| **f8** | Last CO2 | `chem_trackings.co2` | Target 1 (CO2) -> Dinormalisasi |
| **f9** | Last CH4 | `chem_trackings.ch4` | Target 2 (CH4) -> Dinormalisasi |
| **f10** | Last N2O | `chem_trackings.n2o` | Target 3 (N2O) -> Dinormalisasi |
| **f11** | Fuel Var | `vehicles.fuel_variant` | Encoding numerik varian bensin (0.1, 0.2, dst) |
| **f12 s/d f23**| Reserved | - | **Wajib bernilai 0.0** (Jangan dihapus dari JSON response) |

---

## 7. Cara Memulai Pengembangan (Quick Start)

### Prasyarat:
- Flutter SDK (diuji dengan 3.47.x; batas minimum di `pubspec.yaml`). Untuk web/desktop/test aktifkan `flutter config --enable-native-assets`; untuk build iOS matikan (lihat README.md).
- Android Studio / VS Code dengan ekstensi Dart & Flutter terpasang.
- Emulator Android/iOS atau perangkat fisik untuk pengujian.

### Langkah Setup:
1.  **Clone repositori** ini ke komputer lokal Anda.
2.  **Jalankan Flutter Pub Get** untuk mengunduh semua package dependency:
    ```bash
    flutter pub get
    ```
3.  **Jalankan Build Runner** (jika ada file generator seperti `freezed` atau `json_serializable`):
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
4.  **Konfigurasi API Endpoint:**
    `baseUrl` ada di `lib/core/constants/network_conts.dart` dan bawaannya `https://cemtrack.id/api`. Arahkan sementara ke backend lokal untuk pengujian, lalu **kembalikan sebelum commit/deploy**.
5.  **Terjemahan:** setelah mengubah `lib/l10n/app_id.arb` / `app_en.arb`, jalankan `flutter gen-l10n`.
6.  **Jalankan Aplikasi:**
    ```bash
    flutter run
    ```

---

## 7a. Build Rilis (APK/AAB) dengan Code Obfuscation

Build rilis **wajib** memakai script `scripts/build_release.sh`, bukan `flutter build apk` polos. Perintah biasa mengompilasi Dart ke native code (AOT) tanpa menyamarkan nama class/method/field internal maupun string literal - keduanya bisa langsung dibaca lewat `strings` pada file APK tanpa alat reverse engineering apapun (pernah jadi temuan VAPT: memetakan seluruh permukaan serangan backend hanya dari APK publik).

```bash
./scripts/build_release.sh apk        # untuk APK
./scripts/build_release.sh appbundle  # untuk AAB (Play Store)
```

Script ini menjalankan `flutter build ... --release --obfuscate --split-debug-info=<folder>`, yang menyamarkan nama class/method/field internal menjadi simbol pendek tak bermakna.

**Batasan penting:** `--obfuscate` **tidak** menyembunyikan isi string literal seperti path endpoint API (`/api/admin/users`) atau nama field JSON - itu tetap plaintext karena bukan simbol kode. Siapa pun yang meng-intercept traffic HTTPS aplikasi tetap langsung melihat endpoint yang sama, jadi pertahanan sesungguhnya harus ada di validasi & otorisasi sisi server (backend), bukan disembunyikan di client.

**Wajib disimpan aman** (jangan di-commit ke git, jangan didistribusikan publik): folder `build/debug-symbols/<timestamp>/` yang dihasilkan tiap build - dipakai untuk menerjemahkan kembali crash report lewat `flutter symbolize`. Kalau folder ini bocor, obfuscation di atas jadi percuma.

---

## 8. Panduan Menambahkan Fitur Baru

Untuk memastikan konsistensi kode di masa mendatang, silakan ikuti petunjuk berikut saat membuat fitur baru:

1.  **Buat Folder Fitur Baru di `lib/features/`**:
    Buat struktur folder berikut:
    ```text
    lib/features/nama_fitur/
    ├── data/
    │   ├── datasources/
    │   └── repositories/
    ├── domain/
    │   ├── repositories/
    │   └── usecases/
    └── presentation/
        ├── bloc/
        └── screens/
    ```
2.  **Daftarkan di Dependency Injection ([injections.dart](lib/injections.dart))**:
    - Daftarkan Data Source, Repository, Use Case, dan BLoC baru di dalam fungsi `init()`.
3.  **Daftarkan Rute Navigasi ([routes.dart](lib/routes.dart))**:
    - Tambahkan konstanta rute baru di kelas `Routes`.
    - Buat entitas `GoRoute` baru di dalam list rute, bungkus screen dengan `BlocProvider` agar lifecycle state terkelola dengan baik.
4.  **Gunakan Komentar DartDoc**:
    - Gunakan penulisan dokumentasi kode `///` untuk kelas, use case, dan fungsi penting agar mempermudah developer lain memahami alur kode Anda.
