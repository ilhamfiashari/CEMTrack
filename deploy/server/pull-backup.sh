#!/bin/bash
# Jalankan di MAC (bukan server): menarik cadangan DB terbaru dari server ke ~/Backups/cemtrack.
# Memverifikasi isi dump (26 tabel + "Dump completed") sebelum menyimpan; menyisakan 8 salinan terbaru.
# Cadangan berisi data pengguna: izin 600 / folder 700. Pastikan disk Mac terenkripsi (FileVault).
set -euo pipefail
SERVER="${SERVER:-CEMTrack@103.250.11.63}"
DEST="${DEST:-$HOME/Backups/cemtrack}"
KEEP="${KEEP:-8}"
umask 077
mkdir -p "$DEST"

LATEST=$(ssh -q "$SERVER" 'sudo sh -c "ls -1 /root/backup_container_*.sql | sort | tail -1"')
[ -n "$LATEST" ] || { echo "GAGAL: tidak ada cadangan di server"; exit 1; }
NAME=$(basename "$LATEST")

if [ -f "$DEST/$NAME" ]; then
  echo "Sudah ada: $DEST/$NAME (tidak ditarik ulang)"
else
  TMP="$DEST/.partial.$$"
  trap 'rm -f "$TMP"' EXIT
  ssh -q "$SERVER" "sudo cat $LATEST" > "$TMP"
  TABEL=$(grep -c 'CREATE TABLE' "$TMP" || true)
  AKHIR=$(tail -1 "$TMP")
  if [ "$TABEL" -ne 26 ] || ! echo "$AKHIR" | grep -q "Dump completed"; then
    echo "GAGAL: dump tidak valid (tabel=$TABEL, akhir='$AKHIR') - tidak disimpan"; exit 1
  fi
  mv "$TMP" "$DEST/$NAME"
  trap - EXIT
  echo "OK: $DEST/$NAME ($(stat -f %z "$DEST/$NAME") byte, $TABEL tabel)"
fi

# Retensi: simpan $KEEP terbaru (nama berformat tanggal -> urutan nama = urutan waktu).
ls -1 "$DEST"/backup_container_*.sql | sort -r | tail -n +$((KEEP + 1)) | while read -r f; do
  echo "hapus lama: $f"; rm -f "$f"
done
echo "tersimpan: $(ls -1 "$DEST"/backup_container_*.sql | wc -l) salinan di $DEST"
