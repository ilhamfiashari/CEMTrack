<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class MfaOtpMail extends Mailable
{
    use Queueable, SerializesModels;

    public function __construct(
        public string $otp,
        public string $name,
        public int $minutes,
        // 'login' = kode faktor kedua saat masuk; 'change' = kode konfirmasi
        // saat mengubah pengaturan MFA di akun.
        public string $purpose,
    ) {}

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: $this->purpose === 'login'
                ? 'Kode Verifikasi Login — CEMTrack App'
                : 'Kode Konfirmasi Keamanan — CEMTrack App',
        );
    }

    public function content(): Content
    {
        return new Content(view: 'emails.mfa-otp');
    }

    public function attachments(): array
    {
        return [];
    }
}
