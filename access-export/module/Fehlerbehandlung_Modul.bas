Option Compare Database
Option Explicit


Public Declare PtrSafe Sub keybd_event Lib "user32" (ByVal bVk As Byte, ByVal bScan As Byte, ByVal dwFlags As LongPtr, ByVal dwExtraInfo As LongPtr)


'---------------------------------------------------------------------------------------
' Fehlerbehandlung - verbindliches Muster für alle Prozeduren
'
'   Private Sub Button_Speichern_Click()
'   On Error GoTo sprFehler
'      ...
'   Exit Sub
'
'   sprFehler:
'   If Fehler_Entwickler() = True Then Stop: Resume
'   Call Fehler("Form_Person Menü", "Button_Speichern_Click")
'   End Sub
'
' - Modul: Name des VBA-Moduls; bei Formularen "Form_<Name>", bei Berichten "Report_<Name>"
' - Routine: Name der Prozedur
' - Funktionen mit Rückgabe Wahr/Falsch setzen vor dem Aufruf von Fehler "<Name> = False".
' - Fehler_Entwickler hält für Entwickler (nicht in einer ACCDE) an: Stop, dann Resume
'   springt in die Zeile, in der der Fehler entstand. Alle anderen Benutzer erhalten über
'   Fehler eine verständliche Meldung und können weiterarbeiten.
' - On Error Resume Next nur dort, wo ein Fehler fachlich erwartet wird; danach mit
'   "On Error GoTo sprFehler" (nicht "On Error GoTo 0") zur Fehlerbehandlung zurückkehren.
'---------------------------------------------------------------------------------------


'Gesicherte Angaben zum letzten Fehler. Jede On-Error-Anweisung setzt das Err-Objekt
'zurück; deshalb werden die Angaben gesichert, bevor eine solche Anweisung ausgeführt wird.
Private mlngFehlernummer        As Long
Private mstrFehlerbeschreibung  As String
Private mstrFehlerquelle        As String
Private mstrServermeldung       As String
Private mstrBackenddetails      As String
Private mbFehler_gesichert      As Boolean



'---------------------------------------------------------------------------------------
' Prozedur       : Fehlerdaten_sichern
' Beschreibung   : Sichert Err und die Fehler des Datenbankzugriffs (ODBC/SQL Server).
'                  Enthält bewusst keine On-Error-Anweisung, damit Err erhalten bleibt.
'---------------------------------------------------------------------------------------
'
Private Sub Fehlerdaten_sichern()

Dim i As Integer
Dim lngAnzahl As Long

If Err.Number = 0 Then Exit Sub

mlngFehlernummer = Err.Number
mstrFehlerbeschreibung = Err.Description
mstrFehlerquelle = Err.Source
mstrServermeldung = vbNullString
mstrBackenddetails = vbNullString
mbFehler_gesichert = True

'Fehler des Datenbankzugriffs nur auswerten, wenn sie zu diesem Fehler gehören
lngAnzahl = DBEngine.Errors.count
If lngAnzahl = 0 Then Exit Sub
If DBEngine.Errors(lngAnzahl - 1).Number <> mlngFehlernummer Then Exit Sub

For i = 0 To lngAnzahl - 1
    mstrBackenddetails = mstrBackenddetails & " Fehlernummer: " & DBEngine.Errors(i).Number & vbCrLf & _
                         " Fehlerbeschreibung: " & DBEngine.Errors(i).Description & vbCrLf & _
                         " Quelle: " & DBEngine.Errors(i).Source & vbCrLf
    'Die erste eigentliche Meldung des Servers merken (ohne die allgemeine Meldung "ODBC-Aufruf fehlgeschlagen")
    If mstrServermeldung = vbNullString And i < lngAnzahl - 1 Then
       mstrServermeldung = Servermeldung_bereinigen(DBEngine.Errors(i).Description)
       End If
    Next i

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Servermeldung_bereinigen
' Beschreibung   : Entfernt den Vorspann "[Microsoft][ODBC Driver ..][SQL Server]" und die
'                  angehängte Fehlernummer "(50000)" aus einer Meldung des SQL Servers
'---------------------------------------------------------------------------------------
'
Private Function Servermeldung_bereinigen(ByVal strMeldung As String) As String

Dim lngPos As Long

lngPos = InStrRev(strMeldung, "]")
If lngPos > 0 Then strMeldung = Mid$(strMeldung, lngPos + 1)

