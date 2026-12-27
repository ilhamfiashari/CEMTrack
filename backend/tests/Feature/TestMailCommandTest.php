<?php

namespace Tests\Feature;

use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class TestMailCommandTest extends TestCase
{
    public function test_sends_one_message_to_the_given_address(): void
    {
        config(['mail.default' => 'array']);

        $this->artisan('mail:test', ['address' => 'uji@contoh.id'])->assertSuccessful();

        $sent = app('mailer')->getSymfonyTransport()->messages();
        $this->assertCount(1, $sent);
        $this->assertSame('uji@contoh.id', $sent[0]->getEnvelope()->getRecipients()[0]->getAddress());
    }

    public function test_reports_why_a_message_cannot_be_sent(): void
    {
        Mail::shouldReceive('raw')->once()->andThrow(new \RuntimeException('Connection timed out'));

        $this->artisan('mail:test', ['address' => 'uji@contoh.id'])
            ->expectsOutputToContain('Connection timed out')
            ->assertFailed();
    }

    public function test_refuses_something_that_is_not_an_address(): void
    {
        Mail::shouldReceive('raw')->never();

        $this->artisan('mail:test', ['address' => 'bukan-email'])->assertExitCode(2);
    }

    public function test_an_unreachable_server_is_given_up_after_a_few_seconds(): void
    {
        $this->assertSame(10, (int) config('mail.mailers.smtp.timeout'));
    }
}
