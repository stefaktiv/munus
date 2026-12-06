Option Compare Database
Option Explicit

'---------------------------------------------------------------------------------------
' Testlauf: automatischer Durchlauf der Menüs nach einem Raster mit Screenshots und
' Protokoll. Ausführliche Beschreibung: tools/testlauf/README.md im Repository.
'
' Ordner (Standard: <Ordner der Datenbank>\Testlauf):
'   Testlauf.ini     lokale Einstellungen (wird nicht ins Repository übernommen)
'   Testraster.csv   Raster (Semikolon, Windows-1252), erzeugt mit tools/testlauf/raster.py
'   Lauf_JJJJ-MM-TT_hhmm\   Screenshots, Protokoll.csv, Übersicht.html, Stand.txt
'
' Im Testmodus (TempVars("Testlauf") = True):
'   - Meldung und Eingabe zeigen nichts an, sondern schreiben in das Protokoll und geben
'     die Antwort aus dem Raster (Spalte Antworten, mit | getrennt) oder eine sichere
'     Standardantwort zurück (Nein bzw. Abbrechen, bei reinen Hinweisen OK)
'   - Fehler schreibt in das Protokoll, statt das Fehlerfenster zu öffnen
'
' Start:  ? Testlauf_starten()          nach der Anmeldung (setzt einen offenen Lauf fort)
'         ? Testlauf_starten(True)      neuen Lauf beginnen
'         ? Testlauf_starten(True, "Aktionen*")   nur die Schritte bestimmter Bereiche
'         Makro "Testlauf" (Aufgabenplanung):  MSACCESS.EXE <Datenbank> /x Testlauf
'
' Schutz echter Daten: Der Testlauf startet nur für Entwickler. Auf einer Datenbank, die nicht
' als Schulung/Test eingestellt ist (Nutzungsart 90), zusätzlich nur mit Echtdaten_erlaubt=ja
' in Testlauf.ini. Testlauf.ini enthält das Kennwort des Testbenutzers im Klartext: nur in einem
' Ordner ablegen, den ausschließlich der Entwickler lesen kann.
'
' Bilder für das Handbuch (Testlauf.ini, tools/testlauf/README.md "Handbuch"):
'   Bildausschnitt=Formular   nur das aktive Formular bzw. die Berichtsvorschau aufnehmen und
'                             die Lage der Steuerelemente in Steuerelemente.csv schreiben
'   Meldungsbilder=ja         Meldefenster und Eingaben echt anzeigen, aufnehmen und
'                             selbsttätig beantworten; Statusmeldungen mit dem Menüband
'   Mails_speichern=ja        jede Mail des Laufs als HTML-Datei im Laufordner
'---------------------------------------------------------------------------------------

Private Type Rechteck
    Links As Long
    Oben As Long
    Rechts As Long
    Unten As Long
End Type

Private Type Punkt
    X As Long
    Y As Long
End Type

Private Type Klassenkennung
    Data1 As Long
    Data2 As Integer
    Data3 As Integer
    Data4(7) As Byte
End Type

Private Declare PtrSafe Function GetWindowRect Lib "user32" (ByVal lngFenster As LongPtr, ByRef udtRechteck As Rechteck) As Long
Private Declare PtrSafe Function GetDC Lib "user32" (ByVal lngFenster As LongPtr) As LongPtr
Private Declare PtrSafe Function ReleaseDC Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngDC As LongPtr) As Long
Private Declare PtrSafe Function PrintWindow Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngDC As LongPtr, ByVal lngFlags As Long) As Long
Private Declare PtrSafe Function CreateCompatibleDC Lib "gdi32" (ByVal lngDC As LongPtr) As LongPtr
Private Declare PtrSafe Function CreateCompatibleBitmap Lib "gdi32" (ByVal lngDC As LongPtr, ByVal lngBreite As Long, ByVal lngHöhe As Long) As LongPtr
Private Declare PtrSafe Function SelectObject Lib "gdi32" (ByVal lngDC As LongPtr, ByVal lngObjekt As LongPtr) As LongPtr
Private Declare PtrSafe Function DeleteObject Lib "gdi32" (ByVal lngObjekt As LongPtr) As Long
Private Declare PtrSafe Function DeleteDC Lib "gdi32" (ByVal lngDC As LongPtr) As Long
Private Declare PtrSafe Function BitBlt Lib "gdi32" (ByVal lngZielDC As LongPtr, ByVal lngX As Long, ByVal lngY As Long, ByVal lngBreite As Long, ByVal lngHöhe As Long, _
                                                     ByVal lngQuellDC As LongPtr, ByVal lngQuellX As Long, ByVal lngQuellY As Long, ByVal lngArt As Long) As Long
Private Declare PtrSafe Function GdipCreateBitmapFromHBITMAP Lib "gdiplus" (ByVal lngBitmap As LongPtr, ByVal lngPalette As LongPtr, ByRef lngBild As LongPtr) As Long
Private Declare PtrSafe Function GdipSaveImageToFile Lib "gdiplus" (ByVal lngBild As LongPtr, ByVal lngDateiname As LongPtr, _
                                                                     ByRef udtFormat As Klassenkennung, ByVal lngParameter As LongPtr) As Long
Private Declare PtrSafe Function GdipDisposeImage Lib "gdiplus" (ByVal lngBild As LongPtr) As Long
Private Declare PtrSafe Function CLSIDFromString Lib "ole32" (ByVal lngText As LongPtr, ByRef udtKennung As Klassenkennung) As Long
Private Declare PtrSafe Sub Testlauf_Pause Lib "kernel32" Alias "Sleep" (ByVal lngMillisekunden As Long)
Private Declare PtrSafe Function ClientToScreen Lib "user32" (ByVal lngFenster As LongPtr, ByRef udtPunkt As Punkt) As Long
Private Declare PtrSafe Function GetDeviceCaps Lib "gdi32" (ByVal lngDC As LongPtr, ByVal lngIndex As Long) As Long
Private Declare PtrSafe Function SetTimer Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngKennung As LongPtr, _
                                                        ByVal lngIntervall As Long, ByVal lngRoutine As LongPtr) As LongPtr
Private Declare PtrSafe Function KillTimer Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngKennung As LongPtr) As Long
Private Declare PtrSafe Function FindWindowW Lib "user32" (ByVal lngKlasse As LongPtr, ByVal lngTitel As LongPtr) As LongPtr
Private Declare PtrSafe Function GetForegroundWindow Lib "user32" () As LongPtr
Private Declare PtrSafe Function GetClassNameW Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngText As LongPtr, ByVal lngLänge As Long) As Long
Private Declare PtrSafe Function IsWindow Lib "user32" (ByVal lngFenster As LongPtr) As Long
Private Declare PtrSafe Function PostMessageW Lib "user32" (ByVal lngFenster As LongPtr, ByVal lngNachricht As Long, _
                                                            ByVal lngWParam As LongPtr, ByVal lngLParam As LongPtr) As Long

Private Const PW_RENDERFULLCONTENT As Long = 2
Private Const SRCCOPY As Long = &HCC0020
Private Const PNG_FORMAT As String = "{557CF406-1A04-11D3-9A73-0000F81EF32E}"
Private Const LOGPIXELSX As Long = 88
Private Const WM_CLOSE As Long = &H10
Private Const WM_COMMAND As Long = &H111

Private mstrLaufordner As String
Private mstrProtokoll As String
Private mlngNr As Long
Private mstrBereich As String
Private mstrFormular As String
Private mstrAktion As String
Private mstrAntworten() As String
Private mintAntwort As Integer
Private mlngFehler_Schritt As Long
Private mbKein_Bild As Boolean
Private mlngFehler_gesamt As Long
Private mlngAbstürze_gesamt As Long
Private mlngMeldungen_gesamt As Long
Private mlngMails As Long
'Bilder für das Handbuch: Bild des laufenden Schritts, Zähler und Zeitgeber der Meldungsbilder
Private mstrBild_Schritt As String
Private mintMeldungsbilder As Integer
Private mintMails_Schritt As Integer
Private mbStatusmeldung As Boolean
Private mlngZeitgeber As LongPtr
Private mstrMeldungsdatei As String
Private mstrMeldungstitel As String
Private mlngMeldungsknopf As Long
Private mintZeitgeber_Takte As Integer
Private mlngMeldungsfenster As LongPtr
Private mbIm_Zeitgeber As Boolean




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_aktiv
' Beschreibung   : Wahr, solange ein Testlauf läuft
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_aktiv() As Boolean

'Bewusst ohne Fehlermeldung: ohne TempVar läuft kein Testlauf
On Error Resume Next
Testlauf_aktiv = (TempVars("Testlauf").Value = True)

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Meldung
' Beschreibung   : Ersatz für MsgBox (gleiche Parameter). Im Testlauf wird nichts
'                  angezeigt: Die Meldung kommt in das Protokoll, zurück kommt die Antwort
'                  aus dem Raster oder die sichere Standardantwort.
'---------------------------------------------------------------------------------------
'
Public Function Meldung(ByVal Prompt As Variant, Optional ByVal Buttons As VbMsgBoxStyle = vbOKOnly, _
                        Optional ByVal Title As Variant, Optional ByVal HelpFile As Variant, _
                        Optional ByVal Context As Variant) As VbMsgBoxResult

Dim strAntwort As String

If Testlauf_aktiv() = False Then
   If Not IsMissing(HelpFile) Then
      Meldung = MsgBox(Prompt, Buttons, Title, HelpFile, Context)
      ElseIf IsMissing(Title) Then
      Meldung = MsgBox(Prompt, Buttons)
      Else
      Meldung = MsgBox(Prompt, Buttons, Title)
      End If
   Exit Function
   End If

'Testlauf: Antwort aus dem Raster, sonst die sichere Standardantwort
strAntwort = Nächste_Antwort()
Meldung = Antwort_Wert(strAntwort, Buttons)
mlngMeldungen_gesamt = mlngMeldungen_gesamt + 1

'Handbuch (Meldungsbilder=ja): das echte Meldefenster zeigen; der Zeitgeber nimmt es auf und
'schließt es mit der Antwort aus dem Raster. Zurück kommt in jedem Fall die Antwort aus dem Raster.
If Meldungsbild_vorbereiten(Als_Text(Title), Meldung) = True Then
   If IsMissing(Title) Then
      Call MsgBox(Prompt, Buttons)
      Else
      Call MsgBox(Prompt, Buttons, Title)
      End If
   Call Meldungsbild_beenden
   End If

Call Protokoll("Meldung", Als_Text(Title) & ": " & Als_Text(Prompt) & " -> " & Antwort_Text(Meldung))

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Eingabe
' Beschreibung   : Ersatz für InputBox (gleiche Parameter). Im Testlauf ohne Anzeige:
'                  Antwort aus dem Raster, sonst der Vorgabewert.
'---------------------------------------------------------------------------------------
'
Public Function Eingabe(ByVal Prompt As Variant, Optional ByVal Title As Variant, Optional ByVal Default As Variant, _
                        Optional ByVal XPos As Variant, Optional ByVal YPos As Variant, _
                        Optional ByVal HelpFile As Variant, Optional ByVal Context As Variant) As String

Dim strAntwort As String

If Testlauf_aktiv() = False Then
   If IsMissing(Title) Then Title = Application.Name
   If IsMissing(Default) Then Default = vbNullString
   If IsMissing(XPos) Or IsMissing(YPos) Then
      Eingabe = InputBox(Prompt, Title, Default)
      Else
      Eingabe = InputBox(Prompt, Title, Default, XPos, YPos)
      End If
   Exit Function
   End If

strAntwort = Nächste_Antwort()
If Len(strAntwort) = 0 Then strAntwort = Als_Text(Default)
Eingabe = strAntwort
mlngMeldungen_gesamt = mlngMeldungen_gesamt + 1

'Handbuch (Meldungsbilder=ja): das Eingabefenster mit der Antwort zeigen, aufnehmen und schließen
If Meldungsbild_vorbereiten(Als_Text(Title), vbCancel) = True Then
   If IsMissing(Title) Then
      Call InputBox(Prompt, , strAntwort)
      Else
      Call InputBox(Prompt, Title, strAntwort)
      End If
   Call Meldungsbild_beenden
   End If

Call Protokoll("Eingabe", Als_Text(Title) & ": " & Als_Text(Prompt) & " -> '" & strAntwort & "'")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Fehler
' Beschreibung   : Wird von Fehler aufgerufen, solange ein Testlauf läuft
'---------------------------------------------------------------------------------------
'
Public Sub Testlauf_Hinweis(ByVal strText As String)

'Statusmeldungen im Hauptmenü (Erfolgsmeldung) kommen im Testlauf ebenfalls in das Protokoll
If Len(Trim$(strText)) = 0 Then Exit Sub

'Handbuch: nach dem Schritt das Menüband mit der Statusmeldung aufnehmen
mbStatusmeldung = True

'Statusmeldungen, die einen Fehler melden ("Fehler ..."), zählen im Testlauf als Fehler
If LCase$(Left$(Trim$(strText), 6)) = "fehler" Then
   mlngFehler_Schritt = mlngFehler_Schritt + 1
   mlngFehler_gesamt = mlngFehler_gesamt + 1
   Call Protokoll("Fehler", "Statusmeldung: " & strText)
   Else
   Call Protokoll("Hinweis", "Statusmeldung: " & strText)
   End If

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Mail
' Beschreibung   : Wird vor jedem Versand einer E-Mail aufgerufen (Outlook-MailItem oder
'                  CDO.Message). Außerhalb des Testlaufs: Wahr, nichts wird verändert.
'                  Im Testlauf werden alle Empfänger (An, CC, BCC) auf die Testdomain aus
'                  Testlauf.ini (Maildomain=) umgeschrieben: vorname.nachname@example.org
'                  wird zu vorname.nachname@<Testdomain>. Die Mail kommt in das Protokoll.
'                  Falsch (nicht versenden): keine Maildomain eingetragen, keine Empfänger
'                  oder Höchstzahl je Lauf (Mails_max=, Standard 100) erreicht.
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_Mail(oMail As Object) As Boolean

Dim strDomain As String
Dim strAn As String
Dim strCC As String
Dim strBCC As String
Dim lngAnhänge As Long
Dim oEmpfänger As Object
Dim oEmpfänger_einzeln As Object
Dim strAdresse As String
Dim strKonto As String
Dim strAn_Datenbank As String
Dim strCC_Datenbank As String

On Error GoTo sprFehler

