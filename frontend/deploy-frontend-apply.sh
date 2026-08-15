#!/bin/bash
# Dipanggil dari lokal via: tar czf - -C build/web . | ssh root@VPS 'bash /var/www/CEMTrack/deploy-frontend-apply.sh'
# Menerima tarball build web Flutter dari stdin, lalu memasangnya menggantikan
# /var/www/cemtrack_web (dengan backup otomatis sebelumnya).
set -e

TS=$(date +%Y%m%d%H%M%S)
BACKUP=/root/cemtrack_web_backup_$TS.tar.gz

echo "==> Backup versi lama ke $BACKUP"
tar -czf $BACKUP -C /var/www cemtrack_web

echo '==> Menyimpan tarball baru dari stdin sementara...'
TMP_DIR=$(mktemp -d)
tar -xzf - -C $TMP_DIR

echo '==> Membersihkan file sampah macOS (kalau ada)...'
find $TMP_DIR -iname '.DS_Store' -o -iname '._*' -delete

echo '==> Mengganti isi /var/www/cemtrack_web...'
rm -rf /var/www/cemtrack_web/*
cp -a $TMP_DIR/. /var/www/cemtrack_web/
rm -rf $TMP_DIR

echo '==> Mengatur ulang kepemilikan file...'
chown -R nginx:nginx /var/www/cemtrack_web

echo "==> Selesai. Backup lama ada di $BACKUP kalau perlu rollback."
ls -la /var/www/cemtrack_web | head -10
