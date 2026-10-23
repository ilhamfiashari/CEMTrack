#!/bin/sh
# Deploy-hook certbot (dan dijalankan manual sekali saat pemasangan): menyalin sertifikat ke /etc/cemtrack-certs
# milik uid 101 (pengguna nginx-unprivileged di container). Kunci privat asli di /etc/letsencrypt hanya terbaca
# root, sehingga nginx tanpa hak root membutuhkan salinan ini. Pasang sebagai:
#   /etc/letsencrypt/renewal-hooks/deploy/00-sync-certs-for-docker.sh   (root, mode 755; berjalan SEBELUM reload nginx)
set -eu
SRC=/etc/letsencrypt/live/cemtrack.id
D=/etc/cemtrack-certs
install -d -m 750 -o 101 -g 101 "$D"
# Tulis ke berkas sementara lalu rename (atomik): nginx tidak pernah membaca berkas setengah jadi.
cp -L "$SRC/fullchain.pem" "$D/.fullchain.new"; cp -L "$SRC/privkey.pem" "$D/.privkey.new"
chown 101:101 "$D/.fullchain.new" "$D/.privkey.new"; chmod 644 "$D/.fullchain.new"; chmod 640 "$D/.privkey.new"
mv -f "$D/.fullchain.new" "$D/fullchain.pem"; mv -f "$D/.privkey.new" "$D/privkey.pem"
echo "sertifikat disalin ke $D"
