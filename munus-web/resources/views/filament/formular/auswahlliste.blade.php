{{-- Auswahlliste neben dem Formular (App\Filament\Formular\Auswahlliste), in der Farbe des aktiven Feldes. --}}
@php
    $feld = $getAktivesFeld();
    $filter = $getFilter();
@endphp
<div @class(['munus-auswahlliste', 'munus-farbe-'.($feld?->getFarbe() ?? 'leer')])>
    @if ($feld === null)
        <p class="munus-auswahlliste-hinweis">Zum Auswählen auf ein farbiges Feld klicken.</p>
    @else
        @php
            $eintraege = $feld->getOptionen($filter);
            $gewaehlt = (string) $feld->getState();
        @endphp
        <div class="munus-auswahlliste-kopf">{{ $feld->getLabel() }}</div>
        <ul class="munus-auswahlliste-eintraege">
            @forelse ($eintraege as $id => $text)
                <li wire:key="{{ $feld->getName() }}-{{ $id }}">
                    <button type="button" @class(['munus-gewaehlt' => $gewaehlt === (string) $id])
                        wire:click="$set(@js($feld->getStatePath()), @js($id))">
                        <span class="munus-pfeil" aria-hidden="true">←</span> {{ $text }}
                    </button>
                </li>
            @empty
                <li class="munus-auswahlliste-hinweis">Keine passenden Einträge.</li>
            @endforelse
        </ul>
        @if (count($eintraege) >= \App\Filament\Formular\Auswahlfeld::HOECHSTENS)
            <p class="munus-auswahlliste-hinweis">Weitere Einträge über den Filter.</p>
        @endif
        <label class="munus-auswahlliste-filter">
            <span>Filter:</span>
            <input type="search" wire:model.live.debounce.300ms="{{ $getFilterPfad() }}" placeholder="Name oder Nummer">
        </label>
    @endif
</div>
