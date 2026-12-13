@php($z = $this->zahlen())
<x-filament-widgets::widget>
    <div @if ($laeuft) wire:poll.750ms="paket" @endif>
        <x-filament::section icon="heroicon-o-paper-airplane" heading="Versand">
            <div style="display: flex; flex-direction: column; gap: .75rem;">
                <div style="height: .6rem; border-radius: 9999px; background: rgba(0,0,0,.08); overflow: hidden;">
                    <div style="height: 100%; width: {{ $z['prozent'] }}%; background: #b8862f;"></div>
                </div>
                <div class="text-sm">
                    {{ $z['gesendet'] }} von {{ $z['gesamt'] }} gesendet
                    @if ($z['fehler'] > 0) · <span style="color: #dc2626;">{{ $z['fehler'] }} mit Fehler</span>@endif
                    @if ($z['offen'] > 0) · {{ $z['offen'] }} noch offen @endif
                </div>
                @if ($this->umleitung())
                    <div class="text-sm" style="color: #b45309;">Testbetrieb: Alle Mails gehen an {{ $this->umleitung() }}.</div>
                @endif
                @if ($laeuft)
                    <div class="text-sm">Wird gesendet … Bitte diese Seite geöffnet lassen.</div>
                @endif
                <div style="display: flex; gap: .5rem; flex-wrap: wrap;">
                    @if ($laeuft)
                        <x-filament::button color="gray" wire:click="anhalten" icon="heroicon-o-pause">Anhalten</x-filament::button>
                    @elseif ($z['offen'] > 0)
                        <x-filament::button wire:click="fortsetzen" icon="heroicon-o-play">Versand fortsetzen</x-filament::button>
                    @endif
                    @if (! $laeuft && $z['fehler'] > 0 && ! $this->inhaltGeloescht())
                        <x-filament::button color="gray" wire:click="erneut" icon="heroicon-o-arrow-path">Fehlgeschlagene erneut senden</x-filament::button>
                    @endif
                </div>
            </div>
        </x-filament::section>
    </div>
</x-filament-widgets::widget>
