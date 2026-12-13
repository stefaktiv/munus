<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/**
 * Anhang einer Serienmail (Base64), für alle Empfänger oder nur für einen. Der Inhalt wird nach einem Jahr gelöscht; Name und Größe
 * bleiben.
 *
 * @property int $id
 * @property int $mailversand_id
 * @property int|null $mailversand_empfaenger_id
 * @property string $name
 * @property string $mime
 * @property int $groesse
 * @property string|null $inhalt
 */
class MailversandAnhang extends Model
{
    public const CREATED_AT = 'angelegt_am';

    public const UPDATED_AT = 'geaendert_am';

    protected $table = 'mailversand_anhaenge';

    protected $fillable = ['mailversand_empfaenger_id', 'name', 'mime', 'groesse', 'inhalt'];

    protected $hidden = ['inhalt'];

    public function daten(): ?string
    {
        return $this->inhalt === null ? null : base64_decode($this->inhalt);
    }
}
