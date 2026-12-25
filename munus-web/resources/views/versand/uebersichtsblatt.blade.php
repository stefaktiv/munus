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
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 9pt; line-height: 1.35; color: #000; }
    .aussteller { font-size: 8pt; text-align: right; }
    .aussteller strong { font-size: 10pt; }
    .absender { font-size: 6.5pt; border-bottom: 0.5pt solid #000; display: inline-block; margin-top: 6mm; }
    .anschrift { height: 22mm; margin-top: 2mm; font-size: 10pt; }
    .datum { text-align: right; margin-bottom: 4mm; }
    h1 { font-size: 10.5pt; margin: 0 0 4mm; }
    p { margin: 0 0 2.5mm; }
    .seitenwechsel { page-break-before: always; }
    table.angaben { border-collapse: collapse; width: 100%; margin: 2mm 0 4mm; }
    table.angaben th { text-align: left; font-weight: normal; color: #333; width: 32mm; padding: 1.1mm 1.5mm; border-bottom: 0.3pt solid #999; vertical-align: top; }
    table.angaben td { padding: 1.1mm 1.5mm; border-bottom: 0.3pt solid #999; vertical-align: top; }
    table.angaben td.wert { width: 62mm; }
    table.angaben td.korrektur { border-left: 0.3pt solid #999; }
    table.angaben tr.kopf th, table.angaben tr.kopf td { font-size: 7.5pt; color: #333; border-bottom: 0.8pt solid #000; padding-top: 0; }
    .kreuz { margin: 1.5mm 0; }
    .kasten { font-family: 'DejaVu Sans', sans-serif; font-size: 11pt; }
    .online { margin-top: 4mm; }
    .online img { width: 28mm; height: 28mm; float: left; margin-right: 4mm; }
    .klein { font-size: 7.5pt; color: #333; word-break: break-all; }
    .rueckgabe { margin-top: 6mm; border-top: 0.5pt solid #000; padding-top: 2mm; font-size: 8pt; }
</style>
</head>
<body>
@foreach ($blaetter as $i => $blatt)
    @if ($i > 0)<div class="seitenwechsel"></div>@endif
    <div class="aussteller">
        <strong>{{ $verbandName }}</strong><br>
        @if ($verband?->zusatz){{ $verband->zusatz }}<br>@endif
        {!! implode('<br>', array_map('e', $verbandZeilen ?? [])) !!}
    </div>

    <div class="absender">{{ implode(', ', [$verbandName, ...($verbandZeilen ?? [])]) }}</div>
    <div class="anschrift">{{ $blatt['empfaenger']->name }}<br>{!! implode('<br>', array_map('e', $blatt['empfaenger']->anschrift ?? [])) !!}</div>

    <div class="datum">{{ $ort ? $ort.', ' : '' }}{{ $heute }}</div>

    <h1>Deine Mitarbeit: {{ $blatt['gemeinde'] }}</h1>

    <p>{{ $blatt['anrede'] }},</p>
    <p>wir möchten unsere Angaben zu Deiner Mitarbeit aktuell halten. Bitte prüfe, was bei uns gespeichert ist,
        trage Änderungen in der rechten Spalte ein und gib uns das Blatt zurück.</p>

    <table class="angaben">
        <tr class="kopf"><th></th><td class="wert">Bei uns gespeichert</td><td class="korrektur">Änderung</td></tr>
        @foreach ($blatt['angaben'] as $feld => $wert)
            <tr><th>{{ $feld }}</th><td class="wert">{{ $wert !== '' ? $wert : '–' }}</td><td class="korrektur"></td></tr>
        @endforeach
    </table>

    <div class="kreuz"><span class="kasten">☐</span> Meine Angaben sind aktuell.</div>
    <div class="kreuz"><span class="kasten">☐</span> Ich arbeite dort nicht mehr mit.</div>

    @if ($blatt['qr'])
        <div class="online">
            <img src="{{ $blatt['qr'] }}" alt="">
            <p>Du kannst Deine Angaben auch online prüfen und ändern: QR-Code mit dem Handy scannen oder die Adresse aufrufen.</p>
            <p class="klein">{!! implode('<br>', array_map('e', str_split($blatt['link'], 64))) !!}</p>
            <div style="clear: both"></div>
        </div>
    @endif

    <div class="rueckgabe">Vielen Dank für Deine Mithilfe! Rückfragen an {{ $benutzer->name() }}@if ($benutzer->funktion), {{ $benutzer->funktion }}@endif.</div>
@endforeach
</body>
</html>
