<?php

namespace App\Services;

use App\Models\Passkey;
use App\Models\User;
use Illuminate\Support\Facades\Cache;
use Illuminate\Validation\ValidationException;
use ParagonIE\ConstantTime\Base64UrlSafe;
use Webauthn\AuthenticatorAssertionResponse;
use Webauthn\AuthenticatorAssertionResponseValidator;
use Webauthn\AuthenticatorAttestationResponse;
use Webauthn\AuthenticatorAttestationResponseValidator;
use Webauthn\AuthenticatorSelectionCriteria;
use Webauthn\CeremonyStep\CeremonyStepManagerFactory;
use Webauthn\CredentialRecord;
use Webauthn\Denormalizer\WebauthnSerializerFactory;
use Webauthn\PublicKeyCredential;
use Webauthn\PublicKeyCredentialCreationOptions;
use Webauthn\PublicKeyCredentialParameters;
use Webauthn\PublicKeyCredentialRequestOptions;
use Webauthn\PublicKeyCredentialRpEntity;
use Webauthn\PublicKeyCredentialUserEntity;
use Webauthn\AttestationStatement\AttestationStatementSupportManager;

/**
 * Implementasi server-side ceremony WebAuthn. Semua challenge disimpan di
 * cache dan diambil dengan Cache::pull(), jadi tidak dapat dipakai ulang.
 */
class PasskeyService
{
    public function hasCredentials(User $user): bool
    {
        return $user->passkeys()->exists();
    }

    /** @return array<string, mixed> */
    public function registrationOptions(User $user): array
    {
        $options = PublicKeyCredentialCreationOptions::create(
            PublicKeyCredentialRpEntity::create($this->rpName(), $this->rpId()),
            PublicKeyCredentialUserEntity::create($user->email, (string) $user->id, $user->name),
            random_bytes(32),
            [
                PublicKeyCredentialParameters::createPk(-7), // ES256
                PublicKeyCredentialParameters::createPk(-257), // RS256
            ],
            AuthenticatorSelectionCriteria::create(
                userVerification: AuthenticatorSelectionCriteria::USER_VERIFICATION_REQUIREMENT_REQUIRED,
                residentKey: AuthenticatorSelectionCriteria::RESIDENT_KEY_REQUIREMENT_PREFERRED,
            ),
            PublicKeyCredentialCreationOptions::ATTESTATION_CONVEYANCE_PREFERENCE_NONE,
            $user->passkeys->map(fn (Passkey $passkey) => $this->credentialRecord($passkey)->getPublicKeyCredentialDescriptor())->all(),
            $this->ttlMilliseconds(),
        );

        Cache::put($this->registrationKey($user), $this->serializer()->serialize($options, 'json'), $this->ttlSeconds());

        return $this->toArray($options);
    }

    public function verifyRegistration(User $user, array $credential): CredentialRecord
    {
        $savedOptions = Cache::pull($this->registrationKey($user));
        if (! is_string($savedOptions)) {
            throw ValidationException::withMessages(['credential' => 'Challenge passkey tidak ada atau sudah kedaluwarsa. Silakan mulai lagi.']);
        }

        try {
            /** @var PublicKeyCredentialCreationOptions $options */
            $options = $this->serializer()->deserialize($savedOptions, PublicKeyCredentialCreationOptions::class, 'json');
            /** @var PublicKeyCredential $publicKeyCredential */
            $publicKeyCredential = $this->serializer()->deserialize(json_encode($credential, JSON_THROW_ON_ERROR), PublicKeyCredential::class, 'json');

            if (! $publicKeyCredential->response instanceof AuthenticatorAttestationResponse) {
                throw new \UnexpectedValueException('Respons registrasi passkey tidak valid.');
            }

            return AuthenticatorAttestationResponseValidator::create($this->ceremonyFactory()->creationCeremony())
                ->check($publicKeyCredential->response, $options, $this->rpId());
        } catch (\Throwable $exception) {
            report($exception);
            throw ValidationException::withMessages(['credential' => 'Passkey tidak dapat diverifikasi. Silakan coba lagi.']);
        }
    }

    /** @return array<string, mixed> */
    public function assertionOptions(User $user, string $mfaToken): array
    {
        $this->mfaGrantUser($mfaToken, $user->id);

        $options = PublicKeyCredentialRequestOptions::create(
            random_bytes(32),
            $this->rpId(),
            $user->passkeys->map(fn (Passkey $passkey) => $this->credentialRecord($passkey)->getPublicKeyCredentialDescriptor())->all(),
            PublicKeyCredentialRequestOptions::USER_VERIFICATION_REQUIREMENT_REQUIRED,
            $this->ttlMilliseconds(),
        );

        Cache::put($this->assertionKey($mfaToken), $this->serializer()->serialize($options, 'json'), $this->ttlSeconds());

        return $this->toArray($options);
    }