If Testlauf_aktiv() = False Then
   Testlauf_Mail = True
   Exit Function
   End If

'Outlook: die Adressen aus den Empfängern lesen (To/CC/BCC zeigen nach dem Auflösen nur
'Namen); CDO kennt keine Empfängerliste, dort gelten die Felder To, CC und BCC.
'Bewusst ohne Fehlermeldung: CDO.Message hat keine Eigenschaft Recipients
On Error Resume Next
Set oEmpfänger = oMail.Recipients
On Error GoTo sprFehler
If oEmpfänger Is Nothing Then
   strAn = CStr(oMail.To)
   strCC = CStr(oMail.CC)
   strBCC = CStr(oMail.BCC)
   Else
   For Each oEmpfänger_einzeln In oEmpfänger
       'Vor dem Auflösen ist Address leer, die eingetragene Adresse steht dann in Name
       strAdresse = CStr(oEmpfänger_einzeln.Address)
       If InStr(strAdresse, "@") = 0 Then strAdresse = CStr(oEmpfänger_einzeln.Name)
       Select Case oEmpfänger_einzeln.Type
              Case 2:    strCC = strCC & ";" & strAdresse
              Case 3:    strBCC = strBCC & ";" & strAdresse
              Case Else: strAn = strAn & ";" & strAdresse
              End Select
       Next oEmpfänger_einzeln
   'Falls Outlook keine Empfänger liefert, die Felder To, CC und BCC verwenden
   If Len(Replace(strAn & strCC & strBCC, ";", "")) = 0 Then
      strAn = CStr(oMail.To)
      strCC = CStr(oMail.CC)
      strBCC = CStr(oMail.BCC)
      End If
   End If
Set oEmpfänger_einzeln = Nothing
Set oEmpfänger = Nothing

strDomain = Ini_Wert("Maildomain", vbNullString)
strAn_Datenbank = Adressen_umschreiben(strAn, vbNullString)
strCC_Datenbank = Adressen_umschreiben(strCC, vbNullString)
strAn = Adressen_umschreiben(strAn, strDomain)
strCC = Adressen_umschreiben(strCC, strDomain)
strBCC = Adressen_umschreiben(strBCC, strDomain)

'Bewusst ohne Fehlermeldung: Die Zahl der Anhänge dient nur dem Protokoll
On Error Resume Next
lngAnhänge = oMail.Attachments.Count
strKonto = oMail.SendUsingAccount.DisplayName
On Error GoTo sprFehler

'Handbuch (Mails_speichern=ja): die Mail mit den Adressen aus der Datenbank (vor dem Umschreiben)
'als HTML-Datei im Laufordner ablegen
If LCase$(Ini_Wert("Mails_speichern", "nein")) = "ja" Then Call Mail_speichern(oMail, strAn_Datenbank, strCC_Datenbank, lngAnhänge)

Call Protokoll("Mail", "An: " & strAn & IIf(Len(strCC) > 0, " | CC: " & strCC, "") & _
               IIf(Len(strBCC) > 0, " | BCC: " & strBCC, "") & " | Betreff: " & CStr(oMail.Subject) & _
               " | Anhänge: " & lngAnhänge & IIf(Len(strKonto) > 0, " | Konto: " & strKonto, ""))

If Len(strDomain) = 0 Then
   Call Protokoll("Hinweis", "Mail nicht versendet: In Testlauf.ini ist keine Maildomain eingetragen")
   Exit Function
   End If
If Len(strAn & strCC & strBCC) = 0 Then
   Call Protokoll("Hinweis", "Mail nicht versendet: keine Empfänger")
   Exit Function
   End If
If mlngMails >= CLng(Val(Ini_Wert("Mails_max", "100"))) Then
   Call Protokoll("Hinweis", "Mail nicht versendet: Höchstzahl je Lauf (Mails_max) erreicht")
   Exit Function
   End If

oMail.To = strAn
oMail.CC = strCC
oMail.BCC = strBCC
mlngMails = mlngMails + 1
Testlauf_Mail = True

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Testlauf_Mail = False
Call Fehler("Testlauf_Modul", "Testlauf_Mail")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Mail_anzeigen
' Beschreibung   : Ersatz für oMail.Display (Outlook): zeigt die Mail an; im Testlauf wird
'                  sie stattdessen über Testlauf_Mail an die Testdomain gesendet (ein offenes
'                  Outlook-Fenster würde den Lauf aufhalten)
'---------------------------------------------------------------------------------------
'
Public Sub Mail_anzeigen(oMail As Object)

On Error GoTo sprFehler

If Testlauf_aktiv() = False Then
   oMail.Display
   ElseIf Testlauf_Mail(oMail) = True Then
   oMail.Send
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Mail_anzeigen")

End Sub




'Schreibt jede Adresse auf die Testdomain um (Trennzeichen ; oder ,; "Name <adresse>" wird
'zur reinen Adresse); ohne Domain bleibt nur die Liste der bereinigten Adressen
Private Function Adressen_umschreiben(ByVal strAdressen As String, strDomain As String) As String

Dim varTeile As Variant
Dim strAdresse As String
Dim strErgebnis As String
Dim intPos As Integer
Dim i As Integer

varTeile = Split(Replace(strAdressen, ",", ";"), ";")
For i = 0 To UBound(varTeile)
    strAdresse = Trim$(varTeile(i))
    intPos = InStr(strAdresse, "<")
    If intPos > 0 Then strAdresse = Mid$(strAdresse, intPos + 1)
    strAdresse = Trim$(Replace(strAdresse, ">", ""))
    intPos = InStr(strAdresse, "@")
    If intPos > 1 Then
       If Len(strDomain) > 0 Then strAdresse = Left$(strAdresse, intPos) & strDomain
       strErgebnis = strErgebnis & IIf(Len(strErgebnis) > 0, "; ", "") & strAdresse
       End If
    Next i

Adressen_umschreiben = strErgebnis

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Datei
' Beschreibung   : Ersatz für das Fenster zur Datei- bzw. Ordnerauswahl im Testlauf. Steht in
'                  der Spalte Antworten als nächste Antwort "Datei:<Name oder Pfad>", wird diese
'                  Datei genommen (ohne Laufwerk: im Ordner Testlauf\Dateien), sonst die erste
'                  passende Datei in Testlauf\Dateien (Filter z. B. "*.pdf;*.png"); bei
'                  bOrdner der Ordner Testlauf\Dateien\. Die Auswahl kommt in das Protokoll.
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_Datei(ByVal strFilter As String, Optional bOrdner As Boolean = False) As String

Dim strOrdner As String
Dim strAuswahl As String
Dim strDatei As String
Dim varFilter As Variant

On Error GoTo sprFehler

strOrdner = Testlauf_Ordner() & "\Dateien"

'Nur eine Antwort "Datei:..." nehmen, andere Antworten gehören zu späteren Meldungen
If mintAntwort <= UBound(mstrAntworten) Then
   If LCase$(Left$(Trim$(mstrAntworten(mintAntwort)), 6)) = "datei:" Then strAuswahl = Trim$(Mid$(Nächste_Antwort(), 7))
   End If

