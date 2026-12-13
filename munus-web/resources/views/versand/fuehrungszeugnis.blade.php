@php
    $verbandName = $verband?->name ?? config('app.name');
    $ort = $verbandZeilen ? preg_replace('/^\d+\s+/', '', (string) end($verbandZeilen)) : null;
    $heute = now()->format('d.m.Y');
@endphp
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 12mm 18mm 10mm 25mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 8.5pt; line-height: 1.3; color: #000; }
    .aussteller { font-size: 8pt; text-align: right; }
    .aussteller strong { font-size: 10pt; }
    .absender { font-size: 6.5pt; border-bottom: 0.5pt solid #000; display: inline-block; margin-top: 6mm; }
    .anschrift { height: 24mm; margin-top: 2mm; font-size: 10pt; }
    .datum { text-align: right; margin-bottom: 4mm; }
    h1 { font-size: 10.5pt; margin: 0 0 3.5mm; }
    p { margin: 0 0 2mm; }
    ol { margin: 0 0 2.5mm; padding-left: 5mm; }
    li { margin-bottom: 1mm; }
    .adresse { margin: 1.5mm 0 1.5mm 6mm; }
    .unterschrift { margin-top: 3mm; }
    .unterschrift img { max-height: 16mm; max-width: 60mm; }
    .platz { height: 10mm; }
    .seitenwechsel { page-break-before: always; }
    .kasten { border: 0.5pt solid #000; padding: 3mm 4mm; margin: 4mm 0; font-size: 10pt; }
    .klein { font-size: 7.5pt; color: #333; }
</style>
</head>
<body>
<div class="aussteller">
    <strong>{{ $verbandName }}</strong><br>
    @if ($verband?->zusatz){{ $verband->zusatz }}<br>@endif
    {!! implode('<br>', array_map('e', $verbandZeilen ?? [])) !!}
</div>

<div class="absender">{{ implode(', ', [$verbandName, ...($verbandZeilen ?? [])]) }}</div>
<div class="anschrift">{{ $name }}<br>{!! implode('<br>', array_map('e', $personZeilen ?? [])) !!}</div>

<div class="datum">{{ $ort ? $ort.', ' : '' }}{{ $heute }}</div>

<h1>Anforderung eines erweiterten Führungszeugnisses für die Mitarbeit im {{ $verbandName }}</h1>

<p>{{ $anrede }},</p>
<p>vielen Dank für Dein Engagement! Es freut uns sehr, dass Du im {{ $verbandName }} zu unseren Mitarbeitern zählst.
    Du arbeitest in einem Bereich mit, in dem ein erweitertes Führungszeugnis gefordert ist.</p>
<p>
    @if ($letztes)
        Du hast uns schon ein Führungszeugnis vorgelegt (ausgestellt am {{ $letztes->ausgestellt_am->format('d.m.Y') }}). Es gilt für alle
        Veranstaltungen bis {{ $letztes->gueltigBis()->format('d.m.Y') }}. Da es danach abläuft, ist es sinnvoll, dass Du schon jetzt ein neues
        für die Mitarbeit bei künftigen Veranstaltungen beantragst.
    @else
        Wir bitten Dich deshalb, uns ein aktuelles erweitertes Führungszeugnis zu schicken, das höchstens drei Monate alt ist.
    @endif
    Der Ablauf ist wie folgt:
</p>
<ol>
    <li>Bitte drucke die Bescheinigung auf der nächsten Seite aus.</li>
    <li>Geh mit der Bescheinigung und Deinem Personalausweis oder Reisepass zur Meldebehörde (Bürgerbüro) und beantrage dort das
        erweiterte Führungszeugnis. Mit der Bescheinigung sollte die Beantragung kostenfrei sein. Gibt es dabei Probleme, ruf bitte am
        besten noch vor dem Bezahlen im Büro des Verbands an; wir versuchen dann, es zu klären.</li>
    <li>Einige Tage oder Wochen später kommt das erweiterte Führungszeugnis per Post. Enthält es keine Einträge, schick es uns bitte
        im Original. Enthält es Einträge, melde Dich bitte vor dem Versand beim Verband. Wir klären dann am besten im persönlichen
        Gespräch, wie es weitergeht.</li>
    <li>Schick das Führungszeugnis im Original an:
        <div class="adresse">{{ $verbandName }}, FZ-Einsicht, {{ implode(', ', $verbandZeilen ?? []) }}</div>
        So öffnet im Verband nur die Person den Brief, die dafür beauftragt ist.</li>
    <li>Im Verband wird anhand Deines Führungszeugnisses geprüft, ob eine Verurteilung wegen einer der in § 72a Abs. 1 SGB VIII
        genannten Straftaten eingetragen ist. Die Prüfung nimmt eine feste Person vor. Wenn Du vorher wissen möchtest, wer das ist,
        wende Dich an das Büro des Verbands. Möchtest Du nicht, dass eine bestimmte Person Einsicht nimmt, nennen wir Dir gerne eine
        andere.</li>
</ol>
<p>In unserer Datenbank vermerken wir nur, dass und wann wir Einsicht genommen haben, das Ausstellungsdatum und ob eine solche
    Verurteilung eingetragen ist. Weitere Angaben speichern wir nicht.</p>
<p>Wenn wir Dir bei der Beantragung oder bei Fragen helfen können, melde Dich gerne. Vielen Dank schon im Voraus für Deine
    Unterstützung!</p>

<div class="unterschrift">
    Viele Grüße<br>
    @if ($unterschrift)<img src="{{ $unterschrift }}" alt="">@else<div class="platz"></div>@endif<br>
    {{ $benutzer->name() }}@if ($benutzer->funktion)<br>{{ $benutzer->funktion }}@endif
</div>

<div class="seitenwechsel"></div>
<div class="aussteller">
    <strong>{{ $verbandName }}</strong><br>
    @if ($verband?->zusatz){{ $verband->zusatz }}<br>@endif
    {!! implode('<br>', array_map('e', $verbandZeilen ?? [])) !!}
</div>

<h1 style="margin-top: 12mm">Bescheinigung zur Vorlage bei der Meldebehörde</h1>
<p><strong>Antrag auf ein erweitertes Führungszeugnis nach § 30a Abs. 1 Nr. 2 Buchst. a des Bundeszentralregistergesetzes (BZRG)</strong></p>

<p>Hiermit bestätigen wir nach § 30a Abs. 2 BZRG, dass</p>
<div class="kasten">
    {{ $briefanrede }}{{ $name }}@if ($person->geburtsdatum), geboren am {{ $person->geburtsdatum->format('d.m.Y') }}@endif
    @if ($personZeilen)<br>wohnhaft {{ implode(', ', $personZeilen) }}@endif
</div>
<p>ehrenamtlich im {{ $verbandName }} in der Kinder- und Jugendarbeit mitarbeitet und für die Prüfung der persönlichen Eignung nach
    § 72a des Achten Buches Sozialgesetzbuch (SGB VIII) ein erweitertes Führungszeugnis benötigt (Belegart NE, Übersendung an den Antragsteller).</p>
<p>Da die Tätigkeit ehrenamtlich für eine gemeinnützige Einrichtung ausgeübt wird, bitten wir, das erweiterte Führungszeugnis
    gebührenfrei auszustellen. Wir verweisen dazu auf die Vorbemerkung 1.1.3 zu Nr. 1130 des Kostenverzeichnisses (Anlage zu § 4 Abs. 1
    des Justizverwaltungskostengesetzes, JVKostG).</p>

<div class="unterschrift">
    {{ $ort ? $ort.', ' : '' }}{{ $heute }}<br>
    @if ($unterschrift)<img src="{{ $unterschrift }}" alt="">@else<div class="platz"></div>@endif<br>
    {{ $benutzer->name() }}@if ($benutzer->funktion), {{ $benutzer->funktion }}@endif<br>
    für den {{ $verbandName }}
</div>
</body>
</html>
