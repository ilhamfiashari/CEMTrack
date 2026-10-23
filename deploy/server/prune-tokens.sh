#!/bin/bash
# Pangkas token Sanctum yang sudah melewati kedaluwarsa mutlak (30 hari, config sanctum.expiration; ditegakkan
# saat autentikasi, jadi token ini sudah tidak berlaku). Margin 1 hari. Kolom expires_at kosong sehingga
# `sanctum:prune-expired` bawaan tidak menyentuhnya. Jalankan sebagai root (timer systemd harian).
set -uo pipefail
cd /opt/cemtrack-docker || exit 1
C="docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"
Q() { $C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" chem_track -N -e "$1"' sh "$1" </dev/null; }
SEBELUM=$(Q "select count(*) from personal_access_tokens")
Q "delete from personal_access_tokens where created_at < now() - interval 31 day" >/dev/null
SESUDAH=$(Q "select count(*) from personal_access_tokens")
echo "token Sanctum: $SEBELUM -> $SESUDAH (dihapus $((SEBELUM-SESUDAH)))"
