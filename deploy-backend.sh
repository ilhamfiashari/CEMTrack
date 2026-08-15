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

echo '==> Mengatur ulang kepemilikan file...'
chown -R nginx:nginx /var/www/CEMTrack/backend

echo '==> Selesai. Status migration terkini:'
php artisan migrate:status | tail -5
