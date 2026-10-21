#!/usr/bin/env bash
# Cutover cemtrack.id: nginx/PHP-FPM host -> stack Docker. Jalankan DI SERVER (user CEMTrack, sudo).
# Downtime = dari "stop nginx host" sampai Docker menjawab 200. Gagal di titik mana pun setelah itu -> rollback otomatis.
set -uo pipefail
cd /opt/cemtrack-docker
C="sudo docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"
HOST_SERVICES="php-fpm cemtrack-ai nginx"
LIVE=/var/www/CEMTrack
TS=$(date +%Y%m%d_%H%M)

probe() { # $1=url-path, $2=kode-yang-diharapkan
  [ "$(curl -sk -o /dev/null -w '%{http_code}' "https://127.0.0.1$1" --resolve cemtrack.id:443:127.0.0.1 -H 'Host: cemtrack.id')" = "$2" ]
}
rollback() {
  echo "!!! GAGAL: $1 -> ROLLBACK ke server lama"
  $C stop nginx
  sudo systemctl start $HOST_SERVICES
  sleep 3
  probe / 200 && echo "ROLLBACK OK: situs lama kembali 200" || echo "ROLLBACK GAGAL - cek manual: systemctl status nginx php-fpm"
  exit 1
}

echo "== 0. Pre-flight (belum ada downtime) =="
for s in db ai app nginx; do
  [ -n "$($C ps --status running -q $s)" ] || { echo "container $s tidak jalan - batal"; exit 1; }
done
[ "$($C ps db --format '{{.Health}}')" = healthy ] || { echo "db belum healthy - batal"; exit 1; }
sudo mkdir -p /var/www/certbot
probe / 200 || { echo "situs live sekarang tidak 200 - batal, periksa dulu"; exit 1; }
echo "refresh .env & frontend dari lokasi live"
sudo cp "$LIVE/backend/.env" backend/.env && sudo chown CEMTrack backend/.env
sudo rm -rf frontend/build/web && sudo cp -a "$LIVE/frontend/build/web" frontend/build/web
sed -i '/^HTTP_PORT=/d; /^HTTPS_PORT=/d' deploy/docker/.env

echo "== 1. DOWNTIME MULAI: stop nginx host =="
sudo systemctl stop nginx || rollback "stop nginx"

echo "== 2. Dump final + impor ke container =="
sudo mysqldump --single-transaction --routines --triggers chem_track > /tmp/final_$TS.sql || rollback "mysqldump"
tail -1 /tmp/final_$TS.sql | grep -q "Dump completed" || rollback "dump tidak lengkap"
$C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"' < /tmp/final_$TS.sql || rollback "impor DB"
U_NEW=$($C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" -N -e "select count(*) from chem_track.users"')
U_OLD=$(sudo mysql -N -e "select count(*) from chem_track.users")
[ "$U_NEW" = "$U_OLD" ] || rollback "jumlah user beda (live=$U_OLD docker=$U_NEW)"
echo "user live=$U_OLD docker=$U_NEW (sama)"

echo "== 3. Sinkron storage terakhir =="
sudo docker run --rm --security-opt label=disable -v cemtrack-docker_app_storage:/dst -v $LIVE/backend/storage:/src:ro alpine \
  sh -c 'cp -a /src/. /dst/ && chown -R 33:33 /dst' || rollback "sync storage"

echo "== 4. Stop php-fpm & ai host, nyalakan nginx Docker di 80/443 =="
sudo systemctl stop php-fpm cemtrack-ai
$C up -d --force-recreate nginx || rollback "start nginx docker"
for i in $(seq 1 20); do probe / 200 && break; sleep 2; done
probe / 200            || rollback "frontend bukan 200"
probe /api/user 401    || rollback "API tanpa login bukan 401"
probe /storage/downloads/cemtrack.apk 200 || rollback "APK bukan 200"

echo "== 5. SELESAI: DOWNTIME BERAKHIR =="
curl -s -o /dev/null -w "dari server (domain): %{http_code}\n" https://cemtrack.id/
echo "DB host (lama) TIDAK diubah/dihapus - jaring pengaman rollback. Dump final: /tmp/final_$TS.sql"
echo "Rollback manual kapan saja: $C stop nginx; sudo systemctl start php-fpm cemtrack-ai nginx"
