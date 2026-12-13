<?php

namespace App\Versand;

use App\Online\Verbindung;

/**
 * Abmeldung von Newslettern: Jede Mail, die als Newsletter verschickt wird, erhält am Ende einen
 * Hinweis mit Abmeldelink und den Kopf „List-Unsubscribe“, damit Mailprogramme eine
 * Abmeldeschaltfläche zeigen. Der Link führt zur Newslettersperre der Onlinekomponente, mit der
 * Mailadresse vorbelegt; die Sperre kommt beim nächsten Abholen nach Munus. Ohne
 * Onlinekomponente bittet der Hinweis um eine Antwort auf die Mail.
 */
class Abmeldung
{
    public static function link(string $adresse): ?string
    {
        return Verbindung::eingerichtet()
            ? Verbindung::adresse().'/newslettersperre.php?'.http_build_query(['ea' => $adresse], '', '&', PHP_QUERY_RFC3986)
            : null;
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
