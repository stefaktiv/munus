
<script>
    // Passkeys (WebAuthn): Umwandlung zwischen den JSON-Optionen von Munus und den Objekten des Browsers
    window.MunusPasskeys = window.MunusPasskeys || {
        unterstuetzt: () => !! (window.PublicKeyCredential && navigator.credentials),
        bytes: (text) => Uint8Array.from(atob(text.replace(/-/g, '+').replace(/_/g, '/') + '='.repeat((4 - text.length % 4) % 4)), (z) => z.charCodeAt(0)),
        text: (puffer) => btoa(String.fromCharCode(...new Uint8Array(puffer))).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, ''),
        anlegeoptionen(json) {
            const o = JSON.parse(json);
            o.challenge = this.bytes(o.challenge);
            o.user.id = this.bytes(o.user.id);
            o.excludeCredentials = (o.excludeCredentials || []).map((c) => ({ ...c, id: this.bytes(c.id) }));
            return o;
        },
        anmeldeoptionen(json) {
            const o = JSON.parse(json);
            o.challenge = this.bytes(o.challenge);
            o.allowCredentials = (o.allowCredentials || []).map((c) => ({ ...c, id: this.bytes(c.id) }));
            return o;
        },
        antwort(c) {
            const r = c.response;
            const antwort = { clientDataJSON: this.text(r.clientDataJSON) };
            if (r.attestationObject) {
                antwort.attestationObject = this.text(r.attestationObject);
                antwort.transports = r.getTransports ? r.getTransports() : [];
            } else {
                antwort.authenticatorData = this.text(r.authenticatorData);
                antwort.signature = this.text(r.signature);
                antwort.userHandle = r.userHandle ? this.text(r.userHandle) : null;
            }
            return JSON.stringify({ id: c.id, rawId: this.text(c.rawId), type: c.type, response: antwort });
        },
        meldung(fehler, rpId) {
            if (fehler && fehler.name === 'SecurityError') {
                return 'Der Browser lehnt den Passkey ab (' + (fehler.message || 'SecurityError') + '). Munus nennt die Domain „' + (rpId || '?')
                    + '“, aufgerufen ist „' + location.hostname + '“' + (location.protocol === 'https:' ? '' : ' ohne https') + '.';
            }
            if (fehler && fehler.name === 'NotAllowedError') return 'Abgebrochen oder abgelaufen. Bitte erneut versuchen.';
            if (fehler && fehler.name === 'InvalidStateError') return 'Dieses Gerät hat schon einen Passkey für Munus.';
            return 'Der Passkey ließ sich nicht verwenden' + (fehler && fehler.message ? ': ' + fehler.message : '.');
        },
    };
</script>

