#!/bin/bash
# Dipanggil dari lokal via:
#   tar czf - -C <stage> cemtrack.apk cemtrack.apk.sha256 | ssh CEMTrack@VPS 'sudo bash /var/www/CEMTrack/backend/deploy-apk-apply.sh'
# (lihat frontend/scripts/publish_apk.sh - sama persis polanya dengan
# frontend/deploy-frontend-apply.sh, cuma target & isi tarball-nya beda.)
#
# Menerima tarball APK rilis + file .sha256-nya dari stdin, memasangnya ke
# backend/storage/app/public/downloads/ - URL publik yang dipakai tombol
# "Aplikasi Android" di halaman login (NetworkConsts.androidApkUrl di
# frontend): https://cemtrack.id/storage/downloads/cemtrack.apk
set -e

TARGET_DIR=/var/www/CEMTrack/backend/storage/app/public/downloads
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
chown -R nginx:nginx "$TARGET_DIR"
chmod 644 "$TARGET_DIR/cemtrack.apk" "$TARGET_DIR/cemtrack.apk.sha256"

# File baru lewat mktemp berlabel SELinux user_tmp_t, bukan tipe yang boleh
# dibaca nginx - tanpa ini nginx membalas 403 meski permission Unix-nya
# benar (gotcha yang sama dengan deploy-frontend-apply.sh). restorecon tidak
# ada di server tanpa SELinux (no-op aman); abaikan kalau perintahnya tak ada.
if command -v restorecon >/dev/null 2>&1; then
  echo '==> Memulihkan label SELinux...'
  restorecon -R "$TARGET_DIR"
fi

echo "==> Selesai."
ls -la "$TARGET_DIR"
