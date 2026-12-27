<?php

namespace App\Mail;

use Illuminate\Bus\Queueable;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Queue\SerializesModels;

class PasswordOtpMail extends Mailable
{
    use Queueable, SerializesModels;

    public $otp;
    public $name;
    public $minutes;

    public function __construct($otp, $name, $minutes = 15)
    {
        $this->otp = $otp;
        $this->name = $name;
        $this->minutes = $minutes;
    }

    public function envelope(): Envelope
    {
        return new Envelope(
            subject: 'Kode reset password CEMTrack: '.$this->otp,
        );
    }

    public function content(): Content
    {
        return new Content(
            view: 'emails.reset-password-otp',
        );
    }

    public function attachments(): array
    {
        return [];
    }
}
