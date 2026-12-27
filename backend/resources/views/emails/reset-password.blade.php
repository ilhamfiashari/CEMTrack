<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8" />
    {{-- Paksa email dirender terang; sebagian email client (terutama Gmail)
         me-render ulang warna otomatis saat perangkat dalam dark mode.
         Logo sengaja berupa gambar dengan piringan putih SOLID di dalamnya
         (cemtrack-logo-email.png): isi gambar tidak ikut dibalik, jadi logo
         tetap terbaca di mode gelap. --}}
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <style>
        body { font-family: 'Inter', sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #eee; border-radius: 10px; }
        .logo { display: block; width: 96px; height: auto; }
        .button { display: inline-block; padding: 10px 20px; background-color: #148a2e; color: #ffffff !important; text-decoration: none; border-radius: 5px; font-weight: bold; margin-top: 20px; }
        .footer { margin-top: 30px; font-size: 0.8em; color: #777; }
    </style>
</head>
<body>
    <div class="container">
        {{-- Piringan PUTIH SOLID ada di dalam gambar logo (bukan latar CSS/bgcolor):
             client email mode gelap (Gmail dll.) membalik warna latar CSS, tetapi
             tidak mengubah isi gambar, jadi logo tetap terbaca di mode gelap. --}}
        <img src="https://cemtrack.id/storage/branding/cemtrack-logo-email.png" alt="CEMTrack" class="logo" width="96" height="96" style="display:block; margin:0 auto 14px; width:96px; height:96px; border-radius:50%;">
        @include('partials.brand')
        <h2>Halo, {{ $name }}!</h2>
        <p>Kami menerima permintaan untuk mereset password akun CEMTrack Anda. Silakan klik tombol di bawah ini untuk melanjutkan:</p>
        <a href="{{ $resetUrl }}" class="button">Reset Password</a>
        <p>Jika Anda tidak merasa melakukan permintaan ini, abaikan email ini.</p>
        <div class="footer">
            &copy; {{ date('Y') }} CEMTrack
        </div>
    </div>
</body>
</html>
