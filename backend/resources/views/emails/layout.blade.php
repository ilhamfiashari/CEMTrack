{{-- Kerangka semua email CEMTrack. Gaya ditulis inline karena banyak klien
     email membuang isi <style>. Kepalanya biru tua merek dengan warna tulisan
     versi latar gelap (CemTrackColors di cemtrack_brand.dart).

     Logo adalah gambar dengan piringan putih SOLID di dalamnya: klien mode
     gelap membalik warna latar CSS, tetapi tidak mengubah isi gambar, jadi
     logo tetap terlihat. --}}
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <meta name="color-scheme" content="light">
    <meta name="supported-color-schemes" content="light">
    <title>@yield('title') - CEMTrack</title>
</head>
<body style="margin:0; padding:0; background-color:#f1f4f3; font-family:Inter,'Segoe UI',Roboto,Arial,sans-serif; color:#13211a;">
    {{-- Cuplikan yang tampil di daftar kotak masuk. --}}
    <div style="display:none; max-height:0; overflow:hidden; opacity:0;">@yield('preview')</div>
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" bgcolor="#f1f4f3" style="background-color:#f1f4f3;">
        <tr>
            <td align="center" style="padding:28px 12px;">
                <table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:560px;">
                    <tr>
                        <td bgcolor="#0b2347" style="background-color:#0b2347; border-radius:16px 16px 0 0; padding:22px 28px;">
                            <table role="presentation" cellpadding="0" cellspacing="0" border="0">
                                <tr>
                                    <td width="68" valign="middle" style="width:68px;">
                                        <img src="https://cemtrack.id/storage/branding/cemtrack-logo-email.png" alt="CEMTrack" width="56" height="56" style="display:block; width:56px; height:56px; border:0; border-radius:50%;">
                                    </td>
                                    <td valign="middle">
                                        <div style="font-size:22px; line-height:1.1; font-weight:800; letter-spacing:-0.03em; color:#f2f7ff;"><span style="color:#5fdc86;">CEM</span>Track</div>
                                        <div style="margin-top:4px; font-size:13px; font-style:italic; color:#c3d0e6;">Carbon Emission Track</div>
                                    </td>
                                </tr>
                            </table>
                        </td>
                    </tr>
                    <tr>
                        <td bgcolor="#ffffff" style="background-color:#ffffff; padding:30px 28px 26px;">
                            <div style="font-size:12px; font-weight:700; letter-spacing:0.12em; text-transform:uppercase; color:#14743d;">@yield('eyebrow')</div>
                            <h1 style="margin:10px 0 0; font-size:22px; line-height:1.3; font-weight:800; color:#13211a;">@yield('title')</h1>
                            <div style="margin-top:4px; font-size:14px; font-style:italic; color:#66756c;">@yield('title_en')</div>
                            <p style="margin:24px 0 0; font-size:15px; line-height:1.65; color:#2f3f36;">@yield('intro')</p>
                            @yield('content')
                            <p style="margin:24px 0 0; font-size:13px; line-height:1.7; color:#4e5e55;">@yield('note')<br><i style="color:#66756c;">@yield('note_en')</i></p>
                        </td>
                    </tr>
                    <tr>
                        <td bgcolor="#f8faf9" style="background-color:#f8faf9; border-top:1px solid #e1e7e2; border-radius:0 0 16px 16px; padding:18px 28px 20px; font-size:12px; line-height:1.7; color:#66756c;">
                            @yield('reason')<br>
                            <span>&copy; {{ date('Y') }} CEMTrack</span><span> · Pemantauan emisi kendaraan</span>
                        </td>
                    </tr>
                </table>
            </td>
        </tr>
    </table>
</body>
</html>
