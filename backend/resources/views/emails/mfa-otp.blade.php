<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    {{-- Paksa email selalu dirender terang - tanpa ini, sebagian email
         client (terutama Gmail) me-render ulang warna secara otomatis
         saat perangkat dalam dark mode, termasuk latar putih logo yang
         sengaja dipasang supaya logo (PNG transparan) tetap terlihat
         jelas - kalau ikut dibalik jadi gelap, logonya terlihat hilang
         lagi persis seperti sebelum background putih ditambahkan. --}}
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <style>
        body { font-family: 'Inter', sans-serif; background: #f7f9fc; color: #111827; }
        .card { max-width: 600px; margin: 30px auto; background: #ffffff; padding: 24px; border-radius: 12px; box-shadow: 0 6px 18px rgba(15,23,42,0.06); }
        .logo-frame { margin: 0 auto 14px; background-color: #ffffff; border-radius: 10px; }
        .logo { display: block; width: 80px; height: auto; }
        .brand { color: #4f46e5; font-weight: 700; font-size: 20px; text-align: center; }
        .otp { display: inline-block; padding: 10px 16px; background: #f3f4f6; border-radius: 8px; font-weight: 700; letter-spacing: 4px; font-size: 22px; }
        .muted { color: #6b7280; }
        .footer { margin-top: 18px; font-size: 12px; color: #9ca3af; }
    </style>
</head>
<body>
    <div class="card">
        <table role="presentation" class="logo-frame" width="96" cellpadding="8" cellspacing="0" border="0" bgcolor="#FFFFFF" style="margin:0 auto 14px; background-color:#FFFFFF; border-radius:10px;">
            <tr>
                <td bgcolor="#FFFFFF" style="background-color:#FFFFFF; padding:8px; border-radius:10px;">
                    <img src="https://cemtrack.id/storage/branding/cemtrack-logo.png" alt="CEMTrack App" class="logo" width="80" style="display:block; width:80px; height:auto;">
                </td>
            </tr>
        </table>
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
        <div class="footer">&copy; {{ date('Y') }} CEMTrack App</div>
    </div>
</body>
</html>
