@php
    $verbandName = $verband?->name ?? config('app.name');
    $ort = $verbandZeilen ? preg_replace('/^\d+\s+/', '', (string) end($verbandZeilen)) : null;
@endphp
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 12mm 18mm 15mm 25mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 10pt; line-height: 1.4; color: #000; }
    .aussteller { font-size: 8pt; text-align: right; }
    .aussteller strong { font-size: 10pt; }
    .absender { font-size: 6.5pt; border-bottom: 0.5pt solid #000; display: inline-block; margin-top: 6mm; }
    .anschrift { height: 30mm; margin-top: 2mm; }
    .datum { text-align: right; margin-bottom: 8mm; }
    h1 { font-size: 10.5pt; margin: 0 0 6mm; }
    p { margin: 0 0 3mm; }
    .unterschrift { margin-top: 5mm; }
    .unterschrift img { max-height: 16mm; max-width: 60mm; }
    .platz { height: 12mm; }
    table.zahlung { margin-top: 8mm; border: 0.5pt solid #888; border-collapse: collapse; page-break-inside: avoid; }
    table.zahlung td { padding: 2mm 3mm; vertical-align: top; font-size: 8.5pt; }
    table.zahlung img { width: 30mm; height: 30mm; }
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

<div class="datum">{{ $ort ? $ort.', ' : '' }}{{ now()->format('d.m.Y') }}</div>

<h1>{{ $betreff }}</h1>

@if (filled($anrede))<p>{{ $anrede }}</p>@endif
@foreach ($absaetze as $absatz)
    <p>{!! nl2br(e($absatz)) !!}</p>
@endforeach

<div class="unterschrift">
    {{ $gruss }}<br>
    @if ($unterschrift)<img src="{{ $unterschrift }}" alt="">@else<div class="platz"></div>@endif<br>
    {{ $benutzer->name() }}@if ($benutzer->funktion)<br>{{ $benutzer->funktion }}@endif
</div>

@if ($girocode)
    <table class="zahlung">
        <tr>
            <td><img src="{{ $girocode }}" alt="GiroCode"></td>
            <td>
                <strong>Überweisung mit GiroCode</strong><br>
                Mit der Banking-App scannen oder überweisen an:<br>
                {{ $konto->empfaenger() }}<br>
                IBAN {{ \App\Models\Konto::ibanFormatiert($konto->iban) }}@if ($konto->bic), BIC {{ $konto->bic }}@endif<br>
                Betrag: {{ \App\Models\Buchung::euro($betrag) }}@if (filled($zweck))<br>Verwendungszweck: {{ $zweck }}@endif
            </td>
        </tr>
    </table>
@endif
</body>
</html>
