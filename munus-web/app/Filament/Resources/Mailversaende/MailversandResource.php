<?php

namespace App\Filament\Resources\Mailversaende;

use App\Filament\Resources\Freizeiten\FreizeitResource;
use App\Filament\Resources\Mailversaende\Seiten\MailversaendeListe;
use App\Filament\Resources\Mailversaende\Seiten\MailversandAnsehen;
use App\Models\Mailversand;
use App\Models\MailversandEmpfaenger;
use App\Versand\Serienmail;
use BackedEnum;
use Filament\Actions\ViewAction;
use Filament\Infolists\Components\TextEntry;
use Filament\Resources\Resource;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\SelectFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\HtmlString;
use UnitEnum;

/**
 * Versandprotokoll der Serienmails, der Mails an die Freizeitleitung und der Anforderungen von
 * Führungszeugnissen (neu gegenüber Munus 1). Sichtbarkeit siehe Mailversand::sichtbarFuer().
 */
class MailversandResource extends Resource
{
    protected static ?string $model = Mailversand::class;

    protected static ?string $modelLabel = 'Mailversand';

    protected static ?string $pluralModelLabel = 'Versandprotokoll';

    protected static ?string $navigationLabel = 'Versandprotokoll';

    protected static ?string $slug = 'versand/protokoll';

    protected static string|UnitEnum|null $navigationGroup = 'Versand';

    protected static ?int $navigationSort = 30;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedInboxStack;

    protected static ?string $recordTitleAttribute = 'betreff';

    public static function canViewAny(): bool
    {
        $benutzer = auth()->user();

        return (bool) ($benutzer?->darf('newsletter.versenden') || $benutzer?->darf('fuehrungszeugnisse.sehen'));
    }

    public static function canView(Model $record): bool
    {
        return $record instanceof Mailversand && $record->sichtbarFuer(auth()->user());
    }

    /** Nur Versände, die der Benutzer sehen darf (eigene immer). */
    public static function getEloquentQuery(): Builder
    {
        $benutzer = auth()->user();
        $anlaesse = array_keys(array_filter([
            Mailversand::SERIENMAIL => $benutzer?->darf('newsletter.versenden'),
            Mailversand::FREIZEIT => $benutzer?->darf('newsletter.versenden'),
            Mailversand::FUEHRUNGSZEUGNIS => $benutzer?->darf('fuehrungszeugnisse.sehen'),
        ]));

        return parent::getEloquentQuery()->where(fn (Builder $q) => $q->whereIn('anlass', $anlaesse)->orWhere('benutzer_id', $benutzer?->id));
    }

    public static function canCreate(): bool
    {
        return false;
    }

    public static function canEdit(Model $record): bool
    {
        return false;
    }

    public static function canDelete(Model $record): bool
    {
        return false;
    }

    public static function infolist(Schema $schema): Schema
    {
        return $schema->columns(1)->components([
            Section::make()->columns(3)->schema([
                TextEntry::make('anlass')->label('Anlass')->formatStateUsing(fn (string $state): string => Mailversand::ANLAESSE[$state] ?? $state),
                TextEntry::make('freizeit_id')->label('Freizeit')->placeholder('–')
                    ->state(fn (Mailversand $record): ?string => $record->freizeit?->bezeichnung())
                    ->url(fn (Mailversand $record): ?string => $record->freizeit && FreizeitResource::canEdit($record->freizeit)
                        ? FreizeitResource::getUrl('edit', ['record' => $record->freizeit]) : null),
                TextEntry::make('angelegt_am')->label('Angelegt')->dateTime('d.m.Y H:i'),
                TextEntry::make('benutzer.vorname')->label('Von')
                    ->state(fn (Mailversand $record): ?string => $record->benutzer?->name()),
                TextEntry::make('empfaengerkreis')->label('Empfänger'),
                TextEntry::make('absender')->label('Absender')
                    ->state(fn (Mailversand $record): string => $record->absender_name.' <'.$record->absender_adresse.'>'),
                TextEntry::make('antwort_adresse')->label('Antworten an')->placeholder('–'),
                TextEntry::make('anhaenge')->label('Anhänge')->placeholder('keine')
                    ->state(fn (Mailversand $record): ?string => self::anhangtext($record)),
                TextEntry::make('betreff')->label('Betreff')->columnSpanFull(),
                TextEntry::make('text')->label('Text')->columnSpanFull()
                    ->state(fn (Mailversand $record): HtmlString|string => $record->inhalt_geloescht_am
                        ? 'Nach einem Jahr gelöscht am '.$record->inhalt_geloescht_am->format('d.m.Y').'.'
                        : new HtmlString(Serienmail::html((string) $record->text)))
                    ->helperText(fn (Mailversand $record): ?string => $record->anlass === Mailversand::FUEHRUNGSZEUGNIS
                        ? '{Absatz} ist je nach Person die Bitte um ein Führungszeugnis oder der Hinweis, dass das vorliegende bald abläuft.' : null),
            ]),
        ]);
    }

