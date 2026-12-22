<?php

namespace App\Sicherheit;

use App\Models\Benutzer;
use App\Models\Zugangsschluessel;
use Cose\Algorithm\Manager;
use Cose\Algorithm\Signature\ECDSA\ES256;
use Cose\Algorithm\Signature\RSA\RS256;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;
use ParagonIE\ConstantTime\Base64UrlSafe;
use Symfony\Component\Serializer\Encoder\JsonEncode;
use Symfony\Component\Serializer\Normalizer\AbstractObjectNormalizer;
use Symfony\Component\Serializer\SerializerInterface;
use Throwable;
use Webauthn\AttestationStatement\AttestationStatementSupportManager;
use Webauthn\AttestationStatement\NoneAttestationStatementSupport;
use Webauthn\AttestationStatement\PackedAttestationStatementSupport;
use Webauthn\AttestationStatement\TPMAttestationStatementSupport;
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
use Webauthn\PublicKeyCredentialDescriptor;
use Webauthn\PublicKeyCredentialParameters;
use Webauthn\PublicKeyCredentialRequestOptions;
use Webauthn\PublicKeyCredentialRpEntity;
use Webauthn\PublicKeyCredentialUserEntity;

/**
 * Anmeldung mit Passkey (WebAuthn): Windows Hello, Fingerabdruck, Gesichtserkennung oder Handy.
 *
 * Ablauf je Vorgang in zwei Schritten: Munus erzeugt Optionen mit einer einmaligen Herausforderung
 * und merkt sie sich in der Sitzung (höchstens fünf Minuten); der Browser fragt das Gerät und
 * schickt die signierte Antwort zurück, die hier geprüft wird. Der Passkey gilt nur für die
 * Domain, unter der er angelegt wurde. Die Geräte müssen den Benutzer selbst prüfen (Fingerabdruck, PIN o. Ä.);
 * Passkeys sind auffindbar, sodass man zur Anmeldung weder E-Mail-Adresse noch Kennwort eingibt.
 */
class Passkeys
{
    private const SITZUNG_REGISTRIERUNG = 'passkeys.registrierung';

    private const SITZUNG_ANMELDUNG = 'passkeys.anmeldung';

    /** Gültigkeit der Herausforderung in Sekunden */
    public const GUELTIGKEIT = 300;

    /**
     * Domain, für die Passkeys gelten (Relying Party ID): die aufgerufene Domain, wie der Browser
     * sie sieht. So passt sie auch, wenn APP_URL abweicht (z. B. mit oder ohne „www“). Eine fremde
     * Domain nützt einem Angreifer nichts: Das Gerät signiert nur für die Domain, auf der der
     * Passkey angelegt wurde, und der Browser setzt die Herkunft selbst.
     */
    public static function domain(): string
    {
        $host = app()->runningInConsole() && ! app()->runningUnitTests() ? null : request()->getHost();

        return $host ?: (string) (parse_url((string) config('app.url'), PHP_URL_HOST) ?: 'localhost');
    }

    /** Herkunft wie im Browser, z. B. https://munus.example.org */
    public static function herkunft(): string
    {
        if (! app()->runningInConsole() || app()->runningUnitTests()) {
            return request()->getSchemeAndHttpHost();
        }
        $teile = parse_url((string) config('app.url'));

        return ($teile['scheme'] ?? 'https').'://'.self::domain().(isset($teile['port']) ? ':'.$teile['port'] : '');
    }

