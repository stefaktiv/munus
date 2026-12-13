@php
    /** Etikett: Absender klein, darunter Name und Anschrift; erweitert mit Zusatzzeile. */
    $etikett = function (?\App\Versand\Empfaenger $e, string $format, ?string $absender): string {
        if ($e === null) {
            return '';
        }
        if ($format === 'rolle_namensschild') {
            return '<div class="ns-vorname">'.e($e->vorname ?: $e->name).'</div>'
                .'<div class="ns-nachname">'.e($e->vorname ? $e->nachname : '').'</div>'
                .($e->gemeinde ? '<div class="ns-zeile">'.e($e->gemeinde).'</div>' : '')
                .($e->zusatz ? '<div class="ns-zeile">'.e($e->zusatz).'</div>' : '');
        }
        $html = $absender ? '<div class="absender">'.e($absender).'</div>' : '';
        $html .= '<div class="name">'.e($e->name).'</div>';
        foreach ($e->anschrift ?? [] as $zeile) {
            $html .= '<div>'.e($zeile).'</div>';
        }
        if ($format === 'rolle_erweitert') {
            foreach (array_filter([$e->gemeinde, $e->zusatz]) as $zeile) {
                $html .= '<div class="erweitert">'.e($zeile).'</div>';
            }
        }

        return $html;
    };
@endphp
<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 0; }
    html, body { margin: 0; padding: 0; font-family: 'DejaVu Sans', sans-serif; color: #000; }
    .seite { position: relative; width: {{ $breite }}mm; height: {{ $hoehe }}mm; overflow: hidden; page-break-after: always; }
    .seite.letzte { page-break-after: auto; }
    .etikett { position: absolute; overflow: hidden; box-sizing: border-box; }
    .absender { font-size: 6.5pt; border-bottom: 0.2mm solid #000; padding-bottom: 0.8mm; margin-bottom: 1.5mm; white-space: nowrap; overflow: hidden; }
    .name { font-weight: bold; }
    .erweitert { font-size: 8pt; margin-top: 1mm; }
    .rolle { font-size: 12pt; line-height: 1.3; }
    .bogen { font-size: 9pt; line-height: 1.25; }
    .bogen .absender { font-size: 5pt; white-space: normal; margin-bottom: 1mm; }
    .umschlag { font-size: 11pt; line-height: 1.35; }
    .umschlag-absender { position: absolute; left: 15mm; top: 12mm; font-size: 8pt; }
    .ns-vorname { font-size: 30pt; font-weight: bold; line-height: 1.1; }
    .ns-nachname { font-size: 16pt; margin-bottom: 3mm; }
    .ns-zeile { font-size: 10pt; }
</style>
</head>
<body>
@foreach ($seiten as $nr => $plaetze)
    <div class="seite{{ $loop->last ? ' letzte' : '' }}">
        @if ($bogen)
            @php [$eb, $eh, $spalten, $zeilen, $links, $oben, $abstandX, $abstandY] = $bogen; @endphp
            @foreach ($plaetze as $i => $e)
                @if ($e)
                    <div class="etikett bogen" style="left: {{ $links + ($i % $spalten) * ($eb + $abstandX) + 4 }}mm; top: {{ $oben + intdiv($i, $spalten) * ($eh + $abstandY) + 3 }}mm; width: {{ $eb - 8 }}mm; height: {{ $eh - 6 }}mm;">{!! $etikett($e, $format, $absender) !!}</div>
                @endif
            @endforeach
        @elseif ($umschlag)
            @if ($absender)<div class="umschlag-absender">{{ $absender }}</div>@endif
            <div class="etikett umschlag" style="left: {{ $umschlag[2] }}mm; top: {{ $umschlag[3] }}mm; width: {{ $umschlag[0] - $umschlag[2] - 15 }}mm;">{!! $etikett($plaetze[0], $format, null) !!}</div>
        @else
            <div class="etikett rolle" style="left: 5mm; top: 4mm; width: {{ $breite - 10 }}mm; height: {{ $hoehe - 8 }}mm;">{!! $etikett($plaetze[0], $format, $absender) !!}</div>
        @endif
    </div>
@endforeach
</body>
</html>
