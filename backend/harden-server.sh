#!/bin/bash
# Pengerasan konfigurasi nginx + PHP di VPS CEMTrack (AlmaLinux 8).
#
# Jalankan dari lokal:
#   ssh root@<IP-SERVER-LAMA> 'bash -s' < backend/harden-server.sh
#   BIND_IP_BLOCK_TO_LOOPBACK=1 ssh root@<IP-SERVER-LAMA> 'bash -s' < backend/harden-server.sh   # + langkah 3
#
# Aman diulang. Sebelum mengubah apa pun, /etc/nginx dan php.d dicadangkan;
# kalau `nginx -t` gagal, konfigurasi otomatis dikembalikan dan nginx tidak
# di-reload.
set -euo pipefail

TS=$(date +%Y%m%d%H%M%S)
BK=/root/hardening_backup_$TS
mkdir -p "$BK"
cp -a /etc/nginx "$BK/nginx"
[ -d /etc/php.d ] && cp -a /etc/php.d "$BK/php.d"
echo "==> Cadangan konfigurasi: $BK"

rollback() {
  echo "!! Gagal - mengembalikan konfigurasi dari $BK"
  rm -rf /etc/nginx && cp -a "$BK/nginx" /etc/nginx
  nginx -t && systemctl reload nginx || true
  exit 1
}

# 1) Sembunyikan versi nginx (header "Server: nginx/1.14.1").
cat > /etc/nginx/conf.d/00-security.conf <<'CONF'
server_tokens off;
CONF
echo "==> [1] server_tokens off"

# 2) Header keamanan: tambahkan `always` (juga pada respons error) dan
#    Permissions-Policy pada server block cemtrack.id.
SITE=/etc/nginx/conf.d/cemtrack_web.conf
if [ -f "$SITE" ]; then
  sed -i 's|add_header X-Frame-Options "SAMEORIGIN";|add_header X-Frame-Options "SAMEORIGIN" always;|' "$SITE"
  sed -i 's|add_header X-Content-Type-Options "nosniff";|add_header X-Content-Type-Options "nosniff" always;|' "$SITE"
  if ! grep -q "Permissions-Policy" "$SITE"; then
    sed -i '/add_header Referrer-Policy/a\    add_header Permissions-Policy "geolocation=(self), camera=(), microphone=(), payment=(), usb=()" always;' "$SITE"
  fi
  echo "==> [2] header keamanan (always + Permissions-Policy)"
fi

# 3) OPSIONAL: server block berbasis IP (Laravel langsung, HTTP polos + sertifikat
#    self-signed) hanya boleh dijangkau oleh proxy internal (127.0.0.1:80), bukan
#    dari internet. Aktifkan dengan BIND_IP_BLOCK_TO_LOOPBACK=1.
LARAVEL=/etc/nginx/conf.d/laravel.conf
if [ "${BIND_IP_BLOCK_TO_LOOPBACK:-0}" = "1" ] && [ -f "$LARAVEL" ]; then
  sed -i 's|^\(\s*\)listen 80;|\1listen 127.0.0.1:80;|' "$LARAVEL"
  sed -i '/^\s*listen 443 ssl;/d' "$LARAVEL"
  echo "==> [3] server block IP dibatasi ke 127.0.0.1:80"
fi

nginx -t 2>&1 || rollback
systemctl reload nginx
echo "==> nginx dimuat ulang"

# 4) PHP: jangan umumkan versi (header X-Powered-By).
if [ -d /etc/php.d ]; then
  echo "expose_php = Off" > /etc/php.d/99-security.ini
  systemctl reload php-fpm 2>/dev/null || systemctl restart php-fpm
  echo "==> [4] expose_php = Off"
fi

echo "==> Selesai. Cadangan: $BK (kembalikan dengan menyalin isinya ke /etc lalu reload nginx)."
echo "==> INGAT: patch OS terpisah - lihat SECURITY.md (dnf update --security, lalu reboot terjadwal)."
