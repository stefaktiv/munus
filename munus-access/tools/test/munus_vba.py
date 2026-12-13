"""1:1-Nachbau der neuen VBA-Funktionen aus MunusZugang.bas, um sie gegen den echten Server zu testen.
Munus_Formular_Kodieren, Munus_Ohne_ZC, Munus_Url_Zerlegen, Munus_Senden, Munus_Holen."""
import hashlib, hmac, secrets, time, urllib.request, urllib.error

UNVERAENDERT = set(b"0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz-._~&=")
HEX = set(b"0123456789ABCDEFabcdef")
USER_AGENT = "Mozilla/5.0 (Windows NT 6.1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/59.0.3071.115 Safari/537.36"


def formular_kodieren(felder: str) -> str:
    b = felder.encode("utf-8")
    s = []
    i = 0
    while i < len(b):
        c = b[i]
        if c in UNVERAENDERT:
            s.append(chr(c))
        elif c == 0x25:  # %
            if i + 2 < len(b) and b[i + 1] in HEX and b[i + 2] in HEX:
                s.append("%")
            else:
                s.append("%25")
        else:
            s.append("%%%02X" % c)
        i += 1
    return "".join(s)


def ohne_zc(abfrage: str) -> str:
    teile = []
    for t in abfrage.split("&"):
        n = t.split("=", 1)[0].upper()
        if t == "" or n in ("ZC", "ZC2"):
            continue
        teile.append(t)
    return "&".join(teile)


def url_zerlegen(url: str):
    if "?" in url:
        adresse, abfrage = url.split("?", 1)
    else:
        adresse, abfrage = url, ""
    abfrage = ohne_zc(abfrage)
    datei = adresse[adresse.rfind("/") + 1:]
    return adresse, datei, abfrage


def http(methode, adresse, datei, abfrage, body: bytes, typ, inhalts_hash, schluessel):
    zeit = str(int(time.time()))
    nonce = secrets.token_hex(16)
    text = "\n".join([methode, datei, abfrage, zeit, nonce, inhalts_hash])
    sig = hmac.new(schluessel.encode(), text.encode("utf-8"), hashlib.sha256).hexdigest()
    url = adresse + ("?" + abfrage if abfrage else "")
    kopf = {"User-Agent": USER_AGENT, "X-Munus-Zeit": zeit, "X-Munus-Nonce": nonce, "X-Munus-Signatur": sig}
    if typ:
        kopf["Content-Type"] = typ
    req = urllib.request.Request(url, data=body if methode == "POST" else None, headers=kopf, method=methode)
    try:
        with urllib.request.urlopen(req) as r:
            return r.read().decode("utf-8")
    except urllib.error.HTTPError as e:      # wie VBA: Antwort auch bei 403 zurückgeben
        return e.read().decode("utf-8", "replace")


def senden(url, felder, s):
    adresse, datei, abfrage = url_zerlegen(url)
    body = formular_kodieren(felder).encode("ascii")
    return http("POST", adresse, datei, abfrage, body, "application/x-www-form-urlencoded",
                hashlib.sha256(body).hexdigest(), s)


def holen(url, zusatz, s):
    adresse, datei, abfrage = url_zerlegen(url)
    if zusatz:
        abfrage = abfrage + "&" + zusatz if abfrage else zusatz
    return http("GET", adresse, datei, abfrage, b"", None, hashlib.sha256(b"").hexdigest(), s)


if __name__ == "__main__":
    probe = "a=Jörg+Söhne&b=100%&c=x%20y&d=#1"
    print(probe, "->", formular_kodieren(probe))
    print("SHA-256:", hashlib.sha256(formular_kodieren(probe).encode()).hexdigest())
    print(url_zerlegen("https://example.org/munus/persgmdexport.php?ZC2="))
    print(url_zerlegen("https://example.org/munus/freizeiten_insert.php?"))
