Option Compare Database




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Datenbankmenue
' Autor          : Stefan
' Datum          : 06.03.2018
' Beschreibung   : Ruft das Datenbankmenü auf
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Datenbankmenue()


On Error GoTo sprFehler

If TempVars("Benutzer_Berechtigungen_setzen").Value = 0 Then
   Call Erfolgsmeldung(2, "Der angemeldete Benutzer hat nicht die nötige Berechtigung um das Datenbankmenü aufzurufen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If



'Die Datengrundlage für die Unterformulare laden
If SPRecordsource("Prod_Aufruf_PersAdr", "_DE", TempVars("DE_ID").Value, , 7) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_DE", TempVars("DE_ID").Value, , 7) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersKto", "_DE", TempVars("DE_ID").Value, , 7) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_DE", TempVars("DE_ID").Value, , 7) = "" Then GoTo sprFehler


'Das Datenbankmenü versteckt öffnen
DoCmd.OpenForm "Datenbankmenü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Datenbankmenü"), "Prod_Aufruf_Datenbankeinstellungen", TempVars("VER_ID").Value, 1) = False Then Exit Sub

'Jetzt die Unterformulare einstellen
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Datenbankmenü", "DE_Unterformular_Adresse", "Adresse Mehrfachtreffer", "ptProd_Aufruf_PersAdr_", False, 1, "PersAdr_inaktuell") = False Then Exit Sub
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Datenbankmenü", "DE_Unterformular_Email", "Email Mehrfachtreffer", "ptProd_Aufruf_PersEmail_", False, 1, "PersEmail_inaktuell") = False Then Exit Sub
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Datenbankmenü", "DE_Unterformular_Konto", "Konto Mehrfachtreffer", "ptProd_Aufruf_PersKto_", False, 1, "PersKto_inaktuell") = False Then Exit Sub
If UFO_nach_HFO_einstellen_Mehrfachtreffer("Datenbankmenü", "DE_Unterformular_Telefon", "Rufnummer Mehrfachtreffer", "ptProd_Aufruf_PersTel_", False, 1, "PersTel_inaktuell") = False Then Exit Sub


'Die Aufrufart festlegen
Forms("Datenbankmenü").Aufrufart.Value = 1

'Nutzung der Datenbank nur für Entwickler einstellbar
Forms("Datenbankmenü").DE_DB_Nutzungsart.visible = (TempVars("Benutzer_Entwickler").Value = -1)

'Logo austauschen nur für Entwickler
Forms("Datenbankmenü").Button_Logo_austauschen.visible = (TempVars("Benutzer_Entwickler").Value = -1)

'Jetzt auf sichtbar schalten
Forms("Datenbankmenü").visible = True




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenbankeinstellungen", "Aufruf_Datenbankmenue", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur        : Datenbankeinstellungen_online_stellen
' Autor           : Stefan
' Datum           : 21.07.2021
' Letzte Änderung : 23.07.2021
' Beschreibung    : Stellt die Datenbankeinstellungen online
'---------------------------------------------------------------------------------------
'
Public Sub Datenbankeinstellungen_online_stellen()

On Error GoTo sprFehler

Dim strParameter As String
Dim rst As DAO.Recordset




'Sicherheitsfrage vor dem Start
Select Case Meldung("Sollen wirklich alle Datenbankeinstellungen in die Onlinekomponente übertragen werden?" & vbCrLf & vbCrLf & _
                   "Hinweis: Die vorherigen Werte werden damit überschrieben. Dies kann zu Fehlfunktionen führen, wenn nicht mehr vorhandene Datenbankeinstellungen noch für gespeicherte Freizeiten / Anmeldungen benötigt werden!", vbQuestion + vbYesNo, "Sicherheitsfrage vor Durchführung")
                   
       Case vbNo
            Exit Sub
            
       End Select



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Sub
   End If



