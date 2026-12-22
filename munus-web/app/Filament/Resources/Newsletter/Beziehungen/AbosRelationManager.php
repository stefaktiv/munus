<?php

namespace App\Filament\Resources\Newsletter\Beziehungen;

use App\Models\Emailadresse;
use App\Models\Newsletter;
use App\Models\Newsletterabo;
use App\Online\Newsletterabgleich;
use Filament\Actions\Action;
use Filament\Actions\DeleteAction;
use Filament\Forms\Components\DatePicker;
use Filament\Forms\Components\TextInput;
use Filament\Notifications\Notification;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Icons\Heroicon;
use Filament\Tables\Columns\IconColumn;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Filters\TernaryFilter;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;

/** Abonnenten eines Newsletters: laufende und beendete Abos, von Hand hinzufügen oder beenden. */
class AbosRelationManager extends RelationManager
{
    protected static string $relationship = 'abos';

    protected static ?string $title = 'Abonnenten';

    protected static ?string $modelLabel = 'Abo';

    protected static ?string $pluralModelLabel = 'Abos';

    public function form(Schema $schema): Schema
    {
        return $schema->components([
            DatePicker::make('beginn')->label('Beginn'),
            DatePicker::make('ende')->label('Ende')->afterOrEqual('beginn')
                ->validationMessages(['after_or_equal' => 'Das Ende darf nicht vor dem Beginn liegen.']),
        ]);
    }

    public function table(Table $table): Table
    {
        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->with('emailadresse'))
            ->columns([
                TextColumn::make('emailadresse.adresse')->label('E-Mail-Adresse')->searchable(),
                TextColumn::make('inhaber')->label('Gehört zu')->wrap()
                    ->state(fn (Newsletterabo $abo): string => implode(', ', $abo->emailadresse?->inhaberliste() ?? []) ?: '–'),
                IconColumn::make('emailadresse.newslettersperre')->label('Gesperrt')->boolean()
                    ->trueColor('danger')->falseIcon(''),
                TextColumn::make('beginn')->label('Beginn')->date('d.m.Y')->sortable(),
                TextColumn::make('ende')->label('Ende')->date('d.m.Y')->sortable(),
                TextColumn::make('quelle')->label('Quelle')
                    ->formatStateUsing(fn (string $state): string => $state === Newsletterabo::ONLINE ? 'Onlinekomponente' : 'von Hand'),
            ])
            ->defaultSort('beginn', 'desc')
            ->filters([TernaryFilter::make('laufend')->label('Laufend')->default(true)
                ->queries(true: fn (Builder $query) => $query->whereNull('ende'), false: fn (Builder $query) => $query->whereNotNull('ende'))])
            ->headerActions([
                Action::make('hinzufuegen')->label('Abo hinzufügen')->icon(Heroicon::OutlinedPlus)
                    ->authorize(fn (): bool => (bool) auth()->user()?->darf('newsletter.versenden'))
                    ->schema([TextInput::make('adresse')->label('E-Mail-Adresse')->email()->required()->maxLength(255)
                        ->helperText('Gibt es die Adresse noch nicht, wird sie ohne Inhaber angelegt. Bitte nur mit Einwilligung des Empfängers.')])
                    ->action(function (array $data): void {
                        /** @var Newsletter $newsletter */
                        $newsletter = $this->getOwnerRecord();
                        $mails = Newsletterabgleich::gleicheAdressen((string) $data['adresse']);
                        if ($mails->isEmpty()) {
                            $mails = collect([Emailadresse::query()->create(['adresse' => trim((string) $data['adresse']), 'privat' => true,
                                'hinweistext' => 'Angelegt für ein Newsletterabo'])]);
                        }
                        foreach ($mails as $mail) {
                            $abo = Newsletterabo::query()->firstOrNew(['newsletter_id' => $newsletter->id, 'emailadresse_id' => $mail->id]);
                            if (! $abo->exists || $abo->ende !== null) {
                                $abo->fill(['beginn' => today(), 'ende' => null, 'quelle' => Newsletterabo::MANUELL])->save();
                            }
                        }
                        Notification::make()->success()->title('Abo eingetragen')->send();
                        if ($mails->count() > 1) {
                            Notification::make()->warning()->persistent()->title('E-Mail-Adresse mehrfach gespeichert')
                                ->body(Newsletterabgleich::mehrfachHinweis((string) $data['adresse'], $mails->count()))->send();
                        }
                        if ($mails->contains(fn (Emailadresse $m): bool => (bool) $m->newslettersperre)) {
                            Notification::make()->warning()->persistent()->title('Newslettersperre')
                                ->body('Die Adresse hat eine Newslettersperre und erhält den Newsletter erst, wenn die Sperre aufgehoben ist.')->send();
                        }
                    }),
            ])
            ->recordActions([
                Action::make('beenden')->label('Beenden')->icon(Heroicon::OutlinedStopCircle)->color('gray')
                    ->visible(fn (Newsletterabo $abo): bool => $abo->ende === null)
                    ->authorize(fn (): bool => (bool) auth()->user()?->darf('newsletter.versenden'))
                    ->requiresConfirmation()->modalHeading('Abo beenden')
                    ->action(fn (Newsletterabo $abo) => $abo->update(['ende' => today()])),
                DeleteAction::make(),
            ]);
    }
}
