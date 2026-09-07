#!/bin/bash
# Build Flutter web (release) lalu kirim & pasang ke VPS menggantikan
# /var/www/CEMTrack/frontend/build/web. Jalankan dari folder frontend/ ini.
#
# Pakai:
#   ./deploy-web.sh

set -e

FLUTTER_BIN="$HOME/Downloads/Baru/flutter/bin"
export PATH="$FLUTTER_BIN:$PATH"

VPS_HOST="root@103.247.10.78"

echo "==> flutter build web --release"
flutter build web --release

echo "==> Mengirim build ke VPS dan memasangnya..."
# ServerAlive* - kalau koneksi macet di tengah upload (pernah terjadi saat
# jaringan lokal tidak stabil), SSH akan menyerah dalam ~30 detik alih-alih
# menggantung tanpa batas waktu yang jelas.
COPYFILE_DISABLE=1 tar --exclude='.DS_Store' --exclude='._*' -czf - -C build/web . \
  | ssh -o ServerAliveInterval=10 -o ServerAliveCountMax=3 "$VPS_HOST" "bash /var/www/CEMTrack/frontend/deploy-frontend-apply.sh"

echo "==> Verifikasi..."
curl -sk -o /dev/null -w 'https://cemtrack.id/ -> %{http_code}\n' "https://cemtrack.id/"

echo "==> Selesai. Ingat hard refresh browser (Cmd+Shift+R) karena service worker Flutter web caching."