'Zuerst die alten Datenbankeinstellungen löschen
strParameter = vbNullString
strParameter = strParameter & "DE_ID=" & TempVars("DE_ID").Value & "&"   'Feldname wie in datenbankeinstellungen_delete.php
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

      
'Jetzt über die Schnittstelle durchführen - Rückmeldung bei Fehler geben
If Onlineschnittstelle("datenbankeinstellungen_delete.php", 1, strParameter, "Datenbankeinstellungen") < 0 Then
   Call Erfolgsmeldung(2, "Fehler Löschen der Datenbankeinstellungen: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
   GoTo sprFehler
   Else
   Call Erfolgsmeldung(2, "Die alten Datenbankeinstellungen wurde erfolgreich aus der Onlinedatenbank gelöscht!", 0, True, False)
   End If



'Alle Datenbankeinstellungen laden
Set rst = SPRecordset("Prod_Aufruf_Datenbankeinstellungen", 1, TempVars("VER_ID").Value, 2)

With rst

     If .EOF Then GoTo sprFehler
               
     .MoveFirst
               
     'Parameter zusammenstellen
     strParameter = vbNullString
     strParameter = strParameter & "DE_ID=" & .Fields("DE_ID").Value & "&"
     strParameter = strParameter & "DE_VER_ID=" & .Fields("DE_VER_ID").Value & "&"
     strParameter = strParameter & "DE_VER_Bezeichnung=" & URLEncode(CNullString(.Fields("DE_VER_Bezeichnung").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_VER_Bezeichnung_mittel=" & URLEncode(CNullString(.Fields("DE_VER_Bezeichnung_mittel").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_VER_Bezeichnung_kurz=" & URLEncode(CNullString(.Fields("DE_VER_Bezeichnung_kurz").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_Strasse=" & URLEncode(CNullString(.Fields("Adr_Strasse").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_Nr_von=" & .Fields("Adr_Nr_von").Value & "&"
     strParameter = strParameter & "Adr_Buchstabe=" & URLEncode(CNullString(.Fields("Adr_Buchstabe").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Adr_PLZ=" & .Fields("Adr_PLZ").Value & "&"
     strParameter = strParameter & "Adr_Ort=" & URLEncode(CNullString(.Fields("Adr_Ort").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Tel_Vorwahl=" & .Fields("Tel_Vorwahl").Value & "&"
     strParameter = strParameter & "Tel_Rufnummer=" & .Fields("Tel_Rufnummer").Value & "&"
     strParameter = strParameter & "Fax_Vorwahl=" & .Fields("Fax_Vorwahl").Value & "&"
     strParameter = strParameter & "Fax_Rufnummer=" & .Fields("Fax_Rufnummer").Value & "&"
     strParameter = strParameter & "Email_Adresse=" & URLEncode(CNullString(.Fields("Email_Adresse").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Email_Adresse_Kassierer=" & URLEncode(CNullString(.Fields("Email_Adresse_Kassierer").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_VER_URL=" & URLEncode(CNullString(.Fields("DE_VER_URL").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_Online_URL=" & URLEncode(CNullString(.Fields("DE_Online_URL").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_PersGmd_bestaetigen_URL=" & URLEncode(CNullString(.Fields("DE_PersGmd_bestaetigen_URL").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_NLS_URL=" & URLEncode(CNullString(.Fields("DE_NLS_URL").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "DE_Pers_Religion_Anzeige=" & CInt(.Fields("DE_Pers_Religion_Anzeige").Value) & "&"
     strParameter = strParameter & "DE_Format_Bestaetigungsmails=" & CInt(.Fields("DE_Format_Bestaetigungsmails").Value) & "&"
     strParameter = strParameter & "DE_VER_Datenschutzerklaerung=" & URLEncode(CNullString(.Fields("DE_VER_Datenschutzerklaerung").Value), False, False, False, 1) & "&"
     strParameter = strParameter & "Benutzername=" & URLEncode(Benutzername, False, True, False, 1) & "&"
               
     'Zeitangabe hinzufügen, um den Internetcache zu umgehen
     strParameter = strParameter & "zz=" & Format(Time, "hhmmss")

     'Leerzeichen bereinigen
     strParameter = Replace(strParameter, " ", "%20")
    
     'Jetzt über die Schnittstelle durchführen - Rückmeldung bei Fehler geben
     If Onlineschnittstelle("datenbankeinstellungen_insert.php", 1, strParameter, "Datenbankeinstellungen") < 0 Then
        Call Erfolgsmeldung(2, "Fehler beim Onlinestellen der Datenbankeinstellungen: " & TempVars("XML_Rückmeldung_Klartext").Value, 2, True, False)
        GoTo sprFehler
        End If
          
     .Close

     End With


Set rst = Nothing



Call Erfolgsmeldung(2, "Die Datenbankeinstellungen wurden erfolgreich in die Onlinedatenbank eingetragen!", 0, True, False)



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Datenbankeinstellungen", "Datenbankeinstellungen_online_stellen", 0, Err.Description)


End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Logo_austauschen
' Beschreibung   : Tauscht das Logo in allen Berichten und Formularen aus, die ein
'                  Bildfeld "Logo" haben. Aufruf über das Datenbankmenü, nur für
'                  Entwickler und nicht im gesperrten Frontend. Der Pfad der Datei wird
'                  in der lokalen Tabelle Frontendeinstellungen (FE_Logo) gespeichert,
'                  damit Munus_Import das Logo nach einem Import wieder einsetzen kann.
'---------------------------------------------------------------------------------------
'
Public Sub Logo_austauschen()

Dim fDialog As Office.FileDialog
Dim strDatei As String
Dim strStart As String
Dim strBericht As String

On Error GoTo sprFehler

If TempVars("Benutzer_Entwickler").Value <> -1 Then
   Call Erfolgsmeldung(2, "Das Logo kann nur ein Benutzer mit der Berechtigung Entwickler austauschen!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If

If TempVars("Frontend_gesperrt").Value = True Then
   Call Erfolgsmeldung(2, "Im gesperrten Frontend lassen sich Berichte und Formulare nicht ändern!", 2, True, False, vbExclamation, "Fehlermeldung")
   Exit Sub
   End If


'Startordner: Ordner des zuletzt gewählten Logos, sonst Ordner der Datenbank
strStart = Logo_Pfad()
If strStart <> "" Then strStart = Left$(strStart, InStrRev(strStart, "\"))
If strStart = "" Then strStart = Application.CurrentProject.Path & "\"

If Testlauf_aktiv() = True Then
   strDatei = Testlauf_Datei("*.png;*.jpg;*.jpeg;*.bmp;*.gif")
   Else
   Set fDialog = Application.FileDialog(msoFileDialogFilePicker)
   With fDialog
        .AllowMultiSelect = False
        .Title = "Logo auswählen"
        .InitialFileName = strStart
        .Filters.Clear
        .Filters.Add "Bilder", "*.png;*.jpg;*.jpeg;*.bmp;*.gif"
        If .Show = True Then strDatei = CStr(.SelectedItems(1))
        End With
   End If

If strDatei = "" Then Exit Sub

If Meldung("Das Logo wird in allen Berichten und Formularen mit einem Bildfeld ""Logo"" durch" & vbCrLf & _
          strDatei & vbCrLf & "ersetzt." & vbCrLf & vbCrLf & _
          "Offene Berichte werden dafür geschlossen. Fortfahren?", vbQuestion + vbYesNo, "Logo austauschen") <> vbYes Then Exit Sub

DoCmd.Hourglass True
strBericht = Logo_einsetzen(strDatei)
DoCmd.Hourglass False

Call Logo_Pfad_speichern(strDatei)

Meldung strBericht & vbCrLf & vbCrLf & _
       "Bitte danach im VBA-Editor 'Debuggen -> Kompilieren' ausführen.", vbInformation, "Logo austauschen"

On Error GoTo 0
Exit Sub

sprFehler:
DoCmd.Hourglass False

If Fehler_Entwickler() = True Then Stop: Resume

Call Fehler("Datenbankeinstellungen", "Logo_austauschen", 0, Err.Description)

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Logo_einsetzen
' Beschreibung   : Bettet die Bilddatei in jedes Bildfeld "Logo" aller Berichte und
'                  Formulare ein. Offene Berichte werden geschlossen, offene Formulare
'                  übersprungen. Gibt eine Zusammenfassung zurück.
'---------------------------------------------------------------------------------------
'
Public Function Logo_einsetzen(ByVal strDatei As String) As String
On Error GoTo sprFehler


Dim obj As AccessObject
Dim lngBerichte As Long
Dim lngFormulare As Long
Dim strFehler As String
Dim strMeldung As String

If Dir$(strDatei) = "" Then
   Logo_einsetzen = "Die Datei " & strDatei & " wurde nicht gefunden."
   Exit Function
   End If

For Each obj In CurrentProject.AllReports
    If obj.IsLoaded Then DoCmd.Close acReport, obj.Name, acSaveNo
    Select Case Logo_in_Objekt(acReport, obj.Name, strDatei, strMeldung)
           Case 1: lngBerichte = lngBerichte + 1
           Case -1: strFehler = strFehler & vbCrLf & "Bericht " & obj.Name & ": " & strMeldung
           End Select
Next obj

For Each obj In CurrentProject.AllForms
    If obj.IsLoaded Then
       'Offene Formulare lassen sich nicht im Entwurf ändern; mit Logo melden
       If Logo_im_offenen_Formular(obj.Name) Then strFehler = strFehler & vbCrLf & "Formular " & obj.Name & ": ist geöffnet, nicht geändert"
       Else
       Select Case Logo_in_Objekt(acForm, obj.Name, strDatei, strMeldung)
              Case 1: lngFormulare = lngFormulare + 1
              Case -1: strFehler = strFehler & vbCrLf & "Formular " & obj.Name & ": " & strMeldung
              End Select
       End If
Next obj

Logo_einsetzen = "Logo ausgetauscht in " & lngBerichte & " Berichten und " & lngFormulare & " Formularen."
If strFehler <> "" Then Logo_einsetzen = Logo_einsetzen & vbCrLf & vbCrLf & "Nicht geändert:" & strFehler

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenbankeinstellungen", "Logo_einsetzen")

End Function


'Ein Objekt im Entwurf öffnen und das Logo einsetzen. Rückgabe: 1 geändert, 0 kein Logo, -1 Fehler
Private Function Logo_in_Objekt(ByVal intTyp As Integer, ByVal strName As String, ByVal strDatei As String, _
                                ByRef strMeldung As String) As Integer

Dim ctl As Control
Dim bGefunden As Boolean

On Error GoTo sprFehler

If intTyp = acReport Then
   DoCmd.OpenReport strName, acViewDesign, , , acHidden
   For Each ctl In Reports(strName).Controls
       If ctl.Name = "Logo" And ctl.ControlType = acImage Then bGefunden = True: Exit For
   Next ctl
   Else
   DoCmd.OpenForm strName, acDesign, , , , acHidden
   For Each ctl In Forms(strName).Controls
       If ctl.Name = "Logo" And ctl.ControlType = acImage Then bGefunden = True: Exit For
   Next ctl
   End If

If bGefunden Then
   ctl.PictureType = 0          'eingebettet
   ctl.Picture = strDatei
   ctl.SizeMode = acOLESizeZoom
   DoCmd.Close intTyp, strName, acSaveYes
   Logo_in_Objekt = 1
   Else
   DoCmd.Close intTyp, strName, acSaveNo
   Logo_in_Objekt = 0
   End If
Exit Function

sprFehler:
'Bewusst ohne Fehlermeldung: Rückgabe -1 und Meldungstext an den Aufrufer
Logo_in_Objekt = -1
strMeldung = Err.Description
On Error Resume Next
DoCmd.Close intTyp, strName, acSaveNo

End Function


Private Function Logo_im_offenen_Formular(ByVal strName As String) As Boolean
Dim ctl As Control
'Bewusst ohne Fehlermeldung: Logo ist optional
On Error Resume Next
For Each ctl In Forms(strName).Controls
    If ctl.Name = "Logo" Then Logo_im_offenen_Formular = True: Exit Function
Next ctl
End Function


'Pfad des zuletzt eingesetzten Logos aus der lokalen Tabelle Frontendeinstellungen
Public Function Logo_Pfad() As String
'Bewusst ohne Fehlermeldung: Feld FE_Logo fehlt in älteren Frontends
On Error Resume Next
Logo_Pfad = Nz(DLookup("FE_Logo", "Frontendeinstellungen", "FE_ID=1"), "")
End Function


'Pfad speichern; das Feld FE_Logo wird bei Bedarf angelegt
Private Sub Logo_Pfad_speichern(ByVal strDatei As String)
On Error GoTo sprFehler


Dim db As DAO.Database
Dim fld As DAO.Field

Set db = CurrentDb
On Error Resume Next
Set fld = db.TableDefs("Frontendeinstellungen").Fields("FE_Logo")
If Err.Number <> 0 Then
   Err.Clear
   db.Execute "ALTER TABLE Frontendeinstellungen ADD COLUMN FE_Logo TEXT(255)", dbFailOnError
   End If
On Error GoTo sprFehler

db.Execute "UPDATE Frontendeinstellungen SET FE_Logo='" & Replace(strDatei, "'", "''") & "' WHERE FE_ID=1", dbFailOnError

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Datenbankeinstellungen", "Logo_Pfad_speichern")

End Sub



'---------------------------------------------------------------------------------------
' Prozedur       : Logo_nach_Import_einsetzen
' Beschreibung   : Munus_Import merkt ein eigenes Logo vor (Datenbankeigenschaft
'                  Munus_Logo_einsetzen). Beim Start setzt ein Entwickler es hier wieder
'                  ein; erst dann ist das Projekt kompiliert und die Entwürfe lassen sich
'                  gefahrlos öffnen.
'---------------------------------------------------------------------------------------
'
Public Sub Logo_nach_Import_einsetzen()

Dim bVorgemerkt As Boolean
Dim strDatei As String

On Error Resume Next
bVorgemerkt = CurrentDb.Properties("Munus_Logo_einsetzen").Value
On Error GoTo sprFehler
If Not bVorgemerkt Then Exit Sub

If TempVars("Benutzer_Entwickler").Value <> -1 Or TempVars("Frontend_gesperrt").Value = True Then Exit Sub

strDatei = Logo_Pfad()
If strDatei <> "" And Dir$(strDatei) <> "" Then
   If Meldung("Nach dem Import das eigene Logo wieder in Berichte und Formulare einsetzen?" & vbCrLf & vbCrLf & strDatei, _
             vbQuestion + vbYesNo, "Logo") = vbYes Then
      DoCmd.Hourglass True
      Meldung Logo_einsetzen(strDatei), vbInformation, "Logo"
      DoCmd.Hourglass False
      End If
   End If

CurrentDb.Properties("Munus_Logo_einsetzen").Value = False

On Error GoTo 0
Exit Sub

sprFehler:
DoCmd.Hourglass False
Call Fehler("Datenbankeinstellungen", "Logo_nach_Import_einsetzen", 0, Err.Description)

End Sub
