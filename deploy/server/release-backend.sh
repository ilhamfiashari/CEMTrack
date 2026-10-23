#!/bin/bash
# Dijalankan di server sebagai root (lewat ci-gate.sh) setelah image baru dimuat.
# Rilis: recreate app/ai -> restart nginx -> migrate -> uji. Gagal di titik mana pun -> kembali ke image :previous.
# Catatan: migrasi yang sudah berhasil dijalankan TIDAK dibatalkan oleh rollback (hanya kodenya).
set -uo pipefail
cd /opt/cemtrack-docker
C="docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"

probe() { [ "$(curl -sk -o /dev/null -w '%{http_code}' "https://127.0.0.1$1" --resolve cemtrack.id:443:127.0.0.1 -H 'Host: cemtrack.id')" = "$2" ]; }
wait_probe() { for _ in $(seq 1 20); do probe "$1" "$2" && return 0; sleep 2; done; return 1; }

rollback() {
  echo "!!! GAGAL: $1 -> kembali ke image sebelumnya"
  for i in app ai; do docker image inspect "cemtrack-$i:previous" >/dev/null 2>&1 && docker tag "cemtrack-$i:previous" "cemtrack-$i:prod"; done
  $C up -d --no-deps --force-recreate app ai
  $C restart nginx
  wait_probe / 200 && echo "ROLLBACK OK (situs 200)" || echo "ROLLBACK GAGAL - periksa manual"
  exit 1
}

$C up -d --no-deps app ai || rollback "recreate app/ai"
$C restart nginx            || rollback "restart nginx"    # nginx menyimpan IP container app saat start
sleep 5
$C exec -T app php artisan migrate --force || rollback "migrate"
$C exec -T app php artisan config:clear >/dev/null
$C exec -T app php artisan route:clear  >/dev/null

wait_probe /          200 || rollback "frontend bukan 200"
wait_probe /api/user  401 || rollback "API tanpa login bukan 401"
echo "RILIS OK: $($C exec -T app php -v | head -1)"