If Len(strAuswahl) > 0 Then
   If InStr(strAuswahl, ":") = 0 And Left$(strAuswahl, 2) <> "\\" Then strAuswahl = strOrdner & "\" & strAuswahl
   ElseIf bOrdner = True Then
   strAuswahl = strOrdner
   Else
   If Len(strFilter) = 0 Then strFilter = "*.*"
   For Each varFilter In Split(strFilter, ";")
       strDatei = Dir(strOrdner & "\" & Trim$(varFilter))
       If Len(strDatei) > 0 Then
          strAuswahl = strOrdner & "\" & strDatei
          Exit For
          End If
       Next varFilter
   End If

If bOrdner = True And Len(strAuswahl) > 0 And Right$(strAuswahl, 1) <> "\" Then strAuswahl = strAuswahl & "\"

If Len(strAuswahl) = 0 Then
   Call Protokoll("Hinweis", "Dateiauswahl: keine passende Datei (" & strFilter & ") in " & strOrdner)
   Else
   mlngMeldungen_gesamt = mlngMeldungen_gesamt + 1
   Call Protokoll("Eingabe", IIf(bOrdner, "Ordnerauswahl", "Dateiauswahl") & " -> '" & strAuswahl & "'")
   End If

Testlauf_Datei = strAuswahl

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Testlauf_Datei")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Kalender_PST
' Beschreibung   : Legt für den Testlauf ("Aktionen Kalender") die Outlook-Datendatei
'                  Testlauf\Dateien\Testlauf_Kalender.pst mit einem Kalender und Testterminen an:
'                    - Termin 10.02.2026 18:30-20:00, Ort, Kategorie "Feier", Teilnehmer
'                      sara.vorlage@example.org (Person 4009 der Testdaten)
'                    - ganztägig 14.-15.03.2026 mit der Kategorie "Testlauf Kategorie"
'                    - Serie ab 05.01.2026 montags und donnerstags 17:00-18:30, 6 Termine;
'                      08.01. fällt aus, 15.01. auf 19:00-20:30 verschoben (neuer Titel)
'                    - ein alter Termin (01.06.2025), der vor dem Zeitraum des Imports liegt
'                  Danach wird die Datei wieder aus Outlook herausgenommen; der Import bindet
'                  sie selbst ein. Kann die alte Datei nicht gelöscht werden (Outlook hält sie
'                  noch), wird sie weiterverwendet.
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_Kalender_PST() As Boolean

On Error GoTo sprFehler

Dim oNS As Object
Dim oStore As Object
Dim oOrdner As Object
Dim oUnterordner As Object
Dim oTermin As Object
Dim oMuster As Object
Dim oVorkommen As Object
Dim strDatei As String

strDatei = Testlauf_Ordner() & "\Dateien"
If Len(Dir(strDatei, vbDirectory)) = 0 Then MkDir strDatei
strDatei = strDatei & "\Testlauf_Kalender.pst"

Set oNS = Outlook_öffnen.GetNamespace("MAPI")

'Datei aus einem früheren Lauf entfernen
Call Kalender_PST_entfernen(oNS, strDatei)
If Len(Dir(strDatei)) > 0 Then
   'Bewusst ohne Fehlermeldung: Outlook gibt die Datei manchmal erst später frei
   On Error Resume Next
   Kill strDatei
   On Error GoTo sprFehler
   If Len(Dir(strDatei)) > 0 Then
      Call Protokoll("Hinweis", "Testlauf_Kalender.pst ist noch in Gebrauch und wird weiterverwendet")
      Testlauf_Kalender_PST = True
      Exit Function
      End If
   End If

'Neue Datendatei anlegen und einen Kalenderordner darin suchen oder anlegen
oNS.AddStoreEx strDatei, 2                                       '2 = olStoreUnicode
Set oStore = Kalender_PST_Store(oNS, strDatei)
If oStore Is Nothing Then Err.Raise vbObjectError + 1, , "Die Datei " & strDatei & " konnte nicht in Outlook eingebunden werden."

For Each oUnterordner In oStore.GetRootFolder.Folders
    If oUnterordner.DefaultItemType = 1 Then                     '1 = olAppointmentItem
       Set oOrdner = oUnterordner
       Exit For
       End If
    Next oUnterordner
If oOrdner Is Nothing Then Set oOrdner = oStore.GetRootFolder.Folders.Add("Testlauf Kalender", 9)   '9 = olFolderCalendar


'Termin mit Uhrzeit, Ort, Kategorie und Teilnehmer
Set oTermin = oOrdner.Items.Add(1)
With oTermin
     .Subject = "Testlauf Outlook Termin"
     .Start = DateSerial(2026, 2, 10) + TimeSerial(18, 30, 0)
     .End = DateSerial(2026, 2, 10) + TimeSerial(20, 0, 0)
     .Location = "Gemeindehaus"
     .Body = "Termin aus der Testdatei des Testlaufs"
     .Categories = "Feier"
     .MeetingStatus = 1                                          '1 = olMeeting, damit die Teilnehmer gespeichert werden
     .Recipients.Add "sara.vorlage@example.org"
     .Recipients.ResolveAll
     .Save
     End With

'Ganztägiger Termin über zwei Tage mit einer Kategorie, die es im Katalog nicht gibt
Set oTermin = oOrdner.Items.Add(1)
With oTermin
     .Subject = "Testlauf Outlook ganztägig"
     .AllDayEvent = True
     .Start = DateSerial(2026, 3, 14)
     .End = DateSerial(2026, 3, 16)
     .Categories = "Testlauf Kategorie"
     .Save
     End With

'Serie: montags und donnerstags, 6 Termine
Set oTermin = oOrdner.Items.Add(1)
With oTermin
     .Subject = "Testlauf Outlook Serie"
     .Start = DateSerial(2026, 1, 5) + TimeSerial(17, 0, 0)
     .End = DateSerial(2026, 1, 5) + TimeSerial(18, 30, 0)
     .Location = "Jugendraum"
     End With
Set oMuster = oTermin.GetRecurrencePattern
With oMuster
     .RecurrenceType = 1                                         '1 = olRecursWeekly
     .DayOfWeekMask = 2 + 16                                     'Montag und Donnerstag
     .Interval = 1
     .PatternStartDate = DateSerial(2026, 1, 5)
     .Occurrences = 6
     End With
oTermin.Save

'Ausnahmen: 08.01. fällt aus, 15.01. wird verschoben
Set oMuster = oTermin.GetRecurrencePattern
Set oVorkommen = oMuster.GetOccurrence(DateSerial(2026, 1, 8) + TimeSerial(17, 0, 0))
oVorkommen.Delete
Set oVorkommen = oMuster.GetOccurrence(DateSerial(2026, 1, 15) + TimeSerial(17, 0, 0))
With oVorkommen
     .Subject = "Testlauf Outlook Serie verschoben"
     .Start = DateSerial(2026, 1, 15) + TimeSerial(19, 0, 0)
     .End = DateSerial(2026, 1, 15) + TimeSerial(20, 30, 0)
     .Save
     End With

'Alter Termin vor dem Zeitraum des Imports
Set oTermin = oOrdner.Items.Add(1)
With oTermin
     .Subject = "Testlauf Outlook alt"
     .Start = DateSerial(2025, 6, 1) + TimeSerial(10, 0, 0)
     .End = DateSerial(2025, 6, 1) + TimeSerial(11, 0, 0)
     .Save
     End With

'Datei wieder aus Outlook herausnehmen
Set oVorkommen = Nothing
Set oMuster = Nothing
Set oTermin = Nothing
Set oOrdner = Nothing
Set oUnterordner = Nothing
Set oStore = Nothing
Call Kalender_PST_entfernen(oNS, strDatei)
Set oNS = Nothing

Testlauf_Kalender_PST = True

Exit Function

sprFehler:
Testlauf_Kalender_PST = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Testlauf_Kalender_PST")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Dialog_öffnen
' Beschreibung   : Ersatz für DoCmd.OpenForm ... acDialog. Außerhalb des Testlaufs unverändert
'                  (das Programm wartet, bis das Fenster geschlossen ist). Im Testlauf öffnet
'                  sich das Fenster normal; die nächste Antwort aus dem Raster ist die
'                  Schaltfläche, die geklickt wird (z. B. "Button_OK"), ohne Antwort wird das
'                  Fenster geschlossen. Handbuch (Meldungsbilder=ja): vorher wird das Fenster
'                  aufgenommen (<Bild des Schritts>_Dialog<n>.png).
'---------------------------------------------------------------------------------------
'
Public Sub Dialog_öffnen(strFormular As String, Optional intDatenmodus As Integer = acFormEdit, _
                         Optional ByVal varOpenArgs As Variant)

Dim strAntwort As String

On Error GoTo sprFehler

If IsMissing(varOpenArgs) Then varOpenArgs = Null

If Testlauf_aktiv() = False Then
   DoCmd.OpenForm strFormular, acNormal, , , intDatenmodus, acDialog, varOpenArgs
   Exit Sub
   End If

DoCmd.OpenForm strFormular, acNormal, , , intDatenmodus, acWindowNormal, varOpenArgs
If Meldungsbilder_aktiv() = True And Len(mstrBild_Schritt) > 0 Then Call Dialogbild(strFormular)
strAntwort = Nächste_Antwort()
mlngMeldungen_gesamt = mlngMeldungen_gesamt + 1
Call Protokoll("Eingabe", "Fenster " & strFormular & " -> " & IIf(Len(strAntwort) > 0, strAntwort, "schließen"))
If Len(strAntwort) > 0 Then CallByName Forms(strFormular), strAntwort & "_Click", VbMethod
If isloaded(strFormular) = True Then DoCmd.Close acForm, strFormular, acSaveNo

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Dialog_öffnen")

End Sub




'Fenstermodus für Berichte und Formulare, die sonst als Dialog das Programm anhalten:
'im Testlauf normal, sonst acDialog
Public Function Fenstermodus() As Integer

Fenstermodus = IIf(Testlauf_aktiv() = True, acWindowNormal, acDialog)

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Programm_starten
' Beschreibung   : Ersatz für Shell: startet ein externes Programm; im Testlauf wird der
'                  Aufruf nur protokolliert
'---------------------------------------------------------------------------------------
'
Public Sub Programm_starten(strAufruf As String, Optional intFenster As VbAppWinStyle = vbNormalFocus)

On Error GoTo sprFehler

If Testlauf_aktiv() = True Then
   Call Protokoll("Hinweis", "Programmaufruf im Testlauf nicht ausgeführt: " & strAufruf)
   Else
   Shell strAufruf, intFenster
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Programm_starten")

End Sub



Public Sub Testlauf_Fehler(strModul As String, strRoutine As String, lngNummer As Long, _
                           strBeschreibung As String, Optional strBemerkungen As String)

mlngFehler_Schritt = mlngFehler_Schritt + 1
mlngFehler_gesamt = mlngFehler_gesamt + 1

Call Protokoll("Fehler", strModul & "." & strRoutine & ": " & lngNummer & " " & strBeschreibung & _
               IIf(Len(strBemerkungen) > 0, " (" & strBemerkungen & ")", ""))

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Nacht
' Beschreibung   : Für das Makro "Testlauf" (Windows-Aufgabenplanung): meldet den Benutzer
'                  aus Testlauf.ini an, startet bzw. setzt den Testlauf fort und beendet
'                  Access auf Wunsch (Beenden=ja)
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_Nacht() As Boolean

Dim intBenutzer_ID As Integer
Dim strKennwort As String

On Error GoTo sprFehler


If isloaded("Hauptmenü") = False Then

   intBenutzer_ID = CInt(Val(Ini_Wert("Benutzer_ID", "1")))
   strKennwort = Ini_Wert("Kennwort", "")

   'Die Anmeldung stellt die Verbindung zur Datenbank her
   If isloaded("Datenbankanmeldung") = False Then DoCmd.OpenForm "Datenbankanmeldung"

   If Kennwort_prüfen(strKennwort, SPLookup("Benutzer_Kennwort", "Benutzer", "Benutzer_ID=" & intBenutzer_ID)) = False Then
      Call Datei_schreiben(Testlauf_Ordner() & "\Anmeldung_fehlgeschlagen.txt", Format(Now, "dd.mm.yyyy hh:nn") & _
                           " Benutzer_ID " & intBenutzer_ID & ": Kennwort aus Testlauf.ini passt nicht")
      GoTo sprEnde
      End If

   'Meldungen beim Start ebenfalls nicht anzeigen
   TempVars.Add "Testlauf", True
   DoCmd.Close acForm, "Datenbankanmeldung", acSaveNo
   Call Datenbankstart(intBenutzer_ID)

   End If


Testlauf_Nacht = Testlauf_starten(False)


sprEnde:
If LCase$(Ini_Wert("Beenden", "nein")) = "ja" Then Application.Quit acQuitSaveNone

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Testlauf_Nacht")
Resume sprEnde

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_starten
' Beschreibung   : Führt das Raster Schritt für Schritt aus. Ohne bNeu wird ein nicht
'                  abgeschlossener Lauf nach dem letzten erledigten Schritt fortgesetzt.
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_starten(Optional bNeu As Boolean = False, Optional strBereich As String = vbNullString) As Boolean

Dim strOrdner As String
Dim strRaster As String
Dim strZeile As String
Dim varSpalte As Variant
Dim intDatei As Integer
Dim lngStart As Long
Dim lngWarten As Long
Dim lngSchritte As Long
Dim dBeginn As Date
Dim lngAbbruch As Long
Dim lngNeustart As Long
Dim lngNachholen As Long
Dim strAblehnung As String

On Error GoTo sprFehler


If isloaded("Hauptmenü") = False Then
   Call Meldung("Bitte zuerst anmelden: Der Testlauf beginnt im Hauptmenü.", vbExclamation, "Testlauf")
   Exit Function
   End If

strOrdner = Testlauf_Ordner()

'Schutz echter Daten (siehe Modulkopf)
strAblehnung = Testlauf_Freigabe()
If Len(strAblehnung) > 0 Then
   Call Datei_schreiben(strOrdner & "\Testlauf_abgelehnt.txt", Format(Now, "dd.mm.yyyy hh:nn") & " " & strAblehnung)
   If Testlauf_aktiv() = False Then Call Meldung(strAblehnung, vbExclamation, "Testlauf")
   Exit Function
   End If

strRaster = Ini_Wert("Raster", strOrdner & "\Testraster.csv")
If Len(Dir(strRaster)) = 0 Then
   Call Meldung("Das Raster wurde nicht gefunden:" & vbCrLf & strRaster, vbExclamation, "Testlauf")
   Exit Function
   End If


'Lauf bestimmen: offenen Lauf fortsetzen oder neuen Ordner anlegen
mstrLaufordner = vbNullString
If bNeu = False Then mstrLaufordner = Offener_Lauf(strOrdner)
If Len(mstrLaufordner) > 0 Then
   lngStart = Val(Datei_lesen(mstrLaufordner & "\Stand.txt"))
   lngAbbruch = Val(Datei_lesen(mstrLaufordner & "\Laufend.txt"))
   Else
   mstrLaufordner = strOrdner & "\Lauf_" & Format(Now, "yyyy-mm-dd_hhnn")
   If Len(Dir(mstrLaufordner, vbDirectory)) = 0 Then MkDir mstrLaufordner
   End If

mstrProtokoll = mstrLaufordner & "\Protokoll.csv"
If Len(Dir(mstrProtokoll)) = 0 Then Call Zeile_anhängen(mstrProtokoll, "Zeit;Nr;Bereich;Formular;Aktion;Ergebnis;Text;Bild")

lngWarten = CLng(Val(Ini_Wert("Wartezeit_ms", "800")))
mlngFehler_gesamt = 0
mlngMeldungen_gesamt = 0
mlngMails = 0
dBeginn = Now

If Testlauf_aktiv() = False Then TempVars.Add "Testlauf", True

mlngNr = lngStart
mstrBereich = "Testlauf"
mstrFormular = vbNullString
mstrAktion = vbNullString
Call Protokoll("Start", IIf(lngStart > 0, "Fortsetzung nach Schritt " & lngStart, "Neuer Lauf") & ", Raster " & strRaster)

'Handbuch: Navigationsbereich ausblenden, wie bei Benutzern ohne Entwicklerrecht
If Meldungsbilder_aktiv() = True Then Call Navigationsbereich_ausblenden

'Der letzte Lauf endete während eines Schritts (Access abgestürzt oder beendet): diesen
'Schritt als Absturz vermerken (getrennt von den Fehlern) und überspringen, damit der Lauf
'nicht erneut dort hängen bleibt
If lngAbbruch > lngStart Then
   mlngNr = lngAbbruch
   Call Protokoll("Absturz", "Abbruch während dieses Schritts (Access abgestürzt oder beendet); Schritt wird übersprungen")
   lngStart = lngAbbruch
   Call Datei_schreiben(mstrLaufordner & "\Stand.txt", CStr(lngStart))
   End If

'Dateien aus Testlauf\Dateien\Vorlagen (z. B. Wordvorlage des externen Freizeittickets)
'in den Ordner Vorlagen neben dem Frontend kopieren, falls sie dort fehlen
Call Vorlagen_bereitstellen(strOrdner & "\Dateien\Vorlagen", Application.CurrentProject.Path & "\Vorlagen")

'Beim Fortsetzen das zuletzt geöffnete Menü neu öffnen (nach einem Neustart von Access ist
'es geschlossen); der abgebrochene Schritt selbst wird dabei nicht wiederholt
If lngStart > 0 Then
   lngNeustart = Wiedereinstieg(strRaster, lngStart)
   If lngNeustart < lngStart Then
      Call Protokoll("Hinweis", "Menü wird ab Schritt " & lngNeustart + 1 & " neu geöffnet (nur Öffnen, Reiter und Vorgaben)")
      lngNachholen = lngStart
      lngStart = lngNeustart
      End If
   End If


'Raster abarbeiten
intDatei = FreeFile
Open strRaster For Input As #intDatei
If Not EOF(intDatei) Then Line Input #intDatei, strZeile     'Kopfzeile

Do While Not EOF(intDatei)
   Line Input #intDatei, strZeile
   If Len(Trim$(strZeile)) > 0 Then
      varSpalte = Split(strZeile & ";;;;;;;;;;;;", ";")
      'Beim Fortsetzen bis zum letzten erledigten Schritt nur das Menü wieder öffnen (Öffnen, Reiter,
      'Vorgaben), keine Klicks oder Eingaben wiederholen (sonst z. B. doppelte Mails)
      If Val(varSpalte(0)) <= lngNachholen Then
         If varSpalte(3) <> "Prozedur" And varSpalte(3) <> "Formular" And varSpalte(3) <> "Reiter" And _
            varSpalte(3) <> "Wert" Then varSpalte(0) = "0"
         End If
      If Val(varSpalte(0)) > lngStart And Val(varSpalte(0)) <> lngAbbruch And _
         (Len(strBereich) = 0 Or varSpalte(1) Like strBereich) Then
         Call Datei_schreiben(mstrLaufordner & "\Laufend.txt", CStr(Val(varSpalte(0))))
         Call Schritt_ausführen(varSpalte, lngWarten)
         Call Datei_schreiben(mstrLaufordner & "\Stand.txt", CStr(Val(varSpalte(0))))
         lngSchritte = lngSchritte + 1
         End If
      End If
   Loop

Close #intDatei
intDatei = 0


mstrBereich = "Testlauf"
mstrFormular = vbNullString
mstrAktion = vbNullString
'Summen über den ganzen Lauf aus dem Protokoll (auch vor einem Neustart nach Absturz)
Call Protokoll_zählen
Call Protokoll("Ende", lngSchritte & " Schritte in " & Format(Now - dBeginn, "hh:nn:ss") & ", " & _
               mlngFehler_gesamt & " Schritte mit Fehlern, " & mlngAbstürze_gesamt & " Abstürze, " & mlngMeldungen_gesamt & " Meldungen")
Call Übersicht_erstellen
Call Datei_schreiben(mstrLaufordner & "\Fertig.txt", Format(Now, "dd.mm.yyyy hh:nn:ss"))

TempVars.Remove "Testlauf"
Testlauf_starten = True

Exit Function

sprFehler:
If intDatei > 0 Then Close #intDatei
TempVars.Remove "Testlauf"
Testlauf_starten = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Testlauf_starten")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Bild
' Beschreibung   : Speichert ein Fenster als PNG (PrintWindow, sonst Bildschirm): das
'                  angegebene Fenster, sonst bei Bildausschnitt=Formular das aktive Formular
'                  bzw. die aktive Berichtsvorschau, sonst (und mit bAnwendung) das
'                  Access-Fenster
'---------------------------------------------------------------------------------------
'
Public Function Testlauf_Bild(ByVal strDatei As String, Optional ByVal lngFenster As LongPtr = 0, _
                              Optional ByVal bAnwendung As Boolean = False) As Boolean

Dim udtRechteck As Rechteck
Dim udtPNG As Klassenkennung
Dim frmAktiv As Object
Dim lngBildschirm As LongPtr
Dim lngSpeicher As LongPtr
Dim lngBitmap As LongPtr
Dim lngAlt As LongPtr
Dim lngBild As LongPtr
Dim lngBreite As Long
Dim lngHöhe As Long

On Error GoTo sprFehler


DoEvents
If lngFenster = 0 Then
   lngFenster = Application.hWndAccessApp
   If bAnwendung = False And Bildausschnitt_Formular() = True Then
      Set frmAktiv = Aktives_Objekt()
      If Not frmAktiv Is Nothing Then lngFenster = frmAktiv.hWnd
      Set frmAktiv = Nothing
      End If
   End If
If GetWindowRect(lngFenster, udtRechteck) = 0 Then Exit Function
lngBreite = udtRechteck.Rechts - udtRechteck.Links
lngHöhe = udtRechteck.Unten - udtRechteck.Oben
If lngBreite <= 0 Or lngHöhe <= 0 Then Exit Function

lngBildschirm = GetDC(0)
lngSpeicher = CreateCompatibleDC(lngBildschirm)
lngBitmap = CreateCompatibleBitmap(lngBildschirm, lngBreite, lngHöhe)
lngAlt = SelectObject(lngSpeicher, lngBitmap)

If PrintWindow(lngFenster, lngSpeicher, PW_RENDERFULLCONTENT) = 0 Then
   Call BitBlt(lngSpeicher, 0, 0, lngBreite, lngHöhe, lngBildschirm, udtRechteck.Links, udtRechteck.Oben, SRCCOPY)
   End If
Call SelectObject(lngSpeicher, lngAlt)

'GDI+ läuft für die ganze Sitzung (GDIplus_bereit), kein Beenden nach jedem Bild
If GDIplus_bereit() = True Then
   If GdipCreateBitmapFromHBITMAP(lngBitmap, 0, lngBild) = 0 Then
      Call CLSIDFromString(StrPtr(PNG_FORMAT), udtPNG)
      Testlauf_Bild = (GdipSaveImageToFile(lngBild, StrPtr(strDatei), udtPNG, 0) = 0)
      Call GdipDisposeImage(lngBild)
      End If
   End If

Call DeleteObject(lngBitmap)
Call DeleteDC(lngSpeicher)
Call ReleaseDC(0, lngBildschirm)

Exit Function

sprFehler:
Testlauf_Bild = False
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Testlauf_Bild")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Schritt_ausführen
' Beschreibung   : Ein Schritt des Rasters. Bewusst ohne Fehlerfenster: Laufzeitfehler
'                  werden protokolliert, danach geht der Testlauf mit dem Screenshot weiter.
'---------------------------------------------------------------------------------------
'
Private Sub Schritt_ausführen(varSpalte As Variant, lngWarten As Long)

Dim strAktion As String
Dim strBild As String
Dim strText As String

On Error GoTo sprFehler


mlngNr = Val(varSpalte(0))
mstrBereich = CStr(varSpalte(1))
mstrFormular = CStr(varSpalte(2))
strAktion = CStr(varSpalte(3))
mstrAktion = strAktion
mlngFehler_Schritt = 0
mbKein_Bild = False
mbStatusmeldung = False
mstrBild_Schritt = CStr(varSpalte(9))
mintMeldungsbilder = 0
mintMails_Schritt = 0
Call Antworten_setzen(CStr(varSpalte(8)))

strText = Trim$(strAktion & " " & varSpalte(4) & " " & varSpalte(6) & " " & varSpalte(7))

If LCase$(Trim$(CStr(varSpalte(10)))) = "nein" Then
   Call Protokoll("übersprungen", strText & IIf(Len(varSpalte(11)) > 0, " - " & varSpalte(11), ""))
   Exit Sub
   End If


Select Case strAktion

       Case "Prozedur", "Bericht"
            Call Prozedur_aufrufen(CStr(varSpalte(4)), CStr(varSpalte(5)))

       Case "Formular"
            DoCmd.OpenForm mstrFormular, acNormal

       Case "Klick"
            Call Schaltfläche_klicken(mstrFormular, CStr(varSpalte(6)), CStr(varSpalte(4)))

       Case "Wert"
            Call Feld_setzen(mstrFormular, CStr(varSpalte(6)), Wert_auflösen(CStr(varSpalte(7))), False)

       Case "Eingabe"
            Call Feld_setzen(mstrFormular, CStr(varSpalte(6)), Wert_auflösen(CStr(varSpalte(7))), True)

       Case "Prüfen"
            Call Wert_prüfen(CStr(varSpalte(4)), CStr(varSpalte(6)), Wert_auflösen(CStr(varSpalte(5))), Wert_auflösen(CStr(varSpalte(7))))

       Case "Reiter"
            Call Reiter_zeigen(mstrFormular, CStr(varSpalte(6)), CInt(Val(varSpalte(7))))

       Case "Schließen"
            If varSpalte(6) = "Berichte" Then
               Call Berichte_schließen
               ElseIf isloaded(mstrFormular) = True Then
               DoCmd.Close acForm, mstrFormular, acSaveNo
               End If

       Case "Warten"
            Call Warten(CLng(Val(varSpalte(7))))

       Case "Menüband"
            'Reiter des Menübands zeigen (Wert = ID des Reiters, z. B. tab_ver1); Bild des Access-Fensters
            gobjRibbon.ActivateTab CStr(varSpalte(7))

       Case "Webseite"
            Call Webseite_prüfen(CStr(Wert_auflösen(CStr(varSpalte(5)))), CStr(varSpalte(7)))

       Case "Webformular"
            Call Webformular_senden(CStr(Wert_auflösen(CStr(varSpalte(5)))), CStr(varSpalte(7)))

       Case "Bild"
            'Formular der Zeile nach vorn holen, damit es aufgenommen wird (z. B. nach einem Klick in einem anderen Formular)
            If isloaded(mstrFormular) = True Then Forms(mstrFormular).SetFocus

       Case Else
            Call Protokoll("Fehler", "Unbekannte Aktion: " & strAktion)

       End Select


sprBild:
Call Warten(lngWarten)

If Len(varSpalte(9)) > 0 And mbKein_Bild = False Then
   If Testlauf_Bild(mstrLaufordner & "\" & varSpalte(9), 0, (strAktion = "Menüband")) = True Then
      strBild = CStr(varSpalte(9))
      If Bildausschnitt_Formular() = True And strAktion <> "Menüband" Then Call Steuerelemente_aktiv(strBild)
      Else
      Call Protokoll("Fehler", "Screenshot konnte nicht gespeichert werden")
      End If
   'Handbuch: Statusmeldung des Schritts mit dem Menüband (Access-Fenster)
   If mbStatusmeldung = True And Meldungsbilder_aktiv() = True Then
      If Testlauf_Bild(mstrLaufordner & "\" & Bildname_ohne_Endung() & "_Status.png", 0, True) = True Then
         Call Protokoll("Hinweis", "Statusmeldung aufgenommen", Bildname_ohne_Endung() & "_Status.png")
         End If
      End If
   End If
mstrBild_Schritt = vbNullString

Call Protokoll(IIf(mlngFehler_Schritt > 0, "Fehler", "OK"), strText, strBild)

Exit Sub

sprFehler:
mlngFehler_Schritt = mlngFehler_Schritt + 1
mlngFehler_gesamt = mlngFehler_gesamt + 1
Call Protokoll("Fehler", "Laufzeitfehler " & Err.Number & ": " & Err.Description)
Resume sprBild

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Prozedur_aufrufen
' Beschreibung   : Application.Run mit den Parametern aus dem Raster (mit | getrennt);
'                  ganze Zahlen werden als Zahl übergeben, alles andere als Text
'---------------------------------------------------------------------------------------
'
Private Sub Prozedur_aufrufen(strProzedur As String, strParameter As String)

Dim varP(9) As Variant
Dim varTeile As Variant
Dim i As Integer
Dim intAnzahl As Integer

If Len(strParameter) > 0 Then
   varTeile = Split(strParameter, "|")
   intAnzahl = UBound(varTeile) + 1
   If intAnzahl > 10 Then intAnzahl = 10
   For i = 0 To intAnzahl - 1
       If varTeile(i) Like "{*}" Then varTeile(i) = CStr(Wert_auflösen(CStr(varTeile(i))))
       If varTeile(i) = "Nothing" Then
          Set varP(i) = Nothing
          ElseIf varTeile(i) Like "#*" Or varTeile(i) Like "-#*" Then
          If IsNumeric(varTeile(i)) And InStr(varTeile(i), ",") = 0 And InStr(varTeile(i), ".") = 0 Then
             varP(i) = CLng(varTeile(i))
             Else
             varP(i) = CStr(varTeile(i))
             End If
          Else
          varP(i) = CStr(varTeile(i))
          End If
       Next i
   End If

Select Case intAnzahl
       Case 0: Application.Run strProzedur
       Case 1: Application.Run strProzedur, varP(0)
       Case 2: Application.Run strProzedur, varP(0), varP(1)
       Case 3: Application.Run strProzedur, varP(0), varP(1), varP(2)
       Case 4: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3)
       Case 5: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4)
       Case 6: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4), varP(5)
       Case 7: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4), varP(5), varP(6)
       Case 8: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4), varP(5), varP(6), varP(7)
       Case 9: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4), varP(5), varP(6), varP(7), varP(8)
       Case Else: Application.Run strProzedur, varP(0), varP(1), varP(2), varP(3), varP(4), varP(5), varP(6), varP(7), varP(8), varP(9)
       End Select

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Schaltfläche_klicken
' Beschreibung   : Löst das Klick-Ereignis einer Schaltfläche aus wie ein Benutzer; die
'                  Klick-Ereignisse der Formulare sind dafür öffentlich. Ist die Schaltfläche
'                  ausgeblendet oder gesperrt, wird sie wie bei einem Benutzer nicht ausgelöst.
'---------------------------------------------------------------------------------------
'
Private Sub Schaltfläche_klicken(strFormular As String, strSchaltfläche As String, strEreignis As String)

