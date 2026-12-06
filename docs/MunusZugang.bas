Attribute VB_Name = "MunusZugang"
'***************************************************************************
' Signierte Aufrufe der Onlinekomponente (HMAC-SHA256)
'
' Fuer die Munus-Datenbank (Schluessel aus den Datenbankeinstellungen):
'   Munus_Senden       - POST mit Formulardaten (*_insert, *_update usw.)
'   Munus_Holen        - GET-Aufruf (z.B. persgmdexport.php)
'   Munus_Datei_Senden - Datei-Upload (dokumentenspeicher_insert.php)
'   Munus_Schluessel_vorhanden - ist der Schluessel hinterlegt?
'
' Allgemein (Schluessel wird uebergeben):
'   Munus_Abruf  - GET-Aufruf
'   Munus_Post   - POST mit Formulardaten
'   Munus_Upload - Datei-Upload
'
' Ersetzt das fruehere Zugangscode-Verfahren (Parameter ZC=...).
' Beschreibung des Verfahrens: docs/zugang-hmac.md
'
' Voraussetzungen: Access 2010 oder neuer (VBA7), Windows Vista oder neuer.
' Die Kryptografie kommt aus Windows (bcrypt.dll), es wird kein .NET benoetigt.
'
' HINWEIS: Dieses Modul ist nach der Spezifikation geschrieben, konnte aber
' nicht in Access getestet werden. Vor dem Einsatz Munus_Selbsttest ausfuehren.
'***************************************************************************
Option Compare Database
Option Explicit

Private Const BCRYPT_ALG_HANDLE_HMAC_FLAG As Long = &H8
'SHA-256 eines leeren Textes (Body bei GET-Aufrufen)
Private Const LEERER_BODY_HASH As String = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
'Kennung wie bei den bisherigen Aufrufen der Datenbank (manche Webhoster sperren unbekannte Programme)
Private Const MUNUS_USER_AGENT As String = "Mozilla/5.0 (Windows NT 6.1) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/59.0.3071.115 Safari/537.36"
'Mindestlaenge eines Schluessels (wie in der Onlinekomponente)
Private Const MUNUS_SCHLUESSEL_MIN As Long = 32

Private Type SYSTEMTIME
    wYear As Integer
    wMonth As Integer
    wDayOfWeek As Integer
    wDay As Integer
    wHour As Integer
    wMinute As Integer
    wSecond As Integer
    wMilliseconds As Integer
End Type

Private Type GUID_T
    Data1 As Long
    Data2 As Integer
    Data3 As Integer
    Data4(0 To 7) As Byte
End Type

Private Declare PtrSafe Sub GetSystemTime Lib "kernel32" (lpSystemTime As SYSTEMTIME)
Private Declare PtrSafe Function CoCreateGuid Lib "ole32" (pGuid As GUID_T) As Long
Private Declare PtrSafe Function BCryptOpenAlgorithmProvider Lib "bcrypt.dll" (ByRef phAlgorithm As LongPtr, ByVal pszAlgId As LongPtr, ByVal pszImplementation As LongPtr, ByVal dwFlags As Long) As Long
Private Declare PtrSafe Function BCryptCloseAlgorithmProvider Lib "bcrypt.dll" (ByVal hAlgorithm As LongPtr, ByVal dwFlags As Long) As Long
Private Declare PtrSafe Function BCryptCreateHash Lib "bcrypt.dll" (ByVal hAlgorithm As LongPtr, ByRef phHash As LongPtr, ByVal pbHashObject As LongPtr, ByVal cbHashObject As Long, ByVal pbSecret As LongPtr, ByVal cbSecret As Long, ByVal dwFlags As Long) As Long
Private Declare PtrSafe Function BCryptHashData Lib "bcrypt.dll" (ByVal hHash As LongPtr, ByVal pbInput As LongPtr, ByVal cbInput As Long, ByVal dwFlags As Long) As Long
Private Declare PtrSafe Function BCryptFinishHash Lib "bcrypt.dll" (ByVal hHash As LongPtr, ByVal pbOutput As LongPtr, ByVal cbOutput As Long, ByVal dwFlags As Long) As Long
Private Declare PtrSafe Function BCryptDestroyHash Lib "bcrypt.dll" (ByVal hHash As LongPtr) As Long