    public function verifyAssertion(string $mfaToken, array $credential): User
    {
        $grant = $this->mfaGrantUser($mfaToken);
        $savedOptions = Cache::pull($this->assertionKey($mfaToken));
        if (! is_string($savedOptions)) {
            throw ValidationException::withMessages(['credential' => 'Challenge passkey tidak ada atau sudah kedaluwarsa. Silakan coba lagi.']);
        }

        $credentialId = $credential['id'] ?? null;
        if (! is_string($credentialId) || $credentialId === '') {
            throw ValidationException::withMessages(['credential' => 'Credential passkey tidak valid.']);
        }

        $passkey = Passkey::where('user_id', $grant['user_id'])->where('credential_id', $credentialId)->first();
        if (! $passkey) {
            throw ValidationException::withMessages(['credential' => 'Passkey tidak terdaftar untuk akun ini.']);
        }

        try {
            /** @var PublicKeyCredentialRequestOptions $options */
            $options = $this->serializer()->deserialize($savedOptions, PublicKeyCredentialRequestOptions::class, 'json');
            /** @var PublicKeyCredential $publicKeyCredential */
            $publicKeyCredential = $this->serializer()->deserialize(json_encode($credential, JSON_THROW_ON_ERROR), PublicKeyCredential::class, 'json');
            if (! $publicKeyCredential->response instanceof AuthenticatorAssertionResponse) {
                throw new \UnexpectedValueException('Respons autentikasi passkey tidak valid.');
            }

            $record = AuthenticatorAssertionResponseValidator::create($this->ceremonyFactory()->requestCeremony())->check(
                $this->credentialRecord($passkey),
                $publicKeyCredential->response,
                $options,
                $this->rpId(),
                (string) $grant['user_id'],
            );

            $passkey->update([
                'credential_data' => $this->serializer()->serialize($record, 'json'),
                'last_used_at' => now(),
            ]);
            Cache::forget($this->mfaGrantKey($mfaToken));

            return User::findOrFail($grant['user_id']);
        } catch (ValidationException $exception) {
            throw $exception;
        } catch (\Throwable $exception) {
            report($exception);
            throw ValidationException::withMessages(['credential' => 'Passkey tidak dapat diverifikasi. Silakan coba lagi.']);
        }
    }

    public function issueMfaGrant(User $user): string
    {
        $token = Base64UrlSafe::encodeUnpadded(random_bytes(32));
        Cache::put($this->mfaGrantKey($token), ['user_id' => $user->id], $this->ttlSeconds());

        return $token;
    }

    /** Hanguskan grant setelah faktor kedua terpenuhi (sekali pakai). */
    public function consumeMfaGrant(string $token): void
    {
        Cache::forget($this->mfaGrantKey($token));
    }

    public function verifyGrantUser(string $token): User
    {
        $grant = $this->mfaGrantUser($token);

        return User::findOrFail($grant['user_id']);
    }

    public function credentialId(CredentialRecord $record): string
    {
        return Base64UrlSafe::encodeUnpadded($record->publicKeyCredentialId);
    }

    public function serializeCredential(CredentialRecord $record): string
    {
        return $this->serializer()->serialize($record, 'json');
    }

    private function credentialRecord(Passkey $passkey): CredentialRecord
    {
        /** @var CredentialRecord $record */
        $record = $this->serializer()->deserialize($passkey->credential_data, CredentialRecord::class, 'json');

        return $record;
    }

    private function ceremonyFactory(): CeremonyStepManagerFactory
    {
        $factory = new CeremonyStepManagerFactory();
        $factory->setAllowedOrigins(config('webauthn.origins'));

        return $factory;
    }

    private function serializer(): \Symfony\Component\Serializer\SerializerInterface
    {
        return (new WebauthnSerializerFactory(AttestationStatementSupportManager::create()))->create();
    }

    /** @return array<string, mixed> */
    private function toArray(object $options): array
    {
        return json_decode($this->serializer()->serialize($options, 'json'), true, flags: JSON_THROW_ON_ERROR);
    }

    /** @return array{user_id: int} */
    private function mfaGrantUser(string $token, ?int $expectedUserId = null): array
    {
        $grant = Cache::get($this->mfaGrantKey($token));
        if (! is_array($grant) || ! isset($grant['user_id']) || ($expectedUserId !== null && (int) $grant['user_id'] !== $expectedUserId)) {
            throw ValidationException::withMessages(['mfa_token' => 'Sesi autentikasi tambahan tidak valid atau sudah kedaluwarsa.']);
        }

        return ['user_id' => (int) $grant['user_id']];
    }

    private function registrationKey(User $user): string
    {
        return 'webauthn:registration:'.$user->id;
    }

    private function assertionKey(string $token): string
    {
        return 'webauthn:assertion:'.hash('sha256', $token);
    }

    private function mfaGrantKey(string $token): string
    {
        return 'webauthn:mfa:'.hash('sha256', $token);
    }

    private function rpId(): string
    {
        return config('webauthn.rp_id');
    }

    private function rpName(): string
    {
        return config('webauthn.rp_name');
    }

    private function ttlSeconds(): int
    {
        return max(60, (int) config('webauthn.challenge_ttl_seconds'));
    }

    private function ttlMilliseconds(): int
    {
        return $this->ttlSeconds() * 1000;
    }
}