    /** Optionen für einen neuen Passkey des Benutzers (als JSON für den Browser) */
    public static function registrierungsoptionen(Benutzer $benutzer): string
    {
        $optionen = PublicKeyCredentialCreationOptions::create(
            PublicKeyCredentialRpEntity::create('Munus', self::domain()),
            PublicKeyCredentialUserEntity::create($benutzer->emailadresse, self::benutzerkennung($benutzer), $benutzer->name()),
            random_bytes(32),
            [PublicKeyCredentialParameters::createPk(-7), PublicKeyCredentialParameters::createPk(-257)],
            AuthenticatorSelectionCriteria::create(
                userVerification: AuthenticatorSelectionCriteria::USER_VERIFICATION_REQUIREMENT_REQUIRED,
                residentKey: AuthenticatorSelectionCriteria::RESIDENT_KEY_REQUIREMENT_REQUIRED,
            ),
            PublicKeyCredentialCreationOptions::ATTESTATION_CONVEYANCE_PREFERENCE_NONE,
            $benutzer->zugangsschluessel()->get()
                ->map(fn (Zugangsschluessel $z): PublicKeyCredentialDescriptor => PublicKeyCredentialDescriptor::create(
                    PublicKeyCredentialDescriptor::CREDENTIAL_TYPE_PUBLIC_KEY, Base64UrlSafe::decodeNoPadding($z->kennung)))->all(),
            self::GUELTIGKEIT * 1000,
        );
        $json = self::json($optionen);
        session()->put(self::SITZUNG_REGISTRIERUNG, ['optionen' => $json, 'benutzer' => $benutzer->id, 'zeit' => time()]);

        return $json;
    }

    /** Prüft die Antwort des Browsers und speichert den neuen Passkey. */
    public static function registrieren(Benutzer $benutzer, string $antwort, string $bezeichnung): Zugangsschluessel
    {
        $gemerkt = session()->pull(self::SITZUNG_REGISTRIERUNG);
        if (! is_array($gemerkt) || $gemerkt['benutzer'] !== $benutzer->id || time() - $gemerkt['zeit'] > self::GUELTIGKEIT) {
            throw self::fehler('Die Anfrage ist abgelaufen. Bitte erneut versuchen.');
        }
        try {
            $optionen = self::serializer()->deserialize($gemerkt['optionen'], PublicKeyCredentialCreationOptions::class, 'json');
            $credential = self::serializer()->deserialize($antwort, PublicKeyCredential::class, 'json');
            if (! $credential->response instanceof AuthenticatorAttestationResponse) {
                throw self::fehler('Unerwartete Antwort des Geräts.');
            }
            $record = AuthenticatorAttestationResponseValidator::create(self::zeremonien()->creationCeremony())
                ->check($credential->response, $optionen, self::domain());
        } catch (ValidationException $e) {
            throw $e;
        } catch (Throwable $e) {
            report($e);
            throw self::fehler('Der Passkey ließ sich nicht prüfen und wurde nicht gespeichert.');
        }
        $kennung = Base64UrlSafe::encodeUnpadded($record->publicKeyCredentialId);
        if (Zugangsschluessel::query()->where('kennung', $kennung)->exists()) {
            throw self::fehler('Dieser Passkey ist schon hinterlegt.');
        }

        return $benutzer->zugangsschluessel()->create(['bezeichnung' => mb_substr(trim($bezeichnung) ?: 'Passkey', 0, 100),
            'kennung' => $kennung, 'daten' => self::json($record)]);
    }

    /** Optionen für die Anmeldung (ohne Benutzer; der Browser bietet die passenden Passkeys an) */
    public static function anmeldeoptionen(): string
    {
        $optionen = PublicKeyCredentialRequestOptions::create(random_bytes(32), self::domain(), [],
            PublicKeyCredentialRequestOptions::USER_VERIFICATION_REQUIREMENT_REQUIRED, self::GUELTIGKEIT * 1000);
        $json = self::json($optionen);
        session()->put(self::SITZUNG_ANMELDUNG, ['optionen' => $json, 'zeit' => time()]);

        return $json;
    }

