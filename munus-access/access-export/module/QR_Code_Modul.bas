Option Compare Database
Option Explicit

'---------------------------------------------------------------------------------------
' QR-Codes: Die Matrix des QR-Codes berechnet SQL Server (Prod_Aufruf_QR_Code,
' Prod_Aufruf_QR_Code_ZR). Dieses Modul stellt den Überweisungstext zusammen und
' speichert die Matrix mit GDI+ (Windows) als PNG-Datei: ein Bildpunkt je Modul,
' hell oder dunkel.
'---------------------------------------------------------------------------------------

Private Type Klassenkennung
    Data1 As Long
    Data2 As Integer
    Data3 As Integer
    Data4(7) As Byte
End Type

Private Declare PtrSafe Function GdipCreateBitmapFromScan0 Lib "gdiplus" (ByVal lngBreite As Long, ByVal lngHöhe As Long, ByVal lngZeilenlänge As Long, _
                                                                           ByVal lngPixelformat As Long, ByVal lngDaten As LongPtr, ByRef lngBitmap As LongPtr) As Long
Private Declare PtrSafe Function GdipBitmapSetPixel Lib "gdiplus" (ByVal lngBitmap As LongPtr, ByVal lngX As Long, ByVal lngY As Long, ByVal lngFarbe As Long) As Long
Private Declare PtrSafe Function GdipSaveImageToFile Lib "gdiplus" (ByVal lngBild As LongPtr, ByVal lngDateiname As LongPtr, _
                                                                     ByRef udtEncoder As Klassenkennung, ByVal lngParameter As LongPtr) As Long
Private Declare PtrSafe Function GdipDisposeImage Lib "gdiplus" (ByVal lngBild As LongPtr) As Long
Private Declare PtrSafe Function CLSIDFromString Lib "ole32" (ByVal lngText As LongPtr, ByRef udtKennung As Klassenkennung) As Long

Private Const PIXELFORMAT_32BPP_ARGB As Long = &H26200A
Private Const PNG_ENCODER As String = "{557CF406-1A04-11D3-9A73-0000F81EF32E}"
Private Const FARBE_HELL As Long = &HFFFFFFFF          'Weiß, deckend
Private Const FARBE_DUNKEL As Long = &HFF000000        'Schwarz, deckend


'---------------------------------------------------------------------------------------
' Prozedur        : QR_Anmeldung_Überweisung
' Autor           : Stefan
' Datum           : 09.08.2021
' Letzte Änderung : 09.08.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function QR_Anmeldung_Überweisung(intPersFZ_ID As Long) As String

On Error GoTo sprFehler


Dim strQR_Überweisungstext As String
Dim strQR_Speicherpfad As String

Dim rst As DAO.Recordset


'Den Speicherpfad für die Grafik mit dem QR-Code bestimmen
strQR_Speicherpfad = Application.CurrentProject.Path & "\Anmeldungen\" & Format(Date, "yyyy-mm-dd") & "_Anmeldung_" & intPersFZ_ID & "_QR_Überweisung.png"


'Den Text und Betrag für den QR-Überweisungscode zusammenstellen
Set rst = SPRecordset("Prod_Aufruf_Anmeldung_Bezahldaten", 1, intPersFZ_ID, 3)

With rst
     If .EOF Then GoTo sprAusstieg
     .MoveFirst
     
     
     'Der QR-Code wird nur erzeugt, wenn überhaupt noch eine Restzahlung offen ist und der Verband
     'ein Konto hat (Datenbankmenü); ohne Konto bleibt die Bestätigung ohne QR-Code
     If Val(Nz(.Fields("Offene_Restzahlung").Value, 0)) > 0 And Len(Nz(TempVars("DE_VER_IBAN").Value, "")) > 0 Then
        strQR_Überweisungstext = QR_Überweisung_zusammenstellen(.Fields("Offene_Restzahlung").Value, Nz(.Fields("Überweisungstext").Value, ""), _
                                                                Nz(TempVars("DE_VER_BIC").Value, ""), Nz(TempVars("DE_VER_IBAN").Value, ""), _
                                                                Nz(TempVars("DE_VER_Bezeichnung").Value, ""))
        Else
        .Close
        GoTo sprAusstieg
        End If
             
     .Close
     End With



'Den QR-Code erzeugen und den Speicherpfad der Grafik als Ergebnis zurückgeben
If QR_Code_erzeugen(strQR_Überweisungstext, strQR_Speicherpfad) = True Then
   QR_Anmeldung_Überweisung = strQR_Speicherpfad
   End If




sprAusstieg:

Set rst = Nothing

    


On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Set rst = Nothing
   
Call Fehler("QR_Code_Modul", "QR_Anmeldung_Überweisung", 0, Err.Description)



End Function
    
    
    


'---------------------------------------------------------------------------------------
' Prozedur        : QR_Überweisung_zusammenstellen
' Autor           : Stefan
' Datum           : 04.02.2015
' Letzte Änderung : 06.08.2021
' Beschreibung    : Stellt den Text einer Überweisung für den QR-Code zusammen
'---------------------------------------------------------------------------------------
'
Public Function QR_Überweisung_zusammenstellen(strBetrag As String, strBetreffzeile As String, _
                                               strBIC As String, strIBAN As String, strEmpfänger As String) As String

