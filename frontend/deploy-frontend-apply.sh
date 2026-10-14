#!/bin/bash
# Dipanggil dari lokal via: tar czf - -C build/web . | ssh root@VPS 'bash /var/www/CEMTrack/frontend/deploy-frontend-apply.sh'
# Menerima tarball build web Flutter dari stdin, lalu memasangnya menggantikan
# /var/www/CEMTrack/frontend/build/web (dengan backup otomatis sebelumnya).
set -e

TARGET_DIR=/var/www/CEMTrack/frontend/build/web
TS=$(date +%Y%m%d%H%M%S)
BACKUP=/root/cemtrack_web_backup_$TS.tar.gz

mkdir -p "$TARGET_DIR"

echo "==> Backup versi lama ke $BACKUP"
if [ -n "$(ls -A "$TARGET_DIR" 2>/dev/null)" ]; then
  tar -czf $BACKUP -C /var/www/CEMTrack/frontend/build web
else
  echo "==> (belum ada versi lama untuk di-backup)"
fi

echo '==> Menyimpan tarball baru dari stdin sementara...'
TMP_DIR=$(mktemp -d)
tar -xzf - -C $TMP_DIR

echo '==> Membersihkan file sampah macOS (kalau ada)...'
find $TMP_DIR -iname '.DS_Store' -o -iname '._*' -delete

echo "==> Mengganti isi $TARGET_DIR..."
rm -rf "$TARGET_DIR"/*
cp -a $TMP_DIR/. "$TARGET_DIR"/
rm -rf $TMP_DIR

echo '==> Mengatur ulang kepemilikan file...'
chown -R nginx:nginx /var/www/CEMTrack/frontend

# File baru lewat mktemp berlabel SELinux user_tmp_t, bukan tipe yang boleh
# dibaca nginx (httpd_sys_content_t) - tanpa ini nginx membalas 403 pada
# seluruh isi folder meski permission Unix-nya benar. restorecon tidak ada
# di server tanpa SELinux (no-op aman); abaikan kalau perintahnya tak ada.
if command -v restorecon >/dev/null 2>&1; then
  echo '==> Memulihkan label SELinux...'
  restorecon -R "$TARGET_DIR"
fi

echo "==> Selesai. Backup lama ada di $BACKUP kalau perlu rollback."
ls -la "$TARGET_DIR" | head -10
