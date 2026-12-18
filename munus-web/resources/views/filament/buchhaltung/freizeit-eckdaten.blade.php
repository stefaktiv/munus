{{-- Eckdaten der Freizeit über der Buchungsliste (Munus 1: Freizeit Finanzen Eckdaten), je Angabe eine Zeile --}}
@php
    $euro = fn (float $betrag): string => \App\Models\Buchung::euro($betrag);
    $fehlt = 'fehlt (im Formular der Freizeit unter „Buchungskonten“)';
@endphp
<dl class="munus-eckdaten">
    <dt>Buchungskonto Einnahmen:</dt><dd @class(['munus-eckdaten-fehlt' => $einnahmen === null])>{{ $einnahmen ?? $fehlt }}</dd>
    <dt>Buchungskonto Ausgaben:</dt><dd @class(['munus-eckdaten-fehlt' => $ausgaben === null])>{{ $ausgaben ?? $fehlt }}</dd>
    <dt>Teilnehmerbeiträge und Stornogebühren (Soll):</dt><dd class="munus-betrag">{{ $euro($werte['teilnehmer_soll']) }}</dd>
    <dt>Teilnehmerbeiträge und Stornogebühren (Ist):</dt><dd class="munus-betrag">{{ $euro($werte['teilnehmer_ist']) }}</dd>
    <dt>Sonstige Einnahmen und Ausgaben (Soll):</dt><dd class="munus-betrag">{{ $euro($werte['sonstige_soll']) }}</dd>
    <dt>Sonstige Einnahmen und Ausgaben (Ist):</dt><dd class="munus-betrag">{{ $euro($werte['sonstige_ist']) }}</dd>
    <dt>Differenz Einnahmen und Ausgaben (Soll):</dt><dd class="munus-betrag munus-fett">{{ $euro($werte['differenz_soll']) }}</dd>
    <dt>Differenz Einnahmen und Ausgaben (Ist):</dt><dd class="munus-betrag munus-fett">{{ $euro($werte['differenz_ist']) }}</dd>
</dl>
