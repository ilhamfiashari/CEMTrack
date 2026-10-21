#!/bin/bash
# Dijalankan di SERVER lewat deploy-web.sh (dikirim lewat scp ke /opt/cemtrack-docker/bin/ lalu `sudo bash`):
#   tar czf - -C build/web . | ssh VPS 'sudo bash /opt/cemtrack-docker/bin/deploy-frontend-apply.sh'
# Menerima tarball build web Flutter dari stdin dan memasangnya menggantikan isi
# /opt/cemtrack-docker/frontend/build/web - folder yang di-mount (read-only) ke container nginx.
# Folder dibiarkan sama (hanya isinya yang diganti) supaya bind-mount container tetap valid.
# Label SELinux tidak perlu diurus: container nginx berjalan dengan label=disable (lihat docker-compose.prod.yml).
set -e

TARGET_DIR=/opt/cemtrack-docker/frontend/build/web
TS=$(date +%Y%m%d%H%M%S)
BACKUP=/root/cemtrack_web_backup_$TS.tar.gz

mkdir -p "$TARGET_DIR"

echo "==> Backup versi lama ke $BACKUP"
if [ -n "$(ls -A "$TARGET_DIR" 2>/dev/null)" ]; then
  tar -czf $BACKUP -C /opt/cemtrack-docker/frontend/build web
else
  echo "==> (belum ada versi lama untuk di-backup)"
fi

echo '==> Menyimpan tarball baru dari stdin sementara...'
TMP_DIR=$(mktemp -d)
tar -xzf - -C $TMP_DIR

echo '==> Membersihkan file sampah macOS (kalau ada)...'
find $TMP_DIR \( -iname '.DS_Store' -o -iname '._*' \) -delete

[ -f "$TMP_DIR/index.html" ] || { echo "index.html tidak ada di tarball - batal, versi lama tidak diubah" >&2; rm -rf $TMP_DIR; exit 1; }

echo "==> Mengganti isi $TARGET_DIR..."
rm -rf "$TARGET_DIR"/*
cp -a $TMP_DIR/. "$TARGET_DIR"/
rm -rf $TMP_DIR

echo '==> Mengatur ulang kepemilikan & permission...'
chown -R root:root "$TARGET_DIR"
chmod -R a+rX "$TARGET_DIR"

echo "==> Selesai. Backup lama ada di $BACKUP kalau perlu rollback."
ls -la "$TARGET_DIR" | head -10
