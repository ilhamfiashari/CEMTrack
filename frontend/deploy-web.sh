#!/bin/bash
# Build Flutter web (release) lalu kirim & pasang ke VPS menggantikan
# /opt/cemtrack-docker/frontend/build/web (dilayani container nginx). Jalankan dari folder frontend/ ini.
#
# Pakai:
#   ./deploy-web.sh

set -e

FLUTTER_BIN="$HOME/Downloads/Baru/flutter/bin"
export PATH="$FLUTTER_BIN:$PATH"

VPS_HOST="CEMTrack@103.250.11.63"

echo "==> flutter build web --release"
flutter build web --release

# Cache registrant plugin web di .dart_tool bisa diam-diam usang (pernah tidak
# memuat plugin printing, sehingga Export PDF gagal dengan MissingPluginException
# di semua browser). Pastikan jumlah plugin terdaftar sama dengan yang dikenali
# Flutter; kalau beda, hapus folder cache build web-nya lalu build ulang.
REGISTRANT=$(ls -t .dart_tool/flutter_build/*/web_plugin_registrant.dart 2>/dev/null | head -1)
EXPECTED=$(python3 -c "import json; print(len(json.load(open('.flutter-plugins-dependencies'))['plugins'].get('web', [])))")
ACTUAL=$(grep -c 'registerWith' "$REGISTRANT" 2>/dev/null || echo 0)
if [ "$EXPECTED" != "$ACTUAL" ]; then
  echo "!! Registrant plugin web usang: terdaftar $ACTUAL dari $EXPECTED plugin ($REGISTRANT)."
  echo "!! Hapus folder $(dirname "$REGISTRANT") lalu jalankan ulang skrip ini."
  exit 1
fi
echo "==> Plugin web terdaftar: $ACTUAL/$EXPECTED"

echo "==> Mengirim build ke VPS dan memasangnya..."
# ServerAlive* - kalau koneksi macet di tengah upload (pernah terjadi saat
# jaringan lokal tidak stabil), SSH akan menyerah dalam ~30 detik alih-alih
# menggantung tanpa batas waktu yang jelas.
SSH_OPTS="-o ServerAliveInterval=10 -o ServerAliveCountMax=3"
# Skrip pemasang selalu dikirim dari repo (tidak bergantung git pull di server).
ssh $SSH_OPTS "$VPS_HOST" "mkdir -p /opt/cemtrack-docker/bin"
scp -q $SSH_OPTS deploy-frontend-apply.sh "$VPS_HOST:/opt/cemtrack-docker/bin/deploy-frontend-apply.sh"
COPYFILE_DISABLE=1 tar --exclude='.DS_Store' --exclude='._*' -czf - -C build/web . \
  | ssh $SSH_OPTS "$VPS_HOST" "sudo bash /opt/cemtrack-docker/bin/deploy-frontend-apply.sh"

echo "==> Verifikasi..."
curl -sk -o /dev/null -w 'https://cemtrack.id/ -> %{http_code}\n' "https://cemtrack.id/"

echo "==> Selesai. Ingat hard refresh browser (Cmd+Shift+R) karena service worker Flutter web caching."
