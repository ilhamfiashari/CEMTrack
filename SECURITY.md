# Keamanan CEMTrack

Hasil audit terhadap OWASP Top 10:2025 dan CWE Top 25 2026 (diperbarui 2026-12-27) serta
langkah pengerasan yang tersisa. Kondisi server dan container ada di
[`deploy/docker/HARDENING.md`](deploy/docker/HARDENING.md); kerangka prosesnya di
`docs/Laporan-Microsoft-SDL-CEMTrack.pdf`.

## OWASP Top 10:2025

| Kategori | Status | Yang dijaga dan yang diperbaiki pada audit Desember 2026 |
|---|---|---|
| A01 Broken Access Control (termasuk SSRF) | Diperbaiki | Token pengguna nonaktif ditolak dan dihapus; superadmin aktif diperiksa ulang saat mengunduh cadangan. Tujuan permintaan keluar tetap, tidak dari input |
| A02 Security Misconfiguration | Diperbaiki | CSP web memblokir (bukan Report-Only), COOP, Android `allowBackup=false` dan `usesCleartextTraffic=false` |
| A03 Software Supply Chain Failures | Dijaga | Lockfile, aksi GitHub dikunci ke SHA, `composer audit`, `npm audit`, pip-audit, OSV, Trivy, SBOM. Tiga paket Composer beradvisori baru sudah diperbarui |
| A04 Cryptographic Failures | Diperbaiki | HTTPS wajib, token reset disimpan sebagai SHA-256, folder cadangan `0700` |
| A05 Injection | Aman | Eloquent dan parameter terikat, Blade ter-escape, sel CSV berawalan rumus dinetralkan |
| A06 Insecure Design | Diperbaiki | Reset password wajib `reset_token` sekali pakai; percobaan OTP/MFA dihitung atomik per akun |
| A07 Authentication Failures | Diperbaiki | Kunci MFA (10 gagal/15 menit), TOTP sekali pakai, password umum ditolak, jawaban dan beban hash sama untuk akun yang tidak ada |
| A08 Software or Data Integrity Failures | Dijaga | Tidak ada deserialisasi objek; hash SHA-256 APK diterbitkan; kode pemulihan cadangan satu kali tebak |
| A09 Security Logging and Alerting Failures | Diperbaiki | Gagal MFA, passkey, reset password, dan perubahan oleh admin masuk log aktivitas; log harian aktif secara bawaan |
| A10 Mishandling of Exceptional Conditions | Diperbaiki | Pesan galat umum ke pengguna, detail hanya di log; fuzz memastikan input rusak tidak menghasilkan 5xx |

## CWE Top 25 2026

| # | CWE | Status | Bukti / catatan |
|---|---|---|---|
| 1 | 79 XSS | Aman | Blade selalu `{{ }}`; Flutter menggambar di canvas; CSP. `SecurityHeadersTest` |
| 2, 24 | 78, 77 Injeksi perintah | Aman | Masukan pengguna tidak pernah masuk ke perintah sistem; `BackupService` memakai argumen tetap |
| 3 | 89 SQL Injection | Aman | Parameter terikat; `selectRaw/whereRaw` hanya teks tetap. `EndpointRobustnessTest` |
| 4 | 306 Tanpa autentikasi | Aman | Route publik didaftar eksplisit. `RouteSecurityInventoryTest` |
| 5, 10, 22 | 284, 862, 863 Otorisasi | Diperbaiki | Kepemilikan objek diperiksa; token akun nonaktif ditolak. `DataOwnershipTest`, `ObjectAuthorizationTest`, `Owasp2025RegressionTest` |
| 6, 25 | 94, 98 Injeksi kode / include | Aman | Tidak ada `eval` atau include dari masukan |
| 7 | 22 Path Traversal | Aman | `/api/media` memakai daftar putih direktori dan pola nama |
| 8 | 502 Deserialisasi | Aman | `allowed_classes: false`. `SignedTokenHardeningTest` |
| 9, 12, 16, 19, 20 | 416, 787, 122, 121, 125 Memori | Bukan kode aplikasi | PHP, Dart, Python aman-memori; komponen native ditutup dengan patch OS dan image |
| 11 | 20 Validasi input | Diperbaiki | Hanya data tervalidasi yang disimpan; batas ditambah untuk kendaraan, FAQ, dan kebijakan password |
| 13 | 918 SSRF | Aman | Tujuan tetap (`ipapi.co`, Nominatim, penyedia peta dan cuaca) |
| 14, 17 | 287, 288 Autentikasi / jalur alternatif | Diperbaiki | Reset password tidak bisa lagi dilanjutkan hanya dengan email setelah OTP diverifikasi orang lain. `Owasp2025RegressionTest` |
| 15 | 434 Unggahan | Diperbaiki | Tipe dan ukuran diperiksa, nama acak, EXIF/GPS dan data di ujung berkas dibuang. `ImageMetadataTest`, `UploadFuzzTest` |
| 18 | 269 Hak istimewa | Aman | Perubahan role hanya superadmin; container tanpa capability |
| 21 | 200 Kebocoran informasi | Diperbaiki | Jawaban sama untuk email tak terdaftar, pesan cadangan umum, foto tanpa lokasi |
| 23 | 693 Mekanisme pelindung | Diperbaiki | CSP memblokir, COOP, HSTS |

