{{-- Formular der Einverständniserklärung (Munus 1: Bericht 204 „Verbindliche Anmeldung“), eine eigene Seite hinter dem Schreiben --}}
<div class="seitenwechsel"></div>
<div class="formular">
    <div class="aussteller"><strong>{{ $verbandName }}</strong></div>
    <h1>Einverständniserklärung der Erziehungsberechtigten</h1>
    <div class="unter">Anmeldung Nr. {{ $f['nummer'] }} · {{ $f['rueckgabe'] }} Fehlende Angaben bitte gut lesbar ergänzen.</div>

    <table>
        <tr><td class="feld">Name</td><td>{{ $f['name'] }}</td></tr>
        <tr><td class="feld">Geburtsdatum</td><td>{{ $f['geburtsdatum'] }}</td></tr>
        <tr><td class="feld">Anschrift</td><td>{{ $f['anschrift'] }}</td></tr>
        <tr><td class="feld">Freizeit</td><td>{{ $f['freizeit'] }}</td></tr>
        <tr><td class="feld">Zeitraum und Ort</td><td>{{ $f['zeitraum'] }}{{ $f['ort'] ? ' in '.$f['ort'] : '' }}</td></tr>
    </table>

    <p>Hiermit melde ich {{ $f['kind'] }} {{ $f['name'] }} {{ $f['als'] }}verbindlich zu dieser Freizeit an und bin mit der Teilnahme
        einverstanden. Die Teilnahmebedingungen des Veranstalters habe ich zur Kenntnis genommen.</p>

    <h2>Erreichbarkeit während der Freizeit</h2>
    <table>
        <tr><td class="feld">Name der Erziehungsberechtigten</td><td><div class="linie"></div></td></tr>
        <tr><td class="feld">Telefon / Handy</td><td><div class="linie"></div></td></tr>
        <tr><td class="feld">Name und Telefon des Hausarztes</td><td><div class="linie"></div></td></tr>
    </table>

    <h2>Gesundheit</h2>
    <p>Folgende gesundheitlichen oder anderen Einschränkungen bestehen (z. B. Allergien, Krankheiten, Medikamente, Behinderungen):</p>
    <div class="linie"></div><div class="linie"></div>
    <p style="margin-top: 2mm">Medikamente: <span class="kasten"></span>nimmt {{ $f['vorname'] }} selbstständig
        &nbsp; <span class="kasten"></span>werden durch Mitarbeiter verabreicht</p>
    <p>Letzte Tetanusimpfung am: ____________________</p>
    <p>Werden bis zur Freizeit Krankheiten bekannt, informieren Sie bitte die Freizeitleitung.</p>

    <h2>Aktivitäten</h2>
    <p>{{ $f['vorname'] }} darf an allen Ausflügen und Aktivitäten der Freizeit teilnehmen:
        <span class="kasten"></span>ja &nbsp; <span class="kasten"></span>nein, mit folgenden Einschränkungen:</p>
    <div class="linie"></div>
    <p style="margin-top: 2mm">{{ $f['vorname'] }} kann <span class="kasten"></span>sicher schwimmen
        &nbsp; <span class="kasten"></span>nicht oder nicht sicher schwimmen.</p>

    <h2>Fotos</h2>
    <p>Während der Freizeit entstehen Fotos und Videos, auf denen Teilnehmer zu sehen sind. Ich bin einverstanden, dass dieses
        Material für die Arbeit des Veranstalters verwendet wird (z. B. Jahresprogramm, Internetseite):
        <span class="kasten"></span>ja &nbsp; <span class="kasten"></span>nein</p>

    <table style="margin-top: 7mm">
        <tr>
            <td style="width: 45%"><div class="linie"></div>Ort, Datum</td>
            <td style="width: 10%"></td>
            <td><div class="linie"></div>Unterschrift der Erziehungsberechtigten</td>
        </tr>
    </table>
</div>