'---------------------------------------------------------------------------
' Signierten GET-Aufruf ausfuehren und die Antwort zurueckgeben.
'   basisUrl:   z.B. "https://www.example.org/anmeldung" (ohne / am Ende)
'   datei:      z.B. "xmlexport.php"
'   abfrage:    URL-Parameter ohne "?", bereits URL-kodiert, z.B. "ID=42"
'   schluessel: $VER_HMAC_Schluessel aus verbandinfo.php
'---------------------------------------------------------------------------
Public Function Munus_Abruf(ByVal basisUrl As String, ByVal datei As String, ByVal abfrage As String, ByVal schluessel As String) As String
On Error GoTo sprFehler

    Dim zeit As String, nonce As String, signatur As String, url As String
    Dim http As Object

    zeit = Munus_Unixzeit()
    nonce = Munus_Nonce()
    signatur = Munus_Signatur("GET", datei, abfrage, zeit, nonce, schluessel)

    url = basisUrl & "/" & datei
    If abfrage <> "" Then url = url & "?" & abfrage

    Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    http.Open "GET", url, False
    http.setRequestHeader "X-Munus-Zeit", zeit
    http.setRequestHeader "X-Munus-Nonce", nonce
    http.setRequestHeader "X-Munus-Signatur", signatur
    http.send

    Munus_Abruf = Munus_Antwort(http, datei)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Abruf")

End Function


'---------------------------------------------------------------------------
' Signierte URL erzeugen (Signatur als URL-Parameter), z.B. fuer Aufrufe,
' bei denen keine HTTP-Header gesetzt werden koennen. Die URL ist nur
' 5 Minuten und nur ein einziges Mal gueltig.
'---------------------------------------------------------------------------
Public Function Munus_SignierteUrl(ByVal basisUrl As String, ByVal datei As String, ByVal abfrage As String, ByVal schluessel As String) As String
On Error GoTo sprFehler

    Dim zeit As String, nonce As String, signatur As String, url As String

    zeit = Munus_Unixzeit()
    nonce = Munus_Nonce()
    signatur = Munus_Signatur("GET", datei, abfrage, zeit, nonce, schluessel)

    url = basisUrl & "/" & datei & "?"
    If abfrage <> "" Then url = url & abfrage & "&"
    Munus_SignierteUrl = url & "munus_zeit=" & zeit & "&munus_nonce=" & nonce & "&munus_signatur=" & signatur

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_SignierteUrl")

End Function


'---------------------------------------------------------------------------
' Signatur nach docs/zugang-hmac.md berechnen
'---------------------------------------------------------------------------
'  inhaltsHash: SHA-256 der gesendeten Daten (Hex). Leer lassen bei GET.
Public Function Munus_Signatur(ByVal methode As String, ByVal datei As String, ByVal abfrage As String, ByVal zeit As String, ByVal nonce As String, ByVal schluessel As String, Optional ByVal inhaltsHash As String = "") As String
On Error GoTo sprFehler

    Dim text As String
    If inhaltsHash = "" Then inhaltsHash = LEERER_BODY_HASH
    text = UCase$(methode) & vbLf & datei & vbLf & abfrage & vbLf & zeit & vbLf & nonce & vbLf & inhaltsHash
    Munus_Signatur = HmacSha256Hex(text, schluessel)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Signatur")

End Function


'---------------------------------------------------------------------------
' Signierter POST-Aufruf mit Formulardaten (application/x-www-form-urlencoded)
'   felder: bereits kodierte Formulardaten, z.B.
'           "FZ_ID=" & Munus_UrlWert(id) & "&FZ_Titel=" & Munus_UrlWert(titel)
' Die Signatur deckt alle gesendeten Daten ab (SHA-256 des Bodys).
'---------------------------------------------------------------------------
Public Function Munus_Post(ByVal basisUrl As String, ByVal datei As String, ByVal felder As String, ByVal schluessel As String, Optional ByVal abfrage As String = "") As String
On Error GoTo sprFehler

    Dim zeit As String, nonce As String, signatur As String, url As String
    Dim http As Object

    zeit = Munus_Unixzeit()
    nonce = Munus_Nonce()
    signatur = Munus_Signatur("POST", datei, abfrage, zeit, nonce, schluessel, Sha256Hex(Utf8Bytes(felder)))

    url = basisUrl & "/" & datei
    If abfrage <> "" Then url = url & "?" & abfrage

    Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    http.Open "POST", url, False
    http.setRequestHeader "Content-Type", "application/x-www-form-urlencoded"
    http.setRequestHeader "X-Munus-Zeit", zeit
    http.setRequestHeader "X-Munus-Nonce", nonce
    http.setRequestHeader "X-Munus-Signatur", signatur
    If felder = "" Then http.send Else http.send Utf8Bytes(felder)

    Munus_Post = Munus_Antwort(http, datei)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Post")

