@php($spalten = $liste->spalten())
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<title>{{ $kopf['ueberschrift'] }}</title>
<style>
    @page { margin: 10mm 10mm 14mm 10mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: {{ $schrift }}pt; color: #111; }
    .kopf { width: 100%; border-collapse: collapse; margin-bottom: 6pt; }
    .kopf td { padding: 0; vertical-align: top; }
    .verband { font-size: 10pt; }
    .ueberschrift { font-size: 18pt; font-weight: bold; margin: 4pt 0 6pt 0; }
    .fett { font-weight: bold; font-size: 10pt; }
    .rechts { text-align: right; }
    .eckdaten { margin: 2pt 0 6pt 0; font-size: 9pt; }
    .eckdaten span { margin-right: 18pt; }
    .vertraulich { color: #b00020; font-weight: bold; margin-bottom: 4pt; }
    table.liste { border-collapse: collapse; table-layout: fixed; }
    table.liste th { text-align: left; font-weight: bold; border-bottom: 1pt solid #000; padding: 2pt 3pt; vertical-align: bottom; }
    table.liste td { border-bottom: 0.4pt solid #bbb; padding: 3pt 3pt; vertical-align: top; word-wrap: break-word; }
    table.liste td.r, table.liste th.r { text-align: right; }
    table.liste tr.abschnitt td { font-weight: bold; font-size: {{ $schrift + 1.5 }}pt; border-bottom: 1pt solid #000; padding-top: 10pt; }
    table.liste tr.summe td { font-weight: bold; border-top: 0.8pt solid #000; }
    thead { display: table-header-group; }
    tr { page-break-inside: avoid; }
    .leer { padding: 8pt 3pt; color: #555; }
    .fussnote { margin-top: 6pt; font-size: 7pt; color: #333; }
    .erstellt { position: fixed; bottom: -9mm; left: 0; font-size: 7pt; color: #4d4d4d; }
    .vortabelle { border-collapse: collapse; margin: 2pt 0 8pt 0; }
    .vortabelle td { font-size: 9pt; padding: 1.5pt 8pt 1.5pt 0; }
    .vortabelle td.b { font-weight: bold; }
    .vortitel { font-weight: bold; font-size: 10pt; margin-top: 6pt; }
    .jugendring td { font-size: 10pt; padding: 1pt 6pt 1pt 0; }
</style>
</head>
<body>
    <div class="erstellt">{{ $kopf['erstellt'] }}</div>

    @if ($liste->kopf() === \App\Listen\Liste::KOPF_JUGENDRING)
        <table class="kopf">
            <tr>
                <td style="width: 34%">
                    <div class="fett" style="font-size: 11pt">Teilnehmerliste</div>
                    <div class="ueberschrift">{{ $kopf['ueberschrift'] }}</div>
                </td>
                <td style="width: 46%">
                    <table class="jugendring">
                        <tr><td>Bezeichnung der Maßnahme:</td><td class="fett">{{ $kopf['titel'] }}</td></tr>
                        <tr><td>Ort der Maßnahme:</td><td class="fett">{{ $kopf['ort'] }}</td></tr>
                        <tr><td>Antragsteller:</td><td class="fett">{{ $kopf['verband'] }}</td></tr>
                    </table>
                </td>
                <td style="width: 20%">
                    <table class="jugendring">
                        <tr><td>Beginnt am:</td><td class="fett">{{ $kopf['beginn'] }}</td></tr>
                        <tr><td>Endet am:</td><td class="fett">{{ $kopf['ende'] }}</td></tr>
                    </table>
                </td>
            </tr>
        </table>
    @else
        <div class="verband">{{ $kopf['verband'] }}</div>
        <div class="ueberschrift">{{ $kopf['ueberschrift'] }}</div>
        <table class="kopf">
            <tr>
                <td class="fett">{{ $kopf['freizeit'] }}</td>
                @if ($liste->kopf() === \App\Listen\Liste::KOPF_BREIT)
                    <td class="fett rechts">Teilnehmerzahl: {{ $kopf['teilnehmerzahl'] }}
                        &nbsp; (min: {{ $kopf['teilnehmer_min'] }} / max: {{ $kopf['teilnehmer_max'] }})</td>
                @endif
            </tr>
            @if (($kopf['id'] ?? null) !== null)
                <tr><td class="fett">Freizeit-ID: {{ $kopf['id'] }}</td></tr>
            @endif
        </table>
    @endif

    @if ($liste->eckdaten())
        <div class="eckdaten">
            @foreach ($liste->eckdaten() as $bezeichnung => $wert)
                <span>{{ $bezeichnung }}: <strong>{{ $wert }}</strong></span>
            @endforeach
        </div>
    @endif
    @foreach ($liste->vortabellen() as $vortabelle)
        <div class="vortitel">{{ $vortabelle['titel'] }}</div>
        <table class="vortabelle">
            @foreach ($vortabelle['zeilen'] as $vorzeile)
                <tr>@foreach ($vorzeile as $wert)<td @class(['b' => is_string($wert) && str_ends_with($wert, ':')])>{{ $wert }}</td>@endforeach</tr>
            @endforeach
        </table>
    @endforeach
    @if ($liste->vertraulich())
        <div class="vertraulich">Vertraulich</div>
    @endif

    <table class="liste">
        <thead>
            <tr>
                @foreach ($spalten as $spalte)
                    <th @class(['r' => $spalte->ausrichtung === 'rechts']) style="width: {{ round($spalte->breite / 20 * $faktor - 6, 1) }}pt">{!! nl2br(e($spalte->titel)) !!}</th>
                @endforeach
            </tr>
        </thead>
        <tbody>
            @forelse ($zeilen as $zeile)
                @if (isset($zeile['abschnitt']))
                    <tr class="abschnitt"><td colspan="{{ count($spalten) }}">{{ $zeile['abschnitt'] }}</td></tr>
                @else
                    <tr @class(['summe' => $zeile['fett']]) @if ($zeile['farbe']) style="color: #{{ $zeile['farbe'] }}" @endif>
                        @foreach ($zeile['zellen'] as $i => $wert)
                            <td @class(['r' => $spalten[$i]->ausrichtung === 'rechts'])>@if (preg_match('~^https?://\S+$~', $wert))<a href="{{ $wert }}">{{ $wert }}</a>@else{!! nl2br(e($wert)) !!}@endif</td>
                        @endforeach
                    </tr>
                @endif
            @empty
                <tr><td class="leer" colspan="{{ count($spalten) }}">Keine Einträge.</td></tr>
            @endforelse
        </tbody>
    </table>

    @if ($liste->fussnote())
        <div class="fussnote">{{ $liste->fussnote() }}</div>
    @endif
</body>
</html>
