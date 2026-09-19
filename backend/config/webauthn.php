<?php

/*
 * WebAuthn hanya aman bila RP ID dan originnya bersifat kanonis. Jangan
 * memakai host dari request, karena header Host dapat dimanipulasi. Production
 * menggunakan cemtrack.id; lingkungan lain wajib mengganti kedua env ini.
 */
return [
    'rp_id' => env('WEBAUTHN_RP_ID', 'cemtrack.id'),
    'rp_name' => env('WEBAUTHN_RP_NAME', 'CEMTrack'),
    'origins' => array_values(array_filter(array_map(
        'trim',
        explode(',', env('WEBAUTHN_ORIGINS', 'https://cemtrack.id')),
    ))),
    'challenge_ttl_seconds' => (int) env('WEBAUTHN_CHALLENGE_TTL_SECONDS', 300),
];
