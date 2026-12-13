<?php

namespace Database\Factories;

use App\Models\Benutzer;
use Illuminate\Database\Eloquent\Factories\Factory;

/**
 * @extends Factory<Benutzer>
 */
class BenutzerFactory extends Factory
{
    protected $model = Benutzer::class;

    public function definition(): array
    {
        return [
            'vorname' => fake()->firstName(),
            'nachname' => fake()->lastName(),
            'emailadresse' => fake()->unique()->userName().'@example.org',
            'emailadresse_bestaetigt_am' => now(),
            'kennwort' => 'munus',
            'aktiv' => true,
        ];
    }

    public function inaktiv(): static
    {
        return $this->state(fn () => ['aktiv' => false]);
    }
}