Dim frm As Form
Dim strName As String
Dim lngFehler As Long
Dim strFehler As String

'Schaltfläche in einem Unterformular: "Unterformular.Schaltfläche"
Set frm = Formular_zum_Pfad(strFormular, strSchaltfläche, strName)

If Len(strName) > 0 Then
   If Schaltfläche_bedienbar(frm, strName) = False Then
      Call Protokoll("Hinweis", "Schaltfläche '" & strSchaltfläche & "' ist ausgeblendet oder gesperrt")
      mbKein_Bild = True
      Exit Sub
      End If
   'Wie bei einem Klick den Fokus auf die Schaltfläche setzen (manche Ereignisse fragen das
   'aktive Steuerelement ab, z. B. die Suchtreffer im Hauptmenü)
   Call Fokus_setzen(strFormular, strSchaltfläche)
   End If

'Bewusst ohne Fehlermeldung an dieser Stelle: Schließt das Ereignis sein eigenes Unterformular
'(z. B. "Neu" in den Suchtreffern), meldet Access danach Fehler 2465, obwohl alles gelaufen ist
Call Ereignis_aufrufen(frm, strEreignis, lngFehler, strFehler)
Set frm = Nothing

If lngFehler = 2465 And InStr(strSchaltfläche, ".") > 0 Then
   Call Protokoll("Hinweis", "Das Unterformular wurde durch den Klick geschlossen")
   ElseIf lngFehler <> 0 And isloaded(strFormular) = False Then
   'Das Ereignis hat sein eigenes Formular geschlossen (z. B. "Weiter" im Import Menü öffnet das
   'Anmeldemenü); Access meldet danach einen Fehler, obwohl alles gelaufen ist
   Call Protokoll("Hinweis", "Das Formular wurde durch den Klick geschlossen (Fehler " & lngFehler & " danach übergangen)")
   ElseIf lngFehler <> 0 Then
   Err.Raise lngFehler, , strFehler
   End If

End Sub


Private Sub Ereignis_aufrufen(frm As Form, strEreignis As String, lngFehler As Long, strFehler As String)

'Bewusst ohne Fehlermeldung: Der Aufrufer wertet den Fehler aus
On Error Resume Next
CallByName frm, strEreignis, VbMethod
lngFehler = Err.Number
strFehler = Err.Description

End Sub


Private Sub Fokus_setzen(strFormular As String, strPfad As String)

'Fokus wie bei einem Mausklick: Formular, ggf. Unterformular-Steuerelemente, Schaltfläche
Dim varTeile As Variant
Dim frm As Form
Dim i As Integer

'Bewusst ohne Fehlermeldung: Der Fokus ist nur eine Annäherung an den Klick des Benutzers
On Error Resume Next
Set frm = Forms(strFormular)
frm.SetFocus
varTeile = Split(strPfad, ".")
For i = 0 To UBound(varTeile)
    frm.Controls(varTeile(i)).SetFocus
    If i < UBound(varTeile) Then Set frm = frm.Controls(varTeile(i)).Form
    Next i
Set frm = Nothing

End Sub


Private Function Formular_zum_Pfad(strFormular As String, strPfad As String, strName As String) As Form

'"Feld" bzw. "Unterformular.Feld" (auch mehrstufig) -> Formular des Feldes, strName = Feld
Dim varTeile As Variant
Dim i As Integer
Dim frm As Form

Set frm = Forms(strFormular)
varTeile = Split(strPfad, ".")
strName = vbNullString
If UBound(varTeile) >= 0 Then
   For i = 0 To UBound(varTeile) - 1
       Set frm = frm.Controls(varTeile(i)).Form
       Next i
   strName = varTeile(UBound(varTeile))
   End If

Set Formular_zum_Pfad = frm

End Function


Private Sub Feld_setzen(strFormular As String, strPfad As String, varWert As Variant, bAktualisierung As Boolean)

'Setzt ein Feld wie eine Auswahl bzw. Eingabe des Benutzers; mit bAktualisierung wird danach
'das Ereignis "Nach Aktualisierung" des Feldes ausgeführt (falls vorhanden)
Dim frm As Form
Dim strName As String

Set frm = Formular_zum_Pfad(strFormular, strPfad, strName)
'Wie bei einer Eingabe zuerst in das Feld gehen (Ereignisse fragen das aktive Steuerelement ab)
If bAktualisierung = True Then Call Fokus_setzen(strFormular, strPfad)
frm.Controls(strName).Value = varWert
If bAktualisierung = True Then Call Ereignis_ausführen(frm, strName & "_AfterUpdate")

Set frm = Nothing

End Sub


Private Sub Ereignis_ausführen(frm As Form, strEreignis As String)

'Bewusst ohne Fehlermeldung: Nicht jedes Feld hat ein Ereignis "Nach Aktualisierung" (Fehler 438,
'bei Formularen meldet Access 2465);
'andere Fehler im Ereignis meldet dessen eigene Fehlerbehandlung
On Error Resume Next
CallByName frm, strEreignis, VbMethod
If Err.Number <> 0 And Err.Number <> 438 And Err.Number <> 2465 Then
   Call Protokoll("Fehler", strEreignis & ": " & Err.Number & " " & Err.Description)
   mlngFehler_Schritt = mlngFehler_Schritt + 1
   mlngFehler_gesamt = mlngFehler_gesamt + 1
   End If

End Sub


Private Sub Wert_prüfen(strTabelle As String, strFeld As String, varKriterium As Variant, varErwartet As Variant)

