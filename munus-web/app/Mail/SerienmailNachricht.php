<?php

namespace App\Mail;

use Illuminate\Mail\Attachment;
use Illuminate\Mail\Mailable;
use Illuminate\Mail\Mailables\Address;
use Illuminate\Mail\Mailables\Content;
use Illuminate\Mail\Mailables\Envelope;
use Illuminate\Mail\Mailables\Headers;

/** Eine Serienmail an einen Empfänger, mit HTML- und Textfassung. */
class SerienmailNachricht extends Mailable
{
    /** @param  list<array{name: string, mime: string, daten: string}>  $dateien */
    public function __construct(
        public string $betreffzeile,
        public string $inhaltHtml,
        public string $klartext,
        public string $absenderName,
        public string $absenderAdresse,
        public ?string $antwortAdresse,
        public array $dateien = [],
        public ?string $abmeldelink = null,
    ) {}

    /** Bei Newslettern: Abmeldelink für die Schaltfläche der Mailprogramme (RFC 2369), Abmeldung mit einem Klick (RFC 8058) */
    public function headers(): Headers
    {
        return new Headers(text: $this->abmeldelink ? [
            'List-Unsubscribe' => '<'.$this->abmeldelink.'>',
            'List-Unsubscribe-Post' => 'List-Unsubscribe=One-Click',
        ] : []);
    }

    public function envelope(): Envelope
    {
        return new Envelope(
            from: new Address($this->absenderAdresse, $this->absenderName),
            replyTo: $this->antwortAdresse ? [new Address($this->antwortAdresse)] : [],
            subject: $this->betreffzeile,
        );
    }

    public function content(): Content
    {
        return new Content(view: 'mail.serienmail', text: 'mail.serienmail-text');
    }

    /** @return list<Attachment> */
    public function attachments(): array
    {
        return array_map(fn (array $d): Attachment => Attachment::fromData(fn () => $d['daten'], $d['name'])->withMime($d['mime']), $this->dateien);
    }
}
