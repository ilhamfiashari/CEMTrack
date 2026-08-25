#!/bin/bash
set -e

echo '==> Menarik perubahan terbaru dari GitHub...'
cd /var/www/CEMTrack
git pull

echo '==> Install dependency composer...'
cd /var/www/CEMTrack/backend
composer install --no-dev --optimize-autoloader --no-interaction

echo '==> Menjalankan migration...'
php artisan migrate --force

echo '==> Membersihkan cache config...'
php artisan config:clear
php artisan route:clear

echo '==> Mengatur ulang kepemilikan dan permission file...'
# Source code dan konfigurasi tidak boleh dapat diubah oleh proses web.
# Hanya dua direktori runtime Laravel yang perlu writable oleh PHP-FPM.
chown -R root:nginx /var/www/CEMTrack/backend
chown -R nginx:nginx /var/www/CEMTrack/backend/storage
chown -R nginx:nginx /var/www/CEMTrack/backend/bootstrap/cache
chmod 640 /var/www/CEMTrack/backend/.env

echo '==> Selesai. Status migration terkini:'
php artisan migrate:status | tail -5
