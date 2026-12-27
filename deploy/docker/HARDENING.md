# Pengerasan server dan container (audit 2026-10-23)

Ringkasan keadaan produksi setelah perbaikan F1-F5 (laporan: `security/`, tidak di-commit).

## Host (AlmaLinux 10.2)
- Pembaruan: `dnf-automatic` (hanya keamanan, `reboot = never`, timer harian). Paket Docker sengaja dikecualikan dari
  update manual (`dnf update --exclude='docker-ce*' --exclude=containerd.io ...`); perbarui Docker secara terpisah.
- SSH: `/etc/ssh/sshd_config.d/00-cemtrack-hardening.conf` (PasswordAuthentication no, PermitRootLogin no,
  X11Forwarding no, MaxAuthTries 3, LoginGraceTime 30, AllowUsers CEMTrack). Mengubahnya: pasang pengembali otomatis dulu,
  `sshd -t`, `systemctl reload sshd`, uji login kunci dari koneksi BARU, baru batalkan pengembali.
- Firewall: `firewalld`, zona `public` = ssh http https dhcpv6-client. Docker memakai backend nftables sendiri
  (`/etc/docker/daemon.json`) dan hidup berdampingan dengan firewalld.
- Catatan: integrasi SELinux di daemon Docker TIDAK aktif (container berjalan `spc_t`). `label=disable`/`:z` tidak
  berefek. Mengaktifkannya (`"selinux-enabled": true`) adalah perubahan besar tersendiri; belum dilakukan.

## Container (`docker-compose.prod.yml`)
- `nginx`: image `nginxinc/nginx-unprivileged:1.30-alpine` (dinaikkan dari 1.27 yang sudah EOL sejak 24 Jun 2025, pada 30 Okt 2026; uid 101; di dalam container 8080/8443, host tetap 80/443), `read_only`,
  `tmpfs /tmp`, `cap_drop: ALL`, `no-new-privileges`.
- `app` (www-data) dan `ai` (aiuser): `read_only`, `tmpfs` (`app` juga `bootstrap/cache`), `cap_drop: ALL`, `no-new-privileges`.
- `db`: `cap_drop: ALL` + lima capability minimal entrypoint MariaDB, `no-new-privileges`, `MARIADB_ROOT_HOST=localhost`
  (hanya `root@localhost`; akun aplikasi `chem_track@%` hanya terjangkau dari jaringan `internal`).

## PHP, log, dan token (audit F6, F8, F9)
- `deploy/docker/php/production.ini` (dipasang ke `conf.d/zz-production.ini`): `display_errors=Off`, `expose_php=Off`,
  `log_errors=On`. Image php tidak membawa php.ini, jadi tanpa berkas ini bawaan mesin yang berlaku.
- `LOG_LEVEL=warning` di `/opt/cemtrack-docker/backend/.env` (bukan debug).
- Token Sanctum: kedaluwarsa mutlak 30 hari ditegakkan saat autentikasi, tetapi kolom `expires_at` kosong sehingga
  `sanctum:prune-expired` tidak menyentuhnya. `cemtrack-prune-tokens.timer` (harian) menghapus token berumur > 31 hari.
- Berkas unggahan di volume storage tidak boleh berbit eksekusi (`find ... -type f -perm /111 -exec chmod a-x`).

## Sertifikat TLS
Kunci privat asli (`/etc/letsencrypt`) hanya terbaca root, sedangkan nginx kini non-root. Deploy-hook certbot
`/etc/letsencrypt/renewal-hooks/deploy/00-sync-certs-for-docker.sh` (sumber: `deploy/server/sync-certs-for-docker.sh`)
menyalin sertifikat ke `/etc/cemtrack-certs` (101:101, kunci 0640) lalu hook `reload-docker-nginx.sh` memuat ulang nginx.
Jalankan skripnya manual bila perlu: `sudo /etc/letsencrypt/renewal-hooks/deploy/00-sync-certs-for-docker.sh`.
Bila sertifikat diperpanjang tetapi nginx tetap memakai yang lama, periksa urutan hook (00- harus sebelum reload).

## Header keamanan (nginx)
`cemtrack.conf`: `server_tokens off`, HSTS `includeSubDomains`, X-Frame-Options DENY, Referrer-Policy, Permissions-Policy,
CSP yang **memblokir**, dan Cross-Origin-Opener-Policy `same-origin-allow-popups` (popup Google tetap jalan).
`frontend/tool/local_server.dart` memasang CSP yang sama di localhost, jadi pelanggaran terlihat sebelum deploy. Setelah deploy, buka
login, peta, dan Google Sign-In dengan DevTools; bila ada sumber sah yang terblokir, tambahkan ke CSP atau kembalikan sementara ke `-Report-Only`.
Penguji otomatis: Chrome tanpa tampilan menangkap `securitypolicyviolation` (lihat riwayat sesi; halaman utama: 0 pelanggaran).
`add_header` di dalam `location` MENIMPA header tingkat server, jadi set lengkap diulang di `location /` dan `/storage/`.

## Cadangan dan pemulihan
- Harian: `cemtrack-backup.timer` -> `/opt/cemtrack-docker/ci/backup-db.sh` (14 salinan, izin 600).
  Notifikasi gagal/berhasil (opsional): isi `HC_PING_URL=...` di `/etc/cemtrack-backup.env` (mis. URL ping healthchecks.io).
- Bulanan: `cemtrack-restore-test.timer` -> `test-restore.sh` memulihkan dump terbaru ke container MariaDB sementara
  (tanpa jaringan, tmpfs), membandingkan jumlah tabel/baris dengan DB live, dan `CHECK TABLE`. Gagal = unit `failed`.
- Penarikan mingguan ke Mac: `deploy/server/pull-backup.sh`.

## Mode maintenance dan unduhan APK
`/storage/downloads/cemtrack.apk` tidak lagi disajikan langsung oleh nginx: `location = ...` meneruskannya ke Laravel
(`/api/downloads/cemtrack.apk`), yang menjawab 503 saat maintenance, atau header `X-Accel-Redirect` ke lokasi `internal`
`/_protected_downloads/` (nginx yang mengirim berkasnya; tidak bisa dibuka langsung dari luar). URL publik tidak berubah,
jadi `publish_apk.sh` dan tombol unduh tetap sama. `cemtrack.conf` TIDAK ikut deploy CI: salin manual ke server
(`/opt/cemtrack-docker/deploy/docker/nginx/`), jalankan `nginx -t` di container, lalu `restart nginx`.