'Prüft einen gespeicherten Wert: SPLookup(Feld, Tabelle, Kriterium) muss den erwarteten Wert liefern
Dim varIst As Variant

varIst = SPLookup(strFeld, strTabelle, Nz(varKriterium, ""))
If Nz(CStr(Nz(varIst, "")), "") = Nz(CStr(Nz(varErwartet, "")), "") Then
   Call Protokoll("Prüfung", strTabelle & "." & strFeld & " = '" & Nz(varIst, "") & "' wie erwartet")
   Else
   Call Protokoll("Fehler", "Prüfung " & strTabelle & "." & strFeld & " (" & Nz(varKriterium, "") & "): erwartet '" & _
                  Nz(varErwartet, "") & "', gefunden '" & Nz(varIst, "") & "'")
   mlngFehler_Schritt = mlngFehler_Schritt + 1
   mlngFehler_gesamt = mlngFehler_gesamt + 1
   End If

End Sub


Private Function Schaltfläche_bedienbar(frm As Form, strSchaltfläche As String) As Boolean

Dim objElement As Object

'Bewusst ohne Fehlermeldung: Ohne Steuerelement gleichen Namens (Ereignis eines anderen
'Steuerelements) wird das Ereignis trotzdem ausgelöst
On Error Resume Next
Schaltfläche_bedienbar = True
Set objElement = frm.Controls(strSchaltfläche)
If Err.Number <> 0 Then Exit Function

'Wie bei einem Benutzer: nur sichtbare, freigegebene Schaltflächen, die nicht auf einem
'ausgeblendeten Reiter oder in einem ausgeblendeten Register liegen
If objElement.Visible = False Or objElement.Enabled = False Then Schaltfläche_bedienbar = False
Set objElement = objElement.Parent
Do While Err.Number = 0 And Not (TypeOf objElement Is Form)
   If objElement.Visible = False Then
      Schaltfläche_bedienbar = False
      Exit Do
      End If
   Set objElement = objElement.Parent
   Loop

Set objElement = Nothing

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Reiter_zeigen
' Beschreibung   : Zeigt eine Seite eines Registers; SetFocus löst wie ein Klick das
'                  Ereignis "Bei Änderung" aus, sonst wird nur der Wert gesetzt
'---------------------------------------------------------------------------------------
'
Private Sub Reiter_zeigen(strFormular As String, strRegister As String, intSeite As Integer)

Dim ctlRegister As Control

Set ctlRegister = Forms(strFormular).Controls(strRegister)

If ctlRegister.Pages(intSeite).Visible = False Then
   Call Protokoll("Hinweis", "Reiter '" & ctlRegister.Pages(intSeite).Caption & "' ist ausgeblendet")
   mbKein_Bild = True
   Exit Sub
   End If

If Seite_fokussieren(Forms(strFormular), ctlRegister, intSeite) = False Then ctlRegister.Value = intSeite

Set ctlRegister = Nothing

End Sub


Private Function Seite_fokussieren(frm As Form, ctlRegister As Control, intSeite As Integer) As Boolean

'Bewusst ohne Fehlermeldung: SetFocus ist nicht immer möglich (z. B. Formular ohne Fokus);
'dann setzt der Aufrufer nur den Wert des Registers
On Error Resume Next
frm.SetFocus
ctlRegister.Pages(intSeite).SetFocus
Seite_fokussieren = (Err.Number = 0)

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Berichte_schließen
' Beschreibung   : Schließt alle geöffneten Berichte
'---------------------------------------------------------------------------------------
'
Private Sub Berichte_schließen()

Do While Reports.Count > 0
   DoCmd.Close acReport, Reports(0).Name, acSaveNo
   Loop

'Der Datenbankengine Zeit geben, die Datenquellen der Berichte freizugeben, bevor der nächste
'Bericht dieselbe Pass-Through-Abfrage neu belegt (Abstürze in ACECORE.DLL bei schneller Folge)
'(Wartezeit in Testlauf.ini: Warten_Berichte_ms, Standard 2000)
DoEvents
DBEngine.Idle dbRefreshCache
Call Warten(CLng(Val(Ini_Wert("Warten_Berichte_ms", "2000"))))
DoEvents

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Übersicht_erstellen
' Beschreibung   : Übersicht.html mit allen Screenshots, nach Bereich und Formular geordnet;
'                  Fehler und Meldungen eines Schritts stehen unter dem Bild
'---------------------------------------------------------------------------------------
'
Private Sub Übersicht_erstellen()

Dim intDatei As Integer
Dim intAusgabe As Integer
Dim strZeile As String
Dim varSpalte As Variant
Dim strBereich As String
Dim strFormular As String
Dim strHinweise As String
Dim strDatei As String

On Error GoTo sprFehler


strDatei = mstrLaufordner & "\Übersicht.html"
intAusgabe = FreeFile
Open strDatei For Output As #intAusgabe
Print #intAusgabe, "<!DOCTYPE html><html lang=""de""><head><meta charset=""windows-1252"">"
Print #intAusgabe, "<title>Munus Testlauf " & HTML(Mid$(mstrLaufordner, InStrRev(mstrLaufordner, "\") + 1)) & "</title>"
Print #intAusgabe, "<style>body{font-family:Segoe UI,Arial,sans-serif;margin:20px}h1{font-size:1.4em}h2{margin-top:2em;border-bottom:1px solid #999}" & _
                   "h3{margin-top:1.5em}figure{margin:1em 0 2em 0}img{max-width:100%;border:1px solid #ccc}" & _
                   ".fehler{color:#b00000}.absturz{color:#b06000}.meldung{color:#555}.zusammenfassung td{padding:2px 10px}</style></head><body>"
Print #intAusgabe, "<h1>Munus Testlauf " & HTML(Format(Now, "dd.mm.yyyy hh:nn")) & "</h1>"
Print #intAusgabe, "<p>" & mlngFehler_gesamt & " Schritte mit Fehlern, " & mlngAbstürze_gesamt & " Abstürze von Access, " & _
                   mlngMeldungen_gesamt & " Meldungen. Einzelheiten in Protokoll.csv.</p>"

intDatei = FreeFile
Open mstrProtokoll For Input As #intDatei
If Not EOF(intDatei) Then Line Input #intDatei, strZeile

Do While Not EOF(intDatei)
   Line Input #intDatei, strZeile
   varSpalte = Split(strZeile & ";;;;;;;;", ";")
   Select Case varSpalte(5)
          Case "Fehler"
               strHinweise = strHinweise & "<div class=""fehler"">Fehler: " & HTML(CStr(varSpalte(6))) & "</div>"
          Case "Absturz"
               strHinweise = strHinweise & "<div class=""absturz"">Absturz von Access in Schritt " & HTML(CStr(varSpalte(1))) & _
                             ": " & HTML(CStr(varSpalte(6))) & "</div>"
          Case "Meldung", "Eingabe", "Hinweis", "übersprungen", "Prüfung"
               strHinweise = strHinweise & "<div class=""meldung"">" & HTML(varSpalte(5) & ": " & varSpalte(6)) & "</div>"
          End Select
   If Len(varSpalte(7)) > 0 Then
      If varSpalte(2) <> strBereich Then
         strBereich = varSpalte(2)
         Print #intAusgabe, "<h2>" & HTML(strBereich) & "</h2>"
         strFormular = vbNullString
         End If
      If varSpalte(3) <> strFormular Then
         strFormular = varSpalte(3)
         Print #intAusgabe, "<h3>" & HTML(strFormular) & "</h3>"
         End If
      Print #intAusgabe, "<figure><img src=""" & HTML(CStr(varSpalte(7))) & """ alt=""" & HTML(CStr(varSpalte(7))) & """>" & _
                         "<figcaption>" & HTML(varSpalte(1) & " " & varSpalte(6)) & strHinweise & "</figcaption></figure>"
      strHinweise = vbNullString
      ElseIf varSpalte(5) = "OK" Then
      strHinweise = vbNullString
      End If
   Loop

Close #intDatei
Print #intAusgabe, "</body></html>"
Close #intAusgabe

Exit Sub

sprFehler:
'Bewusst ohne Fehlerfenster: die Übersicht ist nur eine Zusammenfassung des Protokolls
Close
Call Protokoll("Fehler", "Übersicht.html: " & Err.Number & " " & Err.Description)

End Sub




'---------------------------------------------------------------------------------------
' Bilder für das Handbuch
'---------------------------------------------------------------------------------------

Private Function Bildausschnitt_Formular() As Boolean
Bildausschnitt_Formular = (LCase$(Ini_Wert("Bildausschnitt", "Fenster")) = "formular")
End Function


Private Function Meldungsbilder_aktiv() As Boolean
Meldungsbilder_aktiv = (LCase$(Ini_Wert("Meldungsbilder", "nein")) = "ja")
End Function


Private Function Bildname_ohne_Endung() As String
Bildname_ohne_Endung = mstrBild_Schritt
If LCase$(Right$(Bildname_ohne_Endung, 4)) = ".png" Then Bildname_ohne_Endung = Left$(Bildname_ohne_Endung, Len(Bildname_ohne_Endung) - 4)
End Function


'Aktive Berichtsvorschau, sonst aktives Formular (Nothing, wenn keines aktiv ist)
Private Function Aktives_Objekt() As Object

'Bewusst ohne Fehlermeldung: Ohne aktiven Bericht bzw. ohne aktives Formular meldet Access
'die Fehler 2476 bzw. 2475; dann gilt das nächste bzw. Nothing
On Error Resume Next
Set Aktives_Objekt = Screen.ActiveReport
If Err.Number <> 0 Then
   Err.Clear
   Set Aktives_Objekt = Screen.ActiveForm
   If Err.Number <> 0 Then Set Aktives_Objekt = Nothing
   End If

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Steuerelemente_aktiv
' Beschreibung   : Schreibt die Lage der sichtbaren Steuerelemente des aktiven Formulars
'                  (mit Unterformularen) in Steuerelemente.csv des Laufordners, in Pixeln
'                  bezogen auf das Bild. Damit schneidet das Werkzeug für die Handbuchbilder
'                  Ausschnitte (Schaltflächen, Feldgruppen) für das Handbuch zu.
'---------------------------------------------------------------------------------------
'
Private Sub Steuerelemente_aktiv(strBild As String)

Dim objAktiv As Object

'Bewusst ohne Fehlermeldung: Die Lage der Steuerelemente ist nur eine Hilfe für die
'Bildausschnitte; fehlt sie, wird der Ausschnitt von Hand bestimmt
On Error Resume Next
Set objAktiv = Aktives_Objekt()
If objAktiv Is Nothing Then Exit Sub
If Not TypeOf objAktiv Is Form Then Exit Sub
Call Steuerelemente_Formular_Bild(strBild, objAktiv)
Set objAktiv = Nothing

End Sub


'Lage der Steuerelemente eines Formulars für das Bild strBild (Aufnahme des Formularfensters)
Private Sub Steuerelemente_Formular_Bild(strBild As String, objAktiv As Object)

Dim udtRechteck As Rechteck
Dim udtPunkt As Punkt
Dim lngDC As LongPtr
Dim sngTwips As Single
Dim strDatei As String

'Bewusst ohne Fehlermeldung: siehe Steuerelemente_aktiv
On Error Resume Next

lngDC = GetDC(0)
sngTwips = 1440 / GetDeviceCaps(lngDC, LOGPIXELSX)
Call ReleaseDC(0, lngDC)
If sngTwips <= 0 Then sngTwips = 15

Call GetWindowRect(objAktiv.hWnd, udtRechteck)
udtPunkt.X = 0
udtPunkt.Y = 0
Call ClientToScreen(objAktiv.hWnd, udtPunkt)

strDatei = mstrLaufordner & "\Steuerelemente.csv"
If Len(Dir(strDatei)) = 0 Then Call Zeile_anhängen(strDatei, "Bild;Pfad;Typ;Beschriftung;Links;Oben;Breite;Höhe")
Call Zeile_anhängen(strDatei, strBild & ";#Fenster;0;" & Ohne_Semikolon(objAktiv.Name) & ";0;0;" & _
                    (udtRechteck.Rechts - udtRechteck.Links) & ";" & (udtRechteck.Unten - udtRechteck.Oben))
Call Steuerelemente_Formular(strDatei, strBild, objAktiv, vbNullString, _
                             (udtPunkt.X - udtRechteck.Links) * sngTwips, (udtPunkt.Y - udtRechteck.Oben) * sngTwips, sngTwips)

End Sub


'Steuerelemente eines Formulars; sngLinks/sngOben = Ursprung des Formulars im Bild (Twips)
Private Sub Steuerelemente_Formular(strDatei As String, strBild As String, ByVal frm As Form, strPfad As String, _
                                    sngLinks As Single, sngOben As Single, sngTwips As Single)

Dim ctl As Control
Dim sngKopf As Single
Dim sngFuß As Single
Dim sngX As Single
Dim sngY As Single
Dim sngAuswahl As Single
Dim intBereich As Integer
Dim strText As String

'Bewusst ohne Fehlermeldung: siehe Steuerelemente_aktiv; Formulare ohne Kopf- oder
'Fußbereich und Steuerelemente ohne Beschriftung melden Fehler, die hier nichts bedeuten
On Error Resume Next

sngKopf = 0
If frm.Section(acHeader).Visible = True Then sngKopf = frm.Section(acHeader).Height
Err.Clear
sngFuß = 0
If frm.Section(acFooter).Visible = True Then sngFuß = frm.Section(acFooter).Height
Err.Clear
sngAuswahl = 0
If frm.RecordSelectors = True Then sngAuswahl = 255

For Each ctl In frm.Controls
    If Steuerelement_sichtbar(ctl) = True Then
       intBereich = acDetail
       intBereich = ctl.Section
       sngX = sngLinks + sngAuswahl + ctl.Left
       Select Case intBereich
              Case acHeader: sngY = sngOben + ctl.Top
              Case acFooter: sngY = sngOben + frm.InsideHeight - sngFuß + ctl.Top
              Case Else:     sngY = sngOben + sngKopf + ctl.Top
              End Select
       strText = vbNullString
       strText = ctl.Caption
       Err.Clear
       Call Zeile_anhängen(strDatei, strBild & ";" & Ohne_Semikolon(strPfad & ctl.Name) & ";" & ctl.ControlType & ";" & _
                           Ohne_Semikolon(Replace(Replace(strText, vbCr, " "), vbLf, " ")) & ";" & _
                           CLng(sngX / sngTwips) & ";" & CLng(sngY / sngTwips) & ";" & _
                           CLng(ctl.Width / sngTwips) & ";" & CLng(ctl.Height / sngTwips))
       If ctl.ControlType = acSubform Then
          If Not ctl.Form Is Nothing Then
             Call Steuerelemente_Formular(strDatei, strBild, ctl.Form, strPfad & ctl.Name & ".", _
                                          sngX + ctl.BorderWidth * sngTwips + sngTwips, sngY + sngTwips, sngTwips)
             End If
          Err.Clear
          End If
       End If
    Next ctl

