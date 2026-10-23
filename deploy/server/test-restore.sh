#!/bin/bash
# Uji PEMULIHAN cadangan DB: pulihkan dump terbaru ke container MariaDB SEMENTARA (tanpa jaringan, data di
# memori) lalu bandingkan dengan DB live. Tidak menyentuh produksi. Jalankan di server: sudo bash test-restore.sh
# Bukti yang dicari: dump benar-benar bisa diimpor (bukan sekadar utuh), jumlah tabel dan baris sesuai.
set -uo pipefail
CD=/opt/cemtrack-docker
C="docker compose -f $CD/docker-compose.prod.yml --env-file $CD/deploy/docker/.env"
NAME=cemtrack-restore-test
DUMP=$(ls -1 /root/backup_container_*.sql 2>/dev/null | sort | tail -1)
[ -n "$DUMP" ] || { echo "GAGAL: tidak ada cadangan di /root"; exit 1; }
IMAGE=$(docker inspect -f '{{.Config.Image}}' cemtrack-docker-db-1 2>/dev/null || echo mariadb:10.11)
cleanup() { docker rm -f "$NAME" >/dev/null 2>&1; }
trap cleanup EXIT
cleanup

echo "cadangan  : $DUMP ($(stat -c %s "$DUMP") byte, $(date -r "$DUMP" '+%F %T'))"
echo "image     : $IMAGE (sama dengan produksi)"
docker run -d --name "$NAME" --network none --memory 512m \
  -e MARIADB_ALLOW_EMPTY_ROOT_PASSWORD=1 -e MARIADB_DATABASE=chem_track \
  --tmpfs /var/lib/mysql:rw,size=512m "$IMAGE" >/dev/null || { echo "GAGAL: container uji tidak bisa dibuat"; exit 1; }

echo -n "menunggu server uji siap"
# Image MariaDB menyalakan server SEMENTARA untuk inisialisasi lalu server FINAL: tunggu "ready for connections" dua kali.
for i in $(seq 1 90); do
  R=$(docker logs "$NAME" 2>&1 | grep -c 'ready for connections')
  if [ "$R" -ge 2 ] && docker exec "$NAME" mariadb -uroot -e 'use chem_track' >/dev/null 2>&1; then echo " ... siap (${i}x)"; break; fi
  echo -n "."; sleep 2
  [ "$i" = 90 ] && { echo; echo "GAGAL: server uji tidak siap"; docker logs --tail 5 "$NAME" 2>&1; exit 1; }
done

echo "mengimpor dump ..."
if ! docker exec -i "$NAME" mariadb -uroot chem_track < "$DUMP"; then echo "GAGAL: impor dump error"; exit 1; fi

Q() { docker exec "$NAME" mariadb -uroot -N chem_track -e "$1" 2>/dev/null; }
L() { $C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" -N chem_track -e "$1"' sh "$1" 2>/dev/null; }

TABEL_UJI=$(Q "select count(*) from information_schema.tables where table_schema='chem_track'")
TABEL_LIVE=$(L "select count(*) from information_schema.tables where table_schema='chem_track'")
echo "tabel     : pulihan=$TABEL_UJI  live=$TABEL_LIVE"

echo "perbandingan jumlah baris (pulihan vs live):"
BEDA=0; TOTAL=0
for t in $(Q "select table_name from information_schema.tables where table_schema='chem_track' order by 1"); do
  a=$(Q "select count(*) from \`$t\`"); b=$(L "select count(*) from \`$t\`"); TOTAL=$((TOTAL+1))
  if [ "$a" != "$b" ]; then BEDA=$((BEDA+1)); printf '  %-32s pulihan=%-6s live=%-6s (selisih %s)\n' "$t" "$a" "$b" "$((b-a))"; fi
done
echo "  $TOTAL tabel dibandingkan, $BEDA berbeda (selisih wajar bila ada aktivitas sejak cadangan dibuat)"

echo "pemeriksaan integritas tabel (CHECK TABLE) pada tabel pulihan:"
BAD=$(docker exec "$NAME" mariadb-check -uroot --check chem_track 2>&1 | grep -vE ' OK$' | head -5)
[ -z "$BAD" ] && echo "  semua tabel OK" || echo "$BAD"

USERS_UJI=$(Q "select count(*) from users"); echo "akun pengguna di pulihan: $USERS_UJI"
if [ "$TABEL_UJI" = "$TABEL_LIVE" ] && [ -z "$BAD" ] && [ "${USERS_UJI:-0}" -gt 0 ]; then
  echo "HASIL: PEMULIHAN BERHASIL - cadangan terbukti dapat dipulihkan"
else
  echo "HASIL: PEMULIHAN BERMASALAH - periksa keluaran di atas"; exit 1
fi
