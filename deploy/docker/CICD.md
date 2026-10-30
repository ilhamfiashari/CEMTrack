# CI/CD CEMTrack

## Yang otomatis (CI) - `.github/workflows/ci.yml`
Jalan di tiap push ke `main`, tiap pull request, dan sebelum deploy:

| Job | Isi |
|---|---|
| backend | PHP 8.5 + MariaDB 10.11 (sama dengan produksi), `artisan test` (termasuk suite `Fuzz`), cek argon2id, `composer audit` |
| backend-npm | `npm audit --audit-level=high` + `vite build` |
| frontend | Flutter 3.47.8: `flutter analyze` + `flutter test` |
| ai-service | `unittest` + fuzz Hypothesis (`requirements-dev.txt`; Python 3.12, sama dengan image produksi) |
| docker | validasi `docker-compose.prod.yml` + build image `app` dan `ai` (tanpa push) |

Semua aksi GitHub dikunci ke commit SHA (komentar di sampingnya menyebut tag) dan checkout memakai
`persist-credentials: false`; Dependabot menaikkan SHA-nya. PR lompatan mayor aksi (mis. `setup-python` 5 ke 7) tidak
bisa diterapkan otomatis karena bentrok dengan SHA; tinjau manual atau tutup dengan `@dependabot close`.

`.github/dependabot.yml` membuka PR otomatis untuk update dependency, termasuk base image `php:8.5.x-fpm`
(supaya rilis keamanan PHP tidak terlewat lagi).

## Pemindaian keamanan - `.github/workflows/security.yml`
Terpisah dari `ci.yml` supaya temuan tidak memblokir deploy; semua job `continue-on-error` sampai temuan awal bersih.
Jalan di push `main`, PR, Senin 03:00 WIB, dan manual: Semgrep, gitleaks, pip-audit + OSV, Trivy, zizmor, hadolint, SBOM,
fuzz (seed acak, dicetak di log), EOL + sertifikat, paket usang. Hanya terjadwal/manual: ZAP baseline dan sslyze.
**Veracode** (pipeline scan, hanya PHP dan Python; Dart tidak didukung) terlewati sampai secret repo
`VERACODE_API_ID` dan `VERACODE_API_KEY` diisi (Settings > Secrets and variables > Actions); kode sumber diunggah ke
Veracode. Pengecualian gitleaks yang sudah ditinjau ada di `.gitleaksignore` (beserta alasannya).

## Deploy (CD) - `.github/workflows/deploy.yml`, MANUAL
Actions -> "Deploy production" -> Run workflow -> pilih `backend`, `web`, atau `all` (+ `with_ai`).
Urutan: konfirmasi `DEPLOY` + branch `main` -> CI lulus -> build native amd64 di GitHub
(tanpa emulasi, jauh lebih cepat dari Mac) -> kirim ke server -> migrate -> uji -> **rollback otomatis** bila uji gagal.
APK TIDAK di-deploy dari CI: keystore rilis tetap di Mac (`frontend/scripts/publish_apk.sh`).

### Model keamanan
Kunci SSH CI dibatasi `restrict,command="/opt/cemtrack-docker/ci/ci-gate.sh"`: tidak ada shell, hanya empat aksi
(`load-image`, `tag-previous`, `release-backend`, `apply-frontend`), dan skrip yang dijalankan root-owned
sehingga tidak bisa diubah lewat CI. Risiko sisa yang jujur: pihak yang menguasai rahasia CI + lolos persetujuan
masih bisa memuat image berbahaya ke container app (bukan ke host). Karena itu reviewer wajib diaktifkan.

## Setup sekali jalan

**1. Buat kunci (di Mac):**
```bash
ssh-keygen -t ed25519 -N "" -C github-actions-cemtrack -f ~/.ssh/cemtrack_ci
```

**2. Pasang skrip & kunci di server (kamu yang menjalankan; skrip dipasang root-owned):**
```bash
cd "/Users/ilhamfirmanashari/Documents/Project/CEM TRACK/CEMTrack"
scp deploy/server/ci-gate.sh deploy/server/release-backend.sh frontend/deploy-frontend-apply.sh CEMTrack@103.250.11.63:/tmp/
PUB="$(cat ~/.ssh/cemtrack_ci.pub)"
ssh CEMTrack@103.250.11.63 "
  sudo install -d -o root -g root -m 755 /opt/cemtrack-docker/ci &&
  sudo install -o root -g root -m 755 /tmp/ci-gate.sh /tmp/release-backend.sh /tmp/deploy-frontend-apply.sh /opt/cemtrack-docker/ci/ &&
  rm /tmp/ci-gate.sh /tmp/release-backend.sh /tmp/deploy-frontend-apply.sh &&
  echo 'restrict,command=\"/opt/cemtrack-docker/ci/ci-gate.sh\" $PUB' >> ~/.ssh/authorized_keys &&
  tail -1 ~/.ssh/authorized_keys | cut -c1-120"
```
Uji gerbangnya (harus ditolak / hanya aksi yang diizinkan):
```bash
ssh -i ~/.ssh/cemtrack_ci -o IdentitiesOnly=yes CEMTrack@103.250.11.63 id        # -> "perintah ditolak"
ssh -i ~/.ssh/cemtrack_ci -o IdentitiesOnly=yes CEMTrack@103.250.11.63 tag-previous && echo ok
```

**3. Secret & environment di GitHub** (Settings):
- Environment `production`: batasi **Deployment branches and tags** ke `main` (rahasia hanya terbaca dari main). Kalau paket GitHub mendukung, aktifkan juga **Required reviewers**. Di paket Free (repo privat) opsi itu tidak ada, jadi workflow meminta konfirmasi ketik `DEPLOY` dan menolak branch selain `main`.
- Secrets pada environment itu: `DEPLOY_HOST` (103.250.11.63), `DEPLOY_USER` (CEMTrack),
  `DEPLOY_SSH_KEY` (isi `~/.ssh/cemtrack_ci`), `DEPLOY_KNOWN_HOSTS` (hasil
  `ssh-keygen -F 103.250.11.63 -f ~/.ssh/known_hosts`, atau `ssh-keyscan -t ed25519 103.250.11.63` lalu cocokkan
  fingerprint dengan yang sudah kamu percaya).
- Branch protection `main`: wajibkan job CI lulus sebelum merge.

**4. Coba:** Run workflow `backend` pertama kali di jam sepi, awasi sampai selesai.

## Rollback
- Otomatis: `release-backend.sh` mengembalikan image `:previous` bila migrate/uji gagal (migrasi yang sudah jalan tidak dibatalkan).
- Web: backup otomatis `/root/cemtrack_web_backup_*.tar.gz` (dibuat `deploy-frontend-apply.sh`).
