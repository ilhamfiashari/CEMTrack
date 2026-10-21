# Migrasi cemtrack.id: nginx/PHP-FPM langsung -> Docker

Prinsip: **server lama tidak disentuh sampai Docker terbukti jalan**, DB lama tidak
dihapus, dan rollback = nyalakan lagi service lama (~1 menit). Semua perintah dijalankan
manual di server (`ssh CEMTrack@103.250.11.63`). Jalankan satu fase, cek hasilnya, baru lanjut.

## Fase 0 - Pengecekan (hanya membaca)
```bash
sudo grep -E '^(DB_CONNECTION|DB_HOST|DB_DATABASE|DB_USERNAME|APP_URL|HASH_DRIVER)' /var/www/CEMTrack/backend/.env
sudo ls /etc/letsencrypt/live/            # harus ada cemtrack.id
docker --version; docker compose version  # kalau belum ada: fase 1
df -h /var /var/lib; free -m              # butuh >= 5 GB bebas, RAM cukup untuk 4 container
sudo systemctl is-active nginx php-fpm cemtrack-ai mariadb
```
Berhenti dan kabari kalau `DB_CONNECTION` bukan `mysql` (mis. sqlite) - langkah dump DB berbeda.

## Fase 1 - Pasang Docker (tidak mengganggu layanan jalan)
```bash
sudo dnf -y install dnf-plugins-core
sudo dnf config-manager --add-repo https://download.docker.com/linux/rhel/docker-ce.repo
sudo dnf -y install docker-ce docker-ce-cli containerd.io docker-compose-plugin
sudo systemctl enable --now docker
sudo docker run --rm hello-world
```
> Catatan AlmaLinux 10 (VPS ini): setelah install, `docker` GAGAL start karena kernel tak punya `xt_addrtype`/`ip_tables`.
> Solusi yang terbukti: swap 2 GB; `sudo alternatives --set iptables /usr/sbin/iptables-nft`; `net.ipv4.ip_forward=1` di
> `/etc/sysctl.d/`; dan `{"firewall-backend":"nftables"}` di `/etc/docker/daemon.json` (Docker 29), lalu `systemctl restart docker`.

(Kalau repo RHEL belum mendukung AlmaLinux 10, hentikan dan kabari - jangan pakai podman-docker diam-diam.)

## Fase 2 - Backup (WAJIB, sebelum apa pun)
```bash
B=/root/migrasi_$(date +%Y%m%d_%H%M); sudo mkdir -p $B
sudo mysqldump --single-transaction --routines --triggers --all-databases > /tmp/all.sql && sudo mv /tmp/all.sql $B/
sudo tar czf $B/storage.tgz -C /var/www/CEMTrack/backend storage
sudo cp /var/www/CEMTrack/backend/.env $B/backend.env
sudo cp /etc/cemtrack-ai.env $B/
sudo tar czf $B/nginx_letsencrypt.tgz /etc/nginx /etc/letsencrypt
sudo ls -lh $B; echo $B
```
Salin juga `$B` ke Mac (`scp`). Backup yang belum pernah dicoba restore belum dianggap aman:
cek `gzip -t` / `head` pada dump.

## Fase 3 - Siapkan stack Docker, jalan PARALEL di port 8080/8443
Stack bekerja dari SALINAN di `/opt/cemtrack-docker`, bukan dari `/var/www/CEMTrack`: tidak perlu `git pull`
(ownership swap sempat membuat nginx lama tak bisa baca backend) dan label SELinux `:z` tidak mengubah
file yang dipakai situs live.

Dari Mac (ship image + file konfigurasi):
```bash
bash deploy/docker/build-and-ship.sh
ssh CEMTrack@103.250.11.63 'sudo mkdir -p /opt/cemtrack-docker/{backend,deploy/docker/nginx,frontend/build} && sudo chown -R CEMTrack /opt/cemtrack-docker'
scp docker-compose.prod.yml CEMTrack@103.250.11.63:/opt/cemtrack-docker/
scp deploy/docker/nginx/cemtrack.conf CEMTrack@103.250.11.63:/opt/cemtrack-docker/deploy/docker/nginx/
scp deploy/docker/.env.example CEMTrack@103.250.11.63:/opt/cemtrack-docker/deploy/docker/.env
```