Set ctl = Nothing

End Sub


'Sichtbar: Steuerelement sichtbar und, falls auf einem Reiter, dieser Reiter gewählt
Private Function Steuerelement_sichtbar(ctl As Control) As Boolean

Dim objEltern As Object

'Bewusst ohne Fehlermeldung: Steuerelemente ohne Reiter haben kein Register als Eltern
On Error Resume Next
If ctl.Visible = False Then Exit Function
If ctl.ControlType = acPage Then
   Steuerelement_sichtbar = (ctl.Parent.Value = ctl.PageIndex)
   Exit Function
   End If
Set objEltern = ctl.Parent
If Err.Number = 0 Then
   If TypeOf objEltern Is Page Then
      If objEltern.Parent.Value <> objEltern.PageIndex Then Exit Function
      If objEltern.Parent.Visible = False Then Exit Function
      End If
   End If
Steuerelement_sichtbar = True
Set objEltern = Nothing

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Meldungsbild_vorbereiten
' Beschreibung   : Handbuch (Meldungsbilder=ja, Schritt mit Bild): startet den Zeitgeber, der
'                  das gleich angezeigte Meldefenster aufnimmt (<Bild>_Meldung<n>.png) und
'                  mit lngKnopf (vbYes, vbNo, vbOK, vbCancel ...) schließt. Wahr = anzeigen.
'---------------------------------------------------------------------------------------
'
Private Function Meldungsbild_vorbereiten(strTitel As String, lngKnopf As Long) As Boolean

If Meldungsbilder_aktiv() = False Then Exit Function
If Len(mstrBild_Schritt) = 0 Or Len(mstrLaufordner) = 0 Then Exit Function
If mlngZeitgeber <> 0 Then Exit Function

mintMeldungsbilder = mintMeldungsbilder + 1
mstrMeldungsdatei = mstrLaufordner & "\" & Bildname_ohne_Endung() & "_Meldung" & mintMeldungsbilder & ".png"
mstrMeldungstitel = strTitel
If Len(mstrMeldungstitel) = 0 Then mstrMeldungstitel = Application.Name
mlngMeldungsknopf = lngKnopf
mintZeitgeber_Takte = 0
mlngMeldungsfenster = 0
mlngZeitgeber = SetTimer(0, 0, 300, AddressOf Meldungsbild_Zeitgeber)
Meldungsbild_vorbereiten = (mlngZeitgeber <> 0)

End Function


'Handbuch: Navigationsbereich ausblenden (Bilder ohne "Alle Access-Objekte")
Private Sub Navigationsbereich_ausblenden()

'Bewusst ohne Fehlermeldung: Ist der Navigationsbereich schon ausgeblendet oder gesperrt, bleibt es dabei
On Error Resume Next
DoCmd.SelectObject acForm, "Hauptmenü", True
RunCommand acCmdWindowHide
If CurrentProject.AllForms("Hauptmenü").IsLoaded = True Then Forms("Hauptmenü").SetFocus

End Sub


'Handbuch: Dialogformular aufnehmen (mit der Lage der Steuerelemente)
Private Sub Dialogbild(strFormular As String)

Dim strBild As String

On Error GoTo sprFehler

