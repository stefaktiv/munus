"""Test-Client für die Access-Schnittstellen. Unabhängige Umsetzung von docs/zugang-hmac.md.

Aufruf als Modul:  aufruf(datei, felder=dict, query="", dateien={name: (dateiname, bytes)}, schluessel=1,
                          via="header", manipulation=None, zeit_versatz=0, nonce=None)
"""
import hashlib, hmac, time, secrets, urllib.request, urllib.parse, urllib.error

BASIS = "http://127.0.0.1:8088/"
SCHLUESSEL = {1: "0123456789abcdef" * 4, 2: "fedcba9876543210" * 4}


def _multipart(felder, dateien):
    grenze = "----munus" + secrets.token_hex(8)
    teile = []
    for n, w in felder.items():
        teile.append(f'--{grenze}\r\nContent-Disposition: form-data; name="{n}"\r\n\r\n'.encode() + str(w).encode("utf-8") + b"\r\n")
    for n, (dn, inhalt) in dateien.items():
        teile.append(f'--{grenze}\r\nContent-Disposition: form-data; name="{n}"; filename="{dn}"\r\n'
                     f'Content-Type: application/octet-stream\r\n\r\n'.encode() + inhalt + b"\r\n")
    teile.append(f"--{grenze}--\r\n".encode())
    return b"".join(teile), "multipart/form-data; boundary=" + grenze


def aufruf(datei, felder=None, query="", dateien=None, schluessel=1, via="header", manipulation=None,
           zeit_versatz=0, nonce=None, ohne_signatur=False):
    felder = felder or {}
    if dateien:
        body, typ = _multipart(felder, dateien)
        kontroll = "".join(f"{n}={w}\n" for n, w in felder.items())
        kontroll += "".join(f"datei:{n}={hashlib.sha256(inh).hexdigest()}\n" for n, (dn, inh) in dateien.items())
        inhalts_hash = hashlib.sha256(kontroll.encode("utf-8")).hexdigest()
        methode = "POST"
    elif felder:
        body = urllib.parse.urlencode(felder).encode()
        typ = "application/x-www-form-urlencoded"
        inhalts_hash = hashlib.sha256(body).hexdigest()
        methode = "POST"
    else:
        body, typ, methode = None, None, "GET"
        inhalts_hash = hashlib.sha256(b"").hexdigest()
    zeit = str(int(time.time()) + zeit_versatz)
    nonce = nonce or secrets.token_hex(16)
    text = "\n".join([methode, datei, query, zeit, nonce, inhalts_hash])
    sig = hmac.new(SCHLUESSEL[schluessel].encode(), text.encode("utf-8"), hashlib.sha256).hexdigest()
    if manipulation == "body" and body:
        body = body.replace(b"1001", b"1002", 1)
    if manipulation == "query":
        query = query + "&x=1"
    url = BASIS + datei
    kopf = {}
    if not ohne_signatur:
        if via == "header":
            kopf = {"X-Munus-Zeit": zeit, "X-Munus-Nonce": nonce, "X-Munus-Signatur": sig}
        else:
            query = (query + "&" if query else "") + f"munus_zeit={zeit}&munus_nonce={nonce}&munus_signatur={sig}"
    if query:
        url += "?" + query
    if typ:
        kopf["Content-Type"] = typ
    req = urllib.request.Request(url, data=body, headers=kopf, method=methode)
    try:
        with urllib.request.urlopen(req) as r:
            return r.status, r.read().decode("utf-8")
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode("utf-8", "replace")
