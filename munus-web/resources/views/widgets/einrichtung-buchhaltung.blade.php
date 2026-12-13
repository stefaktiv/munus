<x-filament-widgets::widget>
    <x-filament::section heading="Einrichtung der Buchhaltung" icon="heroicon-o-clipboard-document-check"
        description="Vor der ersten Buchung bitte noch erledigen:">
        <ul style="list-style: disc; padding-left: 1.25rem; display: grid; gap: 0.35rem;">
            @foreach ($this::offen() as [$text, $ziel])
                <li><a href="{{ $ziel }}" class="fi-link" style="text-decoration: underline;">{{ $text }}</a></li>
            @endforeach
        </ul>
    </x-filament::section>
</x-filament-widgets::widget>
