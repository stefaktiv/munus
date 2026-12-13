{{-- Monatsansicht des Kalenders (App\Filament\Pages\Monatsansicht) --}}
@php($farben = ['termin' => '#b8862f', 'serie' => '#8a6420', 'geburtstag' => '#15803d', 'freizeit' => '#1d4ed8'])
<x-filament-panels::page>
    <div style="display: flex; gap: 1.5rem; flex-wrap: wrap; align-items: center;" class="text-sm">
        <label style="display: flex; gap: .4rem; align-items: center;">
            <input type="checkbox" wire:model.live="geburtstage" class="fi-checkbox-input"> Geburtstage
        </label>
        <label style="display: flex; gap: .4rem; align-items: center;">
            <input type="checkbox" wire:model.live="freizeiten" class="fi-checkbox-input"> Freizeiten
        </label>
        <span style="display: flex; gap: 1rem; color: #6b7280;">
            <span><span style="color: {{ $farben['termin'] }};">■</span> Termin</span>
            <span><span style="color: {{ $farben['geburtstag'] }};">■</span> Geburtstag</span>
            <span><span style="color: {{ $farben['freizeit'] }};">■</span> Freizeit</span>
        </span>
    </div>

    <div style="overflow-x: auto;">
        <table style="width: 100%; min-width: 700px; table-layout: fixed; border-collapse: collapse;" class="text-sm">
            <thead>
                <tr>
                    @foreach (['Montag', 'Dienstag', 'Mittwoch', 'Donnerstag', 'Freitag', 'Samstag', 'Sonntag'] as $name)
                        <th style="padding: .4rem; text-align: left; font-weight: 600; color: #6b7280;">{{ $name }}</th>
                    @endforeach
                </tr>
            </thead>
            <tbody>
                @foreach ($this->wochen() as $woche)
                    <tr>
                        @foreach ($woche as $tag)
                            <td style="vertical-align: top; height: 7rem; padding: .3rem; border: 1px solid rgba(0,0,0,.1);
                                background: {{ $tag['heute'] ? '#fdf3df' : ($tag['im_monat'] ? '#ffffff' : '#f6f3ee') }};">
                                <div style="font-weight: {{ $tag['heute'] ? 700 : 500 }}; color: {{ $tag['im_monat'] ? 'inherit' : '#9ca3af' }}; margin-bottom: .2rem;">
                                    {{ $tag['tag']->day }}
                                </div>
                                @foreach ($tag['termine'] as $t)
                                    <a href="{{ $t['url'] }}" title="{{ $t['titel'] }}{{ $t['zeit'] !== '' ? ' · '.$t['zeit'] : '' }}{{ $t['ort'] ? ' · '.$t['ort'] : '' }}{{ $t['personen'] !== '' ? ' · '.$t['personen'] : '' }}"
                                        style="display: block; margin-bottom: .15rem; padding: .05rem .3rem; border-radius: .25rem; overflow: hidden; font-size: .78rem;
                                            white-space: nowrap; text-overflow: ellipsis; color: #fff; background: {{ $farben[$t['art']] ?? '#6b7280' }};">
                                        @if ($t['zeit'] !== '' && $t['zeit'] !== 'ganztägig')<span style="opacity: .85;">{{ substr($t['zeit'], 0, 5) }}</span> @endif{{ $t['titel'] }}
                                    </a>
                                @endforeach
                            </td>
                        @endforeach
                    </tr>
                @endforeach
            </tbody>
        </table>
    </div>
</x-filament-panels::page>
