<?php

namespace App\Versand;

use App\Online\Verbindung;

/**
 * Abmeldung von Newslettern mit einem Klick (RFC 8058): Jede Mail, die als Newsletter verschickt
 * wird, erhält am Ende einen Hinweis mit Abmeldelink und die Köpfe „List-Unsubscribe“ und
 * „List-Unsubscribe-Post“, damit Mailprogramme eine Abmeldeschaltfläche zeigen. Der Link führt auf
 * newsletterabmeldung.php der Onlinekomponente und ist je E-Mail-Adresse mit dem gemeinsamen
 * Schlüssel signiert; dort genügt ein Klick ohne weitere Eingabe. Die Sperre kommt beim nächsten
 * Abholen nach Munus. Ohne Onlinekomponente bittet der Hinweis um eine Antwort auf die Mail.
 */
class Abmeldung
{
    public static function link(string $adresse): ?string
    {
        return Verbindung::eingerichtet()
            ? Verbindung::adresse().'/newsletterabmeldung.php?'.http_build_query(['ea' => $adresse, 's' => self::signatur($adresse)], '', '&', PHP_QUERY_RFC3986)
            : null;
    }

    /**
     * Signatur des Abmeldelinks; die Onlinekomponente prüft sie mit Newsletterabmeldung_Signatur().
     * Die Vorsilbe trennt sie von den Signaturen der Schnittstelle. Sie läuft nicht ab, damit der
     * Link auch in älteren Mails gilt.
     */
    public static function signatur(string $adresse): string
    {
        return hash_hmac('sha256', 'newsletterabmeldung|'.mb_strtolower(trim($adresse)), (string) config('munus.online.schluessel'));
    }

    /** Seite der Onlinekomponente, auf der man Newsletter auswählt oder abbestellt */
    public static function auswahl(): ?string
    {
        return Verbindung::eingerichtet() ? Verbindung::adresse().'/newsletterauswahl.php' : null;
    }

    /** @return array{0: string, 1: string} HTML und Text des Hinweises */
    public static function fuss(string $adresse, string $absender): array
    {
        $link = self::link($adresse);
        $auswahl = self::auswahl();
        $einleitung = 'Du erhältst diese Mail als Newsletter von '.$absender.' an '.$adresse.'.';
        if ($link === null) {
            $text = $einleitung.' Wenn Du keine Newsletter mehr erhalten möchtest, antworte bitte kurz auf diese Mail.';

            return ['<p style="color:#6b7280;font-size:12px">'.e($text).'</p>', "\n\n-- \n".$text];
        }
        $html = '<p style="color:#6b7280;font-size:12px">'.e($einleitung).' Keine Newsletter mehr erhalten: <a href="'.e($link).'">abmelden</a>'
            .($auswahl ? ' · <a href="'.e($auswahl).'">Newsletter auswählen</a>' : '').'</p>';
        $text = "\n\n-- \n".$einleitung."\nKeine Newsletter mehr erhalten: ".$link.($auswahl ? "\nNewsletter auswählen: ".$auswahl : '');

        return [$html, $text];
    }
}
