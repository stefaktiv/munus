<?php

namespace App\Filament\Buchhaltung;

use App\Filament\Resources\Buchungen\BuchungResource;
use App\Models\Anmeldung;
use App\Models\Buchung;
use App\Models\Buchungsart;
use App\Models\Freizeit;
use Filament\Resources\RelationManagers\RelationManager;
use Filament\Schemas\Schema;
use Filament\Support\Enums\Alignment;
use Filament\Tables\Columns\TextColumn;
use Filament\Tables\Table;
use Illuminate\Database\Eloquent\Builder;
use Illuminate\Database\Eloquent\Model;

/**
 * Reiter „Kalkulation“ einer Freizeit (Munus 1: Kostenvoranschlag im Reiter Buchhaltung der
 * Freizeit): geplante Einnahmen und Ausgaben (Buchungsarten mit dem Merkmal Planung, die nicht
 * an einer Anmeldung hängen). Beträge „pro Teilnehmer, Mitarbeiter oder Begleitperson“ werden
 * mit der Zahl der Anmeldungen hochgerechnet, die weder abgesagt noch storniert sind.
 * Daneben stehen die erwarteten Gebühren aus den Teilnehmerkonten und das Ist der EÜR.
 */
class KalkulationRelationManager extends RelationManager
{
    protected static string $relationship = 'buchungen';

    protected static ?string $title = 'Kalkulation';

    protected static ?string $modelLabel = 'Planwert';

    protected static ?string $pluralModelLabel = 'Planwerte';

    public static function canViewForRecord(Model $ownerRecord, string $pageClass): bool
    {
        return (bool) auth()->user()?->can('viewAny', Buchung::class);
    }

    public function isReadOnly(): bool
    {
        return false;
    }

    /** Zahl der Personen je Zielgruppe der Buchungsart (1 Teilnehmer, 2 Begleitpersonen, 4 Mitarbeiter). */
    public static function anzahl(Freizeit $freizeit, int $zielgruppe): int
    {
        $query = $freizeit->anmeldungen()->where('absage', false)->where('stornierung', false);

        return match ($zielgruppe) {
            1 => $query->where('status', '<', Anmeldung::STATUS_BEGLEITPERSON)->count(),
            2 => $query->where('status', '>=', Anmeldung::STATUS_BEGLEITPERSON)->where('status', '<', Anmeldung::STATUS_MITARBEITER)->count(),
            4 => $query->where('status', '>=', Anmeldung::STATUS_MITARBEITER)->count(),
            default => 1,
        };
    }

    /** Gesamtbetrag eines Planwerts (hochgerechnet bei Beträgen je Person). */
    public static function gesamt(Buchung $buchung, Freizeit $freizeit): float
    {
        $art = $buchung->buchungsart;

        return round((float) $buchung->betrag * ($art?->je_anmeldung ? self::anzahl($freizeit, (int) $art->zielgruppe) : 1), 2);
    }

    /** @return array{plan: float, gebuehren: float, ist: float} */
    public static function summen(Freizeit $freizeit): array
    {
        $plan = Buchung::query()->where('freizeit_id', $freizeit->id)->whereNull('anmeldung_id')
            ->whereHas('buchungsart', fn (Builder $a) => $a->where('kostenvoranschlag', true)->where('bei_anmeldung', false))
            ->with('buchungsart')->get()->sum(fn (Buchung $b): float => self::gesamt($b, $freizeit));
        $gebuehren = (float) Buchung::query()->where('freizeit_id', $freizeit->id)->whereNotNull('anmeldung_id')
            ->where(fn (Builder $q) => $q->whereIn('buchungsart_id', [51, 52, 53, 54, 55])->orWhere('buchungsart_id', '>', 150))->sum('betrag');
        $ist = (float) Buchung::query()->where('freizeit_id', $freizeit->id)->euer()->sum('betrag');

        return ['plan' => round($plan, 2), 'gebuehren' => round($gebuehren, 2), 'ist' => round($ist, 2)];
    }

    public function form(Schema $schema): Schema
    {
        return $schema->components(BuchungResource::felder($this->getOwnerRecord(), planung: true));
    }

    public function table(Table $table): Table
    {
        /** @var Freizeit $freizeit */
        $freizeit = $this->getOwnerRecord();
        $summen = self::summen($freizeit);

        return $table
            ->modifyQueryUsing(fn (Builder $query) => $query->whereNull('anmeldung_id')->with('buchungsart')
                ->whereHas('buchungsart', fn (Builder $a) => $a->where('kostenvoranschlag', true)->where('bei_anmeldung', false)))
            ->description('Plan: '.Buchung::euro($summen['plan']).' · Gebühren laut Teilnehmerkonten: '.Buchung::euro($summen['gebuehren'])
                .' · Plan mit Gebühren: '.Buchung::euro($summen['plan'] + $summen['gebuehren']).' · Ist (EÜR): '.Buchung::euro($summen['ist']))
            ->defaultSort('buchungsart_id')
            ->columns([
                TextColumn::make('buchungsart_id')->label('Art')
                    ->formatStateUsing(fn (Buchung $record): string => $record->buchungsart_id.' '.$record->buchungsart?->titel),
                TextColumn::make('text')->label('Text')->wrap(),
                TextColumn::make('betrag')->label('Betrag')->alignment(Alignment::End)
                    ->formatStateUsing(fn (string $state): string => Buchung::euro($state)),
                TextColumn::make('anzahl')->label('Anzahl')->alignment(Alignment::End)
                    ->state(fn (Buchung $record): ?int => $record->buchungsart?->je_anmeldung ? self::anzahl($freizeit, (int) $record->buchungsart->zielgruppe) : null),
                TextColumn::make('gesamt')->label('Gesamt')->alignment(Alignment::End)
                    ->state(fn (Buchung $record): float => self::gesamt($record, $freizeit))
                    ->formatStateUsing(fn ($state): string => Buchung::euro((float) $state))
                    ->color(fn ($state): ?string => (float) $state < 0 ? 'danger' : null),
            ])
            ->headerActions([BuchungResource::anlegenAktion(
                fn (array $data, RelationManager $livewire): Model => $livewire->getOwnerRecord()->buchungen()->create($data))
                ->label('Planwert erfassen')->modalHeading('Planwert erfassen')
                ->fillForm(['buchungsart_id' => Buchungsart::KOSTENVORANSCHLAG, 'zuordnung' => 'freizeit', 'datum' => today()->toDateString()])])
            ->recordActions(BuchungResource::zeilenaktionen())
            ->paginated(false)
            ->emptyStateHeading('Noch keine Planwerte')
            ->emptyStateDescription('Geplante Einnahmen und Ausgaben, z. B. Unterkunft pro Teilnehmer (Art 131) oder ein Kostenvoranschlag (Art 135).');
    }
}
