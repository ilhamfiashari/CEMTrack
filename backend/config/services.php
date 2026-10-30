<?php

return [

    'ambient_weather' => [
        'url' => env('AMBIENT_WEATHER_URL', 'https://api.open-meteo.com/v1/forecast'),
        'api_key' => env('AMBIENT_WEATHER_API_KEY'),
    ],

    /*
    |--------------------------------------------------------------------------
    | Third Party Services
    |--------------------------------------------------------------------------
    |
    | This file is for storing the credentials for third party services such
    | as Mailgun, Postmark, AWS and more. This file provides the de facto
    | location for this type of information, allowing packages to have
    | a conventional file to locate the various service credentials.
    |
    */

    'postmark' => [
        'key' => env('POSTMARK_API_KEY'),
    ],

    'resend' => [
        'key' => env('RESEND_API_KEY'),
    ],

    'ses' => [
        'key' => env('AWS_ACCESS_KEY_ID'),
        'secret' => env('AWS_SECRET_ACCESS_KEY'),
        'region' => env('AWS_DEFAULT_REGION', 'us-east-1'),
    ],

    'slack' => [
        'notifications' => [
            'bot_user_oauth_token' => env('SLACK_BOT_USER_OAUTH_TOKEN'),
            'channel' => env('SLACK_BOT_USER_DEFAULT_CHANNEL'),
        ],
    ],

    'ai_inference' => [
        // FastAPI hanya listen di loopback; endpoint publik tetap Laravel.
        'url' => env('AI_INFERENCE_URL', 'http://127.0.0.1:8100'),
        'token' => env('AI_INFERENCE_TOKEN'),
    ],

    'google' => [
        // OAuth Web Client ID bersifat publik, tetapi tetap dapat dioverride
        // per-environment untuk rotasi atau project Firebase yang berbeda.
        'client_id' => env(
            'GOOGLE_CLIENT_ID',
            '417808207068-9jtpmah2s1bsfvpf8fb6t9dq0cd2t52p.apps.googleusercontent.com'
        ),
    ],

];
