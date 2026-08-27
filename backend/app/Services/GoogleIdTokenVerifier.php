<?php

namespace App\Services;

use Google\Auth\AccessToken;
use RuntimeException;
use Symfony\Component\Cache\Adapter\FilesystemAdapter;

class GoogleIdTokenVerifier
{
    /**
     * Verify a Google ID token and return its trusted claims.
     *
     * The Google client validates the JWT signature, audience, issuer, and
     * expiration. Identity fields from the request body must never be used as
     * a substitute for these verified claims.
     */
    public function verify(string $idToken): ?array
    {
        $clientId = (string) config('services.google.client_id');

        if ($clientId === '') {
            throw new RuntimeException('Google OAuth client ID is not configured.');
        }

        $cache = new FilesystemAdapter(
            namespace: 'google-id-token',
            defaultLifetime: 3600,
            directory: storage_path('framework/cache/google-oauth'),
        );
        $verifier = new AccessToken(cache: $cache);
        $claims = $verifier->verify($idToken, ['audience' => $clientId]);

        if (! is_array($claims)) {
            return null;
        }

        $emailVerified = filter_var(
            $claims['email_verified'] ?? false,
            FILTER_VALIDATE_BOOL,
        );

        if (
            ! $emailVerified
            || empty($claims['email'])
            || empty($claims['sub'])
        ) {
            return null;
        }

        return $claims;
    }
}