On Error GoTo sprFehler


Dim strText As String



strText = ""

strText = strText & "BCD" & vbLf                                    'Service Tag
strText = strText & "001" & vbLf                                    'Version
strText = strText & "1" & vbLf                                      'Charakter-Set / UTF-8
strText = strText & "SCT" & vbLf                                    'Identification-Code
strText = strText & strBIC & vbLf                                   'BIC
strText = strText & strEmpfänger & vbLf                             'Empfänger
strText = strText & strIBAN & vbLf                                  'IBAN
strText = strText & "EUR" & strBetrag & vbLf                        'Geldbetrag
strText = strText & "GDDS" & vbLf                                   'Purpose
strText = strText & "QR " & strBetreffzeile                         'Betreff / Referenz


QR_Überweisung_zusammenstellen = strText



On Error GoTo 0
Exit Function


sprFehler:

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("QR_Code_Modul", "QR_Überweisung_zusammenstellen", 0, Err.Description)



End Function



'---------------------------------------------------------------------------------------
' Prozedur        : QR_Code_erzeugen
' Autor           : Stefan
' Datum           : 06.08.2021
' Letzte Änderung : 22.11.2026
' Beschreibung    : Generiert aus einem übergebenen Text einen QR-Code und speichert ihn
'                   als PNG unter strSpeicherpfad
'---------------------------------------------------------------------------------------
'
Public Function QR_Code_erzeugen(strEingabetext As String, strSpeicherpfad As String) As Boolean

Dim intVersionID As Integer
Dim intVersionWidth As Integer
Dim strTemptext As String
Dim rst As DAO.Recordset
Dim udtPNG As Klassenkennung
Dim lngBitmap As LongPtr
Dim lngX As Long
Dim lngY As Long

On Error GoTo sprFehler

'Fehlerhafte Übergabewerte abfangen
If Leer(strEingabetext) = True Then
   Call Erfolgsmeldung(2, "Ein QR-Code kann nicht aus einem leeren String erzeugt werden!", 3, True)
   Exit Function
   End If

'Workaround bzgl. eines Fehlers mit der Länge bei VbLF
strTemptext = Replace(strEingabetext, vbLf, vbCrLf)

'Anhand des Textes wird die kleinste mögliche Versions-ID des QR-Codes bestimmt,
'daraus ergibt sich die Größe des Feldes
intVersionID = SPAktionsabfrage("Prod_Aufruf_QR_Code_ZR", 1, 1, strTemptext, 0, 0)
intVersionWidth = SPAktionsabfrage("Prod_Aufruf_QR_Code_ZR", 1, 2, vbNullString, intVersionID, 0, 7)
If intVersionWidth <= 0 Then Exit Function

'GDI+ (läuft für die ganze Sitzung, siehe GDIplus_bereit) und ein helles Bild anlegen
If GDIplus_bereit() = False Then Exit Function

If GdipCreateBitmapFromScan0(intVersionWidth, intVersionWidth, 0, PIXELFORMAT_32BPP_ARGB, 0, lngBitmap) <> 0 Then GoTo sprAufräumen
For lngY = 0 To intVersionWidth - 1
    For lngX = 0 To intVersionWidth - 1
        GdipBitmapSetPixel lngBitmap, lngX, lngY, FARBE_HELL
    Next lngX
Next lngY

'Die Module des QR-Codes eintragen (bolQRBild = wahr: hell, sonst dunkel)
Set rst = SPRecordset("Prod_Aufruf_QR_Code", 1, strEingabetext, intVersionID, 7)
If Not rst Is Nothing Then
   Do Until rst.EOF
      GdipBitmapSetPixel lngBitmap, CLng(rst.Fields("Spalte").Value) - 1, CLng(rst.Fields("Zeile").Value) - 1, _
                         IIf(CBool(Nz(rst.Fields("bolQRBild").Value, False)), FARBE_HELL, FARBE_DUNKEL)
      rst.MoveNext
      Loop
   rst.Close
   Set rst = Nothing
   End If

'Eine vorhandene Datei ersetzen
If Dir$(strSpeicherpfad) <> vbNullString Then
   On Error GoTo sprDatei_nicht_löschbar
   Kill strSpeicherpfad
   On Error GoTo sprFehler
   End If

'Als PNG speichern
CLSIDFromString StrPtr(PNG_ENCODER), udtPNG
QR_Code_erzeugen = (GdipSaveImageToFile(lngBitmap, StrPtr(strSpeicherpfad), udtPNG, 0) = 0)

sprAufräumen:
If lngBitmap <> 0 Then GdipDisposeImage lngBitmap
Exit Function


sprDatei_nicht_löschbar:
Call Erfolgsmeldung(2, "Die bereits vorhandene Datei " & strSpeicherpfad & " konnte vor der Neuerstellung nicht gelöscht werden! Ggf. in einem anderen Programm geöffnet?", 3, True)
QR_Code_erzeugen = True
Resume sprAufräumen


sprFehler:
QR_Code_erzeugen = False
If lngBitmap <> 0 Then GdipDisposeImage lngBitmap
lngBitmap = 0

If Fehler_Entwickler() = True Then Stop: Resume

Call Fehler("QR_Code_Modul", "QR_Code_erzeugen", 0, Err.Description)

End Function
