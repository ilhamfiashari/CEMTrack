#!/usr/bin/env bash
# Build APK rilis (obfuscated) lalu unggah ke server sebagai
# https://cemtrack.id/storage/downloads/cemtrack.apk - dipakai tombol
# "Aplikasi Android" di halaman login (NetworkConsts.androidApkUrl).
#
# File tidak masuk git (storage/app/public di-ignore). Folder debug-symbols
# hasil build TIDAK diunggah. Pakai --skip-build untuk mengunggah APK yang
# sudah ada di build/app/outputs/flutter-apk/.
set -euo pipefail
cd "$(dirname "$0")/.."

SERVER="${SERVER:-root@103.247.10.78}"
REMOTE_DIR="${REMOTE_DIR:-/var/www/CEMTrack/backend/storage/app/public/downloads}"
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

ssh $SSH_OPTS "$SERVER" "mkdir -p '$REMOTE_DIR'"
# Unggah ke nama sementara lalu rename, supaya pengunduh tidak pernah
# mendapat file setengah jadi.
until rsync --partial -e "ssh $SSH_OPTS" "$STAGE/cemtrack.apk" "$STAGE/cemtrack.apk.sha256" "$SERVER:$REMOTE_DIR/.incoming/" 2>/dev/null \
   || { ssh $SSH_OPTS "$SERVER" "mkdir -p '$REMOTE_DIR/.incoming'" && rsync --partial -e "ssh $SSH_OPTS" "$STAGE/cemtrack.apk" "$STAGE/cemtrack.apk.sha256" "$SERVER:$REMOTE_DIR/.incoming/"; }; do
  echo "Unggah terputus, mengulang..."; sleep 3
done
ssh $SSH_OPTS "$SERVER" "cd '$REMOTE_DIR' && mv -f .incoming/cemtrack.apk .incoming/cemtrack.apk.sha256 . && rmdir .incoming && chown -R nginx:nginx . && chmod 644 cemtrack.apk cemtrack.apk.sha256"

echo "Terunggah. Verifikasi:"
curl -sI https://cemtrack.id/storage/downloads/cemtrack.apk | head -5
echo "SHA-256 lokal: $(cut -d' ' -f1 "$STAGE/cemtrack.apk.sha256")"
