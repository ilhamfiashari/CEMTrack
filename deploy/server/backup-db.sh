#!/bin/bash
# Cadangan DB produksi (container db) ke /root dengan izin 600. Jalankan di server: sudo bash backup-db.sh
# Hanya MEMBACA dari database. Setelah cadangan baru TERBUKTI valid, menyisakan 14 cadangan terbaru
# (yang lebih lama dihapus). Kalau cadangan baru tidak valid, tidak ada yang dihapus.
set -uo pipefail
umask 077

# Kait pemantauan (opsional): isi HC_PING_URL di /etc/cemtrack-backup.env (mis. URL ping healthchecks.io).
# Berhasil -> ping URL; gagal -> ping URL/fail. Tanpa berkas itu skrip berjalan seperti biasa.
[ -f /etc/cemtrack-backup.env ] && . /etc/cemtrack-backup.env
ping_hc() { [ -n "${HC_PING_URL:-}" ] || return 0
  if [ "$1" -eq 0 ]; then curl -fsS -m 10 -o /dev/null "$HC_PING_URL" || true; else curl -fsS -m 10 -o /dev/null "$HC_PING_URL/fail" || true; fi; }
trap 'ping_hc $?' EXIT
cd /opt/cemtrack-docker || { echo "GAGAL: /opt/cemtrack-docker tidak ada"; exit 1; }
F="/root/backup_container_$(date +%Y%m%d_%H%M).sql"

docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env exec -T db \
  sh -c 'mariadb-dump -uroot -p"$MARIADB_ROOT_PASSWORD" --single-transaction --routines --triggers "$MARIADB_DATABASE"' > "$F"
RC=$?
[ $RC -eq 0 ] || { echo "GAGAL: mariadb-dump exit=$RC"; rm -f "$F"; exit 1; }

TABEL=$(grep -c 'CREATE TABLE' "$F")
AKHIR=$(tail -1 "$F")
UKURAN=$(stat -c %s "$F")
ls -l "$F"
echo "tabel : $TABEL (harus 26)"
echo "ukuran: $UKURAN byte"
echo "akhir : $AKHIR"
if [ "$TABEL" -ne 26 ] || ! echo "$AKHIR" | grep -q "Dump completed"; then
  echo "GAGAL: dump tidak valid - JANGAN hapus apa pun"; exit 1
fi
echo "OK: cadangan valid -> $F"

# Retensi: simpan 14 terbaru (nama berformat tanggal, jadi urutan nama = urutan waktu).
KEEP=14
OLD=$(ls -1 /root/backup_container_*.sql 2>/dev/null | sort | head -n -"$KEEP")
if [ -n "$OLD" ]; then
  echo "hapus cadangan lama (di luar $KEEP terbaru):"; echo "$OLD"
  echo "$OLD" | xargs -r shred -u
fi
echo "tersisa: $(ls -1 /root/backup_container_*.sql | wc -l) cadangan"