Tetap dijaga walau tidak lagi di daftar 2026: 352 CSRF (Bearer token, `@csrf`, double-submit cookie Google),
476 NULL, 639 IDOR, dan 770 tanpa batas (`per_page` maks. 100, throttle per IP dan per akun).

Dependensi: `composer audit` dan `npm audit --omit=dev` bersih; Dependabot, OSV-Scanner, Trivy, dan pemeriksa EOL
(`security/check_eol.py`) berjalan di CI. Semgrep (PHP, Python, OWASP Top 10, CWE Top 25, rahasia, infra) 27 Des 2026: 0 temuan.

## Pemindaian otomatis (`.github/workflows/security.yml`)

SAST (Semgrep dengan aturan Flutter buatan sendiri di `security/semgrep-flutter.yml`),
pemindaian rahasia (gitleaks), dependensi (pip-audit, OSV), image dan repo (Trivy), keamanan workflow (zizmor),
Dockerfile (hadolint), SBOM, fuzz testing, DAST pasif (ZAP baseline) dan TLS (sslyze) ke produksi, serta pemeriksa
EOL. Semua non-blocking sampai temuan awal bersih. Aksi GitHub dikunci ke SHA.

**Fuzz testing** (30 Okt 2026) menemukan dan menutup enam cacat: 500 pada `POST /api/login` bila `id_token` berupa array,
500 pada `/notifications/{id}/read` dengan ID non-angka, offset meluap pada `?page=` raksasa, 500 pada aturan `exists`
dengan input array, AI service membalas `null` (NaN) untuk angka ekstrem, dan AI service 500 untuk `Infinity` karena
respons 422 menyalin input.

## Yang masih terbuka

1. **CSP masih mengizinkan `'unsafe-inline'` untuk script**: diperlukan skrip pembuka di `web/index.html` dan Google
   Identity Services. Berikutnya: pindahkan skrip ke berkas sendiri atau pakai hash.
2. **Pendaftaran masih memberi tahu bahwa email sudah dipakai** (dibatasi 5/menit/IP), dan lama jawaban lupa password
   sedikit berbeda karena email dikirim langsung. Berikutnya: kirim lewat antrean.
3. **Token web disimpan di penyimpanan browser**, jadi XSS yang lolos CSP bisa membacanya. Berikutnya: cookie `HttpOnly`.
4. **Mengunduh atau memulihkan cadangan belum meminta password ulang.**
5. Image dasar `composer:2` dan `python:3.12-slim` belum dikunci ke digest; pemindaian keamanan di CI belum memblokir merge.
6. DAST terautentikasi belum ada. Audit ini berupa tinjauan kode, pemindaian, dan tes otomatis, bukan uji penetrasi pihak ketiga.
7. Belum ada fitur hapus akun dan ekspor data oleh pengguna.

Yang sudah selesai dan tidak lagi perlu dijalankan manual: kunci Google Cloud lama yang pernah ter-commit sudah dicabut (8 Nov 2026), patch OS (`dnf-automatic`, kernel terbaru), nginx non-root
1.30 dengan `server_tokens off`, SSH hanya kunci, firewalld, dan container `read_only` + `cap_drop: ALL`.

## Regresi

`RouteSecurityInventoryTest` menggagalkan build bila ada route baru tanpa
autentikasi, tanpa throttle (untuk route publik), atau route admin yang tidak
menolak pengunjung/user biasa. `backend/tests/Fuzz` menggagalkan build bila input acak menghasilkan 5xx,
kebocoran internal, atau akses terlarang.
