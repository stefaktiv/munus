@php
    $euro = fn ($b) => \App\Buchhaltung\Zuwendungen::euro($b);
    $sammel = ! $z->einzelbestaetigung;
    $zwecke = trim((string) $e['zwecke']);
    $datum = fn ($d) => $d ? \Illuminate\Support\Carbon::parse($d)->format('d.m.Y') : '';
    $verzicht = $buchungen->first()?->buchungsart_id === \App\Models\Buchungsart::SPENDE_VERZICHT_AUFWENDUNGSERSATZ;
@endphp
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 15mm 20mm 12mm 25mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 8.5pt; line-height: 1.25; color: #000; }
    .aussteller { font-size: 8pt; }
    .aussteller strong { font-size: 10pt; }
    .absender { font-size: 6.5pt; border-bottom: 0.5pt solid #000; display: inline-block; margin-top: 8mm; }
    .anschrift { height: 24mm; margin-top: 2mm; font-size: 10pt; }
    h1 { font-size: 12pt; margin: 3mm 0 1mm; }
    p { margin: 0 0 2mm; }
    .untertitel { margin-bottom: 3mm; }
    .feld { border: 0.5pt solid #000; padding: 1.5mm 2mm; margin-bottom: 3mm; }
    .etikett { font-size: 7pt; color: #333; }
    table { border-collapse: collapse; width: 100%; }
    td, th { vertical-align: top; }
    .liste th { text-align: left; border-bottom: 0.5pt solid #000; font-size: 8pt; padding: 1mm; }
    .liste td { padding: 1mm; border-bottom: 0.3pt solid #999; }
    .rechts { text-align: right; white-space: nowrap; }
    .unterschrift { margin-top: 5mm; }
    .linie { border-top: 0.5pt solid #000; width: 75mm; padding-top: 1mm; font-size: 7pt; }
    .hinweis { margin-top: 5mm; font-size: 7pt; }
    .ersatz { font-weight: bold; margin-bottom: 2mm; }
    .nummer { float: right; font-size: 8pt; }
    .seitenwechsel { page-break-before: always; }
</style>
</head>
<body>
<div class="aussteller">
    <span class="nummer">Nr. {{ $z->nummer }}</span>
    <strong>{{ $verband?->name }}</strong><br>
    @if ($verband?->zusatz){{ $verband->zusatz }}<br>@endif
    {!! nl2br(e((string) $verbandAnschrift)) !!}
</div>

<div class="absender">{{ $verband?->name }}, {{ str_replace("\n", ', ', (string) $verbandAnschrift) }}</div>
<div class="anschrift">{{ $z->empfaenger_name }}<br>{!! nl2br(e((string) $z->empfaenger_anschrift)) !!}</div>

@if ($ersetzt)
    <div class="ersatz">Ersatz für die Zuwendungsbestätigung Nr. {{ $ersetzt->nummer }} vom {{ $ersetzt->angelegt_am->format('d.m.Y') }}; diese ist ungültig.</div>
@endif

<h1>{{ $sammel ? 'Sammelbestätigung über Geldzuwendungen' : 'Bestätigung über Geldzuwendungen' }}</h1>
<div class="untertitel">
    @if ($e['vorlage'] === 'oeffentlich')
        im Sinne des § 10b des Einkommensteuergesetzes an inländische juristische Personen des öffentlichen Rechts oder inländische öffentliche Dienststellen
    @else
        im Sinne des § 10b des Einkommensteuergesetzes an eine der in § 5 Abs. 1 Nr. 9 des Körperschaftsteuergesetzes bezeichneten Körperschaften, Personenvereinigungen oder Vermögensmassen
    @endif
</div>

<div class="feld"><div class="etikett">Name und Anschrift des Zuwendenden:</div>
    {{ $z->empfaenger_name }}, {{ str_replace("\n", ', ', (string) $z->empfaenger_anschrift) }}</div>

<table class="feld"><tr>
    <td style="width: 34%"><div class="etikett">{{ $sammel ? 'Gesamtbetrag der Zuwendung' : 'Betrag der Zuwendung' }} – in Ziffern –</div>{{ $euro($z->betrag) }}</td>
    <td style="width: 36%"><div class="etikett">– in Buchstaben –</div>{{ $inWorten }}</td>
    <td><div class="etikett">{{ $sammel ? 'Zeitraum der Sammelbestätigung' : 'Tag der Zuwendung' }}</div>
        {{ $sammel ? $datum($z->beginn).' bis '.$datum($z->ende) : $datum($z->beginn) }}</td>
</tr></table>

@unless ($sammel)
    <p>Es handelt sich um den Verzicht auf Erstattung von Aufwendungen: {{ $verzicht ? 'Ja' : 'Nein' }}</p>
@endunless

@if ($e['vorlage'] === 'oeffentlich')
    <p>Es wird bestätigt, dass die Zuwendung nur zur Förderung {{ $zwecke }} verwendet wird.</p>
@else
    @if ($e['bescheid'] === 'freistellung')
        <p>Wir sind wegen Förderung {{ $zwecke }} nach dem Freistellungsbescheid bzw. nach der Anlage zum Körperschaftsteuerbescheid des Finanzamtes {{ $e['finanzamt'] }}, StNr. {{ $e['steuernummer'] }}, vom {{ $datum($e['bescheid_datum']) }} für den letzten Veranlagungszeitraum {{ $e['veranlagungszeitraum'] }} nach § 5 Abs. 1 Nr. 9 des Körperschaftsteuergesetzes von der Körperschaftsteuer und nach § 3 Nr. 6 des Gewerbesteuergesetzes von der Gewerbesteuer befreit.</p>
    @else
        <p>Die Einhaltung der satzungsmäßigen Voraussetzungen nach den §§ 51, 59, 60 und 61 AO wurde vom Finanzamt {{ $e['finanzamt'] }}, StNr. {{ $e['steuernummer'] }}, mit Bescheid vom {{ $datum($e['bescheid_datum']) }} nach § 60a AO gesondert festgestellt. Wir fördern nach unserer Satzung {{ $zwecke }}.</p>
    @endif
    <p>Es wird bestätigt, dass die Zuwendung nur zur Förderung {{ $zwecke }} verwendet wird.</p>
@endif
<p>Die Zuwendung wird von uns unmittelbar für den angegebenen Zweck verwendet.</p>
@if ($sammel)
    <p>Es wird bestätigt, dass über die in der Gesamtsumme enthaltenen Zuwendungen keine weiteren Bestätigungen, weder formelle Zuwendungsbestätigungen noch Beitragsquittungen oder Ähnliches, ausgestellt wurden und werden.</p>
    <p>Ob es sich um den Verzicht auf Erstattung von Aufwendungen handelt, ist der Anlage zur Sammelbestätigung zu entnehmen.</p>
@endif

<div class="unterschrift">
    {{ $e['ort'] }}, {{ $z->angelegt_am->format('d.m.Y') }}
    @if ($e['maschinell'])
        <p>Diese Bestätigung wurde maschinell erstellt und ist ohne Unterschrift gültig.</p>
    @else
        <div style="height: 10mm"></div>
        <div class="linie">{{ $e['unterzeichner'] }}@if ($e['funktion']), {{ $e['funktion'] }}@endif<br>(Ort, Datum und Unterschrift des Zuwendungsempfängers)</div>
    @endif
</div>

<div class="hinweis"><strong>Hinweis:</strong><br>
    Wer vorsätzlich oder grob fahrlässig eine unrichtige Zuwendungsbestätigung erstellt oder veranlasst, dass Zuwendungen nicht zu den in der Zuwendungsbestätigung angegebenen steuerbegünstigten Zwecken verwendet werden, haftet für die entgangene Steuer (§ 10b Abs. 4 EStG, § 9 Abs. 3 KStG, § 9 Nr. 5 GewStG).
    @if ($e['vorlage'] === 'koerperschaft')
        <br>Diese Bestätigung wird nicht als Nachweis für die steuerliche Berücksichtigung der Zuwendung anerkannt, wenn das Datum des Freistellungsbescheides länger als 5 Jahre bzw. das Datum der Feststellung der Einhaltung der satzungsmäßigen Voraussetzungen nach § 60a Abs. 1 AO länger als 3 Jahre seit Ausstellung der Bestätigung zurückliegt (§ 63 Abs. 5 AO).
    @endif
</div>

@if ($sammel)
    <div class="seitenwechsel"></div>
    <h1>Anlage zur Sammelbestätigung Nr. {{ $z->nummer }} vom {{ $z->angelegt_am->format('d.m.Y') }}</h1>
    <div class="untertitel">{{ $z->empfaenger_name }}, {{ str_replace("\n", ', ', (string) $z->empfaenger_anschrift) }}</div>
    <table class="liste">
        <tr><th>Datum der Zuwendung</th><th>Art der Zuwendung</th><th>Verzicht auf die Erstattung von Aufwendungen (ja/nein)</th><th class="rechts" style="width: 25mm">Betrag</th></tr>
        @foreach ($buchungen as $b)
            <tr><td>{{ $b->datum->format('d.m.Y') }}</td><td>Geldzuwendung</td>
                <td>{{ $b->buchungsart_id === \App\Models\Buchungsart::SPENDE_VERZICHT_AUFWENDUNGSERSATZ ? 'ja' : 'nein' }}</td>
                <td class="rechts">{{ $euro($b->betrag) }}</td></tr>
        @endforeach
        <tr><td colspan="3"><strong>Gesamtsumme</strong></td><td class="rechts"><strong>{{ $euro($z->betrag) }}</strong></td></tr>
    </table>
@endif
</body>
</html>