mintMeldungsbilder = mintMeldungsbilder + 1
strBild = Bildname_ohne_Endung() & "_Dialog" & mintMeldungsbilder & ".png"
Call Warten(CLng(Val(Ini_Wert("Wartezeit_ms", "800"))))
If Testlauf_Bild(mstrLaufordner & "\" & strBild, Forms(strFormular).hWnd) = True Then
   Call Steuerelemente_Formular_Bild(strBild, Forms(strFormular))
   Call Protokoll("Hinweis", "Dialog aufgenommen", strBild)
   End If

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Testlauf_Modul", "Dialogbild")

End Sub


Private Sub Meldungsbild_beenden()
If mlngZeitgeber <> 0 Then Call KillTimer(0, mlngZeitgeber)
mlngZeitgeber = 0
mlngMeldungsfenster = 0
End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Meldungsbild_Zeitgeber
' Beschreibung   : Zeitgeber (alle 300 ms, solange das Meldefenster offen ist): sucht das
'                  Fenster, nimmt es auf und klickt die Antwort; ist der Knopf nicht vorhanden,
'                  wird das Fenster der Reihe nach mit Schließen, Abbrechen, OK und Nein beendet.
'                  Öffentlich, weil Windows die Routine über AddressOf aufruft.
'---------------------------------------------------------------------------------------
'
Public Sub Meldungsbild_Zeitgeber(ByVal lngFenster As LongPtr, ByVal lngNachricht As Long, _
                                  ByVal lngKennung As LongPtr, ByVal lngZeit As Long)

'Bewusst ohne Fehlermeldung: Ein Fehler in einer von Windows aufgerufenen Routine würde Access
'beenden; ein fehlendes Bild steht im Protokoll
On Error Resume Next

'Nicht erneut eintreten, solange das Bild aufgenommen wird (die Aufnahme ruft DoEvents auf)
If mbIm_Zeitgeber = True Then Exit Sub
mbIm_Zeitgeber = True
mintZeitgeber_Takte = mintZeitgeber_Takte + 1
Call Meldungsbild_Takt
mbIm_Zeitgeber = False

End Sub


Private Sub Meldungsbild_Takt()

Dim lngDialog As LongPtr

'Bewusst ohne Fehlermeldung: siehe Meldungsbild_Zeitgeber
On Error Resume Next

If mlngMeldungsfenster = 0 Then
   lngDialog = FindWindowW(StrPtr("#32770"), StrPtr(mstrMeldungstitel))
   If lngDialog = 0 And mintZeitgeber_Takte > 2 Then lngDialog = Dialog_im_Vordergrund()
   If lngDialog = 0 Then
      'Nach rund 15 Sekunden ohne Fenster aufgeben (der Wächter beendet notfalls Access)
      If mintZeitgeber_Takte > 50 Then Call Meldungsbild_beenden
      Exit Sub
      End If
   mlngMeldungsfenster = lngDialog
   Call Testlauf_Pause(150)
   If Testlauf_Bild(mstrMeldungsdatei, lngDialog) = True Then
      Call Protokoll("Hinweis", "Meldungsbild aufgenommen", Mid$(mstrMeldungsdatei, InStrRev(mstrMeldungsdatei, "\") + 1))
      Else
      Call Protokoll("Hinweis", "Meldungsbild konnte nicht gespeichert werden")
      End If
   Call PostMessageW(lngDialog, WM_COMMAND, mlngMeldungsknopf, 0)
   Exit Sub
   End If

If IsWindow(mlngMeldungsfenster) = 0 Then
   Call Meldungsbild_beenden
   Exit Sub
   End If

Select Case mintZeitgeber_Takte Mod 4
       Case 0: Call PostMessageW(mlngMeldungsfenster, WM_CLOSE, 0, 0)
       Case 1: Call PostMessageW(mlngMeldungsfenster, WM_COMMAND, vbCancel, 0)
       Case 2: Call PostMessageW(mlngMeldungsfenster, WM_COMMAND, vbOK, 0)
       Case 3: Call PostMessageW(mlngMeldungsfenster, WM_COMMAND, vbNo, 0)
       End Select

End Sub


'Dialogfenster (#32770) im Vordergrund, sonst 0
Private Function Dialog_im_Vordergrund() As LongPtr

Dim lngFenster As LongPtr
Dim strKlasse As String
Dim lngLänge As Long

lngFenster = GetForegroundWindow()
If lngFenster = 0 Then Exit Function
strKlasse = String$(64, vbNullChar)
lngLänge = GetClassNameW(lngFenster, StrPtr(strKlasse), 64)
If Left$(strKlasse, lngLänge) = "#32770" Then Dialog_im_Vordergrund = lngFenster

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Mail_speichern
' Beschreibung   : Handbuch (Mails_speichern=ja): legt die Mail als HTML-Datei im Laufordner ab
'                  (<Bild des Schritts>_Mail<n>.html, ohne Bild <Nr>_Mail<n>.html), mit Kopf
'                  (An, CC, Betreff, Anhänge) und dem Text der Mail. Die Adressen sind die aus
'                  der Datenbank, nicht die auf die Testdomain umgeschriebenen.
'---------------------------------------------------------------------------------------
'
Private Sub Mail_speichern(oMail As Object, strAn As String, strCC As String, lngAnhänge As Long)

Dim strText As String
Dim strAnhänge As String
Dim strDatei As String
Dim strName As String
Dim oStrom As Object
Dim i As Long

'Bewusst ohne Fehlermeldung: Outlook und CDO haben unterschiedliche Eigenschaften (Anhänge,
'Text); was fehlt, bleibt leer. Die Mail selbst wird davon nicht berührt.
On Error Resume Next

For i = 1 To lngAnhänge
    strName = vbNullString
    strName = oMail.Attachments(i).FileName
    If Len(strName) = 0 Then strName = oMail.Attachments(i).DisplayName
    strAnhänge = strAnhänge & IIf(Len(strAnhänge) > 0, ", ", "") & strName
    Next i

strText = oMail.HTMLBody
If Len(strText) = 0 Then strText = "<pre>" & HTML(CStr(oMail.TextBody)) & "</pre>"
If Len(strText) = 0 Or strText = "<pre></pre>" Then strText = "<pre>" & HTML(CStr(oMail.Body)) & "</pre>"

mintMails_Schritt = mintMails_Schritt + 1
If Len(mstrBild_Schritt) > 0 Then
   strDatei = Bildname_ohne_Endung() & "_Mail" & mintMails_Schritt & ".html"
   Else
   strDatei = mlngNr & "_Mail" & mintMails_Schritt & ".html"
   End If

Set oStrom = CreateObject("ADODB.Stream")
oStrom.Type = 2
oStrom.Charset = "utf-8"
oStrom.Open
oStrom.WriteText "<!-- Munus Testlauf: Mail" & vbCrLf & _
                 "An: " & HTML(strAn) & vbCrLf & "CC: " & HTML(strCC) & vbCrLf & _
                 "Betreff: " & HTML(CStr(oMail.Subject)) & vbCrLf & "Anhänge: " & HTML(strAnhänge) & vbCrLf & "-->" & vbCrLf & strText
oStrom.SaveToFile mstrLaufordner & "\" & strDatei, 2
oStrom.Close
Set oStrom = Nothing

Call Protokoll("Hinweis", "Mail gespeichert", strDatei)

End Sub



'---------------------------------------------------------------------------------------
' Hilfsfunktionen
'---------------------------------------------------------------------------------------
'
Private Sub Protokoll(strErgebnis As String, ByVal strText As String, Optional strBild As String)

Dim strZeile As String

strText = Replace(Replace(Replace(strText, vbCrLf, " "), vbCr, " "), vbLf, " ")
strZeile = Format(Now, "hh:nn:ss") & ";" & mlngNr & ";" & Ohne_Semikolon(mstrBereich) & ";" & Ohne_Semikolon(mstrFormular) & ";" & _
           mstrAktion & ";" & strErgebnis & ";" & Ohne_Semikolon(strText) & ";" & Ohne_Semikolon(strBild)

If Len(mstrProtokoll) = 0 Then
   Debug.Print "Testlauf: " & strZeile
   Exit Sub
   End If

Call Zeile_anhängen(mstrProtokoll, strZeile)

End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Webseite_prüfen
' Beschreibung   : Aktion "Webseite": ruft die Seite strURL ab (z. B. das Anmeldeformular einer
'                  Freizeit auf dem Testwebspace) und prüft, ob sie den Text strErwartet enthält
'                  (mit "!" davor: nicht enthält). Die Seite wird im Laufordner gespeichert.
'---------------------------------------------------------------------------------------
'
Private Sub Webseite_prüfen(strURL As String, ByVal strErwartet As String)

Dim strSeite As String
Dim bNicht As Boolean

If Len(strURL) = 0 Then
   Call Web_Fehler("Keine Adresse für die Webseite (leerer Wert im Raster oder in der Datenbank)")
   Exit Sub
   End If

bNicht = (Left$(strErwartet, 1) = "!")
If bNicht = True Then strErwartet = Mid$(strErwartet, 2)

strSeite = Web_abrufen(strURL, vbNullString)
Call Web_speichern(strSeite, 0)

If (InStr(1, strSeite, strErwartet, vbTextCompare) > 0) <> bNicht Then
   Call Protokoll("Prüfung", "Webseite " & strURL & IIf(bNicht, " ohne ", " mit ") & "'" & strErwartet & "' wie erwartet")
   Else
   Call Web_Fehler("Webseite " & strURL & IIf(bNicht, " enthält ", " ohne ") & "'" & strErwartet & "'")
   End If

End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Webformular_senden
' Beschreibung   : Aktion "Webformular": füllt ein mehrseitiges Webformular aus und sendet es ab
'                  wie ein Browser (wie tools/test/anmeldung.py): Seite lesen, Felder übernehmen
'                  (versteckte Felder, Vorgaben, erste gültige Auswahl, Zustimmungen), leere
'                  Standardfelder füllen, die Angaben aus dem Raster (Feld=Wert, mit | getrennt)
'                  einsetzen und an die Adresse des Formulars senden; höchstens 8 Seiten.
'                  Jede Seite wird im Laufordner gespeichert, Fehlermeldungen des Formulars
'                  kommen in das Protokoll.
'---------------------------------------------------------------------------------------
'
Private Sub Webformular_senden(strURL As String, strAngaben As String)

Dim oFelder As Object
Dim strSeite As String
Dim strAktion As String
Dim strDaten As String
Dim varSchlüssel As Variant
Dim varPaar As Variant
Dim intSeite As Integer
Dim intPos As Integer
Dim strStart As String

If Len(strURL) = 0 Then
   Call Web_Fehler("Keine Adresse für das Webformular (leerer Wert im Raster oder in der Datenbank)")
   Exit Sub
   End If

strSeite = Web_abrufen(strURL, vbNullString)
strStart = URL_ohne_Abfrage(strURL)

For intSeite = 1 To 8

    Call Web_speichern(strSeite, intSeite)
    Call Web_Meldungen(strSeite, intSeite)

    Set oFelder = CreateObject("Scripting.Dictionary")
    strAktion = Formular_lesen(strSeite, oFelder)
    If strAktion = vbNullChar Then
       Call Protokoll("Hinweis", "Webformular: Seite " & intSeite & " ohne Formular (Ende): " & Web_Titel(strSeite))
       Exit Sub
       End If

    'Leere Standardfelder füllen (wie ein Benutzer), dann die Angaben aus dem Raster
    Call Feld_vorgeben(oFelder, "nachname", "Testlauf")
    Call Feld_vorgeben(oFelder, "vorname", "Paula")
    Call Feld_vorgeben(oFelder, "strasse", "Teststraße")
    Call Feld_vorgeben(oFelder, "hausnummer", "5")
    Call Feld_vorgeben(oFelder, "plz", "77777")
    Call Feld_vorgeben(oFelder, "ort", "Musterstadt")
    Call Feld_vorgeben(oFelder, "email", "testlauf.anmeldung@" & Ini_Wert("Maildomain", "example.org"))
    Call Feld_vorgeben(oFelder, "geburtstag", "3")
    Call Feld_vorgeben(oFelder, "geburtsmonat", "4")
    Call Feld_vorgeben(oFelder, "geburtsjahr", CStr(Year(Date) - 12))
    Call Feld_vorgeben(oFelder, "vorwahl", "0777")
    Call Feld_vorgeben(oFelder, "rufnummer", "123456")
    For Each varPaar In Split(strAngaben, "|")
        intPos = InStr(varPaar, "=")
        If intPos > 1 Then oFelder(Trim$(Left$(varPaar, intPos - 1))) = CStr(Wert_auflösen(Mid$(varPaar, intPos + 1)))
        Next varPaar

    strDaten = vbNullString
    For Each varSchlüssel In oFelder.Keys
        strDaten = strDaten & IIf(Len(strDaten) > 0, "&", "") & URL_kodieren(CStr(varSchlüssel)) & "=" & URL_kodieren(CStr(oFelder(varSchlüssel)))
        Next varSchlüssel

    'Führt das Formular zurück zur ersten Seite (z. B. "Weitere Anmeldung"), ist es abgeschlossen
    If intSeite > 1 And StrComp(URL_ohne_Abfrage(URL_auflösen(strURL, strAktion)), strStart, vbTextCompare) = 0 Then
       Call Protokoll("Prüfung", "Webformular abgeschlossen nach Seite " & intSeite & ": " & Web_Titel(strSeite))
       Exit Sub
       End If

    strURL = URL_auflösen(strURL, strAktion)
    Call Protokoll("Hinweis", "Webformular: Seite " & intSeite & " (" & Web_Titel(strSeite) & ") senden an " & strURL)
    strSeite = Web_abrufen(strURL, strDaten)
    Set oFelder = Nothing

    Next intSeite

Call Web_Fehler("Webformular: nach 8 Seiten noch nicht abgeschlossen")

End Sub




'Liest das erste Formular der Seite: Rückgabe die Adresse (action), vbNullChar ohne Formular
Private Function Formular_lesen(strSeite As String, oFelder As Object) As String

Dim oRegExp As Object
Dim oTreffer As Object
Dim oTeil As Object
Dim strFormular As String
Dim strAttribute As String
Dim strTyp As String
Dim strName As String
Dim strWert As String
Dim strErster As String
Dim strGewählt As String
Dim oOption As Object
Dim oOptionen As Object
Dim varSchlüssel As Variant

Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.IgnoreCase = True
oRegExp.Global = False
oRegExp.Pattern = "<form\b([^>]*)>([\s\S]*?)</form>"
If oRegExp.Test(strSeite) = False Then
   Formular_lesen = vbNullChar
   Exit Function
   End If
Set oTreffer = oRegExp.Execute(strSeite)(0)
Formular_lesen = Attribut(oTreffer.SubMatches(0), "action")
strFormular = oTreffer.SubMatches(1)

oRegExp.Global = True

'Eingabefelder (Kontrollkästchen und Optionsfelder: das markierte, sonst das erste)
oRegExp.Pattern = "<input\b([^>]*)>"
For Each oTeil In oRegExp.Execute(strFormular)
    strAttribute = oTeil.SubMatches(0)
    strName = Attribut(strAttribute, "name")
    strTyp = LCase$(Attribut(strAttribute, "type"))
    If Len(strName) > 0 And strTyp <> "submit" And strTyp <> "button" And strTyp <> "image" And strTyp <> "reset" Then
       strWert = Attribut(strAttribute, "value")
       If strTyp = "checkbox" Or strTyp = "radio" Then
          If Len(strWert) = 0 Then strWert = "on"
          If oFelder.Exists(strName) = False Or Attribut_vorhanden(strAttribute, "checked") = True Then oFelder(strName) = strWert
          Else
          oFelder(strName) = strWert
          End If
       End If
    Next oTeil

'Textbereiche
oRegExp.Pattern = "<textarea\b([^>]*)>([\s\S]*?)</textarea>"
For Each oTeil In oRegExp.Execute(strFormular)
    strName = Attribut(oTeil.SubMatches(0), "name")
    If Len(strName) > 0 Then oFelder(strName) = HTML_dekodieren(oTeil.SubMatches(1))
    Next oTeil

'Auswahllisten: die gewählte Option, sonst die erste gültige
oRegExp.Pattern = "<select\b([^>]*)>([\s\S]*?)</select>"
For Each oTeil In oRegExp.Execute(strFormular)
    strName = Attribut(oTeil.SubMatches(0), "name")
    If Len(strName) > 0 Then
       strErster = vbNullString
       strGewählt = vbNullString
       Set oOptionen = CreateObject("VBScript.RegExp")
       oOptionen.IgnoreCase = True
       oOptionen.Global = True
       oOptionen.Pattern = "<option\b([^>]*)>([^<]*)"
       For Each oOption In oOptionen.Execute(oTeil.SubMatches(1))
           If Attribut_vorhanden(oOption.SubMatches(0), "value") = True Then
              strWert = Attribut(oOption.SubMatches(0), "value")
              Else
              strWert = Trim$(HTML_dekodieren(oOption.SubMatches(1)))
              End If
           If strWert <> "" And strWert <> "0" And strWert <> "-1" And strWert <> "Bitte auswählen" Then
              If Len(strErster) = 0 Then strErster = strWert
              If Attribut_vorhanden(oOption.SubMatches(0), "selected") = True Then strGewählt = strWert
              End If
           Next oOption
       oFelder(strName) = IIf(Len(strGewählt) > 0, strGewählt, strErster)
       Set oOptionen = Nothing
       End If
    Next oTeil

'Zustimmungen (Datenschutz, Teilnahmebedingungen) wie ein Benutzer setzen
For Each varSchlüssel In oFelder.Keys
    strName = LCase$(CStr(varSchlüssel))
    If strName Like "datenschutz*" Or strName Like "agb*" Or strName Like "einverst*" Or strName Like "teilnahmebed*" Then
       If Len(oFelder(varSchlüssel)) = 0 Then oFelder(varSchlüssel) = "on"
       End If
    Next varSchlüssel

Set oRegExp = Nothing

End Function


'Wert eines Attributs in einem HTML-Tag (ohne Attribut: leer)
Private Function Attribut(strAttribute As String, strName As String) As String

Dim oRegExp As Object
Dim oTreffer As Object

Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.IgnoreCase = True
oRegExp.Pattern = "(^|\s)" & strName & "\s*=\s*(""([^""]*)""|'([^']*)'|([^\s>]+))"
If oRegExp.Test(strAttribute) = True Then
   Set oTreffer = oRegExp.Execute(strAttribute)(0)
   Attribut = HTML_dekodieren(oTreffer.SubMatches(2) & oTreffer.SubMatches(3) & oTreffer.SubMatches(4))
   End If
Set oRegExp = Nothing

End Function


Private Function Attribut_vorhanden(strAttribute As String, strName As String) As Boolean

Dim oRegExp As Object

Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.IgnoreCase = True
oRegExp.Pattern = "(^|\s)" & strName & "(\s|=|/|$)"
Attribut_vorhanden = oRegExp.Test(strAttribute)
Set oRegExp = Nothing

End Function


'Füllt ein vorhandenes, leeres Feld (Name ohne Beachtung der Groß- und Kleinschreibung)
Private Sub Feld_vorgeben(oFelder As Object, strName As String, strWert As String)

Dim varSchlüssel As Variant

For Each varSchlüssel In oFelder.Keys
    If StrComp(CStr(varSchlüssel), strName, vbTextCompare) = 0 Then
       If Len(oFelder(varSchlüssel)) = 0 Then oFelder(varSchlüssel) = strWert
       Exit Sub
       End If
    Next varSchlüssel

End Sub


'Ruft eine Webseite ab: ohne Daten GET, mit Daten POST (Formular, UTF-8)
Private Function Web_abrufen(strURL As String, strDaten As String) As String

Dim oHTTP As Object

Set oHTTP = CreateObject("MSXML2.ServerXMLHTTP.6.0")
If Len(strDaten) = 0 Then
   oHTTP.Open "GET", strURL, False
   oHTTP.send
   Else
   oHTTP.Open "POST", strURL, False
   oHTTP.setRequestHeader "Content-Type", "application/x-www-form-urlencoded; charset=UTF-8"
   oHTTP.send strDaten
   End If
If oHTTP.Status <> 200 Then Call Web_Fehler("HTTP " & oHTTP.Status & " bei " & strURL)
Web_abrufen = oHTTP.responseText
Set oHTTP = Nothing

End Function


'Adresse des Formulars relativ zur aktuellen Seite auflösen
Private Function URL_ohne_Abfrage(strURL As String) As String

If InStr(strURL, "?") > 0 Then
   URL_ohne_Abfrage = Left$(strURL, InStr(strURL, "?") - 1)
   Else
   URL_ohne_Abfrage = strURL
   End If

End Function


Private Function URL_auflösen(strBasis As String, strAktion As String) As String

Dim intPos As Integer

Select Case True
       Case Len(strAktion) = 0
            URL_auflösen = strBasis
       Case LCase$(Left$(strAktion, 7)) = "http://" Or LCase$(Left$(strAktion, 8)) = "https://"
            URL_auflösen = strAktion
       Case Left$(strAktion, 1) = "/"
            intPos = InStr(InStr(strBasis, "//") + 2, strBasis, "/")
            If intPos = 0 Then intPos = Len(strBasis) + 1
            URL_auflösen = Left$(strBasis, intPos - 1) & strAktion
       Case Left$(strAktion, 1) = "?"
            intPos = InStr(strBasis, "?")
            If intPos = 0 Then intPos = Len(strBasis) + 1
            URL_auflösen = Left$(strBasis, intPos - 1) & strAktion
       Case Else
            intPos = InStr(strBasis, "?")
            If intPos = 0 Then intPos = Len(strBasis) + 1
            URL_auflösen = Left$(strBasis, InStrRev(Left$(strBasis, intPos - 1), "/")) & strAktion
       End Select

End Function


'Prozentkodierung in UTF-8 für Formulardaten
Private Function URL_kodieren(strText As String) As String

Dim i As Long
Dim lngZeichen As Long
Dim strErgebnis As String

For i = 1 To Len(strText)
    lngZeichen = AscW(Mid$(strText, i, 1)) And &HFFFF&
    Select Case lngZeichen
           Case 48 To 57, 65 To 90, 97 To 122, 45, 46, 95, 126
                strErgebnis = strErgebnis & ChrW(lngZeichen)
           Case 32
                strErgebnis = strErgebnis & "+"
           Case Is < 128
                strErgebnis = strErgebnis & "%" & Right$("0" & Hex(lngZeichen), 2)
           Case Is < 2048
                strErgebnis = strErgebnis & "%" & Hex(192 + (lngZeichen \ 64)) & "%" & Hex(128 + (lngZeichen And 63))
           Case Else
                strErgebnis = strErgebnis & "%" & Hex(224 + (lngZeichen \ 4096)) & "%" & Hex(128 + ((lngZeichen \ 64) And 63)) & _
                              "%" & Hex(128 + (lngZeichen And 63))
           End Select
    Next i

URL_kodieren = strErgebnis

End Function


Private Function HTML_dekodieren(ByVal strText As String) As String

Dim oRegExp As Object
Dim oTreffer As Object

strText = Replace(Replace(Replace(Replace(Replace(strText, "&quot;", """"), "&lt;", "<"), "&gt;", ">"), "&#039;", "'"), "&nbsp;", " ")
Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.Global = True
oRegExp.Pattern = "&#(\d+);"
For Each oTreffer In oRegExp.Execute(strText)
    strText = Replace(strText, oTreffer.Value, ChrW(CLng(oTreffer.SubMatches(0))))
    Next oTreffer
Set oRegExp = Nothing
HTML_dekodieren = Replace(strText, "&amp;", "&")

End Function


Private Function Web_Titel(strSeite As String) As String

Dim oRegExp As Object

Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.IgnoreCase = True
oRegExp.Pattern = "<title>([\s\S]*?)</title>"
If oRegExp.Test(strSeite) = True Then Web_Titel = Trim$(HTML_dekodieren(oRegExp.Execute(strSeite)(0).SubMatches(0)))
Set oRegExp = Nothing

End Function


'Fehlermeldungen des Formulars (class="error_p" bzw. rote Schrift) in das Protokoll
Private Sub Web_Meldungen(strSeite As String, intSeite As Integer)

Dim oRegExp As Object
Dim oTreffer As Object
Dim strText As String

Set oRegExp = CreateObject("VBScript.RegExp")
oRegExp.IgnoreCase = True
oRegExp.Global = True
oRegExp.Pattern = "class=""error_p""[^>]*>([\s\S]*?)</p>|<font color=""?#FF0000""?>([\s\S]*?)</font>"
For Each oTreffer In oRegExp.Execute(strSeite)
    strText = oTreffer.SubMatches(0) & oTreffer.SubMatches(1)
    oRegExp.Pattern = "<[^>]+>"
    strText = Trim$(HTML_dekodieren(oRegExp.Replace(strText, " ")))
    oRegExp.Pattern = "class=""error_p""[^>]*>([\s\S]*?)</p>|<font color=""?#FF0000""?>([\s\S]*?)</font>"
    If Len(strText) > 0 Then Call Protokoll("Hinweis", "Webformular Seite " & intSeite & " meldet: " & strText)
    Next oTreffer
Set oRegExp = Nothing

End Sub


'Seite im Laufordner speichern: <Nr>_Web_<Seite>.html (UTF-8)
Private Sub Web_speichern(strSeite As String, intSeite As Integer)

Dim oStrom As Object

Set oStrom = CreateObject("ADODB.Stream")
oStrom.Type = 2
oStrom.Charset = "utf-8"
oStrom.Open
oStrom.WriteText strSeite
oStrom.SaveToFile mstrLaufordner & "\" & mlngNr & "_Web_" & intSeite & ".html", 2
oStrom.Close
Set oStrom = Nothing

End Sub


Private Sub Web_Fehler(strText As String)

mlngFehler_Schritt = mlngFehler_Schritt + 1
mlngFehler_gesamt = mlngFehler_gesamt + 1
Call Protokoll("Fehler", strText)

End Sub



Private Function Wert_auflösen(strWert As String) As Variant
'Platzhalter im Raster: {Jahr} = laufendes Jahr, {Heute} = heutiges Datum,
'{ID:Feld,Tabelle,Kriterium} = größter Wert von Feld in Tabelle (z. B. die ID eines im Lauf
'angelegten Datensatzes), {Wert:Feld,Tabelle,Kriterium} = Wert von Feld (z. B. ein Link),
'{Mail:name} = name@<Maildomain aus Testlauf.ini> (ohne Maildomain name@example.org)
Dim varTeile As Variant
Select Case True
       Case strWert = "{Jahr}": Wert_auflösen = Year(Date)
       Case strWert = "{Heute}": Wert_auflösen = Date
       Case strWert Like "{ID:*}"
            varTeile = Split(Mid$(strWert, 5, Len(strWert) - 5), ",", 3)
            Wert_auflösen = Nz(SPLookup("MAX(" & varTeile(0) & ")", CStr(varTeile(1)), CStr(varTeile(2))), 0)
       Case strWert Like "{Wert:*}"
            varTeile = Split(Mid$(strWert, 7, Len(strWert) - 7), ",", 3)
            Wert_auflösen = Nz(SPLookup(CStr(varTeile(0)), CStr(varTeile(1)), CStr(varTeile(2))), "")
       Case strWert Like "{Mail:*}"
            Wert_auflösen = Mid$(strWert, 7, Len(strWert) - 7) & "@" & Ini_Wert("Maildomain", "example.org")
       Case Else: Wert_auflösen = strWert
       End Select
End Function


Private Function Als_Text(varWert As Variant) As String
If IsMissing(varWert) Then Exit Function
If IsNull(varWert) Or IsError(varWert) Then Exit Function
Als_Text = CStr(varWert)
End Function


Private Function Ohne_Semikolon(ByVal strText As String) As String
Ohne_Semikolon = Replace(strText, ";", ",")
End Function


Private Sub Antworten_setzen(strAntworten As String)
If Len(Trim$(strAntworten)) = 0 Then
   ReDim mstrAntworten(0)
   mstrAntworten(0) = vbNullString
   Else
   mstrAntworten = Split(strAntworten, "|")
   End If
mintAntwort = 0
End Sub


Private Function Nächste_Antwort() As String

'Bewusst ohne Fehlermeldung: ohne gesetzte Antworten gilt die Standardantwort
On Error Resume Next
If mintAntwort <= UBound(mstrAntworten) Then
   Nächste_Antwort = Trim$(mstrAntworten(mintAntwort))
   mintAntwort = mintAntwort + 1
   End If

End Function


Private Function Antwort_Wert(strAntwort As String, intButtons As VbMsgBoxStyle) As VbMsgBoxResult

Select Case LCase$(strAntwort)
       Case "ja": Antwort_Wert = vbYes
       Case "nein": Antwort_Wert = vbNo
       Case "ok": Antwort_Wert = vbOK
       Case "abbrechen": Antwort_Wert = vbCancel
       Case "wiederholen": Antwort_Wert = vbRetry
       Case "ignorieren": Antwort_Wert = vbIgnore
       Case "abbruch": Antwort_Wert = vbAbort
       Case Else
            'Sichere Standardantwort
            Select Case intButtons And 7
                   Case vbOKOnly: Antwort_Wert = vbOK
                   Case vbYesNo: Antwort_Wert = vbNo
                   Case vbAbortRetryIgnore: Antwort_Wert = vbAbort
                   Case Else: Antwort_Wert = vbCancel
                   End Select
       End Select

End Function


Private Function Antwort_Text(intAntwort As VbMsgBoxResult) As String
Select Case intAntwort
       Case vbYes: Antwort_Text = "Ja"
       Case vbNo: Antwort_Text = "Nein"
       Case vbOK: Antwort_Text = "OK"
       Case vbCancel: Antwort_Text = "Abbrechen"
       Case vbRetry: Antwort_Text = "Wiederholen"
       Case vbIgnore: Antwort_Text = "Ignorieren"
       Case vbAbort: Antwort_Text = "Abbruch"
       End Select
End Function


Private Sub Warten(lngMillisekunden As Long)

Dim sngEnde As Single

sngEnde = Timer + lngMillisekunden / 1000
Do While Timer < sngEnde
   DoEvents
   Call Testlauf_Pause(20)
   Loop
DoEvents

End Sub


Public Function Testlauf_Ordner() As String

Testlauf_Ordner = CurrentProject.Path & "\Testlauf"
If Len(Dir(Testlauf_Ordner, vbDirectory)) = 0 Then MkDir Testlauf_Ordner

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Testlauf_Freigabe
' Beschreibung   : Leer, wenn der Testlauf starten darf, sonst der Grund der Ablehnung.
'                  Nur Entwickler; außerhalb von Schulung/Test (Nutzungsart 90) zusätzlich
'                  nur mit Echtdaten_erlaubt=ja in Testlauf.ini
'---------------------------------------------------------------------------------------
'
Private Function Testlauf_Freigabe() As String

If Nz(TempVars("Benutzer_Entwickler").Value, 0) <> -1 Then
   Testlauf_Freigabe = "Der Testlauf ist nur für Entwickler freigegeben."
   ElseIf Nz(TempVars("DE_DB_Nutzungsart").Value, 0) <> 90 And LCase$(Ini_Wert("Echtdaten_erlaubt", "nein")) <> "ja" Then
   Testlauf_Freigabe = "Diese Datenbank ist nicht als Schulung/Test eingestellt. Der Testlauf kann echte Daten ändern und löschen. " & _
                       "Wer das bewusst will, trägt in Testlauf.ini die Zeile Echtdaten_erlaubt=ja ein."
   End If

End Function




Private Function Ini_Wert(strSchlüssel As String, strStandard As String) As String

Dim intDatei As Integer
Dim strZeile As String
Dim strDatei As String
Dim intPos As Integer

Ini_Wert = strStandard
strDatei = Testlauf_Ordner() & "\Testlauf.ini"
If Len(Dir(strDatei)) = 0 Then Exit Function

intDatei = FreeFile
Open strDatei For Input As #intDatei
Do While Not EOF(intDatei)
   Line Input #intDatei, strZeile
   strZeile = Trim$(strZeile)
   intPos = InStr(strZeile, "=")
   If intPos > 1 And Left$(strZeile, 1) <> ";" And Left$(strZeile, 1) <> "#" Then
      If StrComp(Trim$(Left$(strZeile, intPos - 1)), strSchlüssel, vbTextCompare) = 0 Then
         Ini_Wert = Trim$(Mid$(strZeile, intPos + 1))
         Exit Do
         End If
      End If
   Loop
Close #intDatei

End Function


Private Function Wiedereinstieg(strRaster As String, lngStand As Long) As Long

'Liefert die Nummer vor dem Öffnen des Menüs, das beim Schritt lngStand offen war
'(ohne offenes Menü lngStand selbst)
Dim intDatei As Integer
Dim strZeile As String
Dim varSpalte As Variant
Dim lngOffen As Long
Dim strFormular As String

intDatei = FreeFile
Open strRaster For Input As #intDatei
If Not EOF(intDatei) Then Line Input #intDatei, strZeile
Do While Not EOF(intDatei)
   Line Input #intDatei, strZeile
   varSpalte = Split(strZeile & ";;;;;;;;;;;;", ";")
   If Val(varSpalte(0)) > lngStand Then Exit Do
   Select Case varSpalte(3)
          Case "Prozedur", "Formular"
               lngOffen = Val(varSpalte(0))
               strFormular = varSpalte(2)
          Case "Schließen"
               If varSpalte(6) <> "Berichte" And varSpalte(2) = strFormular Then lngOffen = 0
          End Select
   Loop
Close #intDatei

If lngOffen > 0 Then Wiedereinstieg = lngOffen - 1 Else Wiedereinstieg = lngStand

End Function


Private Function Offener_Lauf(strOrdner As String) As String

Dim colOrdner As New Collection
Dim strName As String
Dim varName As Variant
Dim strNeuester As String

'Erst alle Laufordner sammeln (Dir lässt sich nicht verschachteln) ...
strName = Dir(strOrdner & "\Lauf_*", vbDirectory)
Do While Len(strName) > 0
   colOrdner.Add strName
   strName = Dir()
   Loop

'... dann den neuesten nicht abgeschlossenen Lauf mit Stand.txt suchen
For Each varName In colOrdner
    If Len(Dir(strOrdner & "\" & varName & "\Fertig.txt")) = 0 And Len(Dir(strOrdner & "\" & varName & "\Stand.txt")) > 0 Then
       If varName > strNeuester Then strNeuester = varName
       End If
    Next varName

If Len(strNeuester) > 0 Then Offener_Lauf = strOrdner & "\" & strNeuester

End Function


'---------------------------------------------------------------------------------------
' Prozedur       : Protokoll_zählen
' Beschreibung   : Zählt Schritte mit Fehlern, Abstürze und Meldungen des ganzen Laufs aus
'                  Protokoll.csv, auch die Zeilen vor einem Neustart nach einem Absturz.
'                  Ein Schritt mit Fehlern zählt einmal (zu jedem Fehler steht zusätzlich
'                  die Schrittzeile mit Ergebnis "Fehler" im Protokoll).
'---------------------------------------------------------------------------------------
'
Private Sub Protokoll_zählen()

Dim intDatei As Integer
Dim strZeile As String
Dim varSpalte As Variant
Dim colFehler As New Collection

On Error GoTo sprFehler


mlngFehler_gesamt = 0
mlngAbstürze_gesamt = 0
mlngMeldungen_gesamt = 0
If Len(Dir(mstrProtokoll)) = 0 Then Exit Sub

intDatei = FreeFile
Open mstrProtokoll For Input As #intDatei
If Not EOF(intDatei) Then Line Input #intDatei, strZeile

Do While Not EOF(intDatei)
   Line Input #intDatei, strZeile
   varSpalte = Split(strZeile & ";;;;;;;;", ";")
   Select Case varSpalte(5)
          Case "Fehler"
               If Schlüssel_vorhanden(colFehler, "N" & varSpalte(1)) = False Then
                  colFehler.Add True, "N" & varSpalte(1)
                  mlngFehler_gesamt = mlngFehler_gesamt + 1
                  End If
          Case "Absturz"
               mlngAbstürze_gesamt = mlngAbstürze_gesamt + 1
          Case "Meldung", "Eingabe"
               mlngMeldungen_gesamt = mlngMeldungen_gesamt + 1
          End Select
   Loop

Close #intDatei

Exit Sub

sprFehler:
'Bewusst ohne Fehlerfenster: die Summen sind nur eine Zusammenfassung des Protokolls
If intDatei > 0 Then Close #intDatei

End Sub




Private Function Schlüssel_vorhanden(col As Collection, strSchlüssel As String) As Boolean
Dim varWert As Variant
'Bewusst ohne Fehlermeldung: ein fehlender Schlüssel löst den Fehler 5 aus
On Error Resume Next
varWert = col.Item(strSchlüssel)
Schlüssel_vorhanden = (Err.Number = 0)
Err.Clear
End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Vorlagen_bereitstellen
' Beschreibung   : Kopiert die Dateien aus strQuelle nach strZiel, wenn sie dort fehlen
'                  (vorhandene Dateien werden nicht überschrieben)
'---------------------------------------------------------------------------------------
'
Private Sub Vorlagen_bereitstellen(strQuelle As String, strZiel As String)

Dim colDateien As New Collection
Dim strName As String
Dim varName As Variant

On Error GoTo sprFehler


If Len(Dir(strQuelle, vbDirectory)) = 0 Then Exit Sub

strName = Dir(strQuelle & "\*.*")
Do While Len(strName) > 0
   colDateien.Add strName
   strName = Dir()
   Loop
If colDateien.Count = 0 Then Exit Sub

If Len(Dir(strZiel, vbDirectory)) = 0 Then MkDir strZiel

For Each varName In colDateien
    If Len(Dir(strZiel & "\" & varName)) = 0 Then
       FileCopy strQuelle & "\" & varName, strZiel & "\" & varName
       Call Protokoll("Hinweis", "Testdatei bereitgestellt: " & strZiel & "\" & varName)
       End If
    Next varName

Exit Sub

sprFehler:
'Bewusst ohne Fehlerfenster: fehlt eine Vorlage, zeigt der betroffene Schritt die Meldung
Call Protokoll("Hinweis", "Testdateien konnten nicht bereitgestellt werden: " & Err.Number & " " & Err.Description)

End Sub



Private Sub Zeile_anhängen(strDatei As String, strZeile As String)
Dim intDatei As Integer
intDatei = FreeFile
Open strDatei For Append As #intDatei
Print #intDatei, strZeile
Close #intDatei
End Sub


Private Sub Datei_schreiben(strDatei As String, strText As String)
Dim intDatei As Integer
intDatei = FreeFile
Open strDatei For Output As #intDatei
Print #intDatei, strText
Close #intDatei
End Sub


Private Function Datei_lesen(strDatei As String) As String
Dim intDatei As Integer
Dim strZeile As String
If Len(Dir(strDatei)) = 0 Then Exit Function
intDatei = FreeFile
Open strDatei For Input As #intDatei
If Not EOF(intDatei) Then Line Input #intDatei, strZeile
Close #intDatei
Datei_lesen = strZeile
End Function


Private Function HTML(ByVal strText As String) As String
HTML = Replace(Replace(Replace(Replace(strText, "&", "&amp;"), "<", "&lt;"), ">", "&gt;"), """", "&quot;")
End Function
