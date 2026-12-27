@extends('emails.layout')

@php($login = $purpose === 'login')

@section('preview', 'Kode berlaku '.$minutes.' menit. Jangan berikan kepada siapa pun.')
@section('eyebrow', $login ? 'Verifikasi dua langkah' : 'Keamanan akun')
@section('title', $login ? 'Kode verifikasi Anda' : 'Konfirmasi perubahan keamanan')
@section('title_en', $login ? 'Your verification code' : 'Confirm your security change')

@section('intro')
    Halo, {{ $name }}.
    @if ($login)
        Gunakan kode berikut untuk menyelesaikan masuk ke CEMTrack.
    @else
        Gunakan kode berikut untuk mengonfirmasi perubahan pengaturan autentikasi dua faktor akun Anda.
    @endif
@endsection

@section('content')
    @include('emails.parts.code', ['label' => 'KODE VERIFIKASI', 'code' => $otp, 'minutes' => $minutes])
@endsection

@section('note')
    Jangan berikan kode ini kepada siapa pun, termasuk yang mengaku dari CEMTrack. Jika bukan Anda yang memintanya, segera ganti password akun Anda.
@endsection
@section('note_en', 'Never share this code with anyone. If you did not ask for it, change your password right away.')
@section('reason', $login ? 'Email ini dikirim karena ada permintaan masuk ke akun CEMTrack Anda.' : 'Email ini dikirim karena ada perubahan pengaturan keamanan yang diminta dari akun CEMTrack Anda.')
