<?php

namespace App\Mail;

use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;

/** Email percobaan dari perintah mail:test. */
class TestDeliveryMail extends Mailable
{
    public function envelope(): Envelope
    {
        return new Envelope(subject: 'Percobaan email CEMTrack');
    }

    public function content(): Content
    {
        return new Content(view: 'emails.test-delivery');
    }
}
