@php
    $verbandName = $verband?->name ?? config('app.name');
@endphp
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 12mm 15mm 12mm 20mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 9pt; line-height: 1.35; color: #000; }
    .aussteller { font-size: 8pt; text-align: right; }
    .aussteller strong { font-size: 10pt; }
    h1 { font-size: 14pt; margin: 3mm 0 3mm; }
    table { width: 100%; border-collapse: collapse; }
    table.angaben td { padding: 1.3mm 2mm; border-bottom: 0.5pt solid #999; vertical-align: top; }
    table.angaben td.feld { width: 38mm; color: #444; }
    table.fahrten { margin-top: 5mm; }
    table.fahrten th, table.fahrten td { border: 0.5pt solid #666; padding: 1mm 1.5mm; height: 5.5mm; }
    table.fahrten th { background: #eee; font-size: 8pt; text-align: left; }
    .rechts { text-align: right; }
    .summe td { font-weight: bold; }
    .klein { font-size: 7.5pt; color: #333; }
    .unterschriften { margin-top: 4mm; }
    .unterschriften td { width: 50%; vertical-align: bottom; padding-right: 8mm; }
    .linie { border-top: 0.5pt solid #000; padding-top: 1mm; margin-top: 10mm; font-size: 8pt; }
    .verband { margin-top: 5mm; border: 0.5pt solid #666; padding: 2mm 3mm; page-break-inside: avoid; }
</style>
</head>
<body>
<div class="aussteller">
    <strong>{{ $verbandName }}</strong><br>
    {!! implode('<br>', array_map('e', $verbandZeilen ?? [])) !!}
</div>

<h1>Fahrtkostenabrechnung</h1>

<table class="angaben">
    <tr><td class="feld">Name</td><td>{{ $name }}</td></tr>
    <tr><td class="feld">Anschrift</td><td>{{ $anschrift }}</td></tr>
    <tr><td class="feld">Anlass</td><td>{{ $anlass }}</td></tr>
    <tr><td class="feld">Kontoinhaber</td><td>{{ $kontoinhaber }}</td></tr>
    <tr><td class="feld">IBAN</td><td>{{ $iban }}</td></tr>
    <tr><td class="feld">Bank</td><td>{{ $bank }}</td></tr>
</table>

<table class="fahrten">
    <tr>
        <th style="width: 20mm">Datum</th><th>Fahrtstrecke (von – nach)</th><th>Zweck</th>
        <th style="width: 15mm" class="rechts">km</th><th style="width: 22mm" class="rechts">Betrag</th>
    </tr>
    @for ($i = 0; $i < $zeilen; $i++)
        <tr><td></td><td></td><td></td><td></td><td></td></tr>
    @endfor
    <tr class="summe"><td colspan="3">Summe Fahrtkosten ({{ $satz }} € je km)</td><td></td><td></td></tr>
    <tr><td colspan="4">Weitere Auslagen (Belege bitte beifügen)</td><td></td></tr>
    <tr class="summe"><td colspan="4">Gesamtbetrag</td><td></td></tr>
</table>
<p class="klein">Bitte die Belege im Original beifügen. Erstattet wird nur, was nicht schon von anderer Seite erstattet wurde.</p>

<table class="unterschriften">
    <tr>
        <td><div class="linie">Ort, Datum</div></td>
        <td><div class="linie">Unterschrift</div></td>
    </tr>
</table>

<div class="verband">
    <strong>Vermerke des Verbands</strong>
    <table class="unterschriften" style="margin-top: 2mm">
        <tr>
            <td><div class="linie">Sachlich und rechnerisch richtig</div></td>
            <td><div class="linie">Ausgezahlt am / Buchung Nr.</div></td>
        </tr>
    </table>
</div>
</body>
</html>
