<?php

namespace App\Filament\Anmeldungen;

use App\Filament\Buchhaltung\Anmeldungsbuchhaltung;
use App\Filament\Stammdaten\Bausteine;
use App\Freizeiten\Statuswechsel;
use App\Models\Anmeldung;
use App\Models\AnmeldungRessource;
use App\Models\Buchung;
use App\Models\Freizeitoption;
use App\Models\Fuehrungszeugnis;
use App\Models\Katalogwert;
use App\Models\Ressource;
use Closure;
use Filament\Actions\Action;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\Radio;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Schemas\Components\Livewire;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Support\Enums\Width;
use Filament\Support\Icons\Heroicon;
use Illuminate\Support\Carbon;
use Livewire\Component;

/**
 * Aktionen an einer Anmeldung, wie im Anmeldemenü von Munus 1: Status ändern, Stornieren,
 * Absagen, Warteliste, Nachrücken, Wiederaufnahme, Gruppe und Optionen, Teilnehmerkonto,
 * Führungszeugnis. Dieselben Aktionen stehen in der Teilnehmerliste und auf der Seite der
 * Anmeldung; die Buchungen dazu übernimmt Statuswechsel.
 *
 * Nach jeder Änderung wird das Ereignis „anmeldung-geaendert“ ausgelöst; die Belegung der
 * Freizeit und die Seite der Anmeldung aktualisieren sich damit.
 */
class Anmeldungsaktionen
{
    /** @return list<Action> */
    public static function statusaktionen(): array
    {
        return [self::status(), self::stornieren(), self::stornodatum(), self::absagen(), self::aufWarteliste(), self::nachruecken(),
            self::wiederaufnehmen()];
    }

    public static function darf(Anmeldung $anmeldung): bool
    {
        return (bool) auth()->user()?->can('update', $anmeldung);
    }

