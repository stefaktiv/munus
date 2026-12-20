<?php

namespace App\Filament\Resources\Brieftexte;

use App\Briefe\Schreiben;
use App\Briefe\Vorgaben;
use App\Filament\Resources\Brieftexte\Seiten\BrieftexteVerwalten;
use App\Models\Brieftext;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Actions\EditAction;
use Filament\Forms\Components\Textarea;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\ToggleButtons;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Components\Utilities\Set;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Texte der Bestätigungen und Schreiben zu Anmeldungen. Je Schreiben lässt sich die Anrede
 * (Du oder Sie) wählen; „Vorgabe einsetzen“ holt den mitgelieferten Text in dieser Form.
 */
class BrieftextResource extends Resource
{
    protected static ?string $model = Brieftext::class;

    protected static ?string $modelLabel = 'Brieftext';

    protected static ?string $pluralModelLabel = 'Brieftexte';

    protected static ?string $slug = 'brieftexte';

    protected static string|UnitEnum|null $navigationGroup = 'Verwaltung';

    protected static ?int $navigationSort = 75;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedDocumentText;

    public const HILFE = 'Platzhalter: {Anrede}, {Vorname}, {Nachname}, {Name}, {Freizeit}, {zur Freizeit} (z. B. „zur Sommerfreizeit“), '
        .'{Freizeitnummer}, {Beginn}, {Ende}, {Ort}, {Anmeldenummer}, {Anmeldedatum}, {Bestätigungsdatum} (Datum der Anmeldebestätigung), {Stornodatum}, {angefordert am}, {Verband}, '
        .'{Benutzer}, {Schreiben}, {Betrag} (offen), {Anzahlung} (offen), {Stornokosten}, {Frist} (in 14 Tagen, bei der Anzahlung in 7), '
        .'{Zahlungsziel} (20 Tage vor Beginn), {Verwendungszweck}, {Wartelistenplatz}, {erinnert am} (Datum der Zahlungserinnerung), '
        .'{Gruppe}, {Gruppenleiter}, {durch Gruppenleiter} (nur bei Gruppenanmeldungen, z. B. „ über Deinen Gruppenleiter Max Mustermann“), '
        .'{Rückgabe} (Satz, wohin die Einverständniserklärung geht: an den Verband oder an den Gruppenleiter). '
        .'Ganze Absätze, die Munus selbst zusammenstellt, stehen allein in einer Zeile: {Zahlungstext}, {Elternbestätigung}, '
        .'{Stornotext}, {Zahlungsübersicht}, {Freizeitticket}, {Anmeldeübersicht}; sind sie leer, entfallen sie. Absätze durch eine Leerzeile trennen. '
        .'Fehlt die Einverständniserklärung der Eltern, liegt das Formular dafür bei; der schriftlichen Anmeldung liegt es immer bei '
        .'(ab 18 als verbindliche Anmeldung zum Unterschreiben). '
        .'Infoschreiben vor der Aussonderung und Datenauskunft kennen nur {Anrede}, {Vorname}, {Nachname}, {Name}, {Verband}, '
        .'{Benutzer}, {Schreiben}, {Frist} (in zwei Monaten) und {Datum}.';

    public static function form(Schema $schema): Schema
    {
        return $schema->columns(1)->components([
            ToggleButtons::make('anrede')->label('Anrede')->required()->inline()->options(Brieftext::ANREDEN)
                ->helperText('Du: „Lieber Max“; Sie: „Sehr geehrter Herr Mustermann“. Die Absätze, die Munus selbst zusammenstellt, folgen der Anrede.'),
            Actions::make([
                Action::make('vorgabe')->label('Vorgabe in dieser Anrede einsetzen')->icon(Heroicon::OutlinedArrowPath)->color('gray')
                    ->requiresConfirmation()->modalHeading('Vorgabe einsetzen')
                    ->modalDescription('Betreff, Brieftext und Mailtext werden durch die mitgelieferte Vorgabe ersetzt. Gespeichert wird erst mit „Speichern“.')
                    ->action(function (Get $get, Set $set, ?Brieftext $record): void {
                        foreach (Vorgaben::fuer((string) $record?->schluessel, (string) $get('anrede')) as $feld => $wert) {
                            $set($feld, $wert);
                        }
                    }),
            ]),
            TextInput::make('betreff')->label('Betreff')->required()->maxLength(255),
            Textarea::make('text')->label('Brieftext')->required()->rows(16)->maxLength(10000)
                ->helperText('Ohne Anrede und Unterschrift; beides setzt Munus. '.self::HILFE),
            Textarea::make('mailtext')->label('Text der Mail')->required()->rows(7)->maxLength(5000)
                ->helperText('Beim Versand per Mail hängt das Schreiben als PDF an. Mit {Empfangsbestätigung} (ein ganzer Satz) oder '
                    .'{Bestätigungslink} (nur die Adresse) bittet die Mail um eine Bestätigung des Empfangs; der Klick wird an der '
                    .'Anmeldung vermerkt. Ohne eingerichtete Onlinekomponente entfallen beide.'),
        ]);
    }

    public static function table(Table $table): Table
    {
        return $table
            ->paginated(false)
            ->defaultSort('id')
            ->columns([
                TextColumn::make('schluessel')->label('Schreiben')->weight('medium')
                    ->formatStateUsing(fn (string $state): string => Schreiben::bezeichnung($state))
                    ->description(fn (Brieftext $record): string => 'Munus 1: '.((Schreiben::ALLE[$record->schluessel] ?? Schreiben::PERSONENSCHREIBEN[$record->schluessel] ?? [null, '–'])[1])),
                TextColumn::make('anrede')->label('Anrede')->badge()->color('gray')
                    ->formatStateUsing(fn (string $state): string => Brieftext::ANREDEN[$state] ?? $state),
                TextColumn::make('betreff')->label('Betreff')->wrap(),
                TextColumn::make('geaendert_am')->label('Geändert')->dateTime('d.m.Y H:i'),
            ])
            ->recordActions([EditAction::make()->iconButton()->modalWidth('4xl')]);
    }

    public static function getPages(): array
    {
        return ['index' => BrieftexteVerwalten::route('/')];
    }
}
