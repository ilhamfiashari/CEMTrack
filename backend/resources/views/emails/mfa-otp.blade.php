<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    {{-- Paksa email dirender terang; sebagian email client (terutama Gmail)
         me-render ulang warna otomatis saat perangkat dalam dark mode.
         Logo sengaja berupa gambar dengan piringan putih SOLID di dalamnya
         (cemtrack-logo-email.png): isi gambar tidak ikut dibalik, jadi logo
         tetap terbaca di mode gelap. --}}
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <style>
        body { font-family: 'Inter', sans-serif; background: #f7f9fc; color: #111827; }
        .card { max-width: 600px; margin: 30px auto; background: #ffffff; padding: 24px; border-radius: 12px; box-shadow: 0 6px 18px rgba(15,23,42,0.06); }
        .logo { display: block; width: 80px; height: auto; }
        .brand { color: #4f46e5; font-weight: 700; font-size: 20px; text-align: center; }
        .otp { display: inline-block; padding: 10px 16px; background: #f3f4f6; border-radius: 8px; font-weight: 700; letter-spacing: 4px; font-size: 22px; }
        .muted { color: #6b7280; }
        .footer { margin-top: 18px; font-size: 12px; color: #9ca3af; }
    </style>
</head>
<body>
    <div class="card">
        {{-- Piringan PUTIH SOLID ada di dalam gambar logo (bukan latar CSS/bgcolor):
             client email mode gelap (Gmail dll.) membalik warna latar CSS, tetapi
             tidak mengubah isi gambar, jadi logo tetap terbaca di mode gelap. --}}
        <img src="https://cemtrack.id/storage/branding/cemtrack-logo-email.png" alt="CEMTrack App" class="logo" width="88" height="88" style="display:block; margin:0 auto 14px; width:88px; height:88px; border-radius:50%;">
        <div class="brand">CEMTrack App</div>
        <p>Halo, {{ $name }}.</p>
        <p class="muted">
            @if ($purpose === 'login')
                Seseorang baru saja memasukkan password atau akun Google Anda untuk masuk ke CEMTrack. Masukkan kode di bawah ini untuk menyelesaikan login. Kode berlaku selama {{ $minutes }} menit.
            @else
                Gunakan kode di bawah ini untuk mengonfirmasi perubahan pengaturan keamanan (autentikasi dua faktor) akun Anda. Kode berlaku selama {{ $minutes }} menit.
            @endif
        </p>
        <div style="text-align:center; margin:18px 0;">
            <span class="otp">{{ $otp }}</span>
        </div>
        <p class="muted">Jangan bagikan kode ini kepada siapapun. Jika bukan Anda yang melakukannya, abaikan email ini dan segera ganti password akun Anda.</p>
        <div class="footer">&copy; {{ date('Y') }} CEMTrack</div>
    </div>
</body>
</html>
