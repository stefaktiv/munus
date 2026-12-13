<!DOCTYPE html>
<html lang="de">
<head>
<meta charset="utf-8">
<style>
    @page { margin: 2mm 3mm; }
    body { font-family: 'DejaVu Sans', sans-serif; font-size: 7pt; line-height: 1.25; color: #000; }
    .aufkleber { page-break-after: always; }
    .aufkleber:last-child { page-break-after: auto; }
    .nummer { font-size: 10.5pt; font-weight: bold; }
    .linie { border-top: 0.5pt solid #000; margin: 0.8mm 0; }
    .klein { font-size: 6.5pt; }
</style>
</head>
<body>
@foreach ($aufkleber as $a)
    <div class="aufkleber">
        <div><span class="nummer">Buchung {{ $a['nummer'] }}</span></div>
        <div>{{ $a['datum'] }} &nbsp;·&nbsp; {{ $a['betrag'] }}</div>
        <div class="linie"></div>
        @if ($a['buchungskonto'])<div>{{ \Illuminate\Support\Str::limit($a['buchungskonto'], 38) }}</div>@endif
        @if ($a['konto'])<div class="klein">{{ \Illuminate\Support\Str::limit($a['konto'], 40) }}</div>@endif
    </div>
@endforeach
</body>
</html>
