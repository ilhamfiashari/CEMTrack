#!/usr/bin/env bash
# Redraws assets/images/phone_*.webp, the pictures phones show instead of the
# moving scene, from the moving scene itself. Run it after the scene or one of
# its photographs changes. Needs Node 22, Google Chrome, cwebp and python3.
set -euo pipefail
cd "$(dirname "$0")/.."

WORK="$(mktemp -d)"
SERVER_PID=""
cleanup() {
  if [[ -n "$SERVER_PID" ]]; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT

flutter build web -t tool/phone_stills_main.dart --no-web-resources-cdn -o "$WORK/web"
python3 -I -m http.server 8765 --bind 127.0.0.1 --directory "$WORK/web" >/dev/null 2>&1 &
SERVER_PID=$!
sleep 1
node tool/phone_stills_shoot.mjs http://127.0.0.1:8765 "$WORK/shots"

for shot in "$WORK"/shots/*.png; do
  cwebp -quiet -q 80 "$shot" -o "assets/images/phone_$(basename "$shot" .png).webp"
done
ls -l assets/images/phone_*.webp