strMeldung = Trim$(strMeldung)
If Right$(strMeldung, 1) = ")" Then
   lngPos = InStrRev(strMeldung, "(")
   If lngPos > 1 Then
      If IsNumeric(Mid$(strMeldung, lngPos + 1, Len(strMeldung) - lngPos - 1)) Then strMeldung = Trim$(Left$(strMeldung, lngPos - 1))
      End If
   End If

Servermeldung_bereinigen = strMeldung

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Fehler_Entwickler
' Beschreibung   : Wahr, wenn ein Entwickler angemeldet ist, das Frontend nicht gesperrt ist,
'                  das Hauptmenü geöffnet ist und keine ACCDE läuft. Dann hält der Aufrufer
'                  mit "Stop: Resume" in der Fehlerzeile an. Sichert vorher die Fehlerdaten.
'---------------------------------------------------------------------------------------
'
Public Function Fehler_Entwickler() As Boolean

Dim lngNummer As Long
Dim strBeschreibung As String
Dim strQuelle As String

'Zuerst sichern - danach darf Err zurückgesetzt werden
lngNummer = Err.Number
strBeschreibung = Err.Description
strQuelle = Err.Source
Call Fehlerdaten_sichern

On Error Resume Next

Fehler_Entwickler = False

'Ohne Fehler (Behandlung gezielt angesprungen) und bei Abbruch durch den Benutzer
'(z. B. Bericht ohne Daten) nicht anhalten
If lngNummer = 0 Or lngNummer = 2501 Then GoTo sprEnde

If Testlauf_aktiv() = True Then GoTo sprEnde
If Nz(TempVars("Benutzer_Entwickler").Value, 0) <> -1 Then GoTo sprEnde
If Nz(TempVars("Frontend_gesperrt").Value, True) <> False Then GoTo sprEnde
If isloaded("Hauptmenü") = False Then GoTo sprEnde
If LCase$(Dateiendung_Datenbank()) = "accde" Then GoTo sprEnde

Debug.Print Format(Now, "hh:mm:ss") & " Fehler " & lngNummer & ": " & strBeschreibung
Fehler_Entwickler = True

'Fehler wird danach nicht aufgerufen: gesicherte Angaben verwerfen
mbFehler_gesichert = False
mlngFehlernummer = 0
mstrFehlerbeschreibung = vbNullString
mstrFehlerquelle = vbNullString
mstrServermeldung = vbNullString
mstrBackenddetails = vbNullString


sprEnde:
'Err für den Aufrufer wiederherstellen
Err.Number = lngNummer
Err.Description = strBeschreibung
Err.Source = strQuelle

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Fehler_Klartext
' Beschreibung   : Verständliche Beschreibung häufiger Fehler für den Benutzer
'---------------------------------------------------------------------------------------
'
Public Function Fehler_Klartext(lngNummer As Long, strServermeldung As String) As String

Dim strText As String

