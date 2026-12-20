<div x-data="{
        fehler: null, laeuft: false,
        async anlegen() {
            this.fehler = null;
            if (! window.MunusPasskeys.unterstuetzt()) { this.fehler = 'Dieser Browser kann keine Passkeys verwenden.'; return; }
            this.laeuft = true;
            let c;
            try {
                c = await navigator.credentials.create({ publicKey: window.MunusPasskeys.anlegeoptionen($wire.passkeyOptionen) });
            } catch (e) { this.fehler = window.MunusPasskeys.meldung(e, JSON.parse($wire.passkeyOptionen).rp.id); this.laeuft = false; return; }
            const ergebnis = await $wire.passkeySpeichern(window.MunusPasskeys.antwort(c));
            this.laeuft = false;
            if (ergebnis && ergebnis.fehler) this.fehler = ergebnis.fehler;
        },
    }" style="display:flex;flex-direction:column;gap:.5rem;align-items:flex-start">
    <p style="font-size:.875rem">Jetzt das Gerät bestätigen lassen: Windows Hello (Gesicht, Fingerabdruck oder PIN), Fingerabdruck am Laptop oder ein Handy über den QR-Code.</p>
    <x-filament::button icon="heroicon-o-finger-print" x-on:click="anlegen()" x-bind:disabled="laeuft">Gerät jetzt verwenden</x-filament::button>
    <p x-show="fehler" x-text="fehler" style="color:var(--danger-600);font-size:.875rem" role="alert"></p>
</div>
