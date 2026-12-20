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
    .anschrift { height: 24mm; margin-top: 2mm; font-size: 10pt; }
    .datum { text-align: right; margin-bottom: 4mm; }
    h1 { font-size: 10.5pt; margin: 0 0 4mm; }
    p { margin: 0 0 2.5mm; }
    .unterschrift { margin-top: 1mm; }
    .unterschrift img { max-height: 16mm; max-width: 60mm; }
    .platz { height: 10mm; }
    .seitenwechsel { page-break-before: always; }
    table.zahlungen { border-collapse: collapse; width: 100%; margin: 1mm 0 3mm; }
    table.zahlungen td { padding: 1mm 1.5mm; border-bottom: 0.3pt solid #999; }
    table.zahlungen td.betrag { text-align: right; white-space: nowrap; }
    table.zahlungen tr.summe td { font-weight: bold; border-bottom: none; border-top: 0.8pt solid #000; }
    .zahlung { margin-top: 6mm; border-top: 0.5pt solid #000; padding-top: 2mm; font-size: 8pt; }
    .zahlung td { vertical-align: top; }
    .zahlung img { width: 30mm; height: 30mm; }
    table.ticket { border-collapse: collapse; width: 100%; margin: 1mm 0 3mm; border: 0.8pt solid #000; }
    table.ticket td { padding: 0.4mm 2mm; vertical-align: top; font-size: 8.5pt; }
    table.ticket td.feld { width: 32mm; color: #444; }
    table.ticket td.qr { width: 32mm; text-align: center; border-left: 0.5pt solid #999; font-size: 7pt; }
    table.ticket td.qr img { width: 28mm; height: 28mm; }
    .tickethinweis { font-size: 7.5pt; margin: 0 0 1.5mm; }
    .formular { font-size: 8.5pt; }
    .formular h1 { font-size: 12pt; margin-bottom: 1mm; }
    .formular p { margin: 0 0 1.5mm; }
    .formular .unter { font-size: 8pt; margin-bottom: 2mm; }
    .formular table { border-collapse: collapse; width: 100%; margin-bottom: 1.5mm; }
    .formular td { padding: 0.6mm 1.5mm; vertical-align: top; }
    .formular td.feld { width: 45mm; color: #444; }
    .formular .linie { border-bottom: 0.5pt solid #000; height: 5mm; }
    .formular h2 { font-size: 9.5pt; margin: 2.5mm 0 1mm; }
    .kasten { display: inline-block; width: 3mm; height: 3mm; border: 0.6pt solid #000; margin-right: 1.5mm; vertical-align: -0.5mm; }
</style>
</head>
<body>
@foreach ($briefe as $i => $brief)
    @if ($i > 0)<div class="seitenwechsel"></div>@endif
    <div class="aussteller">
        <strong>{{ $verbandName }}</strong><br>
        @if ($verband?->zusatz){{ $verband->zusatz }}<br>@endif
        {!! implode('<br>', array_map('e', $verbandZeilen ?? [])) !!}
    </div>

    <div class="absender">{{ implode(', ', [$verbandName, ...($verbandZeilen ?? [])]) }}</div>
    <div class="anschrift">{{ $anschriften[$i]->name }}<br>{!! implode('<br>', array_map('e', $anschriften[$i]->anschrift ?? [])) !!}</div>

    <div class="datum">{{ $ort ? $ort.', ' : '' }}{{ $heute }}</div>

    <h1>{{ $brief->betreff }}</h1>

    <p>{{ $brief->werte['Anrede'] }},</p>
    @foreach ($brief->absaetze as $absatz)
        @if (is_array($absatz) && isset($absatz['ticket']))
            <table class="ticket"><tr>
                <td><table style="width: 100%">
                    @foreach ($absatz['ticket'] as $zeile)
                        <tr><td class="feld">{{ $zeile[0] }}</td><td>{{ $zeile[1] }}</td></tr>
                    @endforeach
                </table></td>
                @if ($absatz['qr'])
                    <td class="qr"><img src="{{ $absatz['qr'] }}" alt="QR-Code"><br>Anmeldung {{ $brief->werte['Anmeldenummer'] }}</td>
                @endif
            </tr></table>
            @foreach ($absatz['hinweise'] as $hinweis)<p class="tickethinweis">{{ $hinweis }}</p>@endforeach
        @elseif (is_array($absatz))
            <table class="zahlungen">
                @forelse ($absatz['tabelle'] as $zeile)
                    <tr><td>{{ $zeile[0] }}</td><td>{{ $zeile[1] }}</td><td class="betrag">{{ $zeile[2] }}</td></tr>
                @empty
                    <tr><td colspan="3">Noch keine Beträge gebucht.</td></tr>
                @endforelse
                <tr class="summe"><td></td><td>{{ $absatz['summe'][0] }}</td><td class="betrag">{{ $absatz['summe'][1] }}</td></tr>
            </table>
        @else
            <p>{!! nl2br(e($absatz)) !!}</p>
        @endif
    @endforeach

    <div class="unterschrift">
        @if ($unterschrift)<img src="{{ $unterschrift }}" alt="">@else<div class="platz"></div>@endif<br>
        {{ $benutzer->name() }}@if ($benutzer->funktion)<br>{{ $benutzer->funktion }}@endif
    </div>

    @if ($brief->konto && ($brief->girocode || in_array($brief->schluessel, \App\Briefe\Schreiben::MIT_GIROCODE, true)))
        <table class="zahlung" style="width: 100%"><tr>
            <td>
                <strong>Bankverbindung</strong><br>
                {{ $brief->konto->empfaenger() }}<br>
                IBAN {{ \App\Models\Konto::ibanFormatiert($brief->konto->iban) }}@if ($brief->konto->bic)<br>BIC {{ $brief->konto->bic }}@endif
                @if ($brief->konto->bank)<br>{{ $brief->konto->bank }}@endif
                <br>Verwendungszweck: {{ $brief->werte['Verwendungszweck'] }}
            </td>
            @if ($brief->girocode)
                <td style="text-align: right">
                    <img src="{{ $brief->girocode }}" alt="GiroCode"><br>
                    GiroCode: {{ number_format($brief->girocodeBetrag, 2, ',', '.') }} €
                </td>
            @endif
        </tr></table>
    @endif

    @if ($brief->formular)
        @include('versand.einverstaendnis', ['f' => $brief->formular, 'verbandName' => $verbandName])
    @endif
@endforeach
</body>
</html>
