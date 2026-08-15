<!DOCTYPE html>
<html>
<head>
    <style>
        body { font-family: 'Inter', sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #eee; border-radius: 10px; }
        .button { display: inline-block; padding: 10px 20px; background-color: #4f46e5; color: #ffffff !important; text-decoration: none; border-radius: 5px; font-weight: bold; margin-top: 20px; }
        .footer { margin-top: 30px; font-size: 0.8em; color: #777; }
        .muted { color: #777; font-size: 0.875em; }
    </style>
</head>
<body>
    <div class="container">
        <h2>Halo, {{ $name }}!</h2>
        <p>Terima kasih sudah mendaftar di CEMTrack. Untuk memastikan email yang Anda daftarkan benar dan aktif, silakan klik tombol di bawah ini untuk memverifikasi akun Anda:</p>
        <a href="{{ $verifyUrl }}" class="button">Verifikasi Email Saya</a>
        <p class="muted">Link ini berlaku selama 24 jam. Setelah email terverifikasi, Anda bisa login menggunakan akun ini di aplikasi CEMTrack.</p>
        <p>Jika Anda tidak merasa mendaftar di CEMTrack, abaikan email ini.</p>
        <div class="footer">
            &copy; {{ date('Y') }} CEMTrack. All rights reserved.
        </div>
    </div>
</body>
</html>
