<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 15mm 18mm 15mm 18mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 9.5pt; line-height: 1.35; color: #000; }
    h1 { font-size: 14pt; margin: 0 0 1mm; }
    .hinweis { font-size: 8.5pt; color: #444; margin-bottom: 5mm; }
    table.posten { width: 100%; border-collapse: collapse; page-break-inside: avoid; border: 0.5pt solid #888; margin-bottom: 4mm; }
    table.posten td { vertical-align: top; padding: 2.5mm 3mm; }
    td.qr { width: 42mm; }
    td.qr img { width: 38mm; height: 38mm; }
    .feld { color: #555; font-size: 8pt; }
    .wert { margin-bottom: 1.5mm; }
    .betrag { font-size: 12pt; font-weight: bold; }
    .summe { text-align: right; font-weight: bold; margin-top: 2mm; }
</style>
</head>
<body>
<h1>{{ $titel }}</h1>
<div class="hinweis">Erstellt am {{ $erstellt }}. Die GiroCodes mit der Banking-App des Kontos scannen, von dem überwiesen wird, und jede Überweisung dort prüfen und freigeben.</div>
@foreach ($posten as $p)
    <table class="posten">
        <tr>
            <td class="qr"><img src="{{ $p['qr'] }}" alt="GiroCode"></td>
            <td>
                <div class="feld">Empfänger</div><div class="wert">{{ $p['u']->empfaenger }}</div>
                <div class="feld">IBAN</div><div class="wert">{{ $p['iban'] }}@if ($p['u']->bic) &nbsp;·&nbsp; BIC {{ $p['u']->bic }}@endif</div>
                <div class="feld">Betrag</div><div class="wert betrag">{{ $p['betrag'] }}</div>
                @if (filled($p['u']->verwendungszweck))<div class="feld">Verwendungszweck</div><div class="wert">{{ $p['u']->verwendungszweck }}</div>@endif
            </td>
        </tr>
    </table>
@endforeach
@if (count($posten) > 1)
    <div class="summe">{{ count($posten) }} Überweisungen, zusammen {{ $summe }}</div>
@endif
</body>
</html>
