@extends('emails.layout')

@section('preview', 'Verifikasi email Anda untuk mengaktifkan akun CEMTrack.')
@section('eyebrow', 'Verifikasi email')
@section('title', 'Aktifkan akun Anda')
@section('title_en', 'Activate your account')

@section('intro')
    Halo, {{ $name }}. Terima kasih sudah mendaftar di CEMTrack. Tekan tombol di bawah untuk memastikan email ini milik Anda.
@endsection

@section('content')
    @include('emails.parts.button', ['url' => $verifyUrl, 'label' => 'Verifikasi Email Saya'])
    <p style="margin:14px 0 0; font-size:13px; color:#4e5e55;">Tautan berlaku 24 jam · The link is valid for 24 hours</p>
@endsection

@section('note', 'Jika Anda tidak merasa mendaftar di CEMTrack, abaikan email ini.')
@section('note_en', 'If you did not sign up for CEMTrack, ignore this e-mail.')
@section('reason', 'Email ini dikirim karena alamat ini dipakai untuk mendaftar di CEMTrack.')
