<div wire:ignore x-data="{
        optionen: null, fehler: null, laeuft: false, bedingt: null, unterstuetzt: window.MunusPasskeys.unterstuetzt(),
        async init() {
            if (! this.unterstuetzt) return;
            await this.laden();
            // Passkey schon beim Klick in das Feld „E-Mail-Adresse“ anbieten, wo der Browser das kann
            if (PublicKeyCredential.isConditionalMediationAvailable && await PublicKeyCredential.isConditionalMediationAvailable()) {
                this.bedingt = new AbortController();
                this.fragen('conditional', this.bedingt.signal);
            }
        },
        async laden() { this.optionen = await $wire.passkeyOptionen(); },
        anmelden() {
            if (this.bedingt) { this.bedingt.abort(); this.bedingt = null; }
            this.fragen('required', undefined);
        },
        async fragen(art, signal) {
            this.fehler = null;
            let c;
            try {
                if (art === 'required') this.laeuft = true;
                c = await navigator.credentials.get({ publicKey: window.MunusPasskeys.anmeldeoptionen(this.optionen), mediation: art, signal });
            } catch (e) {
                this.laeuft = false;
                if (e.name !== 'AbortError' && art === 'required') this.fehler = window.MunusPasskeys.meldung(e, JSON.parse(this.optionen).rpId);
                return;
            }
            this.laeuft = true;
            const ergebnis = await $wire.passkeyAnmelden(window.MunusPasskeys.antwort(c));
            if (ergebnis && ergebnis.fehler) { this.fehler = ergebnis.fehler; this.laeuft = false; await this.laden(); }
        },
    }" class="fi-passkey-anmeldung">
    <template x-if="unterstuetzt">
        <div style="display:flex;flex-direction:column;gap:.75rem">
            <div style="display:flex;align-items:center;gap:.75rem;color:var(--gray-500);font-size:.875rem">
                <span style="flex:1;border-top:1px solid var(--gray-200)"></span>oder<span style="flex:1;border-top:1px solid var(--gray-200)"></span>
            </div>
            <x-filament::button color="gray" icon="heroicon-o-finger-print" x-on:click="anmelden()" x-bind:disabled="laeuft || ! optionen" class="w-full">
                Mit Passkey anmelden
            </x-filament::button>
            <p x-show="fehler" x-text="fehler" style="color:var(--danger-600);font-size:.875rem" role="alert"></p>
            <p style="color:var(--gray-500);font-size:.75rem;text-align:center">Windows Hello, Fingerabdruck oder Handy – ohne Kennwort. Einrichten im Profil.</p>
        </div>
    </template>
</div>
