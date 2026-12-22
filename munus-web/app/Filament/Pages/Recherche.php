<?php

namespace App\Filament\Pages;

use App\Stammdaten\Recherche as Suche;
use BackedEnum;
use Filament\Actions\Action;
use Filament\Forms\Components\TextInput;
use Filament\Forms\Components\Toggle;
use Filament\Forms\Components\ToggleButtons;
use Filament\Notifications\Notification;
use Filament\Pages\Page;
use Filament\Schemas\Components\Actions;
use Filament\Schemas\Components\EmbeddedSchema;
use Filament\Schemas\Components\EmbeddedTable;
use Filament\Schemas\Components\Form;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Components\Utilities\Get;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Concerns\InteractsWithTable;
use Filament\Tables\Contracts\HasTable;
use Filament\Tables\Table;
use UnitEnum;

/**
 * Recherche (Munus 1: Adresse, Email, Konto und Rufnummer suchen): Wem gehört eine Rufnummer,
 * E-Mail-Adresse, Adresse oder ein Konto? Lesen dürfen alle angemeldeten Benutzer, wie bei den
 * Stammdaten.
 */
class Recherche extends Page implements HasTable
{
    use InteractsWithTable;

    protected static ?string $title = 'Recherche';

    protected static ?string $slug = 'recherche';

    protected static string|UnitEnum|null $navigationGroup = 'Stammdaten';

    protected static ?int $navigationSort = 80;

    protected static string|BackedEnum|null $navigationIcon = Heroicon::OutlinedMagnifyingGlass;

    /** @var array<string, mixed>|null */
    public ?array $data = [];

    /** Angaben der letzten Suche; null, solange nicht gesucht wurde */
    public ?array $suche = null;

    public static function canAccess(): bool
    {
        return (bool) auth()->user()?->aktiv;
    }

    public function mount(): void
    {
        $this->form->fill(['art' => 'rufnummer', 'inaktuelle' => false]);
    }

    public function form(Schema $schema): Schema
    {
        $sichtbar = fn (string $feld) => fn (Get $get): bool => in_array($feld, Suche::FELDER[$get('art')] ?? [], true);

        return $schema->statePath('data')->components([
            Section::make()->schema([
                ToggleButtons::make('art')->label('Gesucht wird')->inline()->required()->live()->columnSpanFull()
                    ->options(Suche::ARTEN)
                    ->icons(['rufnummer' => Heroicon::OutlinedPhone, 'emailadresse' => Heroicon::OutlinedAtSymbol,
                        'adresse' => Heroicon::OutlinedHome, 'konto' => Heroicon::OutlinedBanknotes]),
                TextInput::make('begriff')->label(fn (Get $get): string => match ($get('art')) {
                    'emailadresse' => 'E-Mail-Adresse oder ein Teil davon',
                    'konto' => 'IBAN, Kontonummer oder Kontoinhaber',
                    default => 'Rufnummer (mit oder ohne Vorwahl)',
                })->helperText(fn (Get $get): string => match ($get('art')) {
                    'emailadresse', 'konto' => 'Mindestens drei Zeichen.',
                    default => 'Mindestens vier Ziffern; Leerzeichen, Striche und die Landesvorwahl werden nicht beachtet.',
                })->maxLength(100)->columnSpanFull()->visible($sichtbar('begriff')),
                TextInput::make('strasse')->label('Straße')->maxLength(100)->visible($sichtbar('strasse')),
                TextInput::make('hausnummer')->label('Hausnummer')->numeric()->minValue(1)->visible($sichtbar('hausnummer')),
                TextInput::make('plz')->label('PLZ')->maxLength(12)->visible($sichtbar('plz')),
                TextInput::make('ort')->label('Ort')->maxLength(50)->visible($sichtbar('ort')),
                Toggle::make('inaktuelle')->label('Auch nicht mehr aktuelle Angaben und Zuordnungen')->columnSpanFull(),
            ])->columns(2),
        ]);
    }

    public function content(Schema $schema): Schema
    {
        return $schema->components([
            Form::make([EmbeddedSchema::make('form')])
                ->id('form')
                ->livewireSubmitHandler('suchen')
                ->footer([
                    Actions::make([Action::make('suchen')->label('Suchen')->icon(Heroicon::OutlinedMagnifyingGlass)->submit('suchen')]),
                ]),
            EmbeddedTable::make()->visible(fn (): bool => $this->suche !== null),
        ]);
    }

    public function suchen(): void
    {
        $daten = $this->form->getState();
        $art = (string) $daten['art'];
        $angaben = array_intersect_key($daten, array_flip(Suche::FELDER[$art] ?? []));
        if (! Suche::ausreichend($art, $angaben)) {
            Notification::make()->warning()->title('Bitte mehr angeben')
                ->body($art === 'adresse' ? 'Bitte mindestens drei Zeichen der Straße, zwei des Orts oder drei Ziffern der PLZ angeben.'
                    : ($art === 'rufnummer' ? 'Bitte mindestens vier Ziffern angeben.' : 'Bitte mindestens drei Zeichen angeben.'))
                ->send();

            return;
        }
        $this->suche = ['art' => $art, 'angaben' => $angaben, 'inaktuelle' => (bool) ($daten['inaktuelle'] ?? false)];
        $this->resetTable();
    }

    /** @return list<array<string, mixed>> */
    public function treffer(): array
    {
        return $this->suche === null ? []
            : Suche::suchen($this->suche['art'], $this->suche['angaben'], $this->suche['inaktuelle']);
    }

    public function table(Table $table): Table
    {
        return $table
            ->records(fn (): array => collect($this->treffer())->keyBy('key')->all())
            ->heading(fn (): ?string => $this->suche === null ? null : 'Treffer: '.Suche::ARTEN[$this->suche['art']])
            ->emptyStateHeading('Nichts gefunden')
            ->emptyStateDescription('Die Angabe ist keiner Person, Gemeinde, keinem Verband, Jugendring und keiner Organisation zugeordnet.')
            ->columns([
                TextColumn::make('angabe')->label('Angabe')->wrap()
                    ->description(fn (array $record): ?string => $record['angabe_aktuell'] ? null : 'besteht nicht mehr'),
                TextColumn::make('typ')->label('Inhaber ist'),
                TextColumn::make('inhaber')->label('Inhaber')->wrap()
                    ->url(fn (array $record): ?string => $record['url'])->color(fn (array $record): ?string => $record['url'] ? 'primary' : 'gray'),
                IconColumn::make('zuordnung_aktuell')->label('Aktuell')
                    ->icon(fn (bool $state): Heroicon => $state ? Heroicon::OutlinedCheckCircle : Heroicon::OutlinedXCircle)
                    ->color(fn (bool $state): string => $state ? 'success' : 'gray')
                    ->tooltip(fn (array $record): ?string => $record['inaktuell_seit'] ? 'Nicht mehr aktuell seit '.$record['inaktuell_seit'] : null),
            ])
            ->paginated(false);
    }
}