Select Case lngNummer

       'Datenbankzugriff (SQL Server über ODBC)
       Case 3146, 3155, 3156, 3157, 3325, 3622
            If strServermeldung <> vbNullString Then
               strText = "Der SQL Server hat die Aktion abgelehnt: " & strServermeldung
               Else
               strText = "Der Zugriff auf den SQL Server ist fehlgeschlagen. Bitte prüfen Sie die Netzwerkverbindung und versuchen Sie es erneut."
               End If

       Case 3151, 3059
            strText = "Es konnte keine Verbindung zum SQL Server hergestellt werden. Bitte prüfen Sie die Netzwerk- bzw. VPN-Verbindung und ob der Server erreichbar ist."

       Case 3021
            strText = "Es ist kein Datensatz ausgewählt, oder der Datensatz ist nicht mehr vorhanden. Bitte die Liste neu laden."

       Case 3022
            strText = "Der Eintrag ist bereits vorhanden und kann nicht ein zweites Mal gespeichert werden."

       Case 3201, 3200
            strText = "Der Datensatz hängt mit anderen Daten zusammen und kann deshalb nicht gespeichert bzw. gelöscht werden."

       'Eingaben und Werte
       Case 94
            strText = "Ein benötigter Wert fehlt (leeres Feld). Bitte prüfen Sie Ihre Eingaben."

       Case 13
            strText = "Ein Wert hat nicht das erwartete Format (z. B. Text statt Zahl oder Datum). Bitte prüfen Sie Ihre Eingaben."

       Case 6
            strText = "Eine Zahl ist zu groß für die Verarbeitung. Bitte prüfen Sie Ihre Eingaben."

       Case 11
            strText = "Bei einer Berechnung wurde durch null geteilt. Bitte prüfen Sie die eingegebenen Werte."

       'Dateien und Ordner
       Case 52, 53, 75, 76
            strText = "Eine Datei oder ein Ordner wurde nicht gefunden. Bitte prüfen Sie den Pfad (z. B. Programm- und Speicherpfad in den Benutzereinstellungen)."

       Case 55, 70
            strText = "Auf eine Datei kann nicht zugegriffen werden. Sie ist möglicherweise noch geöffnet oder schreibgeschützt. Bitte schließen Sie die Datei und versuchen Sie es erneut."

       Case 57, 68, 71
            strText = "Das Laufwerk ist nicht bereit oder nicht erreichbar."

       Case 61
            strText = "Der Datenträger ist voll."

       'Andere Programme (Outlook, Word, Excel)
       Case 429, 462, -2147023174
            strText = "Ein benötigtes Programm (z. B. Outlook, Word oder Excel) ist nicht installiert oder konnte nicht gestartet werden."

       'Formulare und Berichte
       Case 2450, 2451
            strText = "Ein benötigtes Formular oder ein Bericht ist nicht geöffnet. Bitte öffnen Sie das Menü erneut."

       Case 2212, 2202, 2213
            strText = "Der Drucker ist nicht verfügbar. Bitte prüfen Sie die Druckereinstellungen."

       'Internet und Onlinekomponente
       Case -2147012889, -2147012867, -2147012894, -2147012866, -2147012865, -2147012744
            strText = "Die Onlinekomponente bzw. das Internet ist nicht erreichbar. Bitte prüfen Sie die Internetverbindung und die Adresse in den Datenbankeinstellungen."

       'Ohne Fehlernummer: gezielt gemeldet (siehe Bemerkung)
       Case 0
            strText = "Die Aktion konnte nicht vollständig ausgeführt werden (siehe Bemerkung)."

       Case Else
            strText = "Die Aktion konnte wegen eines unerwarteten Programmfehlers nicht ausgeführt werden."

       End Select


Fehler_Klartext = strText

End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Fehler
' Autor          : Stefan Bauer
' Datum          : 22.11.2013
' Letzte Änderung: 25.11.2026 - Fehlerdaten werden gesichert, bevor On Error sie
'                  zurücksetzt; Meldungen des SQL Servers und Klartext für den Benutzer
' Beschreibung   : Gibt eine Fehlermeldung mit allen verfügbaren Details aus
'---------------------------------------------------------------------------------------
'
Public Sub Fehler(strModul As String, strRoutine As String, Optional XXX_löschen_XXX As Boolean, Optional strBemerkungen As String)

Dim lngNummer As Long
Dim strBeschreibung As String
Dim strQuelle As String
Dim strServermeldung As String
Dim strBackenddetails As String
Dim strKlartext As String
Dim strEmailtext As String
Dim strFehlertext As String
Dim strDetails As String
Dim strBitVersion As String


'Fehlerdaten sichern, bevor die folgende On-Error-Anweisung Err zurücksetzt
'(wurde bereits Fehler_Entwickler aufgerufen, sind sie schon gesichert)
Call Fehlerdaten_sichern

On Error Resume Next

lngNummer = mlngFehlernummer
strBeschreibung = mstrFehlerbeschreibung
strQuelle = mstrFehlerquelle
strServermeldung = mstrServermeldung
strBackenddetails = mstrBackenddetails

'Gesicherte Angaben verbrauchen
mbFehler_gesichert = False
mlngFehlernummer = 0
mstrFehlerbeschreibung = vbNullString
mstrFehlerquelle = vbNullString
mstrServermeldung = vbNullString
mstrBackenddetails = vbNullString


'Abbruch durch den Benutzer (z. B. Bericht ohne Daten) nicht als Fehler melden
If lngNummer = 2501 Then Exit Sub

'Die Bemerkung nicht doppelt ausgeben, wenn sie nur die Fehlerbeschreibung enthält
If strBemerkungen = strBeschreibung Then strBemerkungen = vbNullString