Di server:
```bash
cd /opt/cemtrack-docker
sudo cp /var/www/CEMTrack/backend/.env backend/.env && sudo chown CEMTrack backend/.env
sudo cp -a /var/www/CEMTrack/frontend/build/web frontend/build/web
# edit deploy/docker/.env: DB_PASSWORD (samakan dgn .env lama atau buat baru), DB_ROOT_PASSWORD,
# AI_INTERNAL_TOKEN (openssl rand -hex 32), HTTP_PORT=8080, HTTPS_PORT=8443
C="sudo docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"
$C create nginx            # membuat volume
# salin sertifikat ke volume (label=disable: container_t tak boleh baca file bertipe cert_t/etc_t di host)
sudo docker run --rm --security-opt label=disable -v cemtrack-docker_letsencrypt:/le -v /etc/letsencrypt:/src:ro alpine sh -c 'cp -rL /src/. /le/'
$C up -d db ai app
```
Nama volume = `<nama-folder>_<volume>`; cek dengan `sudo docker volume ls`.

### Impor data (hanya MEMBACA dari sumber live)
```bash
sudo mysqldump --single-transaction --routines --triggers chem_track | \
  $C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"'
sudo docker run --rm --security-opt label=disable -v cemtrack-docker_app_storage:/dst -v /var/www/CEMTrack/backend/storage:/src:ro alpine \
  sh -c 'cp -a /src/. /dst/ && chown -R 33:33 /dst'
$C up -d nginx
```

### Uji (live masih dilayani server lama)
```bash
curl -sk -o /dev/null -w '%{http_code}\n' https://127.0.0.1:8443/ --resolve cemtrack.id:8443:127.0.0.1 -H 'Host: cemtrack.id'   # 200
curl -sk -o /dev/null -w '%{http_code}\n' https://cemtrack.id:8443/api/<route-terlindungi> --resolve cemtrack.id:8443:127.0.0.1  # 401
$C exec app php artisan migrate:status | tail
$C logs --tail=50 app ai nginx
```
Uji login nyata (akun uji) lewat `--resolve`, termasuk user ber-hash bcrypt lama, dan cek `/storage/downloads/cemtrack.apk`.
**Jangan lanjut kalau ada yang gagal.** Bersihkan dengan `$C down` (data live tidak terpengaruh).

## Fase 4 - Cutover (jam sepi, ~2-5 menit downtime)
```bash
cd /var/www/CEMTrack/backend && php artisan down      # hentikan tulis
# dump final -> impor ulang (agar data terbaru ikut)
sudo mysqldump --single-transaction --routines --triggers chem_track > /tmp/final.sql
$C exec -T db sh -c 'mariadb -uroot -p"$MARIADB_ROOT_PASSWORD" "$MARIADB_DATABASE"' < /tmp/final.sql
# sinkron storage terakhir (upload baru):
sudo docker run --rm --security-opt label=disable -v cemtrack-docker_app_storage:/dst -v /var/www/CEMTrack/backend/storage:/src:ro alpine sh -c 'cp -a /src/. /dst/ && chown -R 33:33 /dst'
# tukar port
sudo systemctl stop nginx php-fpm cemtrack-ai
# ubah HTTP_PORT/HTTPS_PORT di deploy/docker/.env (hapus barisnya), lalu:
$C up -d --force-recreate nginx
curl -sk -o /dev/null -w '%{http_code}\n' https://cemtrack.id/ --resolve cemtrack.id:443:127.0.0.1
```
Biarkan `mariadb` host tetap hidup dan datanya utuh - itu jaring pengaman rollback.
Jangan `systemctl disable` apa pun dulu.

## Rollback (kapan saja dalam masa pantau)
```bash
$C stop nginx
sudo systemctl start php-fpm cemtrack-ai nginx
cd /var/www/CEMTrack/backend && php artisan up
```
Catatan: data yang masuk saat Docker aktif ada di DB container, bukan DB lama. Kalau rollback
setelah ada transaksi baru, dump DB container dan impor ke DB lama dulu.

## Fase 5 - Setelah stabil (>= 1-2 minggu)
- Perpanjang sertifikat: `sudo docker compose ... run --rm certbot renew --webroot -w /var/www/certbot`,
  jadwalkan lewat cron/systemd timer, lalu `$C exec nginx nginx -s reload`. **Pastikan ini jalan sebelum
  sertifikat lama habis**, karena certbot host tidak lagi memperbarui salinan di volume.
- Baru setelah itu `systemctl disable nginx php-fpm cemtrack-ai`, dan sesuaikan `deploy-web.sh` /
  `deploy-backend.sh` / `publish_apk.sh` (tidak lagi `chown nginx` di host; backend = `docker compose up -d --build app`).
- Aktifkan firewall: hanya 22, 80, 443 (Docker mem-bypass firewalld untuk port yang dipublikasikan; DB & AI
  sengaja tidak dipublikasikan).
