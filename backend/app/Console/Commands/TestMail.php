<?php

namespace App\Console\Commands;

use App\Mail\TestDeliveryMail;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Mail;

/**
 * Mengirim satu email percobaan, supaya gangguan SMTP ketahuan sebelum
 * pengguna menunggu kode yang tidak pernah sampai.
 */
class TestMail extends Command
{
    protected $signature = 'mail:test {address : Alamat penerima}';

    protected $description = 'Kirim email percobaan dan tampilkan penyebabnya bila gagal';

    public function handle(): int
    {
        $address = (string) $this->argument('address');
        if (! filter_var($address, FILTER_VALIDATE_EMAIL)) {
            $this->error('Alamat email tidak valid.');

            return self::INVALID;
        }

        $mailer = (string) config('mail.default');
        $this->line('Mailer: '.$mailer);
        if ($mailer === 'smtp') {
            $this->line('Server: '.config('mail.mailers.smtp.host').':'.config('mail.mailers.smtp.port'));
        }

        try {
            Mail::to($address)->send(new TestDeliveryMail);
        } catch (\Throwable $exception) {
            // Pesan dari server email bisa memuat alamat, tidak pernah kata sandi.
            $this->error('Gagal: '.$exception->getMessage());

            return self::FAILURE;
        }

        $this->info('Terkirim ke '.$address.'. Periksa juga folder spam.');

        return self::SUCCESS;
    }
}