'Ohne Fehlernummer und ohne Bemerkung gibt es nichts zu melden: Die Fehlerbehandlung wurde
'gezielt angesprungen (z. B. nach einer leeren Rückgabe) oder der Fehler ist schon gemeldet
If lngNummer = 0 And strBemerkungen = vbNullString Then Exit Sub

'Im Testlauf (Testlauf_Modul) kein Fehlerfenster: der Fehler kommt in das Protokoll
If Testlauf_aktiv() = True Then
   Call Testlauf_Fehler(strModul, strRoutine, lngNummer, strBeschreibung & IIf(Len(strServermeldung) > 0, " - " & strServermeldung, ""), strBemerkungen)
   Exit Sub
   End If


#If Win64 Then
    strBitVersion = "64 bit"
    #Else
    strBitVersion = "32 bit"
    #End If


strKlartext = Fehler_Klartext(lngNummer, strServermeldung)


'Technische Angaben für den Administrator
strDetails = "Datum: " & Format(Now, "dd.mm.yyyy") & ", " & Format(Now, "hh:mm") & " Uhr" & vbCrLf & _
             "Modul: " & strModul & vbCrLf & _
             "Routine: " & strRoutine & vbCrLf & _
             "Fehlernummer: " & lngNummer & vbCrLf & _
             "Fehlerbeschreibung: " & strBeschreibung & vbCrLf & _
             "Quelle: " & strQuelle & vbCrLf & _
             IIf(strBemerkungen <> vbNullString, "Bemerkung: " & strBemerkungen & vbCrLf, "") & _
             "Datenbankpfad: " & CurrentDb.Name & vbCrLf & _
             "Benutzerkonto: " & CurrentUser() & vbCrLf & _
             "Angemeldeter Benutzer: " & Benutzername & vbCrLf & _
             "DB Version: " & DMax("Versionsnr_Nr", "Versionsnummer") & vbCrLf & _
             "Dateiendung: " & Dateiendung_Datenbank & vbCrLf & _
             "Access: " & Application.Version & " (" & strBitVersion & ", Build " & Application.Build & _
             ", kompiliert: " & Application.IsCompiled & ")"

If strBackenddetails <> vbNullString Then
   strDetails = strDetails & vbCrLf & vbCrLf & "Fehler im Backend-System:" & vbCrLf & strBackenddetails
   End If


'Text für das Fehlerfenster: zuerst Klartext, dann die technischen Angaben
strFehlertext = "WAS IST PASSIERT?" & vbCrLf & strKlartext & vbCrLf & vbCrLf & _
                "WAS KÖNNEN SIE TUN?" & vbCrLf & _
                "Sie können weiterarbeiten. Bitte prüfen Sie, ob die letzte Aktion vollständig ausgeführt wurde. " & _
                "Tritt der Fehler erneut auf, melden Sie ihn bitte mit den folgenden Angaben." & vbCrLf & vbCrLf & _
                "TECHNISCHE ANGABEN" & vbCrLf & strDetails


'Text für die E-Mail
strEmailtext = "<html><head><title>Fehlermeldung von Munus</title>" & vbCrLf & _
               "<style type='text/css'>" & vbCrLf & "body { background-color:#FFFFFF; margin-left:10px; }" & vbCrLf & _
               "p,li,td  { font-size:85%; line-height:100%; font-family:Arial,sans-serif; } </style></head>" & _
               "<body><p><b>Lieber Datenbankadministrator,</b><br><br>Folgender Fehler trat in Munus auf:<br><br>" & _
               "<b>" & HTML_Text(strKlartext) & "</b><br><br>" & _
               Replace(HTML_Text(strDetails), vbCrLf, "<br>") & "<br>"


'Ist das Fehlerfenster noch geöffnet, den Fehler als Folgefehler anhängen (die Ursache bleibt oben)
If isloaded("Infofenster Fehlermeldung") = True Then
   If Forms("Infofenster Fehlermeldung").visible = True Then
      Forms("Infofenster Fehlermeldung").Fehlermeldung.Value = Forms("Infofenster Fehlermeldung").Fehlermeldung.Value & vbCrLf & vbCrLf & _
            "WEITERER FEHLER (möglicherweise eine Folge des ersten)" & vbCrLf & strKlartext & vbCrLf & strDetails
      Forms("Infofenster Fehlermeldung").Fehlermeldung_Email.Value = Forms("Infofenster Fehlermeldung").Fehlermeldung_Email.Value & _
            "<br><br><b>Weiterer Fehler:</b><br>" & Replace(HTML_Text(strDetails), vbCrLf, "<br>") & "<br>"
      Exit Sub
      End If
   End If


