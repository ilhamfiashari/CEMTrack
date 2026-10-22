#!/usr/bin/env bash
# Deploy backend Laravel (dan opsional ai-service) ke stack Docker di production.
# Jalankan dari Mac:  bash deploy/docker/deploy-backend.sh        # hanya backend
#                     bash deploy/docker/deploy-backend.sh ai     # backend + ai-service
#                     SKIP_BUILD=1 bash deploy/docker/deploy-backend.sh   # kirim image yang sudah dibuild
# Alur: build image amd64 di Mac -> kirim ke server -> recreate container -> migrate -> uji.
# Catatan: kalau backend/.env berubah, salin dulu ke /opt/cemtrack-docker/backend/.env di server.
set -euo pipefail
SERVER="${SERVER:-CEMTrack@103.250.11.63}"
cd "$(dirname "$0")/../.."

IMAGES=(cemtrack-app:prod)
# SKIP_BUILD=1 -> pakai image cemtrack-app:prod / cemtrack-ai:prod yang sudah ada di Mac (tanpa build ulang).
if [[ "${SKIP_BUILD:-0}" != "1" ]]; then
  docker build --pull --platform linux/amd64 -f backend/Dockerfile.prod -t cemtrack-app:prod backend
  [[ "${1:-}" == "ai" ]] && docker build --platform linux/amd64 -t cemtrack-ai:prod ai-service
fi
[[ "${1:-}" == "ai" ]] && IMAGES+=(cemtrack-ai:prod)

for img in "${IMAGES[@]}"; do
  echo "==> kirim $img"
  docker save "$img" | gzip | ssh "$SERVER" 'gunzip | sudo docker load'
done

ssh "$SERVER" 'bash -s' <<'REMOTE'
set -e
cd /opt/cemtrack-docker
C="sudo docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"
$C up -d --no-deps app ai
# nginx menyimpan IP container app saat start; restart agar tidak 502 setelah app dibuat ulang.
$C restart nginx
sleep 3
$C exec -T app php artisan migrate --force
$C exec -T app php artisan config:clear
$C exec -T app php artisan route:clear
c() { curl -sk -o /dev/null -w "$1: %{http_code}\n" "https://127.0.0.1$2" --resolve cemtrack.id:443:127.0.0.1 -H 'Host: cemtrack.id'; }
c frontend /
c "api (harus 401)" /api/user
$C ps
REMOTE
echo "Selesai."
