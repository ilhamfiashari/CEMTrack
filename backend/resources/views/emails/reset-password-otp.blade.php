@extends('emails.layout')

@section('preview', 'Kode berlaku '.$minutes.' menit. Jangan berikan kepada siapa pun.')
@section('eyebrow', 'Reset password')
@section('title', 'Kode reset password Anda')
@section('title_en', 'Your password reset code')

@section('intro')
    Halo, {{ $name }}. Gunakan kode berikut untuk melanjutkan reset password akun CEMTrack Anda.
@endsection

@section('content')
    @include('emails.parts.code', ['label' => 'KODE OTP', 'code' => $otp, 'minutes' => $minutes])
@endsection

@section('note', 'Jangan berikan kode ini kepada siapa pun, termasuk yang mengaku dari CEMTrack. Jika Anda tidak meminta reset password, abaikan email ini.')
@section('note_en', 'Never share this code with anyone. If you did not ask to reset your password, ignore this e-mail.')
@section('reason', 'Email ini dikirim karena ada permintaan reset password untuk akun CEMTrack Anda.')
