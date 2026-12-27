@extends('emails.layout')

@section('preview', 'Buat password baru untuk akun CEMTrack Anda.')
@section('eyebrow', 'Reset password')
@section('title', 'Buat password baru')
@section('title_en', 'Set a new password')

@section('intro')
    Halo, {{ $name }}. Kami menerima permintaan untuk mereset password akun CEMTrack Anda. Tekan tombol di bawah untuk melanjutkan.
@endsection

@section('content')
    @include('emails.parts.button', ['url' => $resetUrl, 'label' => 'Reset Password'])
@endsection

@section('note', 'Jika Anda tidak merasa melakukan permintaan ini, abaikan email ini.')
@section('note_en', 'If you did not ask for this, ignore this e-mail.')
@section('reason', 'Email ini dikirim karena ada permintaan reset password untuk akun CEMTrack Anda.')