End Function


'---------------------------------------------------------------------------
' Signierter Datei-Upload (multipart/form-data), z.B. dokumentenspeicher_insert.php
'   felder:     Feldnamen und Werte abwechselnd, unkodiert, z.B.
'               Array("DS_ID", 11, "DS_Dateiendung", "pdf")
'               Feldnamen nur aus A-Z, a-z, 0-9 und _ (PHP aendert sonst den Namen).
'   dateiFeld:  Name des Dateifeldes, z.B. "uploadfile"
'   dateiPfad:  vollstaendiger Pfad der hochzuladenden Datei
' Signiert wird ein Kontrolltext: je Feld "name=wert" & vbLf in Sende-
' Reihenfolge, danach "datei:" & dateiFeld & "=" & SHA-256 der Datei & vbLf.
'---------------------------------------------------------------------------
Public Function Munus_Upload(ByVal basisUrl As String, ByVal datei As String, felder As Variant, ByVal dateiFeld As String, ByVal dateiPfad As String, ByVal schluessel As String) As String
On Error GoTo sprFehler

    Dim zeit As String, nonce As String, signatur As String, grenze As String
    Dim kontroll As String, body As Variant, http As Object

    grenze = "----munus" & Munus_Nonce()
    body = Munus_Multipart(felder, dateiFeld, dateiPfad, grenze, kontroll)

    zeit = Munus_Unixzeit()
    nonce = Munus_Nonce()
    signatur = Munus_Signatur("POST", datei, "", zeit, nonce, schluessel, Sha256Hex(Utf8Bytes(kontroll)))

    Set http = CreateObject("MSXML2.ServerXMLHTTP.6.0")
    http.Open "POST", basisUrl & "/" & datei, False
    http.setRequestHeader "Content-Type", "multipart/form-data; boundary=" & grenze
    http.setRequestHeader "X-Munus-Zeit", zeit
    http.setRequestHeader "X-Munus-Nonce", nonce
    http.setRequestHeader "X-Munus-Signatur", signatur
    http.send body

    Munus_Upload = Munus_Antwort(http, datei)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Upload")

End Function


'Body fuer einen Datei-Upload (multipart/form-data) zusammenstellen.
'kontroll erhaelt den Kontrolltext, ueber den signiert wird (docs/zugang-hmac.md).
Private Function Munus_Multipart(felder As Variant, ByVal dateiFeld As String, ByVal dateiPfad As String, _
                                 ByVal grenze As String, ByRef kontroll As String) As Variant
