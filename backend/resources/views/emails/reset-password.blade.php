<!DOCTYPE html>
<html>
<head>
    <meta charset="utf-8" />
    {{-- Paksa email selalu dirender terang - lihat catatan yang sama di
         reset-password-otp.blade.php --}}
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <style>
        body { font-family: 'Inter', sans-serif; line-height: 1.6; color: #333; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; border: 1px solid #eee; border-radius: 10px; }
        .logo-frame { margin: 0 auto 20px; background-color: #ffffff; border-radius: 10px; }
        .logo { display: block; width: 96px; height: auto; }
        .button { display: inline-block; padding: 10px 20px; background-color: #4f46e5; color: #ffffff !important; text-decoration: none; border-radius: 5px; font-weight: bold; margin-top: 20px; }
        .footer { margin-top: 30px; font-size: 0.8em; color: #777; }
    </style>
</head>
<body>
    <div class="container">
        <table role="presentation" class="logo-frame" width="112" cellpadding="8" cellspacing="0" border="0" bgcolor="#FFFFFF" style="margin:0 auto 20px; background-color:#FFFFFF; border-radius:10px;">
            <tr>
                <td bgcolor="#FFFFFF" style="background-color:#FFFFFF; padding:8px; border-radius:10px;">
                    <img src="https://cemtrack.id/storage/branding/cemtrack-logo.png" alt="CEMTrack App" class="logo" width="96" style="display:block; width:96px; height:auto;">
                </td>
            </tr>
        </table>
        <h2>Halo, {{ $name }}!</h2>
        <p>Kami menerima permintaan untuk mereset password akun CEMTrack App Anda. Silakan klik tombol di bawah ini untuk melanjutkan:</p>
        <a href="{{ $resetUrl }}" class="button">Reset Password</a>
        <p>Jika Anda tidak merasa melakukan permintaan ini, abaikan email ini.</p>
        <div class="footer">
            &copy; {{ date('Y') }} CEMTrack App. All rights reserved.
        </div>
    </div>
</body>
</html>
