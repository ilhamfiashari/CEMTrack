{{-- Kotak kode. Angkanya tetap satu teks utuh supaya bisa disalin. --}}
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="margin-top:22px;">
    <tr>
        <td align="center" bgcolor="#eef7f1" style="background-color:#eef7f1; border:1px solid #cfe6d8; border-radius:14px; padding:20px 12px;">
            <div style="font-size:12px; font-weight:700; letter-spacing:0.14em; color:#14743d;">{{ $label }}</div>
            <div style="margin-top:12px; padding-left:10px; font-family:'SFMono-Regular',Menlo,Consolas,monospace; font-size:34px; line-height:1.1; font-weight:700; letter-spacing:10px; color:#13211a;">{{ $code }}</div>
            <div style="margin-top:12px; font-size:13px; color:#4e5e55;">Berlaku {{ $minutes }} menit · Valid for {{ $minutes }} {{ (int) $minutes === 1 ? 'minute' : 'minutes' }}</div>
        </td>
    </tr>
</table>
