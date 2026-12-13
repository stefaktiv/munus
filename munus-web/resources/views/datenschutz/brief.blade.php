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
    h2 { font-size: 9.5pt; margin: 5mm 0 1.5mm; }
    p { margin: 0 0 2.5mm; }
    .unterschrift { margin-top: 1mm; }
    .unterschrift img { max-height: 16mm; max-width: 60mm; }
    .platz { height: 10mm; }
    .seitenwechsel { page-break-before: always; }
    table.daten { border-collapse: collapse; width: 100%; font-size: 8pt; }
    table.daten th { text-align: left; border-bottom: 0.8pt solid #000; padding: 0.8mm 1.2mm; }
    table.daten td { border-bottom: 0.3pt solid #999; padding: 0.8mm 1.2mm; vertical-align: top; }
    .leer { font-size: 8pt; color: #444; }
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
    <div class="anschrift">{{ $brief['empfaenger']->name }}<br>{!! implode('<br>', array_map('e', $brief['empfaenger']->anschrift ?? [])) !!}</div>

    <div class="datum">{{ $ort ? $ort.', ' : '' }}{{ $heute }}</div>

    <h1>{{ $brief['betreff'] }}</h1>

    <p>{{ $brief['anrede'] }},</p>
    @foreach ($brief['absaetze'] as $absatz)
        <p>{!! nl2br(e($absatz)) !!}</p>
    @endforeach

    <div class="unterschrift">
        @if ($unterschrift)<img src="{{ $unterschrift }}" alt="">@else<div class="platz"></div>@endif<br>
        {{ $benutzer->name() }}@if ($benutzer->funktion)<br>{{ $benutzer->funktion }}@endif
    </div>

    @if ($brief['auskunft'])
        <div class="seitenwechsel"></div>
        <h1>Gespeicherte Daten zu {{ $brief['empfaenger']->name }} (Stand {{ $heute }})</h1>
        @foreach ($brief['auskunft'] as $titel => $zeilen)
            <h2>{{ $titel }}</h2>
            @if (count($zeilen) <= 1)
                <div class="leer">Keine Angaben gespeichert.</div>
            @else
                <table class="daten">
                    <tr>@foreach ($zeilen[0] as $spalte)<th>{{ $spalte }}</th>@endforeach</tr>
                    @foreach (array_slice($zeilen, 1) as $zeile)
                        <tr>@foreach ($zeile as $zelle)<td>{!! nl2br(e($zelle)) !!}</td>@endforeach</tr>
                    @endforeach
                </table>
            @endif
        @endforeach
    @endif
@endforeach
</body>
</html>
