Option Compare Database
Option Explicit

'---------------------------------------------------------------------------------------
' Systemfunktionen: Kennwörter (PBKDF2), Zufallscodes, Prüfsummen von Dateien und die
' Zwischenablage. Alles nutzt Schnittstellen von Windows (bcrypt.dll bzw. user32/kernel32).
'---------------------------------------------------------------------------------------

'GDI+ (Bilder speichern: QR-Codes, Screenshots des Testlaufs); einmal je Sitzung gestartet
Private Type GdiplusStartupInput
    GdiplusVersion As Long
    DebugEventCallback As LongPtr
    SuppressBackgroundThread As Long
    SuppressExternalCodecs As Long
End Type
Private Declare PtrSafe Function GdiplusStartup Lib "gdiplus" (ByRef lngToken As LongPtr, ByRef udtEingabe As GdiplusStartupInput, ByVal lngAusgabe As LongPtr) As Long
Private Declare PtrSafe Function GdiplusShutdown Lib "gdiplus" (ByVal lngToken As LongPtr) As Long
Private mlngGdiplusToken As LongPtr

'Windows CNG (Cryptography API: Next Generation)
Private Declare PtrSafe Function BCryptOpenAlgorithmProvider Lib "bcrypt" (ByRef lngAlgorithmus As LongPtr, ByVal lngAlgID As LongPtr, _
                                                                           ByVal lngImplementierung As LongPtr, ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function BCryptCloseAlgorithmProvider Lib "bcrypt" (ByVal lngAlgorithmus As LongPtr, ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function BCryptCreateHash Lib "bcrypt" (ByVal lngAlgorithmus As LongPtr, ByRef lngHash As LongPtr, ByVal lngHashObjekt As LongPtr, _
                                                                ByVal lngHashObjektLänge As Long, ByVal lngSchlüssel As LongPtr, _
                                                                ByVal lngSchlüsselLänge As Long, ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function BCryptHashData Lib "bcrypt" (ByVal lngHash As LongPtr, ByVal lngDaten As LongPtr, ByVal lngLänge As Long, _
                                                              ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function BCryptFinishHash Lib "bcrypt" (ByVal lngHash As LongPtr, ByVal lngAusgabe As LongPtr, ByVal lngLänge As Long, _
                                                                ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function BCryptDestroyHash Lib "bcrypt" (ByVal lngHash As LongPtr) As Long
Private Declare PtrSafe Function BCryptGenRandom Lib "bcrypt" (ByVal lngAlgorithmus As LongPtr, ByVal lngPuffer As LongPtr, ByVal lngLänge As Long, _
                                                               ByVal lngFlags As Long) As Long
'Die Zahl der Durchläufe ist ein 64-Bit-Wert; Currency hat 64 Bit (Wert / 10000), auch im 32-Bit-Office
Private Declare PtrSafe Function BCryptDeriveKeyPBKDF2 Lib "bcrypt" (ByVal lngPRF As LongPtr, ByVal lngKennwort As LongPtr, ByVal lngKennwortLänge As Long, _
                                                                     ByVal lngSalt As LongPtr, ByVal lngSaltLänge As Long, ByVal curDurchläufe As Currency, _
                                                                     ByVal lngSchlüssel As LongPtr, ByVal lngSchlüsselLänge As Long, ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function WideCharToMultiByte Lib "kernel32" (ByVal lngCodepage As Long, ByVal lngFlags As Long, ByVal lngText As LongPtr, _
                                                                     ByVal lngTextLänge As Long, ByVal lngPuffer As LongPtr, ByVal lngPufferLänge As Long, _
                                                                     ByVal lngErsatz As LongPtr, ByVal lngErsatzBenutzt As LongPtr) As Long

'Zwischenablage
Private Declare PtrSafe Function OpenClipboard Lib "user32" (ByVal lngFenster As LongPtr) As Long
Private Declare PtrSafe Function CloseClipboard Lib "user32" () As Long
Private Declare PtrSafe Function EmptyClipboard Lib "user32" () As Long
Private Declare PtrSafe Function SetClipboardData Lib "user32" (ByVal lngFormat As Long, ByVal lngSpeicher As LongPtr) As LongPtr
Private Declare PtrSafe Function GlobalAlloc Lib "kernel32" (ByVal lngFlags As Long, ByVal lngGröße As LongPtr) As LongPtr
Private Declare PtrSafe Function GlobalLock Lib "kernel32" (ByVal lngSpeicher As LongPtr) As LongPtr
Private Declare PtrSafe Function GlobalUnlock Lib "kernel32" (ByVal lngSpeicher As LongPtr) As Long
Private Declare PtrSafe Function GlobalFree Lib "kernel32" (ByVal lngSpeicher As LongPtr) As LongPtr
Private Declare PtrSafe Sub RtlMoveMemory Lib "kernel32" (ByVal lngZiel As LongPtr, ByVal lngQuelle As LongPtr, ByVal lngLänge As LongPtr)

Private Const BCRYPT_ALG_HANDLE_HMAC_FLAG As Long = &H8
Private Const BCRYPT_USE_SYSTEM_PREFERRED_RNG As Long = &H2
Private Const CP_UTF8 As Long = 65001
Private Const CF_UNICODETEXT As Long = 13
Private Const GMEM_MOVEABLE_ZEROINIT As Long = &H42

'Kennwörter: PBKDF2 mit HMAC-SHA256
Private Const KENNWORT_KENNUNG As String = "PBKDF2"
Private Const KENNWORT_DURCHLÄUFE As Long = 100000
Private Const KENNWORT_SALT_LÄNGE As Long = 16
Private Const KENNWORT_HASH_LÄNGE As Long = 32

'Zeichen für Zufallscodes: Großbuchstaben und Ziffern ohne leicht verwechselbare (0/O, 1/I)
Private Const CODE_ZEICHEN As String = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"


'---------------------------------------------------------------------------------------
' Prozedur       : Kennwort_Hash
' Beschreibung   : Erzeugt den Speicherwert für ein Kennwort:
'                  PBKDF2$<Durchläufe>$<Salt hex>$<Hash hex>  (PBKDF2-HMAC-SHA256 über die
'                  UTF-8-Bytes des Kennworts, 16 Byte Zufallssalt, 32 Byte Ergebnis)
'---------------------------------------------------------------------------------------
'
Public Function Kennwort_Hash(ByVal strKennwort As String) As String

Dim bytSalt() As Byte

bytSalt = Zufallsbytes(KENNWORT_SALT_LÄNGE)
Kennwort_Hash = KENNWORT_KENNUNG & "$" & KENNWORT_DURCHLÄUFE & "$" & Bytes_Hex(bytSalt) & "$" & _
                Bytes_Hex(PBKDF2_SHA256(strKennwort, bytSalt, KENNWORT_DURCHLÄUFE, KENNWORT_HASH_LÄNGE))

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Kennwort_prüfen
' Beschreibung   : Prüft ein eingegebenes Kennwort gegen den gespeicherten Wert aus
'                  Kennwort_Hash. Andere Formate (Klartext, alte Prüfsummen) gelten nicht.
'---------------------------------------------------------------------------------------
'
Public Function Kennwort_prüfen(ByVal strKennwort As String, ByVal varGespeichert As Variant) As Boolean

Dim varTeile As Variant
Dim lngDurchläufe As Long
Dim bytSalt() As Byte
Dim strErwartet As String

On Error GoTo sprAusstieg

varTeile = Split(Nz(varGespeichert, ""), "$")
If UBound(varTeile) <> 3 Then Exit Function
If varTeile(0) <> KENNWORT_KENNUNG Then Exit Function

lngDurchläufe = CLng(varTeile(1))
If lngDurchläufe < 1000 Then Exit Function
bytSalt = Hex_Bytes(CStr(varTeile(2)))
strErwartet = UCase$(CStr(varTeile(3)))
If Len(strErwartet) = 0 Or Len(strErwartet) Mod 2 <> 0 Then Exit Function

Kennwort_prüfen = (StrComp(Bytes_Hex(PBKDF2_SHA256(strKennwort, bytSalt, lngDurchläufe, Len(strErwartet) \ 2)), strErwartet, vbBinaryCompare) = 0)

sprAusstieg:
'Bewusst ohne Fehlermeldung: ungültiger Hashwert bedeutet "Kennwort falsch"
End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Zufallscode
' Beschreibung   : Zufälliger Code aus Großbuchstaben und Ziffern (für Zugangscodes in
'                  Links). Quelle ist der Zufallsgenerator von Windows.
'---------------------------------------------------------------------------------------
'
Public Function Zufallscode(ByVal intLänge As Integer) As String
On Error GoTo sprFehler


Dim bytZufall() As Byte
Dim i As Integer

bytZufall = Zufallsbytes(intLänge)
For i = 0 To intLänge - 1
    'Len(CODE_ZEICHEN) = 32 teilt 256 ohne Rest: alle Zeichen gleich wahrscheinlich
    Zufallscode = Zufallscode & Mid$(CODE_ZEICHEN, (bytZufall(i) Mod Len(CODE_ZEICHEN)) + 1, 1)
Next i

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Zufallscode")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Datei_MD5
' Beschreibung   : MD5-Prüfsumme einer Datei (32 Hexadezimalzeichen, Großbuchstaben),
'                  z. B. um Änderungen an gespeicherten Dokumenten zu erkennen.
'---------------------------------------------------------------------------------------
'
Public Function Datei_MD5(ByVal strDatei As String) As String
On Error GoTo sprFehler


Const BLOCK As Long = 65536
Dim lngAlgorithmus As LongPtr
Dim lngHash As LongPtr
Dim intDatei As Integer
Dim lngRest As Long
Dim lngTeil As Long
Dim bytBlock() As Byte
Dim bytErgebnis(15) As Byte

Call CNG_pruefen(BCryptOpenAlgorithmProvider(lngAlgorithmus, StrPtr("MD5"), 0, 0), "MD5")
Call CNG_pruefen(BCryptCreateHash(lngAlgorithmus, lngHash, 0, 0, 0, 0, 0), "MD5")

intDatei = FreeFile
Open strDatei For Binary Access Read As #intDatei
lngRest = LOF(intDatei)
Do While lngRest > 0
   lngTeil = IIf(lngRest > BLOCK, BLOCK, lngRest)
   ReDim bytBlock(lngTeil - 1)
   Get #intDatei, , bytBlock
   Call CNG_pruefen(BCryptHashData(lngHash, VarPtr(bytBlock(0)), lngTeil, 0), "MD5")
   lngRest = lngRest - lngTeil
Loop
Close #intDatei

Call CNG_pruefen(BCryptFinishHash(lngHash, VarPtr(bytErgebnis(0)), 16, 0), "MD5")
BCryptDestroyHash lngHash
BCryptCloseAlgorithmProvider lngAlgorithmus, 0

Datei_MD5 = Bytes_Hex(bytErgebnis)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Datei_MD5")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Systemfunktionen_Selbsttest
' Beschreibung   : Prüft Kennwortverfahren, Zufallscodes und MD5 mit festen, unabhängig
'                  berechneten Werten. Aufruf im Direktfenster:  ? Systemfunktionen_Selbsttest()
'---------------------------------------------------------------------------------------
'
Public Function Systemfunktionen_Selbsttest() As Boolean
On Error GoTo sprFehler


Dim strWert As String
Dim strCode As String
Dim bytDaten() As Byte

Systemfunktionen_Selbsttest = True

'Fest berechnete PBKDF2-Werte (Salt 00112233...EEFF)
If Not Kennwort_prüfen("munus", "PBKDF2$100000$00112233445566778899AABBCCDDEEFF$FA5B3BA565AF1D22D265B9A7CE443C038ADC2A4D2F6AA07D33D892C50E42CC7F") Then
   Debug.Print "FEHLER: PBKDF2 für 'munus'": Systemfunktionen_Selbsttest = False
   End If
If Not Kennwort_prüfen("Grüße €", "PBKDF2$100000$00112233445566778899AABBCCDDEEFF$88F5F9124BB6706953676BD110CA10C6E79CAE8EB20F5522B95F24EC1F1478A1") Then
   Debug.Print "FEHLER: PBKDF2 mit Umlauten": Systemfunktionen_Selbsttest = False
   End If

'Neuer Hash mit Zufallssalt: richtiges Kennwort passt, falsches nicht
strWert = Kennwort_Hash("Test1234")
If Not Kennwort_prüfen("Test1234", strWert) Or Kennwort_prüfen("Test1235", strWert) Or Kennwort_prüfen("Test1234", "Test1234") Then
   Debug.Print "FEHLER: Kennwort_Hash / Kennwort_prüfen": Systemfunktionen_Selbsttest = False
   End If

'Zufallscode: Länge und Zeichen
strCode = Zufallscode(40)
If Len(strCode) <> 40 Or strCode Like "*[!" & CODE_ZEICHEN & "]*" Or strCode = Zufallscode(40) Then
   Debug.Print "FEHLER: Zufallscode": Systemfunktionen_Selbsttest = False
   End If

'MD5 von "abc"
bytDaten = StrConv("abc", vbFromUnicode)
If Hash_Hex("MD5", bytDaten, 16) <> "900150983CD24FB0D6963F7D28E17F72" Then
   Debug.Print "FEHLER: MD5": Systemfunktionen_Selbsttest = False
   End If

If Systemfunktionen_Selbsttest Then Debug.Print "Systemfunktionen_Selbsttest: alles in Ordnung."

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Systemfunktionen_Selbsttest = False
Call Fehler("Systemfunktionen", "Systemfunktionen_Selbsttest")

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Zwischenablage_setzen
' Beschreibung   : Ersetzt den Inhalt der Zwischenablage durch den Text (Unicode).
'                  Rückgabe: True, wenn es geklappt hat.
'---------------------------------------------------------------------------------------
'
Public Function Zwischenablage_setzen(ByVal varText As Variant) As Boolean
On Error GoTo sprFehler


Dim strText As String
Dim lngSpeicher As LongPtr
Dim lngZeiger As LongPtr
Dim i As Integer

strText = Nz(varText, "")

'Speicher für den Text samt abschließender Null anlegen und füllen
lngSpeicher = GlobalAlloc(GMEM_MOVEABLE_ZEROINIT, (Len(strText) + 1) * 2)
If lngSpeicher = 0 Then Exit Function
lngZeiger = GlobalLock(lngSpeicher)
If lngZeiger = 0 Then
   GlobalFree lngSpeicher
   Exit Function
   End If
If Len(strText) > 0 Then RtlMoveMemory lngZeiger, StrPtr(strText), Len(strText) * 2
GlobalUnlock lngSpeicher

'Die Zwischenablage kann kurz von einem anderen Programm belegt sein
For i = 1 To 10
    If OpenClipboard(0) <> 0 Then Exit For
    Sleep 20
Next i
If i > 10 Then
   GlobalFree lngSpeicher
   Exit Function
   End If

EmptyClipboard
If SetClipboardData(CF_UNICODETEXT, lngSpeicher) <> 0 Then
   Zwischenablage_setzen = True        'Der Speicher gehört jetzt der Zwischenablage
   Else
   GlobalFree lngSpeicher
   End If
CloseClipboard

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Zwischenablage_setzen = False
Call Fehler("Systemfunktionen", "Zwischenablage_setzen")

End Function


'=========================================================================== Hilfsfunktionen

'PBKDF2-HMAC-SHA256 über die UTF-8-Bytes des Kennworts
Private Function PBKDF2_SHA256(ByVal strKennwort As String, bytSalt() As Byte, ByVal lngDurchläufe As Long, ByVal lngLänge As Long) As Byte()
On Error GoTo sprFehler


Dim lngAlgorithmus As LongPtr
Dim bytKennwort() As Byte
Dim bytErgebnis() As Byte
Dim lngKennwort As LongPtr
Dim lngStatus As Long

bytKennwort = Utf8_Bytes(strKennwort)
If UBound(bytKennwort) >= 0 Then lngKennwort = VarPtr(bytKennwort(0))
ReDim bytErgebnis(lngLänge - 1)

Call CNG_pruefen(BCryptOpenAlgorithmProvider(lngAlgorithmus, StrPtr("SHA256"), 0, BCRYPT_ALG_HANDLE_HMAC_FLAG), "SHA256")
lngStatus = BCryptDeriveKeyPBKDF2(lngAlgorithmus, lngKennwort, UBound(bytKennwort) + 1, VarPtr(bytSalt(0)), UBound(bytSalt) + 1, _
                                  CCur(lngDurchläufe) / 10000@, VarPtr(bytErgebnis(0)), lngLänge, 0)
BCryptCloseAlgorithmProvider lngAlgorithmus, 0
Call CNG_pruefen(lngStatus, "PBKDF2")

PBKDF2_SHA256 = bytErgebnis

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "PBKDF2_SHA256")

End Function


'Prüfsumme eines Byte-Felds als Hex-Text
Private Function Hash_Hex(ByVal strAlgorithmus As String, bytDaten() As Byte, ByVal lngLänge As Long) As String
On Error GoTo sprFehler


Dim lngAlgorithmus As LongPtr
Dim lngHash As LongPtr
Dim bytErgebnis() As Byte

ReDim bytErgebnis(lngLänge - 1)
Call CNG_pruefen(BCryptOpenAlgorithmProvider(lngAlgorithmus, StrPtr(strAlgorithmus), 0, 0), strAlgorithmus)
Call CNG_pruefen(BCryptCreateHash(lngAlgorithmus, lngHash, 0, 0, 0, 0, 0), strAlgorithmus)
If UBound(bytDaten) >= 0 Then Call CNG_pruefen(BCryptHashData(lngHash, VarPtr(bytDaten(0)), UBound(bytDaten) + 1, 0), strAlgorithmus)
Call CNG_pruefen(BCryptFinishHash(lngHash, VarPtr(bytErgebnis(0)), lngLänge, 0), strAlgorithmus)
BCryptDestroyHash lngHash
BCryptCloseAlgorithmProvider lngAlgorithmus, 0
Hash_Hex = Bytes_Hex(bytErgebnis)

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Hash_Hex")

End Function


'Zufallsbytes aus dem Zufallsgenerator von Windows
Private Function Zufallsbytes(ByVal lngAnzahl As Long) As Byte()
On Error GoTo sprFehler


Dim bytZufall() As Byte

ReDim bytZufall(lngAnzahl - 1)
Call CNG_pruefen(BCryptGenRandom(0, VarPtr(bytZufall(0)), lngAnzahl, BCRYPT_USE_SYSTEM_PREFERRED_RNG), "Zufallszahlen")
Zufallsbytes = bytZufall

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Zufallsbytes")

End Function


'Text als UTF-8-Bytes (leerer Text: leeres Feld mit UBound -1)
Private Function Utf8_Bytes(ByVal strText As String) As Byte()
On Error GoTo sprFehler


Dim lngLänge As Long
Dim bytErgebnis() As Byte

If Len(strText) = 0 Then
   Utf8_Bytes = vbNullString
   Exit Function
   End If
lngLänge = WideCharToMultiByte(CP_UTF8, 0, StrPtr(strText), Len(strText), 0, 0, 0, 0)
ReDim bytErgebnis(lngLänge - 1)
WideCharToMultiByte CP_UTF8, 0, StrPtr(strText), Len(strText), VarPtr(bytErgebnis(0)), lngLänge, 0, 0
Utf8_Bytes = bytErgebnis

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Utf8_Bytes")

End Function


Private Function Bytes_Hex(bytDaten() As Byte) As String
On Error GoTo sprFehler

Dim i As Long
For i = LBound(bytDaten) To UBound(bytDaten)
    Bytes_Hex = Bytes_Hex & Right$("0" & Hex$(bytDaten(i)), 2)
Next i

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Bytes_Hex")

End Function


Private Function Hex_Bytes(ByVal strHex As String) As Byte()
On Error GoTo sprFehler

Dim bytErgebnis() As Byte
Dim i As Long
If Len(strHex) = 0 Or Len(strHex) Mod 2 <> 0 Then Err.Raise vbObjectError + 711, "Hex_Bytes", "Ungültiger Hexadezimaltext"
ReDim bytErgebnis(Len(strHex) \ 2 - 1)
For i = 0 To UBound(bytErgebnis)
    bytErgebnis(i) = CByte("&H" & Mid$(strHex, i * 2 + 1, 2))
Next i
Hex_Bytes = bytErgebnis

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "Hex_Bytes")

End Function


'Status einer CNG-Funktion prüfen (0 = Erfolg)
Private Sub CNG_pruefen(ByVal lngStatus As Long, ByVal strWas As String)
If lngStatus <> 0 Then Err.Raise vbObjectError + 701, "Systemfunktionen", strWas & ": Windows-Kryptografie meldet Status &H" & Hex$(lngStatus)
End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : GDIplus_bereit
' Beschreibung   : Startet GDI+ einmal je Sitzung und lässt es laufen (Wahr = bereit).
'                  Wiederholtes Starten und Beenden von GDI+ im selben Access-Prozess
'                  (Access und Office nutzen GDI+ selbst) führte zu Abstürzen; deshalb
'                  beenden die Aufrufer GDI+ nicht. Es endet mit Access (GDIplus_beenden
'                  ist nur für Sonderfälle).
'---------------------------------------------------------------------------------------
'
Public Function GDIplus_bereit() As Boolean

Dim udtStart As GdiplusStartupInput

On Error GoTo sprFehler

If mlngGdiplusToken <> 0 Then
   GDIplus_bereit = True
   Exit Function
   End If

udtStart.GdiplusVersion = 1
If GdiplusStartup(mlngGdiplusToken, udtStart, 0) = 0 Then
   GDIplus_bereit = True
   Else
   mlngGdiplusToken = 0
   End If

Exit Function

sprFehler:
GDIplus_bereit = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "GDIplus_bereit")

End Function


Public Sub GDIplus_beenden()

On Error GoTo sprFehler

If mlngGdiplusToken <> 0 Then Call GdiplusShutdown(mlngGdiplusToken)
mlngGdiplusToken = 0

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Systemfunktionen", "GDIplus_beenden")

End Sub