On Error GoTo sprFehler

    Dim i As Long, inhalt As Variant, dateiname As String, body As Object

    inhalt = DateiLesen(dateiPfad)
    dateiname = Mid$(dateiPfad, InStrRev(dateiPfad, "\") + 1)
    kontroll = ""

    Set body = CreateObject("ADODB.Stream")
    body.Type = 1
    body.Open
    For i = LBound(felder) To UBound(felder) Step 2
        kontroll = kontroll & CStr(felder(i)) & "=" & Nz(felder(i + 1), "") & vbLf
        StreamText body, "--" & grenze & vbCrLf & "Content-Disposition: form-data; name=""" & CStr(felder(i)) & """" & vbCrLf & vbCrLf _
                         & Nz(felder(i + 1), "") & vbCrLf
    Next i
    kontroll = kontroll & "datei:" & dateiFeld & "=" & Sha256Hex(inhalt) & vbLf
    StreamText body, "--" & grenze & vbCrLf & "Content-Disposition: form-data; name=""" & dateiFeld & """; filename=""" & dateiname & """" & vbCrLf _
                     & "Content-Type: application/octet-stream" & vbCrLf & vbCrLf
    body.Write inhalt
    StreamText body, vbCrLf & "--" & grenze & "--" & vbCrLf

    body.Position = 0
    Munus_Multipart = body.Read
    body.Close

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Multipart")

End Function


'===========================================================================
' Aufrufe aus der Munus-Datenbank
'
' Der Schluessel steht in den Datenbankeinstellungen (SQL Server, Spalte
' DE_HMAC_Schluessel) und wird beim Start als TempVar DE_HMAC_Schluessel geladen.
' Eingetragen wird er im Datenbankmenue, Reiter Verband, Feld HMAC-Schluessel
' (Wert von $VER_HMAC_Schluessel aus config/verbandinfo.php). Er gilt fuer alle
' Schnittstellen.
'
' Die Antwort des Servers wird immer zurueckgegeben, auch wenn er den Zugang
' ablehnt (dann <Rueckmeldung>-1</Rueckmeldung>). So bleibt die bisherige
' Auswertung in den Modulen unveraendert. Ohne Schluessel: Meldung und "".
'===========================================================================

'---------------------------------------------------------------------------
' Signierter POST mit Formulardaten.
'   url:    vollstaendige Adresse wie bisher, z.B.
'           TempVars("DE_Online_URL").Value & "freizeiten_insert.php?"
'   felder: "name=wert&name=wert..." wie bisher. Die Werte werden hier korrekt
'           kodiert (UTF-8; Umlaute, +, %, # ...). Bereits kodierte %XX bleiben.
'           Ein "&" innerhalb eines Wertes trennt allerdings weiterhin Felder.
'---------------------------------------------------------------------------
Public Function Munus_Senden(ByVal url As String, ByVal felder As String) As String
On Error GoTo sprFehler

    Dim adresse As String, datei As String, abfrage As String, body As String

    Munus_Url_Zerlegen url, adresse, datei, abfrage
    body = Munus_Formular_Kodieren(felder)
    Munus_Senden = Munus_Http("POST", adresse, datei, abfrage, Utf8Bytes(body), _
                              "application/x-www-form-urlencoded", Sha256Hex(Utf8Bytes(body)))

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Senden")

End Function


'---------------------------------------------------------------------------
' Signierter GET-Aufruf, z.B. Munus_Holen(url, "ID=" & id)
'   abfrage: weitere URL-Parameter, bereits kodiert (Munus_UrlWert)
' Alte Parameter ZC= bzw. ZC2= in der URL (aus den Datenbankeinstellungen)
' werden ignoriert.
'---------------------------------------------------------------------------
Public Function Munus_Holen(ByVal url As String, Optional ByVal abfrage As String = "") As String
On Error GoTo sprFehler

    Dim adresse As String, datei As String, urlAbfrage As String

    Munus_Url_Zerlegen url, adresse, datei, urlAbfrage
    If urlAbfrage <> "" And abfrage <> "" Then
        abfrage = urlAbfrage & "&" & abfrage
    ElseIf abfrage = "" Then
        abfrage = urlAbfrage
    End If
    Munus_Holen = Munus_Http("GET", adresse, datei, abfrage, Empty, "", LEERER_BODY_HASH)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Holen")

End Function


'---------------------------------------------------------------------------
' Signierter Datei-Upload, z.B.
'   Munus_Datei_Senden(TempVars("DE_Online_URL").Value & "dokumentenspeicher_insert.php", _
'                      Array("DS_ID", 11, "DS_Dateiendung", "pdf"), "uploadfile", "C:\...\Flyer.pdf")
'   felder: Feldnamen und Werte abwechselnd, unkodiert; jeder Name nur einmal
'---------------------------------------------------------------------------
Public Function Munus_Datei_Senden(ByVal url As String, felder As Variant, ByVal dateiFeld As String, ByVal dateiPfad As String) As String
On Error GoTo sprFehler

    Dim adresse As String, datei As String, abfrage As String
    Dim grenze As String, kontroll As String, body As Variant

    Munus_Url_Zerlegen url, adresse, datei, abfrage
    grenze = "----munus" & Munus_Nonce()
    body = Munus_Multipart(felder, dateiFeld, dateiPfad, grenze, kontroll)
    Munus_Datei_Senden = Munus_Http("POST", adresse, datei, abfrage, body, _
                                    "multipart/form-data; boundary=" & grenze, Sha256Hex(Utf8Bytes(kontroll)))

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Datei_Senden")

End Function


'---------------------------------------------------------------------------
' Ist der Schluessel fuer die Onlineschnittstelle hinterlegt?
'---------------------------------------------------------------------------
Public Function Munus_Schluessel_vorhanden() As Boolean
    Munus_Schluessel_vorhanden = (Len(TempWert("DE_HMAC_Schluessel")) >= MUNUS_SCHLUESSEL_MIN)
End Function


'---------------------------------------------------------------------------
' Formulardaten "name=wert&..." fuer den Versand kodieren (UTF-8, RFC 3986).
' Unveraendert bleiben A-Z a-z 0-9 - . _ ~, die Trenner & und = sowie bereits
' kodierte Folgen %XX. Alles andere wird als %XX geschrieben.
'---------------------------------------------------------------------------
Public Function Munus_Formular_Kodieren(ByVal felder As String) As String
On Error GoTo sprFehler

    Dim b As Variant, i As Long, n As Long, c As Integer, s As String

    b = Utf8Bytes(felder)
    n = ByteLaenge(b)
    For i = 0 To n - 1
        c = b(i)
        Select Case c
            Case 48 To 57, 65 To 90, 97 To 122, 45, 46, 95, 126, 38, 61   '0-9 A-Z a-z - . _ ~ & =
                s = s & Chr$(c)
            Case 37                                                       '%
                If i + 2 <= n - 1 Then
                    If IstHex(b(i + 1)) And IstHex(b(i + 2)) Then s = s & "%" Else s = s & "%25"
                Else
                    s = s & "%25"
                End If
            Case Else
                s = s & "%" & Right$("0" & Hex$(c), 2)
        End Select
    Next i
    Munus_Formular_Kodieren = s

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Formular_Kodieren")

End Function


'Signierte Anfrage per WinHttp senden und die Antwort zurueckgeben
Private Function Munus_Http(ByVal methode As String, ByVal adresse As String, ByVal datei As String, _
                            ByVal abfrage As String, ByVal body As Variant, ByVal typ As String, _
                            ByVal inhaltsHash As String) As String
    Dim schluessel As String, zeit As String, nonce As String, http As Object

    schluessel = TempWert("DE_HMAC_Schluessel")
    If Len(schluessel) < MUNUS_SCHLUESSEL_MIN Then
        Meldung "Fuer die Onlineschnittstelle (" & datei & ") ist kein HMAC-Schluessel hinterlegt." & vbCrLf & _
               "Bitte im Datenbankmenue, Reiter Verband, das Feld HMAC-Schluessel ausfuellen.", vbExclamation, "Munus"
        Exit Function
    End If

    zeit = Munus_Unixzeit()
    nonce = Munus_Nonce()

    Set http = CreateObject("WinHttp.WinHttpRequest.5.1")
    On Error GoTo Verbindungsfehler
    If abfrage <> "" Then
        http.Open methode, adresse & "?" & abfrage, False
    Else
        http.Open methode, adresse, False
    End If
    http.setRequestHeader "User-Agent", MUNUS_USER_AGENT
    If typ <> "" Then http.setRequestHeader "Content-Type", typ
    http.setRequestHeader "X-Munus-Zeit", zeit
    http.setRequestHeader "X-Munus-Nonce", nonce
    http.setRequestHeader "X-Munus-Signatur", Munus_Signatur(methode, datei, abfrage, zeit, nonce, schluessel, inhaltsHash)
    If ByteLaenge(body) > 0 Then
        http.send body
    Else
        http.send
    End If
    On Error GoTo Verbindungsfehler   'zurueck zur Fehlerbehandlung (statt GoTo 0)

    Munus_Http = http.responseText
    Exit Function

Verbindungsfehler:
'Bewusst ohne Fehlermeldung: eigene verstaendliche Meldung (Munus_Fehlertext)
    'Netzwerkfehler verstaendlich melden; Rueckgabe "" (Onlineschnittstelle liefert dann -99)
    Meldung "Die Onlinekomponente ist nicht erreichbar:" & vbCrLf & adresse & vbCrLf & vbCrLf & _
           Munus_Fehlertext(Err.Number, Err.Description), vbExclamation, "Munus"
    Munus_Http = ""
End Function


'Klartext zu WinHTTP-Fehlern (Fehlernummer 12xxx bzw. &H80072xxx)
Private Function Munus_Fehlertext(ByVal nummer As Long, ByVal beschreibung As String) As String
On Error GoTo sprFehler

    Select Case nummer And &HFFFF&
        Case 12007
            Munus_Fehlertext = "Die Adresse wurde nicht gefunden. Bitte die Online-URL im Datenbankmenue (Reiter Verband) pruefen." & vbCrLf & _
                               "Nach einer Aenderung die Einstellungen mit 'Uebernehmen' speichern oder Access neu starten."
        Case 12029, 12030
            Munus_Fehlertext = "Der Server hat die Verbindung abgelehnt oder ist nicht erreichbar. Internetverbindung und Online-URL pruefen."
        Case 12002
            Munus_Fehlertext = "Zeitueberschreitung: Der Server hat nicht rechtzeitig geantwortet."
        Case 12044, 12157, 12175, 12038, 12037, 12045
            Munus_Fehlertext = "Problem mit der HTTPS-Verbindung (Zertifikat oder Verschluesselung). Zertifikat des Webspace und Datum/Uhrzeit des Rechners pruefen."
        Case 12005, 12006
            Munus_Fehlertext = "Die Online-URL ist ungueltig. Sie muss mit https:// beginnen, z.B. https://www.example.org/munus/"
        Case Else
            Munus_Fehlertext = beschreibung & " (Fehler " & (nummer And &HFFFF&) & ")"
    End Select

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Fehlertext")

End Function


'Adresse ohne Abfrage, Dateiname und Abfrage (ohne alte ZC-Parameter) ermitteln
Private Sub Munus_Url_Zerlegen(ByVal url As String, ByRef adresse As String, ByRef datei As String, ByRef abfrage As String)
On Error GoTo sprFehler

    Dim pos As Long
    pos = InStr(url, "?")
    If pos > 0 Then
        adresse = Left$(url, pos - 1)
        abfrage = Munus_Ohne_ZC(Mid$(url, pos + 1))
    Else
        adresse = url
        abfrage = ""
    End If
    datei = Mid$(adresse, InStrRev(adresse, "/") + 1)

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Url_Zerlegen")

End Sub


'Parameter ZC= und ZC2= sowie leere Teile aus einer Abfrage entfernen
Private Function Munus_Ohne_ZC(ByVal abfrage As String) As String
On Error GoTo sprFehler

    Dim teile As Variant, i As Long, feldname As String, s As String
    teile = Split(abfrage, "&")
    For i = LBound(teile) To UBound(teile)
        feldname = UCase$(Split(teile(i) & "=", "=")(0))
        If teile(i) <> "" And feldname <> "ZC" And feldname <> "ZC2" Then
            If s <> "" Then s = s & "&"
            s = s & teile(i)
        End If
    Next i
    Munus_Ohne_ZC = s

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Ohne_ZC")

End Function


'Wert einer TempVar als Text ("" wenn nicht vorhanden)
Private Function TempWert(ByVal tempName As String) As String
'Bewusst ohne Fehlermeldung: fehlende TempVar ergibt leeren Wert
    On Error Resume Next
    TempWert = Nz(TempVars(tempName).Value, "")
End Function


Private Function IstHex(ByVal c As Integer) As Boolean
    IstHex = (c >= 48 And c <= 57) Or (c >= 65 And c <= 70) Or (c >= 97 And c <= 102)
End Function


'Antwort pruefen und als Text zurueckgeben
Private Function Munus_Antwort(http As Object, ByVal datei As String) As String
On Error GoTo sprFehler

    If http.Status = 403 Then
        Err.Raise vbObjectError + 403, datei, "Zugriff verweigert - Schluessel, Uhrzeit (UTC) und HTTPS pruefen. Details im Fehlerlog des Webservers."
    ElseIf http.Status <> 200 Then
        Err.Raise vbObjectError + http.Status, datei, "Fehler " & http.Status & " beim Aufruf von " & datei
    End If
    Munus_Antwort = http.responseText

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Antwort")

End Function


'Text als UTF-8 an einen Binaer-Stream anhaengen
Private Sub StreamText(body As Object, ByVal text As String)
    If text <> "" Then body.Write Utf8Bytes(text)
End Sub


'Text als UTF-8-Bytes (ohne BOM)
Private Function Utf8Bytes(ByVal text As String) As Variant
On Error GoTo sprFehler

    Dim stream As Object
    If text = "" Then
        Utf8Bytes = Empty
        Exit Function
    End If
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2
    stream.Charset = "utf-8"
    stream.Open
    stream.WriteText text
    stream.Position = 0
    stream.Type = 1
    stream.Position = 3             'UTF-8-BOM ueberspringen
    Utf8Bytes = stream.Read
    stream.Close

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Utf8Bytes")

End Function


'Datei binaer einlesen
Private Function DateiLesen(ByVal pfad As String) As Variant
On Error GoTo sprFehler

    Dim stream As Object
    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 1
    stream.Open
    stream.LoadFromFile pfad
    DateiLesen = stream.Read
    stream.Close

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "DateiLesen")

End Function


'Aktuelle Unix-Zeit (Sekunden seit 1.1.1970, UTC)
Public Function Munus_Unixzeit() As String
On Error GoTo sprFehler

    Dim st As SYSTEMTIME, jetzt As Date
    GetSystemTime st
    jetzt = DateSerial(st.wYear, st.wMonth, st.wDay) + TimeSerial(st.wHour, st.wMinute, st.wSecond)
    Munus_Unixzeit = Format$(Round((jetzt - DateSerial(1970, 1, 1)) * 86400#, 0), "0")

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Unixzeit")

End Function


'Wert fuer die URL kodieren (UTF-8, RFC 3986), z.B. "ID=" & Munus_UrlWert(id) & "&b=" & Munus_UrlWert(nachname)
'Die Onlinekomponente arbeitet mit UTF-8. Latin-1-kodierte Werte werden uebergangsweise
'noch erkannt und umgewandelt, sollten aber durch diese Funktion ersetzt werden.
Public Function Munus_UrlWert(ByVal wert As Variant) As String
On Error GoTo sprFehler

    Dim stream As Object, bytes() As Byte, i As Long, b As Integer, s As String
    If IsNull(wert) Then Exit Function
    If CStr(wert) = "" Then Exit Function

    Set stream = CreateObject("ADODB.Stream")
    stream.Type = 2                 'Text
    stream.Charset = "utf-8"
    stream.Open
    stream.WriteText CStr(wert)
    stream.Position = 0
    stream.Type = 1                 'Binaer
    stream.Position = 3             'UTF-8-BOM ueberspringen
    bytes = stream.Read
    stream.Close

    For i = LBound(bytes) To UBound(bytes)
        b = bytes(i)
        Select Case b
            Case 48 To 57, 65 To 90, 97 To 122, 45, 46, 95, 126   '0-9 A-Z a-z - . _ ~
                s = s & Chr$(b)
            Case Else
                s = s & "%" & Right$("0" & Hex$(b), 2)
        End Select
    Next i
    Munus_UrlWert = s

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_UrlWert")

End Function


'Zufaelliger Einmalwert (32 Hex-Zeichen)
Public Function Munus_Nonce() As String
On Error GoTo sprFehler

    Dim g As GUID_T, i As Integer, s As String
    If CoCreateGuid(g) <> 0 Then Err.Raise vbObjectError + 1, "Munus_Nonce", "GUID konnte nicht erzeugt werden"
    s = Right$("00000000" & Hex$(g.Data1), 8) & Right$("0000" & Hex$(g.Data2), 4) & Right$("0000" & Hex$(g.Data3), 4)
    For i = 0 To 7
        s = s & Right$("00" & Hex$(g.Data4(i)), 2)
    Next i
    Munus_Nonce = LCase$(s)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "Munus_Nonce")

End Function


'HMAC-SHA256 ueber einen Text (als UTF-8) als Hex-Zeichenkette (Kleinbuchstaben)
Private Function HmacSha256Hex(ByVal text As String, ByVal schluessel As String) As String
    HmacSha256Hex = HashHex(Utf8Bytes(text), Utf8Bytes(schluessel))
End Function

'SHA-256 ueber Bytes als Hex-Zeichenkette (Kleinbuchstaben)
Private Function Sha256Hex(ByVal daten As Variant) As String
    Sha256Hex = HashHex(daten, Empty)
End Function

'SHA-256 (schluessel = Empty) bzw. HMAC-SHA256 (schluessel = Bytes) mit bcrypt.dll
'daten und schluessel: Byte-Arrays in einem Variant (leere Arrays sind erlaubt)
Private Function HashHex(ByVal daten As Variant, ByVal schluessel As Variant) As String
On Error GoTo sprFehler

    Dim hAlg As LongPtr, hHash As LongPtr, status As Long, flags As Long
    Dim d() As Byte, k() As Byte, dLaenge As Long, kLaenge As Long
    Dim ergebnis(0 To 31) As Byte, i As Integer, s As String

    dLaenge = ByteLaenge(daten)
    kLaenge = ByteLaenge(schluessel)
    If dLaenge > 0 Then d = daten
    If kLaenge > 0 Then k = schluessel: flags = BCRYPT_ALG_HANDLE_HMAC_FLAG

    status = BCryptOpenAlgorithmProvider(hAlg, StrPtr("SHA256"), 0, flags)
    If status <> 0 Then Err.Raise vbObjectError + 2, "HashHex", "BCryptOpenAlgorithmProvider: " & Hex$(status)

    If kLaenge > 0 Then
        status = BCryptCreateHash(hAlg, hHash, 0, 0, VarPtr(k(0)), kLaenge, 0)
    Else
        status = BCryptCreateHash(hAlg, hHash, 0, 0, 0, 0, 0)
    End If
    If status = 0 And dLaenge > 0 Then status = BCryptHashData(hHash, VarPtr(d(0)), dLaenge, 0)
    If status = 0 Then status = BCryptFinishHash(hHash, VarPtr(ergebnis(0)), 32, 0)

    If hHash <> 0 Then BCryptDestroyHash hHash
    BCryptCloseAlgorithmProvider hAlg, 0
    If status <> 0 Then Err.Raise vbObjectError + 3, "HashHex", "Hash-Berechnung fehlgeschlagen: " & Hex$(status)

    For i = 0 To 31
        s = s & Right$("00" & Hex$(ergebnis(i)), 2)
    Next i
    HashHex = LCase$(s)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("MunusZugang", "HashHex")

End Function

'Anzahl Bytes in einem Variant mit Byte-Array (0 bei Empty oder leerem Array)
Private Function ByteLaenge(ByVal wert As Variant) As Long
    If Not IsArray(wert) Then Exit Function
'Bewusst ohne Fehlermeldung: Pruefung der Textlaenge
    On Error Resume Next
    ByteLaenge = UBound(wert) - LBound(wert) + 1
    If Err.Number <> 0 Then ByteLaenge = 0
    On Error GoTo 0
End Function


'---------------------------------------------------------------------------
' Selbsttest mit dem Testvektor aus docs/zugang-hmac.md
' Im Direktfenster ausfuehren:  ? Munus_Selbsttest()
'---------------------------------------------------------------------------
Public Function Munus_Selbsttest() As Boolean
On Error GoTo sprFehler

    Const S As String = "0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef"
    Const N As String = "0123456789abcdef0123456789abcdef"
    Dim ok As Boolean, ist As String

    ok = True
    ' 1. GET ohne Daten
    ist = Munus_Signatur("GET", "importiert.php", "ID=42", "1700000000", N, S)
    ok = ok And Pruefe("GET", ist, "93159ec77a184ed7ea40c441328b2f72fd64b1e549db0c92daff82d5158ad1b6")

    ' 2. POST mit Formulardaten
    ist = Sha256Hex(Utf8Bytes("FZ_ID=1001&FZ_Titel=Sommerfreizeit%20am%20See"))
    ok = ok And Pruefe("POST-Body", ist, "f389608553c5759e5bddf03de0c90b4473ae94c3f4ef5753ebf0470d67015c0a")
    ist = Munus_Signatur("POST", "freizeiten_insert.php", "", "1700000000", N, S, ist)
    ok = ok And Pruefe("POST", ist, "8bbec7b2e4a3c9670b662d088cd219c81da6daf4c36049db1741e867b3da2c1b")

    ' 3. Upload: Kontrolltext aus Feldern und Datei-Hash
    ist = Sha256Hex(Utf8Bytes("%PDF-1.4 Test"))
    ok = ok And Pruefe("Datei", ist, "1d937a3cfe2bf4242a153c8c10e382b519200e5c24b568c405ebc7c81c8cc3b6")
    ist = Sha256Hex(Utf8Bytes("DS_ID=11" & vbLf & "DS_Dateiendung=pdf" & vbLf & "datei:uploadfile=" & ist & vbLf))
    ok = ok And Pruefe("Kontrolltext", ist, "004f8fbf59dcd8d54aadbb9379660c6d0a034f7dfc1536f877cf7159ab1252df")
    ist = Munus_Signatur("POST", "dokumentenspeicher_insert.php", "", "1700000000", N, S, ist)
    ok = ok And Pruefe("Upload", ist, "e7bd71905ec82f2606430a167efaa8dc52fca1e3def892a33b196212e98e1d5b")

    ' 4. Kodierung der Formulardaten fuer Munus_Senden (Umlaute, +, %, #)
    ist = Munus_Formular_Kodieren("a=J" & ChrW(246) & "rg+S" & ChrW(246) & "hne&b=100%&c=x%20y&d=#1")
    ok = ok And Pruefe("Kodierung", ist, "a=J%C3%B6rg%2BS%C3%B6hne&b=100%25&c=x%20y&d=%231")
    ok = ok And Pruefe("Kodierung-Hash", Sha256Hex(Utf8Bytes(ist)), "dc495e755a9600a241db328f3346e9d75c7d9d1132a8c826c536d8d26b88057e")

    ' 5. Alte Zugangscode-Parameter in gespeicherten Adressen werden entfernt
    ok = ok And Pruefe("Ohne ZC", Munus_Ohne_ZC("ZC2=&ID=5&zc=12&&V=a"), "ID=5&V=a")

    Munus_Selbsttest = ok

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Munus_Selbsttest = False
Call Fehler("MunusZugang", "Munus_Selbsttest")

End Function

Private Function Pruefe(ByVal name As String, ByVal ist As String, ByVal soll As String) As Boolean
    Pruefe = (ist = soll)
    If Not Pruefe Then Debug.Print "Selbsttest " & name & " fehlgeschlagen, berechnet: " & ist
End Function