    public static function status(): Action
    {
        return Action::make('status')->label('Status ändern')->icon(Heroicon::OutlinedArrowsRightLeft)
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading('Status ändern')->modalSubmitActionLabel('Ändern')->modalWidth(Width::Large)
            ->modalDescription('Beim Wechsel zwischen Teilnehmer und Mitarbeiter werden die Gebühren neu gebucht. Mitarbeiter stehen nie auf der Warteliste, Teilnehmer haben keine Aufgaben.')
            ->fillForm(fn (Anmeldung $record): array => ['status' => $record->status])
            ->schema([Bausteine::katalogfeld('status', 'Neuer Status', Anmeldung::KATALOG_STATUS)->required()])
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                if ((int) $data['status'] === $record->status) {
                    return;
                }
                $warteliste = Statuswechsel::statusAendern($record, (int) $data['status']);
                Notification::make()->success()->title('Status geändert: '.Katalogwert::klartext(Anmeldung::KATALOG_STATUS, $record->status))
                    ->body($warteliste ? 'Es ist kein Platz frei; '.$record->person->name().' steht auf der Warteliste.' : null)->send();
                self::fuehrungszeugnisHinweis($record);
                self::geaendert($livewire);
            });
    }

    public static function stornieren(): Action
    {
        return Action::make('stornieren')->label('Stornieren')->icon(Heroicon::OutlinedArrowUturnLeft)->color('danger')
            ->visible(fn (Anmeldung $record): bool => in_array($record->stand(), ['angemeldet', 'warteliste'], true))
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading('Stornierung durch die Person')->modalSubmitActionLabel('Stornieren')->modalWidth(Width::Large)
            ->modalDescription('Gebühren und Rabatte fallen weg; stattdessen wird die Stornogebühr gebucht. Bereits gezahlte Beträge werden mit ihr verrechnet.')
            ->fillForm(fn (Anmeldung $record): array => ['stornierung_am' => today()->toDateString(),
                'gebuehr' => Statuswechsel::stornogebuehr($record, today())])
            ->schema(fn (Anmeldung $record): array => self::stornofelder($record))
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                $belegte = $record->belegtPlatz();
                Statuswechsel::stornieren($record, Carbon::parse($data['stornierung_am']), (float) ($data['gebuehr'] ?? 0));
                self::platzFreiHinweis($record, $belegte, 'Storniert');
                self::geaendert($livewire);
            });
    }

    public static function stornodatum(): Action
    {
        return Action::make('stornodatum')->label('Stornodatum ändern')->icon(Heroicon::OutlinedCalendarDays)
            ->visible(fn (Anmeldung $record): bool => $record->stornierung)
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading('Stornodatum ändern')->modalSubmitActionLabel('Ändern')->modalWidth(Width::Large)
            ->modalDescription('Die Stornogebühr wird neu berechnet und neu gebucht.')
            ->fillForm(fn (Anmeldung $record): array => ['stornierung_am' => $record->stornierung_am?->toDateString(),
                'gebuehr' => Statuswechsel::stornogebuehr($record, $record->stornierung_am ?? today())])
            ->schema(fn (Anmeldung $record): array => self::stornofelder($record))
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                Statuswechsel::stornodatumAendern($record, Carbon::parse($data['stornierung_am']), (float) ($data['gebuehr'] ?? 0));
                Notification::make()->success()->title('Stornodatum geändert')->send();
                self::geaendert($livewire);
            });
    }

    /** @return array<int, mixed> */
    private static function stornofelder(Anmeldung $anmeldung): array
    {
        return [
            DatePicker::make('stornierung_am')->label('Storniert am')->required()->live()
                ->afterStateUpdated(fn (?string $state, Set $set) => $state ? $set('gebuehr', Statuswechsel::stornogebuehr($anmeldung, Carbon::parse($state))) : null),
            TextInput::make('gebuehr')->label('Stornogebühr')->numeric()->minValue(0)->suffix('€')->required()
                ->helperText(fn (Get $get): string => Statuswechsel::stornohinweis($anmeldung, Carbon::parse($get('stornierung_am') ?: today()))
                    .' Der Betrag lässt sich ändern, z. B. auf 0 aus Kulanz.')
                ->visible(fn (): bool => (bool) auth()->user()?->can('create', Buchung::class)),
        ];
    }

    public static function absagen(): Action
    {
        return Action::make('absagen')->label('Absagen')->icon(Heroicon::OutlinedXCircle)->color('danger')
            ->visible(fn (Anmeldung $record): bool => in_array($record->stand(), ['angemeldet', 'warteliste'], true))
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading('Absage durch den Veranstalter')->modalSubmitActionLabel('Absagen')->modalWidth(Width::Large)
            ->modalDescription('Gebühren und Rabatte fallen weg, eine Stornogebühr gibt es nicht. Bereits gezahlte Beträge stehen danach als Guthaben im Teilnehmerkonto.')
            ->schema([
                DatePicker::make('absage_am')->label('Abgesagt am')->default(today())->required(),
                TextInput::make('absage_grund')->label('Grund')->maxLength(255),
            ])
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                $belegte = $record->belegtPlatz();
                Statuswechsel::absagen($record, Carbon::parse($data['absage_am']), $data['absage_grund'] ?? null);
                self::platzFreiHinweis($record, $belegte, 'Abgesagt');
                self::geaendert($livewire);
            });
    }

    public static function aufWarteliste(): Action
    {
        return Action::make('warteliste')->label('Auf die Warteliste')->icon(Heroicon::OutlinedQueueList)
            ->visible(fn (Anmeldung $record): bool => $record->stand() === 'angemeldet' && ! $record->istMitarbeiter())
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->requiresConfirmation()->modalHeading('Auf die Warteliste setzen')
            ->modalDescription(fn (Anmeldung $record): string => $record->person->name().' kommt auf die Warteliste. Gebühren und Rabatte fallen weg, solange die Person dort steht.')
            ->action(function (Anmeldung $record, Component $livewire): void {
                Statuswechsel::aufWarteliste($record);
                self::platzFreiHinweis($record, true, 'Auf der Warteliste');
                self::geaendert($livewire);
            });
    }

    public static function nachruecken(): Action
    {
        return Action::make('nachruecken')->label('Von der Warteliste nachrücken')->icon(Heroicon::OutlinedArrowUpCircle)
            ->visible(fn (Anmeldung $record): bool => $record->stand() === 'warteliste')
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->requiresConfirmation()->modalHeading('Von der Warteliste nachrücken')
            ->modalDescription(fn (Anmeldung $record): string => ($record->freizeit->hatPlatzFuer($record->person->geschlecht)
                ? $record->person->name().' bekommt einen festen Platz.'
                : 'Die Freizeit ist voll (gegebenenfalls nach Geschlecht). '.$record->person->name().' trotzdem nachrücken lassen? Dann bitte die Höchstzahl der Teilnehmer erhöhen.')
                .' Die Gebühren werden gebucht.')
            ->action(function (Anmeldung $record, Component $livewire): void {
                Statuswechsel::nachruecken($record);
                Notification::make()->success()->title('Nachgerückt')->send();
                self::geaendert($livewire);
            });
    }

    public static function wiederaufnehmen(): Action
    {
        return Action::make('wiederaufnehmen')->label('Wieder aufnehmen')->icon(Heroicon::OutlinedArrowPath)
            ->visible(fn (Anmeldung $record): bool => $record->absage || $record->stornierung)
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->requiresConfirmation()->modalHeading('Wieder aufnehmen')
            ->modalDescription('Absage oder Stornierung werden aufgehoben, eine Stornogebühr fällt weg und die Gebühren werden neu gebucht. Ist kein Platz frei, kommt die Person ohne Gebühren auf die Warteliste.')
            ->action(function (Anmeldung $record, Component $livewire): void {
                $warteliste = Statuswechsel::wiederaufnehmen($record);
                Notification::make()->success()->title($warteliste ? 'Wieder aufgenommen, auf der Warteliste' : 'Wieder aufgenommen')->send();
                self::fuehrungszeugnisHinweis($record);
                self::geaendert($livewire);
            });
    }

    public static function befreien(): Action
    {
        return Action::make('befreien')->label('Vom Führungszeugnis befreien')->icon(Heroicon::OutlinedShieldExclamation)
            ->visible(fn (Anmeldung $record): bool => in_array($record->fuehrungszeugnisStand(), ['fehlt', 'abgelaufen', 'laeuft_ab'], true))
            ->authorize(fn (): bool => (bool) auth()->user()?->darf('fuehrungszeugnisse.schreiben'))
            ->requiresConfirmation()->modalHeading('Vom Führungszeugnis befreien')
            ->modalDescription(fn (Anmeldung $record): string => $record->person->name().' muss für diese Freizeit kein Führungszeugnis vorlegen, z. B. weil er keine Teilnehmer betreut.')
            ->action(function (Anmeldung $record, Component $livewire): void {
                $record->update(['fuehrungszeugnis_befreit' => true]);
                Notification::make()->success()->title('Befreit')->send();
                self::geaendert($livewire);
            });
    }

    public static function befreiungAufheben(): Action
    {
        return Action::make('befreiungAufheben')->label('Befreiung vom Führungszeugnis aufheben')->icon(Heroicon::OutlinedShieldCheck)
            ->visible(fn (Anmeldung $record): bool => $record->fuehrungszeugnis_befreit)
            ->authorize(fn (): bool => (bool) auth()->user()?->darf('fuehrungszeugnisse.schreiben'))
            ->requiresConfirmation()->modalHeading('Befreiung aufheben')
            ->action(function (Anmeldung $record, Component $livewire): void {
                $record->update(['fuehrungszeugnis_befreit' => false]);
                Notification::make()->success()->title('Befreiung aufgehoben')->send();
                self::geaendert($livewire);
            });
    }

    /** Gruppe und Optionen in einem Fenster (für die Teilnehmerliste). */
    /** Teilnehmerkonto in einem Fenster (für die Teilnehmerliste). */
    public static function teilnehmerkonto(): Action
    {
        return Action::make('teilnehmerkonto')->label('Teilnehmerkonto')->icon(Heroicon::OutlinedBanknotes)
            ->visible(fn (): bool => self::siehtBuchhaltung())
            ->modalHeading(fn (Anmeldung $record): string => 'Teilnehmerkonto: '.$record->person->name().', '.$record->freizeit->titel)
            ->modalWidth(Width::SevenExtraLarge)
            ->modalSubmitAction(false)->modalCancelActionLabel('Schließen')
            ->schema(fn (Anmeldung $record): array => [
                Livewire::make(Anmeldungsbuchhaltung::class, ['anmeldungId' => $record->id])->key('anmeldungsbuchhaltung-'.$record->id),
            ]);
    }

    public static function siehtBuchhaltung(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class);
    }

    public static function siehtFuehrungszeugnisse(): bool
    {
        return (bool) auth()->user()?->can('viewAny', Fuehrungszeugnis::class);
    }

    // ------------------------------------------------------------ Gruppe und Optionen

    /**
     * Gruppen und Optionen sind wie in Munus 1 getrennt: Eine Person ist in höchstens einer
     * Gruppe und wählt je Option genau eine Auswahlmöglichkeit. Zugeteilt wird nur, was zur Person
     * passt (Zielgruppe, nur ♂/♀) und noch Platz hat (gesamt und nach Geschlecht).
     */
    public static function hatGruppen(Anmeldung $anmeldung): bool
    {
        return $anmeldung->freizeit->gruppenliste()->where('aktuell', true)->exists() || self::gruppeVon($anmeldung) !== null;
    }

    public static function hatOptionen(Anmeldung $anmeldung): bool
    {
        return $anmeldung->freizeit->optionen()->exists();
    }

    public static function gruppeVon(Anmeldung $anmeldung): ?Ressource
    {
        return Ressource::query()->gruppen()->whereKey(self::zugeordnet($anmeldung))->with('person')->first();
    }

    /** Ressourcen, die einer Anmeldung gerade zugeordnet sind. @return list<int> */
    public static function zugeordnet(Anmeldung $anmeldung): array
    {
        return $anmeldung->zuordnungen()->where('inaktuell', false)->pluck('ressource_id')->map(fn ($id): int => (int) $id)->all();
    }

    private static function bearbeitbar(Anmeldung $anmeldung): bool
    {
        return ! $anmeldung->absage && ! $anmeldung->stornierung;
    }

    /**
     * Wählbare Ressourcen: aktuelle, die zur Person passen, und die schon zugeordnete.
     *
     * @param  iterable<Ressource>  $ressourcen
     * @return array<int, Ressource>
     */
    private static function waehlbar(Anmeldung $anmeldung, iterable $ressourcen): array
    {
        $ids = self::zugeordnet($anmeldung);
        $liste = [];
        foreach ($ressourcen as $r) {
            if (in_array($r->id, $ids, true) || ($r->aktuell && $r->passtZu($anmeldung))) {
                $liste[$r->id] = $r;
            }
        }

        return $liste;
    }

    /** z. B. „Kanutour + 25,00 €“ */
    private static function bezeichnung(Ressource $r): string
    {
        return $r->titel.((float) $r->aufpreis != 0 ? ' '.((float) $r->aufpreis > 0 ? '+ ' : '').Buchung::euro((float) $r->aufpreis) : '');
    }

    /** Munus 1: „Es sind keine Plätze mehr bei der Auswahlmöglichkeit …“ */
    private static function platzregel(Anmeldung $anmeldung): Closure
    {
        $ids = self::zugeordnet($anmeldung);

        return function (string $attribute, mixed $wert, Closure $fail) use ($anmeldung, $ids): void {
            $r = filled($wert) ? Ressource::query()->find((int) $wert) : null;
            if ($r === null || in_array($r->id, $ids, true)) {
                return;
            }
            if (! $r->passtZu($anmeldung)) {
                $fail('„'.$r->titel.'“ passt nicht zu dieser Person.');
            } elseif (! $r->hatPlatzFuer($anmeldung->person?->geschlecht)) {
                $fail('Bei „'.$r->titel.'“ ist kein Platz mehr frei'.($r->geschlecht_egal ? '' : ' (für dieses Geschlecht)')
                    .'. Erst die Plätze im Freizeitmenü erhöhen oder andere Personen herausnehmen.');
            }
        };
    }

    /**
     * Teilt aus einem Bereich (Gruppen der Freizeit oder Auswahlmöglichkeiten einer Option) genau
     * eine Ressource zu oder keine. Aufpreise bucht das Teilnehmerkonto beim Zuteilen und nimmt sie
     * beim Entfernen zurück.
     *
     * @param  list<int>  $bereich
     */
    public static function zuteilen(Anmeldung $anmeldung, array $bereich, ?int $ressourceId): void
    {
        $ressourceId = $ressourceId !== null && in_array($ressourceId, $bereich, true) ? $ressourceId : null;
        $anmeldung->zuordnungen()->whereIn('ressource_id', $bereich)
            ->when($ressourceId !== null, fn ($q) => $q->where('ressource_id', '!=', $ressourceId))->get()->each->delete();
        if ($ressourceId === null) {
            return;
        }
        $zuordnung = AnmeldungRessource::query()->firstOrNew(['anmeldung_id' => $anmeldung->id, 'ressource_id' => $ressourceId]);
        $zuordnung->fill(['inaktuell' => false, 'inaktuell_seit' => null]);
        if (! $zuordnung->exists || $zuordnung->isDirty()) {
            $zuordnung->save();
        }
    }

    /** Gruppe zuteilen (Munus 1: Reiter „Gruppe“). */
    public static function gruppe(): Action
    {
        return Action::make('gruppe')->label('Gruppe')->icon(Heroicon::OutlinedUserGroup)
            ->visible(fn (Anmeldung $record): bool => self::hatGruppen($record) && self::bearbeitbar($record))
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading(fn (Anmeldung $record): string => 'Gruppe: '.$record->person->name())
            ->modalSubmitActionLabel('Speichern')->modalWidth(Width::Large)
            ->fillForm(fn (Anmeldung $record): array => ['gruppe' => self::gruppeVon($record)?->id ?? 0])
            ->schema(fn (Anmeldung $record): array => [
                Radio::make('gruppe')->hiddenLabel()
                    ->options(fn (): array => [0 => 'Keine Gruppe'] + array_map(fn (Ressource $r): string => $r->titel,
                        self::waehlbar($record, $record->freizeit->gruppenliste()->with('person')->get())))
                    ->descriptions(fn (): array => array_map(fn (Ressource $r): string => implode(' · ', array_filter([
                        $r->person ? 'Leitung: '.$r->person->name() : null, Ressource::mitglieder($r), $r->freitext()])), self::waehlbar($record, $record->freizeit->gruppenliste()->with('person')->get())))
                    ->rule(fn (): Closure => self::platzregel($record)),
            ])
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                self::zuteilen($record, $record->freizeit->gruppenliste()->pluck('id')->map(fn ($id): int => (int) $id)->all(),
                    filled($data['gruppe'] ?? null) ? (int) $data['gruppe'] : null);
                Notification::make()->success()->title('Gespeichert')->send();
                self::geaendert($livewire);
            });
    }

    /** Munus 1: „Zum Gruppenleiter machen“ */
    public static function gruppenleiter(): Action
    {
        return Action::make('gruppenleiter')->label('Zum Gruppenleiter machen')->icon(Heroicon::OutlinedStar)->color('gray')
            ->visible(fn (Anmeldung $record): bool => ($g = self::gruppeVon($record)) !== null && $g->person_id !== $record->person_id)
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->requiresConfirmation()
            ->modalHeading(fn (Anmeldung $record): string => $record->person->name().' zum Gruppenleiter machen?')
            ->modalDescription(fn (Anmeldung $record): string => ($g = self::gruppeVon($record))?->person
                ? 'Bisher leitet '.$g->person->name().' die Gruppe „'.$g->titel.'“.' : 'Die Gruppe „'.self::gruppeVon($record)?->titel.'“ hat noch keinen Gruppenleiter.')
            ->modalSubmitActionLabel('Zum Gruppenleiter machen')
            ->action(function (Anmeldung $record, Component $livewire): void {
                self::gruppeVon($record)?->update(['person_id' => $record->person_id]);
                Notification::make()->success()->title('Gruppenleiter geändert')->send();
                self::geaendert($livewire);
            });
    }

    /** Eine Option ändern (Seite der Anmeldung): nur die Auswahlmöglichkeiten dieser Option. */
    public static function option(Freizeitoption $option): Action
    {
        return Action::make('option_'.$option->id)->label('Ändern')->icon(Heroicon::OutlinedPencilSquare)->link()
            ->visible(fn (Anmeldung $record): bool => self::bearbeitbar($record))
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading($option->titel)->modalSubmitActionLabel('Speichern')->modalWidth(Width::Large)
            ->modalDescription(fn (Anmeldung $record): ?string => trim(($option->beschreibung ?? '').' '.(self::mitBetrag($option)
                ? 'Ein Betrag wird im Teilnehmerkonto gebucht bzw. zurückgenommen; die Person ggf. über die geänderten Kosten informieren.' : '')) ?: null)
            ->fillForm(fn (Anmeldung $record): array => ['auswahl' => $option->auswahlVon($record->load('zuordnungen'))?->id ?? 0])
            ->schema(fn (Anmeldung $record): array => [self::optionsfeld($record, $option, 'auswahl')->hiddenLabel()])
            ->action(function (Anmeldung $record, array $data, Component $livewire) use ($option): void {
                self::optionSpeichern($record, $option, $data['auswahl'] ?? null);
                Notification::make()->success()->title('Gespeichert')->send();
                self::geaendert($livewire);
            });
    }

    /** Alle Optionen auf einmal (Teilnehmerliste), je Option eine Auswahl. */
    public static function optionen(): Action
    {
        return Action::make('optionen')->label('Optionen')->icon(Heroicon::OutlinedListBullet)
            ->visible(fn (Anmeldung $record): bool => self::hatOptionen($record) && self::bearbeitbar($record))
            ->authorize(fn (Anmeldung $record): bool => self::darf($record))
            ->modalHeading(fn (Anmeldung $record): string => 'Optionen: '.$record->person->name())
            ->modalSubmitActionLabel('Speichern')->modalWidth(Width::Large)
            ->fillForm(function (Anmeldung $record): array {
                $record->load('zuordnungen');

                return $record->freizeit->optionen()->with('ressourcen')->get()
                    ->mapWithKeys(fn (Freizeitoption $o): array => ['option_'.$o->id => $o->auswahlVon($record)?->id ?? 0])->all();
            })
            ->schema(fn (Anmeldung $record): array => $record->freizeit->optionen()->with('ressourcen')->get()
                ->filter(fn (Freizeitoption $o): bool => $o->aktuell || $o->auswahlVon($record->load('zuordnungen')) !== null)
                ->map(fn (Freizeitoption $o) => self::optionsfeld($record, $o, 'option_'.$o->id)->label($o->titel))->values()->all())
            ->action(function (Anmeldung $record, array $data, Component $livewire): void {
                foreach ($record->freizeit->optionen()->with('ressourcen')->get() as $o) {
                    if (array_key_exists('option_'.$o->id, $data)) {
                        self::optionSpeichern($record, $o, $data['option_'.$o->id]);
                    }
                }
                Notification::make()->success()->title('Gespeichert')->send();
                self::geaendert($livewire);
            });
    }

    private static function mitBetrag(Freizeitoption $option): bool
    {
        return $option->ressourcen->contains(fn (Ressource $r): bool => (float) $r->aufpreis != 0);
    }

    private static function optionsfeld(Anmeldung $anmeldung, Freizeitoption $option, string $name): Radio
    {
        $waehlbar = self::waehlbar($anmeldung, $option->ressourcen);

        return Radio::make($name)
            ->options([0 => 'Keine Auswahl'] + array_map(fn (Ressource $r): string => self::bezeichnung($r), $waehlbar))
            ->descriptions(array_filter(array_map(fn (Ressource $r): string => implode(' · ', array_filter([$r->freitext(), $r->beschreibung])), $waehlbar)))
            ->rule(fn (): Closure => self::platzregel($anmeldung));
    }

    public static function optionSpeichern(Anmeldung $anmeldung, Freizeitoption $option, mixed $auswahl): void
    {
        self::zuteilen($anmeldung, $option->ressourcen->pluck('id')->map(fn ($id): int => (int) $id)->all(),
            filled($auswahl) && (int) $auswahl > 0 ? (int) $auswahl : null);
    }

    // ------------------------------------------------------------ Hinweise

    /** Ereignis für die Belegung der Freizeit und die Seite der Anmeldung. */
    public static function geaendert(Component $livewire): void
    {
        $livewire->dispatch('belegung-aktualisieren');
        $livewire->dispatch('anmeldung-geaendert');
    }

    /** Nach Absage, Stornierung oder Warteliste: auf die Warteliste hinweisen, wenn ein Platz frei wurde. */
    public static function platzFreiHinweis(Anmeldung $anmeldung, bool $belegteVorher, string $titel = 'Gespeichert'): void
    {
        $warteliste = $anmeldung->freizeit->anmeldungen()->teilnehmer()->aufWarteliste()->whereKeyNot($anmeldung->id)->count();
        Notification::make()->success()->title($titel)
            ->body($belegteVorher && $warteliste > 0 ? "Ein Platz ist frei geworden. Personen auf der Warteliste: {$warteliste}." : null)
            ->persistent($belegteVorher && $warteliste > 0)->send();
    }

    /** Munus 1: Beim Mitarbeiter wird das Führungszeugnis geprüft (Führungszeugnis_erforderlich). */
    public static function fuehrungszeugnisHinweis(Anmeldung $anmeldung): void
    {
        $stand = $anmeldung->fuehrungszeugnisStand();
        if (! self::siehtFuehrungszeugnisse() || ! in_array($stand, ['fehlt', 'abgelaufen', 'laeuft_ab', 'gesperrt'], true)) {
            return;
        }
        $name = $anmeldung->person->name();
        Notification::make()->warning()->persistent()->title('Führungszeugnis: '.Fuehrungszeugnis::STAENDE[$stand][0])
            ->body(match ($stand) {
                'fehlt' => $name.' muss für diese Freizeit noch ein Führungszeugnis vorlegen.',
                'abgelaufen' => 'Das Führungszeugnis von '.$name.' ist zu Beginn der Freizeit älter als fünf Jahre.',
                'laeuft_ab' => 'Das Führungszeugnis von '.$name.' ist älter als vier Jahre und läuft bald ab.',
                'gesperrt' => 'Im Führungszeugnis von '.$name.' ist eine Verurteilung nach § 72a Abs. 1 SGB VIII eingetragen.',
            })->send();
    }
}