    /** Prüft die Anmeldung und liefert den Benutzer (nur aktive Benutzer). */
    public static function anmelden(string $antwort): Benutzer
    {
        $gemerkt = session()->pull(self::SITZUNG_ANMELDUNG);
        if (! is_array($gemerkt) || time() - $gemerkt['zeit'] > self::GUELTIGKEIT) {
            throw self::fehler('Die Anfrage ist abgelaufen. Bitte erneut versuchen.');
        }
        try {
            $optionen = self::serializer()->deserialize($gemerkt['optionen'], PublicKeyCredentialRequestOptions::class, 'json');
            $credential = self::serializer()->deserialize($antwort, PublicKeyCredential::class, 'json');
        } catch (Throwable) {
            throw self::fehler('Die Anmeldung mit dem Passkey ist fehlgeschlagen.');
        }
        if (! $credential->response instanceof AuthenticatorAssertionResponse) {
            throw self::fehler('Die Anmeldung mit dem Passkey ist fehlgeschlagen.');
        }
        $schluessel = Zugangsschluessel::query()->with('benutzer')
            ->where('kennung', Base64UrlSafe::encodeUnpadded($credential->rawId))->first();
        if ($schluessel === null) {
            throw self::fehler('Dieser Passkey ist in Munus nicht (mehr) hinterlegt. Bitte mit Kennwort anmelden.');
        }
        try {
            $record = self::serializer()->deserialize($schluessel->daten, CredentialRecord::class, 'json');
            $record = AuthenticatorAssertionResponseValidator::create(self::zeremonien()->requestCeremony())
                ->check($record, $credential->response, $optionen, self::domain(), $credential->response->userHandle);
        } catch (Throwable) {
            throw self::fehler('Die Anmeldung mit dem Passkey ist fehlgeschlagen.');
        }
        $benutzer = $schluessel->benutzer;
        if ($benutzer === null || ! $benutzer->aktiv) {
            throw self::fehler('Die Anmeldung mit dem Passkey ist fehlgeschlagen.');
        }
        // Zähler und Nutzung ohne Protokolleintrag je Anmeldung fortschreiben
        DB::table('zugangsschluessel')->where('id', $schluessel->id)
            ->update(['daten' => self::json($record), 'zuletzt_genutzt_am' => now()]);

        return $benutzer;
    }

    /** Stabile, nicht sprechende Kennung des Benutzers für das Gerät (keine E-Mail-Adresse) */
    private static function benutzerkennung(Benutzer $benutzer): string
    {
        return hash_hmac('sha256', 'benutzer:'.$benutzer->id, (string) config('app.key'), true);
    }

    private static function zeremonien(): CeremonyStepManagerFactory
    {
        $fabrik = new CeremonyStepManagerFactory;
        // Hinter einem Proxy meldet PHP mitunter http, obwohl der Browser https nutzt.
        $fabrik->setAllowedOrigins(array_values(array_unique([self::herkunft(), preg_replace('#^http://#', 'https://', self::herkunft())])));
        $fabrik->setAttestationStatementSupportManager(self::formate());
        // Ohne HTTPS nur auf dem eigenen Rechner (Entwicklung)
        $fabrik->setSecuredRelyingPartyId(['localhost']);

        return $fabrik;
    }

    private static function serializer(): SerializerInterface
    {
        static $serializer = null;

        return $serializer ??= (new WebauthnSerializerFactory(self::formate()))->create();
    }

    /** Bekannte Formate der Gerätebescheinigung; Munus wertet sie nicht aus, nimmt sie aber an. */
    private static function formate(): AttestationStatementSupportManager
    {
        return AttestationStatementSupportManager::create([new NoneAttestationStatementSupport,
            PackedAttestationStatementSupport::create(Manager::create()->add(ES256::create(), RS256::create())),
            TPMAttestationStatementSupport::create()]);
    }

    private static function json(object $wert): string
    {
        return self::serializer()->serialize($wert, 'json', [AbstractObjectNormalizer::SKIP_NULL_VALUES => true, JsonEncode::OPTIONS => JSON_THROW_ON_ERROR]);
    }

    private static function fehler(string $meldung): ValidationException
    {
        return ValidationException::withMessages(['passkey' => $meldung]);
    }
}
