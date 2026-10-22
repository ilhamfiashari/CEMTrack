#!/usr/bin/env bash
# Build image di Mac (linux/amd64) lalu kirim ke server, supaya VPS 2 GB tidak ikut build.
# Pakai: bash deploy/docker/build-and-ship.sh   (server harus sudah punya Docker - Fase 1)
set -euo pipefail
SERVER="${SERVER:-CEMTrack@103.250.11.63}"
cd "$(dirname "$0")/../.."

docker build --pull --platform linux/amd64 -f backend/Dockerfile.prod -t cemtrack-app:prod backend
docker build --platform linux/amd64 -t cemtrack-ai:prod ai-service

for img in cemtrack-app:prod cemtrack-ai:prod; do
  echo "==> kirim $img"
  docker save "$img" | gzip | ssh "$SERVER" 'gunzip | sudo docker load'
done
echo "Selesai. Di server jalankan: docker compose ... up -d (tanpa --build)."
