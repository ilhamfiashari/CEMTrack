#!/usr/bin/env bash
# Build APK rilis (obfuscated) lalu unggah ke server sebagai
# https://cemtrack.id/storage/downloads/cemtrack.apk - dipakai tombol
# "Aplikasi Android" di halaman login (NetworkConsts.androidApkUrl).
#
# File tidak masuk git (storage/app/public di-ignore). Folder debug-symbols
# hasil build TIDAK diunggah. Pakai --skip-build untuk mengunggah APK yang
# sudah ada di build/app/outputs/flutter-apk/.
#
# Polanya sama dengan deploy-web.sh: tar lewat stdin ke skrip server-side
# yang jalan root lewat sudo (lihat backend/deploy-apk-apply.sh) - BUKAN
# rsync+ssh manual seperti versi lama skrip ini, karena backend/storage di
# server (root:nginx) tidak bisa ditulis langsung oleh user SSH biasa tanpa
# sudo, dan butuh restorecon (SELinux) setelah file baru masuk.
set -euo pipefail
cd "$(dirname "$0")/.."

# Server lama (root@<IP-SERVER-LAMA>) sudah dimatikan sejak migrasi 2026-10-13/14
# - lihat README/memory deploy. Produksi sekarang di sini, user non-root
# dengan passwordless sudo.
SERVER="${SERVER:-CEMTrack@103.250.11.63}"
APK="build/app/outputs/flutter-apk/app-release.apk"
SSH_OPTS="-o ConnectTimeout=30 -o ServerAliveInterval=5 -o ServerAliveCountMax=6 -o IPQoS=none"

if [[ "${1:-}" != "--skip-build" ]]; then
  ./scripts/build_release.sh apk
fi
[[ -f "$APK" ]] || { echo "APK tidak ditemukan: $APK" >&2; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
cp "$APK" "$STAGE/cemtrack.apk"
(cd "$STAGE" && shasum -a 256 cemtrack.apk > cemtrack.apk.sha256)

echo "Mengirim APK ke $SERVER dan memasangnya ke volume storage container..."
ssh $SSH_OPTS "$SERVER" "mkdir -p /opt/cemtrack-docker/bin"
scp -q $SSH_OPTS ../backend/deploy-apk-apply.sh "$SERVER:/opt/cemtrack-docker/bin/deploy-apk-apply.sh"
tar -czf - -C "$STAGE" cemtrack.apk cemtrack.apk.sha256 \
  | ssh $SSH_OPTS "$SERVER" "sudo bash /opt/cemtrack-docker/bin/deploy-apk-apply.sh"

echo "Terunggah. Verifikasi:"
curl -sI https://cemtrack.id/storage/downloads/cemtrack.apk | head -5
echo "SHA-256 lokal: $(cut -d' ' -f1 "$STAGE/cemtrack.apk.sha256")"