'Falls möglich, das Formular mit der Fehlermeldung anzeigen
DoCmd.OpenForm "Infofenster Fehlermeldung", acNormal, , , acFormEdit, acHidden

If isloaded("Infofenster Fehlermeldung") = True Then
   Forms("Infofenster Fehlermeldung").Fehlermeldung.Value = strFehlertext
   Forms("Infofenster Fehlermeldung").Fehlermeldung_Email.Value = strEmailtext
   Forms("Infofenster Fehlermeldung").visible = True
   Exit Sub
   End If


'Falls nicht, direkt die Rückfrage zur Fehlermail anzeigen
Call Fehler_Email(strFehlertext, strEmailtext)

End Sub



'Zeichen, die in HTML eine Bedeutung haben, maskieren
Private Function HTML_Text(ByVal strText As String) As String

strText = Replace(strText, "&", "&amp;")
strText = Replace(strText, "<", "&lt;")
strText = Replace(strText, ">", "&gt;")
HTML_Text = strText

End Function



'------------------------------------------------------------------------------------------
' Prozedur        : Fehler_Email
' Autor           : Stefan
' Datum           : 25.08.2019
' Letzte Änderung : 25.11.2026
' Beschreibung    : Verschickt die E-Mail mit der Fehlermeldung an den DB-Entwickler
'------------------------------------------------------------------------------------------
'
Public Sub Fehler_Email(strFehlertext As String, strEmailtext As String)

Dim strRückgabetext As String
Dim strEmpfänger As String


On Error Resume Next

'Im Testlauf keine Fehlermails: Fehler stehen im Protokoll des Testlaufs
If Testlauf_aktiv() = True Then Exit Sub


strRückgabetext = "Soll die Fehlermeldung per E-Mail an den Datenbankadministrator verschickt werden?" & vbCrLf & vbCrLf & _
                  "HINWEIS: Bitte beschreiben Sie in der E-Mail noch kurz, wie es zu dem Fehler kam (ggf. mit Screenshot und IDs der betroffenen Datensätze)." & vbCrLf & vbCrLf & _
                  strFehlertext


'Fragen, ob eine E-Mail mit der Fehlermeldung an den Administrator verschickt werden soll
Select Case Meldung(strRückgabetext, vbExclamation + vbYesNo, "Fehler in Munus")

       Case vbNo
            Exit Sub

       End Select


'Ende der E-Mail
strEmailtext = strEmailtext & "<br><br>Viele Grüße<br><br><br>" & Benutzername & "<br><br></body></html>"


'Die Empfängeradresse des Datenbankadministrators bestimmen
strEmpfänger = SPAktionsabfrage_str("Prod_Aufruf_Admin_Email", 3)


'Jetzt die Fehlermeldung per E-Mail verschicken
If Funktion_Mailversand(strEmpfänger, vbNullString, vbNullString, "Fehlermeldung - Munus", strEmailtext, _
                        True, False, False, "Fehlermeldung - Munus") = False Then
   Meldung "Die Fehlermeldung konnte nicht per E-Mail versandt werden! Bitte benachrichtigen Sie den Administrator auf anderem Weg.", vbExclamation, "Fehler in Munus"
   Exit Sub
   End If


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Screenshot_erzeugen
' Autor           : Stefan
' Datum           : 25.08.2019
' Letzte Änderung : 25.08.2019
' Beschreibung    : Erstellt einen Screenshot vom gesamten Bildschirminhalt oder dem aktiven Fenster
'------------------------------------------------------------------------------------------
'
Public Sub Screenshot_erzeugen(ByVal Aktives_Fenster As Boolean)

Const KEYEVENTF_KEYUP = &H2
Const VK_MENU = &H12
Const VK_SNAPSHOT = &H2C

On Error Resume Next   'Fehler beim Tastendruck sind unkritisch

If Aktives_Fenster = True Then keybd_event VK_MENU, 0, 0, 0 '' ALT-Taste

keybd_event VK_SNAPSHOT, 0, 0, 0 '' Druck-Taste
keybd_event VK_SNAPSHOT, 0, KEYEVENTF_KEYUP, 0

If Aktives_Fenster = True Then keybd_event VK_MENU, 0, KEYEVENTF_KEYUP, 0

DoEvents

End Sub
