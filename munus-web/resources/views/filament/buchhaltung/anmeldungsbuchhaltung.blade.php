{{-- Buchhaltung einer Anmeldung (App\Filament\Buchhaltung\Anmeldungsbuchhaltung): Stand und Buchungen --}}
@php
    $stand = $this->stand();
    $euro = fn (?float $betrag): string => \App\Models\Buchung::euro($betrag);
@endphp
<div class="munus-anmeldungsbuchhaltung">
    <dl class="munus-stand">
        <div><dt>Gebühren</dt><dd>{{ $euro($stand['gebuehren']) }}</dd></div>
        <div><dt>Rabatte</dt><dd>{{ $euro($stand['rabatte']) }}</dd></div>
        @if ($stand['stornogebuehren'] !== 0.0 || $stand['storno_bezahlt'] !== 0.0)
            <div><dt>Stornogebühren</dt><dd>{{ $euro($stand['stornogebuehren']) }}</dd></div>
        @endif
        <div><dt>Bezahlt</dt><dd>{{ $euro($stand['bezahlt'] + $stand['storno_bezahlt']) }}</dd></div>
        <div>
            <dt>{{ $stand['offen'] < 0 ? 'Guthaben' : 'Offen' }}</dt>
            <dd @class(['munus-stand-offen', 'munus-stand-rot' => $stand['offen'] > 0,
                'munus-stand-gelb' => $stand['offen'] < 0, 'munus-stand-gruen' => $stand['offen'] == 0])>
                {{ $euro(abs($stand['offen'])) }}
            </dd>
        </div>
        @if ($stand['anzahlung_offen'] !== null)
            <div><dt>Anzahlung offen</dt><dd>{{ $euro($stand['anzahlung_offen']) }}</dd></div>
        @endif
    </dl>

    {{ $this->table }}

    <x-filament-actions::modals />
</div>
