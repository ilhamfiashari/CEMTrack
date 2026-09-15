<?php

/*
|--------------------------------------------------------------------------
| Cross-Origin Resource Sharing (CORS)
|--------------------------------------------------------------------------
|
| Sebelum berkas ini ada, Laravel memakai bawaannya: allowed_origins = ['*'],
| artinya situs mana pun boleh memanggil API ini dari browser.
|
| Itu BUKAN lubang kritis di aplikasi ini, karena autentikasinya memakai
| Bearer token (localStorage), bukan cookie, dan 'supports_credentials'
| bernilai false - browser tidak pernah ikut mengirim kredensial ke origin
| asing, dan situs jahat tidak bisa membaca token milik origin lain. Jadi
| sesi pengguna tidak bisa dibajak lewat jalur ini.
|
| Tetap dibatasi karena dua alasan praktis: menutup penyalahgunaan API dari
| halaman web pihak ketiga (scraping/abuse lewat browser korban), dan supaya
| kalau suatu saat pindah ke autentikasi berbasis cookie, konfigurasinya
| sudah aman lebih dulu - bukan menyisakan '*' yang saat itu berubah jadi
| lubang CSRF sungguhan.
|
*/

$origins = trim((string) env('CORS_ALLOWED_ORIGINS', ''));

if ($origins !== '') {
    // Produksi: daftar origin eksplisit, dipisah koma.
    // Contoh: CORS_ALLOWED_ORIGINS=https://cemtrack.id,https://www.cemtrack.id
    $allowedOrigins = array_values(array_filter(array_map('trim', explode(',', $origins))));
} elseif (env('APP_ENV') === 'production') {
    // Produksi tanpa CORS_ALLOWED_ORIGINS: jatuh ke APP_URL saja, bukan '*'.
    // Sengaja ketat - kalau frontend-nya beda domain, deployer WAJIB mengisi
    // CORS_ALLOWED_ORIGINS. Lebih baik gagal terlihat (request diblokir dan
    // ketahuan saat uji coba) daripada diam-diam terbuka ke seluruh internet.
    $allowedOrigins = array_values(array_filter([env('APP_URL')]));
} else {
    // Dev lokal: bebas, supaya `flutter run -d chrome` di port acak mana pun
    // (5001, 8080, dst) tetap bisa memanggil `php artisan serve`.
    $allowedOrigins = ['*'];
}

return [

    'paths' => ['api/*', 'sanctum/csrf-cookie'],

    'allowed_methods' => ['*'],

    'allowed_origins' => $allowedOrigins,

    'allowed_origins_patterns' => [],

    'allowed_headers' => ['*'],

    'exposed_headers' => [],

    'max_age' => 0,

    // Tetap false: API ini memakai Bearer token, tidak pernah butuh cookie
    // lintas origin. Menyalakannya bersama allowed_origins '*' juga ditolak
    // browser, dan bersama daftar origin eksplisit akan membuka jalur CSRF
    // yang sekarang tidak ada.
    'supports_credentials' => false,

];
