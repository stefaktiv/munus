<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Relations\BelongsTo;

/**
 * Person bei einer Organisation (Munus 1: OrgVerknüpfung), Art aus Katalog 17
 * (Ansprechpartner, Geschäftsführer …).
 */
class PersonOrganisation extends Verknuepfung
{
    public const SEITEN = ['person_id' => [Person::class, 'person'], 'organisation_id' => [Organisation::class, 'organisation']];

    public const KATALOG_ART = 17;

    protected $table = 'person_organisation';

    protected $fillable = ['person_id', 'organisation_id', 'art', 'zusatz', 'inaktuell'];

    protected function casts(): array
    {
        return ['art' => 'integer', 'inaktuell' => 'boolean'];
    }

    public function person(): BelongsTo
    {
        return $this->belongsTo(Person::class)->withTrashed();
    }

    public function organisation(): BelongsTo
    {
        return $this->belongsTo(Organisation::class)->withTrashed();
    }
}
