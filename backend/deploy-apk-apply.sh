#!/bin/bash
# Dipanggil dari lokal via:
#   tar czf - -C <stage> cemtrack.apk cemtrack.apk.sha256 | ssh CEMTrack@VPS 'sudo bash /opt/cemtrack-docker/bin/deploy-apk-apply.sh'
# (lihat frontend/scripts/publish_apk.sh - sama persis polanya dengan
# frontend/deploy-frontend-apply.sh, cuma target & isi tarball-nya beda.)
#
# Menerima tarball APK rilis + file .sha256-nya dari stdin, memasangnya ke
# backend/storage/app/public/downloads/ - URL publik yang dipakai tombol
# "Aplikasi Android" di halaman login (NetworkConsts.androidApkUrl di
# frontend): https://cemtrack.id/storage/downloads/cemtrack.apk
set -e

# Storage Laravel hidup di volume Docker (dipakai bersama container app & nginx).
VOLUME_ROOT=$(docker volume inspect cemtrack-docker_app_storage --format '{{.Mountpoint}}')
[ -d "$VOLUME_ROOT" ] || { echo "volume cemtrack-docker_app_storage tidak ditemukan" >&2; exit 1; }
TARGET_DIR="$VOLUME_ROOT/app/public/downloads"
mkdir -p "$TARGET_DIR"

echo '==> Menyimpan tarball baru dari stdin sementara...'
TMP_DIR=$(mktemp -d)
tar -xzf - -C "$TMP_DIR"

[ -f "$TMP_DIR/cemtrack.apk" ] || { echo "cemtrack.apk tidak ada di tarball" >&2; exit 1; }
[ -f "$TMP_DIR/cemtrack.apk.sha256" ] || { echo "cemtrack.apk.sha256 tidak ada di tarball" >&2; exit 1; }

echo "==> Memasang ke $TARGET_DIR..."
# Ke nama sementara lalu rename - pengunduh yang sedang mengambil file lama
# tidak pernah mendapat file setengah jadi saat penggantian berlangsung.
mv "$TMP_DIR/cemtrack.apk" "$TARGET_DIR/cemtrack.apk.new"
mv "$TMP_DIR/cemtrack.apk.sha256" "$TARGET_DIR/cemtrack.apk.sha256.new"
mv -f "$TARGET_DIR/cemtrack.apk.new" "$TARGET_DIR/cemtrack.apk"
mv -f "$TARGET_DIR/cemtrack.apk.sha256.new" "$TARGET_DIR/cemtrack.apk.sha256"
rm -rf "$TMP_DIR"

echo '==> Mengatur ulang kepemilikan file...'
chown -R 33:33 "$TARGET_DIR"   # uid www-data di container app
chmod 644 "$TARGET_DIR/cemtrack.apk" "$TARGET_DIR/cemtrack.apk.sha256"

# Label SELinux tidak perlu diurus: container nginx berjalan dengan label=disable.

echo "==> Selesai."
ls -la "$TARGET_DIR"
