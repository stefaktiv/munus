<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 25mm 25mm 20mm 25mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 11pt; line-height: 1.5; color: #000; }
    .blatt { page-break-after: always; }
    .blatt:last-child { page-break-after: auto; }
    .verband { text-align: center; font-size: 10pt; letter-spacing: 0.5pt; margin-bottom: 30mm; }
    h1 { text-align: center; font-size: 30pt; letter-spacing: 3pt; margin: 0 0 4mm; }
    .untertitel { text-align: center; font-size: 13pt; margin-bottom: 20mm; }
    .text { font-size: 12pt; margin-bottom: 8mm; }
    .inhalte { font-size: 10.5pt; margin-bottom: 8mm; }
    .unterschrift { margin-top: 30mm; width: 75mm; }
    .linie { border-top: 0.5pt solid #000; padding-top: 1.5mm; font-size: 9.5pt; }
</style>
</head>
<body>
@foreach ($blaetter as $text)
    <div class="blatt">
        <div class="verband">{{ $verband }}</div>
        <h1>{{ $angaben['ueberschrift'] ?? 'Zertifikat' }}</h1>
        @if (filled($angaben['untertitel'] ?? null))<div class="untertitel">{{ $angaben['untertitel'] }}</div>@endif
        <div class="text">{{ $text }}</div>
        @if (filled($angaben['inhalte'] ?? null))<div class="inhalte">{!! nl2br(e($angaben['inhalte'])) !!}</div>@endif
        <div class="unterschrift">
            <div style="margin-bottom: 14mm">{{ trim(($angaben['ort'] ?? '').(filled($angaben['ort'] ?? null) && $datum ? ', ' : '').($datum ?? '')) }}</div>
            <div class="linie">{{ $angaben['unterzeichner'] ?? '' }}@if (filled($angaben['funktion'] ?? null))<br>{{ $angaben['funktion'] }}@endif</div>
        </div>
    </div>
@endforeach
</body>
</html>
