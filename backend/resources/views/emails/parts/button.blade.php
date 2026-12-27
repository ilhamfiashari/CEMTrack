{{-- Tombol tautan, dengan alamat cadangan bila tombol tidak bisa ditekan. --}}
<table role="presentation" cellpadding="0" cellspacing="0" border="0" style="margin-top:22px;">
    <tr>
        <td bgcolor="#14743d" style="background-color:#14743d; border-radius:10px;">
            <a href="{{ $url }}" style="display:inline-block; padding:13px 26px; font-size:15px; font-weight:700; color:#ffffff; text-decoration:none;">{{ $label }}</a>
        </td>
    </tr>
</table>
<p style="margin:14px 0 0; font-size:12px; line-height:1.6; color:#66756c;">
    Jika tombol tidak berfungsi, salin tautan ini ke browser:<br>
    <a href="{{ $url }}" style="color:#14743d; word-break:break-all;">{{ $url }}</a>
</p>
