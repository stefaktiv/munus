{{-- Farbiges Auswahlfeld (App\Filament\Formular\Auswahlfeld): Klick öffnet die Auswahlliste, ✕ leert das Feld. --}}
@php
    $statePath = $getStatePath();
    $text = $getText();
    $gesperrt = $isDisabled();
@endphp
<x-dynamic-component :component="$getFieldWrapperView()" :field="$field">
    <div @class(['munus-auswahlfeld', 'munus-farbe-'.$getFarbe(), 'munus-aktiv' => $isAktiv(), 'munus-gesperrt' => $gesperrt])>
        <button type="button" class="munus-auswahlfeld-wert" id="{{ $getId() }}"
            @if ($gesperrt) disabled @else wire:click="$set(@js($getListenPfad()), @js($getName())); $set(@js($getFilterPfad()), '')" @endif>
            @if (filled($text))
                {{ $text }}
            @elseif (! $gesperrt)
                <span class="munus-auswahlfeld-leer">auswählen …</span>
            @endif
        </button>
        @if (! $gesperrt && filled($text))
            <button type="button" class="munus-auswahlfeld-leeren" title="Leeren" aria-label="{{ $getLabel() }} leeren"
                wire:click="$set(@js($statePath), null)">✕</button>
        @endif
    </div>
</x-dynamic-component>
