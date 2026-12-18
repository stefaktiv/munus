<x-filament-widgets::widget>
    <x-filament::section heading="Demnächst" :description="'Termine, Freizeiten und Geburtstage der nächsten '.$tage.' Tage'">
        @if ($termine === [])
            <p class="munus-demnaechst-leer">Keine Termine in den nächsten {{ $tage }} Tagen.</p>
        @else
            <table class="munus-demnaechst">
                <tbody>
                    @foreach ($termine as $termin)
                        <tr>
                            <td class="munus-demnaechst-datum">{{ \App\Filament\Widgets\Demnaechst::datum($termin) }}</td>
                            <td class="munus-demnaechst-zeit">{{ in_array($termin['zeit'], ['', 'ganztägig'], true) ? '' : $termin['zeit'] }}</td>
                            <td><span class="munus-demnaechst-art munus-demnaechst-{{ $termin['art'] }}">{{ $termin['typ'] ?? 'Termin' }}</span></td>
                            <td>
                                @if ($termin['url'])
                                    <a href="{{ $termin['url'] }}">{{ $termin['titel'] }}</a>
                                @else
                                    {{ $termin['titel'] }}
                                @endif
                                @if ($termin['ort'])
                                    <span class="munus-demnaechst-ort">· {{ $termin['ort'] }}</span>
                                @endif
                            </td>
                        </tr>
                    @endforeach
                </tbody>
            </table>
        @endif
    </x-filament::section>
</x-filament-widgets::widget>
