<?php
/*****************************************************************************
 * Mailversand über SMTP mit PHPMailer (lib/PHPMailer, LGPL 2.1)
 *
 * Zugangsdaten: $VER_SMTP_* in config/verbandinfo.php
 * Alle Mails werden als UTF-8-HTML mit Textalternative verschickt.
 *****************************************************************************/

use PHPMailer\PHPMailer\PHPMailer;
use PHPMailer\PHPMailer\Exception as PHPMailerException;

require_once __DIR__ . "/lib/PHPMailer/Exception.php";
require_once __DIR__ . "/lib/PHPMailer/PHPMailer.php";
require_once __DIR__ . "/lib/PHPMailer/SMTP.php";

/**
 * Mail verschicken.
 *
 * @param string|array $an       Empfänger (Adresse oder Liste von Adressen)
 * @param string       $betreff  Betreff (beliebige Zeichen, wird korrekt kodiert)
 * @param string       $html     Inhalt als HTML
 * @param array        $optionen 'absendername' => Anzeigename,
 *                               'antwort_an'   => Adresse für Antworten,
 *                               'cc' / 'bcc'   => Adresse oder Liste von Adressen
 * @return bool true, wenn der Server die Mail angenommen hat
 */
function Mail_senden($an, string $betreff, string $html, array $optionen = array()): bool
{
    global $VER_SMTP_Host, $VER_SMTP_Port, $VER_SMTP_Sicherheit, $VER_SMTP_Benutzer,
           $VER_SMTP_Passwort, $VER_SMTP_Absender, $VER_mittel, $VER_Email;

    // Ohne SMTP-Server (z. B. in der Musterumgebung) ist der Mailversand abgeschaltet.
    if (trim((string)$VER_SMTP_Host) === "") {
        error_log("munus: kein SMTP-Server eingetragen, Mail nicht versandt: " . Mail_Kopfzeile($betreff));
        return false;
    }

    $mail = new PHPMailer(true);
    try {
        $mail->isSMTP();
        $mail->Host       = (string)$VER_SMTP_Host;
        $mail->Port       = (int)$VER_SMTP_Port;
        $mail->SMTPAuth   = ((string)$VER_SMTP_Benutzer !== "");
        $mail->Username   = (string)$VER_SMTP_Benutzer;
        $mail->Password   = (string)$VER_SMTP_Passwort;
        if ($VER_SMTP_Sicherheit === "ssl") {
            $mail->SMTPSecure = PHPMailer::ENCRYPTION_SMTPS;
        } elseif ($VER_SMTP_Sicherheit === "tls") {
            $mail->SMTPSecure = PHPMailer::ENCRYPTION_STARTTLS;
        } else {
            $mail->SMTPSecure  = "";
            $mail->SMTPAutoTLS = false;
        }
        $mail->CharSet  = PHPMailer::CHARSET_UTF8;
        $mail->Encoding = PHPMailer::ENCODING_BASE64;

        $mail->setFrom((string)$VER_SMTP_Absender, Mail_Kopfzeile($optionen['absendername'] ?? (string)$VER_mittel));
        $mail->addReplyTo(Mail_Kopfzeile($optionen['antwort_an'] ?? (string)$VER_Email));
        $empfaenger = Mail_Adressen($an);
        if (count($empfaenger) === 0) {
            error_log("munus: Mailversand ohne gültigen Empfänger abgebrochen");
            return false;
        }
        foreach ($empfaenger as $adresse) {
            $mail->addAddress($adresse);
        }
        foreach (Mail_Adressen($optionen['cc'] ?? array()) as $adresse) {
            $mail->addCC($adresse);
        }
        foreach (Mail_Adressen($optionen['bcc'] ?? array()) as $adresse) {
            $mail->addBCC($adresse);
        }

        $mail->isHTML(true);
        $mail->Subject = Mail_Kopfzeile($betreff);
        $mail->Body    = $html;
        $mail->AltBody = Mail_Textfassung($html);

        return $mail->send();
    } catch (PHPMailerException $e) {
        error_log("munus: Mailversand fehlgeschlagen: " . $mail->ErrorInfo);
        return false;
    }
}

/** Adressliste vereinheitlichen: Liste oder durch Komma/Semikolon getrennter Text, nur gültige Adressen */
function Mail_Adressen($adressen): array
{
    $liste = array();
    foreach ((array)$adressen as $eintrag) {
        foreach (preg_split('/[,;]/', (string)$eintrag) as $adresse) {
            $adresse = Mail_Kopfzeile($adresse);
            if ($adresse !== "" && PHPMailer::validateAddress($adresse)) {
                $liste[] = $adresse;
            } elseif ($adresse !== "") {
                error_log("munus: ungültige Mailadresse übersprungen: " . $adresse);
            }
        }
    }
    return array_values(array_unique($liste));
}

/** Zeilenumbrüche aus Kopfzeilen entfernen (Schutz gegen Header-Injection) */
function Mail_Kopfzeile(string $wert): string
{
    return trim(str_replace(array("\r", "\n", "\0"), " ", $wert));
}

/** Einfache Textfassung einer HTML-Mail für Mailprogramme ohne HTML */
function Mail_Textfassung(string $html): string
{
    $text = preg_replace('/<(head|style|script|title)\b[^>]*>.*?<\/\1>/is', "", $html);
    $text = preg_replace('/<li\b[^>]*>/i', "\n- ", $text);
    $text = preg_replace('/<br\s*\/?>|<\/p>|<\/tr>|<\/h[1-6]>|<\/?(ul|ol|div|table)\b[^>]*>/i', "\n", $text);
    $text = preg_replace('/<a [^>]*href=["\']([^"\']+)["\'][^>]*>(.*?)<\/a>/is', '$2 ($1)', $text);
    $text = html_entity_decode(strip_tags($text), ENT_QUOTES | ENT_HTML5, "UTF-8");
    $text = preg_replace("/[ \t]+\n/", "\n", preg_replace("/^[ \t]+/m", "", $text));
    return trim(preg_replace("/\n{3,}/", "\n\n", $text));
}