    public static function table(Table $table): Table
    {
        $anzahl = fn (string $stand): \Closure => fn (Builder $q) => $q->where('stand', $stand);

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('benutzer')->withCount([
                'empfaenger',
                'empfaenger as gesendet_count' => $anzahl(MailversandEmpfaenger::GESENDET),
                'empfaenger as fehler_count' => $anzahl(MailversandEmpfaenger::FEHLER),
            ]))
            ->defaultSort('angelegt_am', 'desc')
            ->columns([
                TextColumn::make('angelegt_am')->label('Datum')->dateTime('d.m.Y H:i')->sortable(),
                TextColumn::make('anlass')->label('Anlass')->badge()->color('gray')->toggleable()
                    ->formatStateUsing(fn (string $state): string => Mailversand::ANLAESSE[$state] ?? $state),
                TextColumn::make('betreff')->label('Betreff')->searchable()->limit(60),
                TextColumn::make('empfaengerkreis')->label('Empfänger')->limit(50)->toggleable(),
                TextColumn::make('benutzer_id')->label('Von')->state(fn (Mailversand $record): ?string => $record->benutzer?->name()),
                TextColumn::make('empfaenger_count')->label('Anzahl')->alignEnd(),
                TextColumn::make('gesendet_count')->label('Gesendet')->alignEnd(),
                TextColumn::make('fehler_count')->label('Fehler')->alignEnd()
                    ->color(fn ($state): ?string => $state > 0 ? 'danger' : null),
            ])
            ->filters([SelectFilter::make('anlass')->label('Anlass')->options(Mailversand::ANLAESSE)])
            ->recordActions([ViewAction::make()->iconButton()])
            ->recordUrl(fn (Mailversand $record): string => static::getUrl('ansehen', ['record' => $record]));
    }

    public static function getRelations(): array
    {
        return [Beziehungen\EmpfaengerRelationManager::class];
    }

    public static function getPages(): array
    {
        return [
            'index' => MailversaendeListe::route('/'),
            'ansehen' => MailversandAnsehen::route('/{record}'),
        ];
    }

    /** Namen der Anhänge; Anhänge je Empfänger zusammengefasst, gelöschte gekennzeichnet */
    public static function anhangtext(Mailversand $record): ?string
    {
        $anhaenge = $record->anhaenge()->get();
        $teile = $anhaenge->whereNull('mailversand_empfaenger_id')->pluck('name')->all();
        if (($eigene = $anhaenge->whereNotNull('mailversand_empfaenger_id')->count()) > 0) {
            $teile[] = $eigene === 1 ? 'ein persönlicher Anhang' : "{$eigene} persönliche Anhänge (je Empfänger einer)";
        }
        if ($teile !== [] && $anhaenge->whereNull('inhalt')->isNotEmpty()) {
            $teile[] = '(Inhalt gelöscht)';
        }

        return $teile === [] ? null : implode(', ', $teile);
    }

    /** Für die Anzeige im Protokoll */
    public static function aufbewahrung(): string
    {
        return Serienmail::AUFBEWAHRUNG_MONATE.' Monate';
    }
}
