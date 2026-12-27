#!/bin/bash
# Ganti pengaturan email produksi, lalu kirim email percobaan. Jalankan dari Mac:
#
#   SERVER=user@host bash deploy/server/set-mail.sh
#
# Kata sandi diketik di terminal (tidak tampil, tidak masuk riwayat shell) dan
# dikirim lewat stdin SSH. Kalau email percobaan gagal, pengaturan lama dipasang
# kembali.
#
# Port 25, 465 dan 587 keluar diblokir penyedia VPS, jadi Gmail tidak bisa
# dipakai langsung. Pakai penyedia yang melayani port 2525, mis. Brevo
# (smtp-relay.brevo.com), Mailjet (in-v3.mailjet.com), SendGrid
# (smtp.sendgrid.net) atau MailerSend (smtp.mailersend.net).
set -euo pipefail

: "${SERVER:?Isi SERVER, mis. SERVER=user@host bash deploy/server/set-mail.sh}"

ask() { # ask VARIABLE "Pertanyaan" "bawaan"
  local answer
  read -r -p "$2${3:+ [$3]}: " answer
  printf -v "$1" '%s' "${answer:-${3:-}}"
}

ask MAIL_HOST "Server SMTP" "smtp-relay.brevo.com"
ask MAIL_PORT "Port" "2525"
ask MAIL_USERNAME "Username SMTP" ""
read -r -s -p "Kata sandi / SMTP key (tidak tampil): " MAIL_PASSWORD; echo
ask MAIL_FROM_ADDRESS "Alamat pengirim yang sudah diverifikasi penyedia" ""
ask TEST_TO "Kirim percobaan ke" "$MAIL_FROM_ADDRESS"

for value in "$MAIL_HOST" "$MAIL_PORT" "$MAIL_USERNAME" "$MAIL_PASSWORD" "$MAIL_FROM_ADDRESS" "$TEST_TO"; do
  [ -n "$value" ] || { echo "Semua isian wajib." >&2; exit 1; }
  case "$value" in *\'*|*$'\n'*) echo "Tanda petik tunggal dan baris baru tidak didukung." >&2; exit 1;; esac
done

REMOTE='set -euo pipefail
cd /opt/cemtrack-docker
C="sudo docker compose -f docker-compose.prod.yml --env-file deploy/docker/.env"
BACKUP="backend/.env.bak-mail-$(date +%Y%m%d%H%M%S)"
sudo cp -p backend/.env "$BACKUP"
read -r TEST_TO
sudo python3 -c "$PY"
apply() { $C up -d --no-deps --force-recreate app </dev/null && $C restart nginx </dev/null && sleep 5; }
apply
if $C exec -T app php artisan mail:test "$TEST_TO" </dev/null; then
  echo "Pengaturan baru dipakai. Cadangan lama: $BACKUP"
else
  sudo cp -p "$BACKUP" backend/.env
  apply
  echo "Gagal: pengaturan lama dipasang kembali." >&2
  exit 1
fi'

# Menulis ulang hanya baris yang diberikan; isi lain .env tidak disentuh.
PY='import sys
new = dict(line.rstrip("\n").split("=", 1) for line in sys.stdin if "=" in line)
new["MAIL_MAILER"] = "smtp"
new["MAIL_SCHEME"] = "null"
path = "backend/.env"
kept = [l for l in open(path).read().splitlines() if l.split("=", 1)[0] not in new]
quoted = {k: (v if v == "null" else "\x27%s\x27" % v) for k, v in new.items()}
open(path, "w").write("\n".join(kept + ["%s=%s" % p for p in quoted.items()]) + "\n")'

{
  printf '%s\n' "$TEST_TO"
  printf 'MAIL_HOST=%s\n' "$MAIL_HOST"
  printf 'MAIL_PORT=%s\n' "$MAIL_PORT"
  printf 'MAIL_USERNAME=%s\n' "$MAIL_USERNAME"
  printf 'MAIL_PASSWORD=%s\n' "$MAIL_PASSWORD"
  printf 'MAIL_FROM_ADDRESS=%s\n' "$MAIL_FROM_ADDRESS"
} | ssh "$SERVER" "PY=$(printf '%q' "$PY"); export PY; bash -c $(printf '%q' "$REMOTE")"
