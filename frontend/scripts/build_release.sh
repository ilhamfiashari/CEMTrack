#!/usr/bin/env bash
# Build APK/AAB rilis dengan Dart code obfuscation aktif.
#
# --obfuscate menyamarkan nama class/method/field internal (mis.
# AuthRepositoryImpl, DeleteVehicleUsecase) menjadi simbol pendek tak
# bermakna di binary hasil kompilasi AOT, sehingga tidak bisa dibaca
# langsung lewat `strings` pada APK seperti build default.
#
# CATATAN: --obfuscate TIDAK mengenkripsi ISI string literal (mis. path
# endpoint '/api/admin/users', nama field JSON) - itu tetap plaintext di
# binary karena memang bukan simbol kode, melainkan data string. Menutup
# celah ini butuh pendekatan lain (string encryption custom) yang secara
# sengaja tidak diterapkan di sini karena nilai keamanannya terbatas: siapa
# pun yang meng-intercept traffic HTTPS aplikasi tetap langsung melihat
# path endpoint yang sama, jadi pertahanan sesungguhnya ada di validasi &
# otorisasi sisi server, bukan di client.
#
# --split-debug-info menyimpan peta simbol asli (dibutuhkan untuk
# menerjemahkan kembali crash report via `flutter symbolize`) ke folder
# terpisah di luar APK/AAB. Folder ini WAJIB disimpan aman (bukan di git,
# bukan didistribusikan publik) - kalau bocor, obfuscation di atas jadi
# percuma karena peta pemulihan nama aslinya ikut bocor.
set -euo pipefail

cd "$(dirname "$0")/.."

SYMBOLS_DIR="build/debug-symbols/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$SYMBOLS_DIR"

TARGET="${1:-apk}" # apk | appbundle

case "$TARGET" in
  apk)
    flutter build apk --release --obfuscate --split-debug-info="$SYMBOLS_DIR"
    ;;
  appbundle)
    flutter build appbundle --release --obfuscate --split-debug-info="$SYMBOLS_DIR"
    ;;
  *)
    echo "Target tidak dikenal: $TARGET (gunakan 'apk' atau 'appbundle')" >&2
    exit 1
    ;;
esac

echo ""
echo "Build selesai. Simpan folder simbol ini di tempat aman (bukan git):"
echo "  $SYMBOLS_DIR"
echo "Dipakai nanti untuk symbolicate crash report:"
echo "  flutter symbolize -i <stack_trace.txt> -d $SYMBOLS_DIR/app.android-arm64.symbols"
