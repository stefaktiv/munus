{{-- Ergänzungen im Kopf jeder Seite: Symbol für Apple-Geräte, Hintergrund im Ton des Logos, Farben der
     Auswahlfelder und der Auswahlliste (Buchungsmaske, wie in Munus 1). --}}
<link rel="apple-touch-icon" href="{{ asset('bilder/apple-touch-icon.png') }}">
<style>
    html:not(.dark) .fi-body { background-color: #fbf8f2; }
    html:not(.dark) .fi-topbar > nav, html:not(.dark) .fi-sidebar-header { background-color: #fffdf9; }

    /* Farben der Auswahlfelder: hell und im dunklen Modus */
    .munus-farbe-rot { --munus-hg: #f6d1d1; --munus-rand: #d99a9a; }
    .munus-farbe-grau { --munus-hg: #e6e6e6; --munus-rand: #b5b5b5; }
    .munus-farbe-gruen { --munus-hg: #d6f5d1; --munus-rand: #93c98a; }
    .munus-farbe-tuerkis { --munus-hg: #cdeff0; --munus-rand: #86c4c7; }
    .munus-farbe-gelb { --munus-hg: #fbf8c8; --munus-rand: #d6cf6f; }
    .munus-farbe-beige { --munus-hg: #f2e1d3; --munus-rand: #cfae93; }
    .munus-farbe-violett { --munus-hg: #f1cff6; --munus-rand: #c993d3; }
    .munus-farbe-blau { --munus-hg: #d8e6fb; --munus-rand: #92b2e0; }
    .munus-farbe-orange { --munus-hg: #fde0c4; --munus-rand: #e0a96f; }
    .munus-farbe-oliv { --munus-hg: #e4ebc6; --munus-rand: #a9b86a; }
    .munus-farbe-leer { --munus-hg: transparent; --munus-rand: rgba(128, 128, 128, .35); }
    .dark .munus-farbe-rot { --munus-hg: rgba(220, 80, 80, .22); --munus-rand: rgba(220, 80, 80, .55); }
    .dark .munus-farbe-grau { --munus-hg: rgba(160, 160, 160, .18); --munus-rand: rgba(160, 160, 160, .45); }
    .dark .munus-farbe-gruen { --munus-hg: rgba(90, 190, 80, .2); --munus-rand: rgba(90, 190, 80, .5); }
    .dark .munus-farbe-tuerkis { --munus-hg: rgba(60, 180, 185, .2); --munus-rand: rgba(60, 180, 185, .5); }
    .dark .munus-farbe-gelb { --munus-hg: rgba(210, 200, 60, .2); --munus-rand: rgba(210, 200, 60, .5); }
    .dark .munus-farbe-beige { --munus-hg: rgba(200, 150, 110, .2); --munus-rand: rgba(200, 150, 110, .5); }
    .dark .munus-farbe-violett { --munus-hg: rgba(190, 100, 210, .22); --munus-rand: rgba(190, 100, 210, .55); }
    .dark .munus-farbe-blau { --munus-hg: rgba(90, 140, 220, .22); --munus-rand: rgba(90, 140, 220, .55); }
    .dark .munus-farbe-orange { --munus-hg: rgba(230, 150, 70, .22); --munus-rand: rgba(230, 150, 70, .55); }
    .dark .munus-farbe-oliv { --munus-hg: rgba(150, 170, 70, .22); --munus-rand: rgba(150, 170, 70, .55); }

    .munus-auswahlfeld { display: flex; align-items: stretch; gap: .25rem; }
    .munus-auswahlfeld-wert { flex: 1; min-height: 2.25rem; padding: .375rem .75rem; text-align: start; font-size: .875rem;
        border-radius: .5rem; background: var(--munus-hg); border: 1px solid var(--munus-rand); cursor: pointer; }
    .munus-auswahlfeld.munus-aktiv .munus-auswahlfeld-wert { outline: 2px solid var(--munus-rand); outline-offset: 1px; }
    .munus-auswahlfeld.munus-gesperrt .munus-auswahlfeld-wert { cursor: default; opacity: .8; }
    .munus-auswahlfeld-leer { opacity: .6; font-style: italic; }
    .munus-auswahlfeld-leeren { width: 2.25rem; border-radius: .5rem; border: 1px solid rgba(128, 128, 128, .35); font-size: .8rem; }
    .munus-auswahlfeld-leeren:hover, .munus-auswahlfeld-wert:hover { filter: brightness(.97); }

    .munus-eckdaten { display: grid; grid-template-columns: max-content auto; gap: .25rem 1rem; font-size: .875rem; align-items: baseline; }
    @media (min-width: 64rem) { .munus-eckdaten { grid-template-columns: max-content minmax(6rem, auto) max-content minmax(6rem, auto); column-gap: 1.5rem; } }
    .munus-eckdaten dt { white-space: nowrap; color: rgb(75 85 99); }
    .dark .munus-eckdaten dt { color: rgb(156 163 175); }
    .munus-eckdaten .munus-betrag { text-align: end; white-space: nowrap; }
    .munus-eckdaten .munus-fett { font-weight: 700; }
    .munus-eckdaten-fehlt { color: rgb(220 38 38); }
    .munus-beleg-fehlt { padding-top: .5rem; }
    /* Belegnummer in der Belegzeile so ausrichten wie die Felder über die ganze Breite (Beschriftung ein Drittel) */
    .munus-belegzeile { container-type: inline-size; }
    @media (min-width: 40rem) {
        .munus-belegzeile .fi-fo-field.fi-fo-field-has-inline-label { grid-template-columns: calc((100cqw - 2rem) / 3) minmax(0, 1fr); }
        .munus-belegzeile .fi-fo-field.fi-fo-field-has-inline-label .fi-fo-field-content-col { grid-column: auto; }
    }
    .munus-anmeldungsbuchhaltung { display: flex; flex-direction: column; gap: 1rem; }
    .munus-stand { display: grid; grid-template-columns: repeat(auto-fill, minmax(9rem, 1fr)); gap: .5rem 1.5rem; font-size: .875rem; }
    .munus-stand dt { color: rgb(107 114 128); }
    .munus-stand dd { font-weight: 500; }
    .munus-stand dd.munus-stand-offen { font-weight: 700; }
    .munus-stand-rot { color: rgb(220 38 38); } .munus-stand-gelb { color: rgb(202 138 4); } .munus-stand-gruen { color: rgb(22 163 74); }
    @media (min-width: 64rem) { .munus-auswahlspalte { position: sticky; top: 1rem; align-self: start; } }
    .munus-auswahlliste { display: flex; flex-direction: column; gap: .5rem; min-height: 22rem; padding: .75rem;
        border-radius: .75rem; background: var(--munus-hg); border: 2px solid var(--munus-rand); }
    .munus-auswahlliste-kopf { font-weight: 600; font-size: .875rem; }
    .munus-auswahlliste-eintraege { flex: 1; overflow-y: auto; max-height: 26rem; display: flex; flex-direction: column; gap: .25rem; }
    .munus-auswahlliste-eintraege button { width: 100%; text-align: start; font-size: .875rem; padding: .3rem .5rem; border-radius: .375rem;
        border: 1px solid var(--munus-rand); background: rgba(255, 255, 255, .55); }
    .dark .munus-auswahlliste-eintraege button { background: rgba(0, 0, 0, .2); }
    .munus-auswahlliste-eintraege button:hover { filter: brightness(.95); }
    .munus-auswahlliste-eintraege button.munus-gewaehlt { font-weight: 600; outline: 2px solid var(--munus-rand); }
    .munus-pfeil { opacity: .6; margin-inline-end: .25rem; }
    .munus-auswahlliste-hinweis { font-size: .8rem; opacity: .7; }
    .munus-auswahlliste-filter { display: flex; align-items: center; gap: .5rem; font-size: .875rem; }
    .munus-auswahlliste-filter input { flex: 1; padding: .3rem .5rem; border-radius: .375rem; border: 1px solid var(--munus-rand);
        background: rgba(255, 255, 255, .7); font-size: .875rem; }
    .dark .munus-auswahlliste-filter input { background: rgba(0, 0, 0, .25); }
    /* Übersicht: Liste „Demnächst“ */
    .munus-demnaechst { width: 100%; font-size: .875rem; border-collapse: collapse; }
    .munus-demnaechst td { padding: .35rem .75rem .35rem 0; vertical-align: top; border-top: 1px solid rgb(0 0 0 / .05); }
    .munus-demnaechst tr:first-child td { border-top: 0; }
    .munus-demnaechst a { color: var(--primary-700); }
    .munus-demnaechst a:hover { text-decoration: underline; }
    .munus-demnaechst-datum { white-space: nowrap; font-weight: 500; width: 9rem; }
    .munus-demnaechst-zeit { white-space: nowrap; color: rgb(107 114 128); width: 5rem; }
    .munus-demnaechst-ort, .munus-demnaechst-leer { color: rgb(107 114 128); }
    .munus-demnaechst-art { display: inline-block; white-space: nowrap; font-size: .75rem; padding: 0 .5rem; border-radius: .375rem; background: rgb(243 244 246); color: rgb(55 65 81); }
    .munus-demnaechst-geburtstag { background: #fce7f3; color: #9d174d; }
    .munus-demnaechst-freizeit { background: var(--primary-100); color: var(--primary-800); }
    .munus-demnaechst-art { width: 6.5rem; text-align: center; }
    /* Obere Navigation: kompakt, bricht nur bei Platzmangel um */
    .fi-topbar-nav-groups { flex-wrap: wrap; column-gap: .125rem; }
    .fi-topbar-nav-groups .fi-topbar-item-btn { padding-inline: .5rem; column-gap: .25rem; white-space: nowrap; }
    .fi-topbar-nav-groups .fi-topbar-item-icon { display: none; }
    .fi-topbar-start, .fi-topbar-end { flex-shrink: 0; }
    .fi-topbar .fi-global-search-field { max-width: 12rem; }
    /* Personen: der Filterbereich ist die Suchmaske */
    .fi-resource-personen.fi-resource-list-records-page .fi-ta-filters-heading { font-size: 0; }
    .fi-resource-personen.fi-resource-list-records-page .fi-ta-filters-heading::before { content: "Personensuche"; font-size: 1rem; }
    /* Übernahme einer Onlineanmeldung: Angaben und Prüfschritte */
    .munus-anmeldedaten { display: grid; grid-template-columns: auto 1fr; gap: .25rem 1rem; font-size: .875rem; }
    .munus-anmeldedaten dt { color: rgb(107 114 128); }
    .munus-anmeldehinweis { margin-top: .75rem; padding: .5rem .75rem; border: 1px solid #e5c400; background: #fff9c4; color: #7a3e00; border-radius: .375rem; font-size: .875rem; }
    .munus-verweis { color: var(--primary-700); text-decoration: underline; }
    .munus-pruefschritte { display: flex; flex-direction: column; gap: .5rem; }
    .munus-schritt { display: grid; grid-template-columns: 1.75rem 7.5rem minmax(10rem, 22rem) 1fr; gap: .25rem .75rem; align-items: baseline; font-size: .875rem; padding: .375rem .5rem; border-radius: .375rem; }
    .munus-schritt-hindernis, .munus-schritt-warnung, .munus-schritt-info { grid-template-columns: 1.75rem 1fr; }
    .munus-schritt-zeichen { display: inline-flex; justify-content: center; align-items: center; width: 1.5rem; height: 1.5rem; border-radius: 9999px; font-weight: 700; font-size: .8rem; }
    .munus-schritt-name { font-weight: 600; }
    .munus-schritt-angabe { color: rgb(55 65 81); }
    .munus-schritt-text { color: rgb(75 85 99); }
    .munus-schritt-ok .munus-schritt-zeichen { background: #dcfce7; color: #166534; }
    .munus-schritt-neu .munus-schritt-zeichen { background: #dbeafe; color: #1e40af; }
    .munus-schritt-leer { opacity: .6; }
    .munus-schritt-leer .munus-schritt-zeichen { background: rgb(243 244 246); color: rgb(107 114 128); }
    .munus-schritt-wahl { background: #fffbeb; }
    .munus-schritt-wahl .munus-schritt-zeichen { background: #fde68a; color: #92400e; }
    .munus-schritt-wahl .munus-schritt-text { color: #92400e; font-weight: 500; }
    div.munus-schritt-wahl { margin: -.25rem 0 .25rem 2.5rem; padding: .5rem .75rem; border-radius: .375rem; }
    .munus-schritt-hindernis { background: #fef2f2; color: #991b1b; font-weight: 500; }
    .munus-schritt-hindernis .munus-schritt-zeichen { background: #fecaca; color: #991b1b; }
    .munus-schritt-warnung { background: #fffbeb; color: #92400e; font-weight: 500; }
    .munus-schritt-warnung .munus-schritt-zeichen { background: #fde68a; color: #92400e; }
    .munus-schritt-info .munus-schritt-zeichen { background: rgb(243 244 246); color: rgb(75 85 99); font-style: italic; }
    @media (max-width: 767px) { .munus-schritt { grid-template-columns: 1.75rem 1fr; } .munus-schritt-angabe, .munus-schritt-text { grid-column: 2; } }
.munus-abholfehler { color: rgb(185 28 28); }
.dark .munus-abholfehler { color: rgb(252 165 165); }
</style>

@include('filament.passkeys.skript')
