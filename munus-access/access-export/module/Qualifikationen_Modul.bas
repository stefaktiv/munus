Option Compare Database




'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Qualifikationen_Menü
' Autor          : Stefan
' Datum          : 04.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Qualifikationen_Menü()

On Error GoTo sprFehler

'Datenbasis für aktuelle Qualifikationen erstellen
If SPRecordsource("Prod_Aufruf_Qualifikationen", "_akt", 0, 1) = "" Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_Qualifikationen", "_fehlt", 0, 2) = "" Then GoTo sprFehler



'Jetzt das Menü öffnen
DoCmd.OpenForm "Qualifikationen Menü", acNormal, , , acFormEdit, acHidden


'Die Sortierung einstellen
Forms("Qualifikationen Menü").QF_Unterformular_aktuelle.Form.OrderBy = "Pers_Nachname, Pers_Vorname, Pers_Geburtsdatum, QF_Art_Klartext"
Forms("Qualifikationen Menü").QF_Unterformular_aktuelle.Form.OrderByOn = True

Forms("Qualifikationen Menü").QF_Unterformular_offen_FZ.Form.OrderBy = "FZ_Beginn DESC, FZ_Titel, Ausgabetext, Pers_Nachname, Pers_Vorname"
Forms("Qualifikationen Menü").QF_Unterformular_offen_FZ.Form.OrderByOn = True


'Sichtbar schalten
Forms("Qualifikationen Menü").visible = True

'Den Reiter mit den Freizeitmitarbeitern gleich aktivieren
Forms("Qualifikationen Menü").QF_Seite_Offen_FZ.SetFocus



On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Aufruf_Qualifikationen_Menü", 0, Err.Description)


End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Qualifikation_Aufruf_Einfachtreffer
' Autor          : Stefan
' Datum          : 27.09.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Qualifikation_Aufruf_Einfachtreffer()

Dim objFormular As Form

On Error GoTo sprFehler


Dim intQF_IF As Long

If isloaded("Person Menü") = False Then Exit Sub


'Kopierte Einträge dürfen nicht verändert werden
If Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.QF_Kopie.Value = True Then
   Call Erfolgsmeldung(2, "Einträge zu Qualifikationen, die aus der Zentraldatei kopiert wurden, dürfen nicht verändert werden!", 2, True, False)
   Exit Sub
   End If


'Die QF-ID befüllen
intQF_IF = Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.QF_ID.Value


'Das Unterformular einstellen
Forms("Person Menü").Person_Unterformular_Qualifikationen.SourceObject = "PersQF Einfachtreffer"

'Das Formular übernehmen
Set objFormular = Forms("Person Menü").Person_Unterformular_Qualifikationen.Form

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(objFormular, "Prod_Aufruf_Qualifikation", intQF_IF) = False Then Exit Sub

'Im Lesemodus die Eingabefelder sperren
Select Case Forms("Person Menü").Aufrufart.Value

       Case Is = 0
            If Formular_Felder_sperren(Forms("Person Menü").Person_Unterformular_Qualifikationen.Form) = False Then GoTo sprFehler
            
       End Select

'Voreinstellungen zum Formular
objFormular.QF_Art_Klartext.Value = objFormular.QF_Art.Value
objFormular.QF_Stufe_Klartext.Value = objFormular.QF_Stufe.Value

If Qualifikation_Einfachtreffer_anpassen(False) = False Then
   Call Erfolgsmeldung(2, "Fehler beim Anpassen des Menüs für die Qualifikation!", 2, True, False)
   End If

'Die Felder sperren lassen, wenn die Aufrufart entsprechend ist, oder die Berechtigung zur Datenänderung fehlt
If Forms("Person Menü").Aufrufart.Value = 0 Then
   If Formular_Felder_sperren(objFormular) = False Then GoTo sprFehler
   End If





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Qualifikation_Aufruf_Einfachtreffer", 0, Err.Description)


End Sub


'---------------------------------------------------------------------------------------
' Prozedur       : Qualifikation_Einfachtreffer_anpassen
' Autor          : Stefan
' Datum          : 28.09.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Qualifikation_Einfachtreffer_anpassen(bDatenänderung As Boolean) As Boolean

On Error GoTo sprFehler

Dim objFormular As Variant


If isloaded("Person Menü") = False Then Exit Function


Set objFormular = Forms("Person Menü").Person_Unterformular_Qualifikationen.Form


Select Case objFormular.QF_Art.Value
       
       'Schulungen
       Case 1000 To 1999, 3000 To 3999
            objFormular.Button_Übernehmen.SetFocus
            objFormular.QF_Stufe_Bez.visible = False
            objFormular.QF_Stufe_Klartext.visible = False
            objFormular.QF_beschränkte_Gültigkeit.visible = True
            objFormular.QF_gültig_von.visible = True
            objFormular.QF_gültig_bis.visible = True
            objFormular.QF_gültig_von.enabled = objFormular.QF_beschränkte_Gültigkeit.Value
            objFormular.QF_gültig_bis.enabled = objFormular.QF_beschränkte_Gültigkeit.Value
            
            If bDatenänderung = True And objFormular.QF_Stufe.Value > 0 Then
               objFormular.QF_Stufe.Value = 0
               End If

       'Allgemeine Qualifikationen
       Case 2000 To 2999, 4000 To 4999
            objFormular.Button_Übernehmen.SetFocus
            objFormular.QF_Stufe_Bez.visible = True
            objFormular.QF_Stufe_Klartext.visible = True
            objFormular.QF_beschränkte_Gültigkeit.visible = False
            objFormular.QF_gültig_von.visible = False
            objFormular.QF_gültig_bis.visible = False
            
            If bDatenänderung = True And objFormular.QF_beschränkte_Gültigkeit.Value = True Then
               objFormular.QF_beschränkte_Gültigkeit.Value = False
               End If
            
       End Select




Qualifikation_Einfachtreffer_anpassen = True


On Error GoTo 0
Exit Function

sprFehler:


Qualifikation_Einfachtreffer_anpassen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Qualifikation_Einfachtreffer_anpassen", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_QF_löschen
' Autor          : Stefan Bauer
' Datum          : 27.09.2018
' Beschreibung   : Löscht eine Qualifikation
'---------------------------------------------------------------------------------------
'
Function Funktion_QF_löschen(intQF_ID As Integer, bFormularSchließen As Boolean, _
                             varFormularSchließen As Variant, bHinweistextAnzeigen As Boolean) As Boolean


On Error GoTo sprFehler



'Sicherheitshalber vor dem Löschen rückfragen
Select Case Meldung("Sollen die Angaben zur Qualifikation mit der ID " & intQF_ID & " " & _
                   "tatsächlich gelöscht werden?", vbYesNo + vbQuestion, "Eintrag zur Qualifikation löschen?")
            
            Case vbNo
                 Funktion_QF_löschen = False
                 Exit Function
            
            End Select



'Das Formular schließen falls gewünscht
If bFormularSchließen = True Then
   DoCmd.Close acForm, varFormularSchließen, acSaveNo
   End If



'Jetzt die gespeicherte Prozedur zum Löschen von Datensätzen aufrufen - zuletzt geändert am: 27.09.2018
If SPAktionsabfrage("Prod_Delete_Qualifikation", 0, intQF_ID) = 0 Then
   
   'Jetzt den Hinweistext anzeigen, dass die Verknüpfung zur Qualifikation NICHT gelöscht wurde
   If bHinweistextAnzeigen = True Then Call Erfolgsmeldung(2, "Fehler beim Löschen des Eintrags zur Qualifikation mit der ID " & intQF_ID, 2, True, False)
   
   Funktion_QF_löschen = False
   Exit Function
   
   Else
   
   'Jetzt den Hinweistext anzeigen, dass der Eintrag zur Qualifikation gelöscht wurde
   If bHinweistextAnzeigen = True Then Call Erfolgsmeldung(2, "Letzte Aktion: " & Format(Time, "HH:MM") & " Uhr: Eintrag zur Qualifikation mit der ID " & intQF_ID & _
                                                           " gelöscht", 0, True, False)

   End If



Funktion_QF_löschen = True


On Error GoTo 0
Exit Function


sprFehler:

Funktion_QF_löschen = False

Call Fehler("Qualifikationen_Modul", "Funktion_QF_löschen", 0, Err.Description)

End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Qualifikation_Zentraldatei
' Autor           : Stefan
' Datum           : 28.09.2018
' Letzte Änderung : 08.10.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Qualifikation_Zentraldatei(intPers_ID As Long, intPersFZ_ID As Long) As Integer

On Error GoTo sprFehler




'Jetzt in der Zentraldatei nach möglichen Treffern suchen
Select Case SPAktionsabfrage("Prod_Suche_Qualifikation", 1, intPers_ID, TempVars("VER_ID").Value, intPersFZ_ID, 1)
            
       
       'Kein Treffer
       Case Is = -1
            Qualifikation_Zentraldatei = -1
            Exit Function
       
       
       'Ein eindeutiger Treffer wurde gefunden
       Case Is = 1
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein aktueller Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname, Vorname und Geburtsdatum). Soll der Treffer zur möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Qualifikation zur Person in Zentraldatei gefunden")
                    
                   Case vbNo
                        Qualifikation_Zentraldatei = -1
                        GoTo sprAusstieg
                    
                   Case vbYes
                        Qualifikation_Zentraldatei = 1
                        
                   End Select
       
       
       'Ein möglicher Treffer wurde gefunden - Nachname plus Geburtsdatum
       Case Is = 2
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein möglicher Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname und Geburtsdatum - unrelevante Treffer bei Zwillingsgeschwistern möglich). Soll der Treffer zur Prüfung und möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Qualifikation zur Person in Zentraldatei gefunden")
                                
                   Case vbNo
                        Qualifikation_Zentraldatei = -1
                        GoTo sprAusstieg
                        
                   Case vbYes
                        Qualifikation_Zentraldatei = 2
                        
                   End Select
                    
                    
       'Ein möglicher Treffer wurde gefunden - Nachname und Vorname
       Case Is = 3
            Select Case Meldung(strHinweistext & "In der Zentraldatei wurde ein möglicher Eintrag bei einem anderen Verband " & _
                                "zur Person gefunden (Zuordnung anhand Nachname und Vorname - unrelevante Treffer bei Personen mit häufigen Nachnamen möglich). Soll der Treffer zur Prüfung und möglichen Übernahme angezeigt werden?", vbYesNo + vbQuestion, _
                                "Aktuelles Qualifikation zur Person in Zentraldatei gefunden")
                                
                   Case vbNo
                        Qualifikation_Zentraldatei = -1
                        GoTo sprAusstieg
                        
                   Case vbYes
                        Qualifikation_Zentraldatei = 3
                        
                   End Select
                    
                    
       Case Else
            GoTo sprAusstieg
       
       End Select



'Die Datengrundlage erstellen
If SPRecordsource("Prod_Suche_Qualifikation", "_zentral", intPers_ID, TempVars("VER_ID").Value, intPersFZ_ID, 2) = "" Then
   Call Erfolgsmeldung(2, "Fehler beim Laden der zentral verfügbaren Daten zur Qualifikation!", 3, True, False)
   GoTo sprAusstieg
   End If


'Jetzt das passende Formular einstellen
Forms("Person Menü").Person_Unterformular_Qualifikationen.SourceObject = "QF Suchtreffer zentral"


'Jetzt das Formular anhand des Trefferergebnisses einstellen
Select Case Qualifikation_Zentraldatei

       Case Is = 1
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Überschrift.Value = "Eindeutige Treffer anhand von Nachname, Vorname und Geburtsdatum"
             
       Case Is = 2
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Überschrift.Value = "Möglicher Treffer anhand von Nachname und Geburtsdatum. Bitte beim entsprechenden Verband abklären."
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Abbrechen.SetFocus
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Übernehmen.visible = False
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Abbrechen.Caption = "Schließen"
            
       Case Is = 3
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Überschrift.Value = "Möglicher Treffer anhand von Nachname und Vorname. Bitte beim entsprechenden Verband abklären."
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Abbrechen.SetFocus
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Übernehmen.visible = False
            Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Button_Abbrechen.Caption = "Schließen"
               
       End Select


'Die Pers-ID übergeben
Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.Pers_ID.Value = intPers_ID

'Die korrekte Sortierung einstellen
Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.OrderBy = "QF_Art, QF_gültig_von, QF_gültig_bis, QF_Stufe"
Forms("Person Menü").Person_Unterformular_Qualifikationen.Form.OrderByOn = True




sprAusstieg:




On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Qualifikation_Zentraldatei", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Qualifikation_für_alle_TN_eintragen
' Autor          : Stefan
' Datum          : 30.09.2018 - zuletzt geändert am: 21.05.2019
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Qualifikation_für_alle_TN_eintragen(FZ_ID As Long)
On Error GoTo sprFehler


Dim intQF_ID As Long
Dim intQF_Art As Long
Dim intZähler_Insert As Integer
Dim intZähler_Update As Integer
Dim rst As DAO.Recordset


'Das Freizeitmenü erst einmal speichern
Call Freizeit_Änderungen_speichern(False)

'Die Qualifikationsart der Schulung übernehmen
intQF_Art = Forms("Freizeit Menü").QF_Art.Value


'Prüfen, ob überhaupt eine Qualifikationsart für die Schulung ausgewählt ist
If intQF_Art = 0 Then
   Call Erfolgsmeldung(2, "Es ist noch keine Schulungsart für die Freizeit festgelegt!", 1, True, False)
   Exit Sub
   End If


'Sicherheitsabfrage vor Datenbankeintrag
Select Case Meldung("Soll wirklich bei allen Teilnehmern der Schulung die entsprechende Qualifikation eingetragen werden?" & vbCrLf & vbCrLf & _
                   "Bitte vergewissern Sie sich, dass kein Teilnehmer bei der Schulung gefehlt hat", vbYesNo + vbQuestion, "Sicherheitsfrage vor Datenänderung")
       Case vbNo
            Exit Sub
       End Select



'Den Recordset mit den aktuellen Freizeitteilnehmern holen
Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Aufruf_Freizeit_Teilnehmer] WHERE StorniertOderAbgesagt=0 AND PersFZ_Warteliste=0")


With rst
     If .EOF Then
        Call Erfolgsmeldung(2, "Offensichtlich sind keine Teilnehmer für die Freizeit vorhanden!", 1, True, False)
        Set rst = Nothing
        Exit Sub
        End If
        
     .MoveFirst
     
     Do Until .EOF
                
        'Prüfen, ob bereits eine Qualifikation für die Anmeldung eingetragen wurde - zuletzt geändert am: 21.05.2019
        If SPCount("QF_ID", "Qualifikationen", "PersFZ_ID=" & .Fields("PersFZ_ID").Value & " AND VER_ID=" & TempVars("VER_ID").Value, "dbo") > 0 Then
           intQF_ID = SPLookup("QF_ID", "Qualifikationen", "PersFZ_ID=" & .Fields("PersFZ_ID").Value & " AND VER_ID=" & TempVars("VER_ID").Value, "dbo")
           
           
           If SPAktionsabfrage("Prod_Update_Qualifikation", 1, intQF_ID, .Fields("Pers_ID").Value, .Fields("PersFZ_ID").Value, TempVars("VER_ID").Value, intQF_Art, -1, SQLDatum(Forms("Freizeit Menü").FZ_Ende.Value), SQLDatum(Forms("Freizeit Menü").QF_mit_Beschränkung_bis.Value), 0, , TempVars("Benutzer_ID").Value, 1) = 0 Then
              Call Erfolgsmeldung(2, "Fehler beim updaten einer bereits bestehenden Qualifikation (ID Nr. " & intQF_ID & ")")
              GoTo sprWeiter
              Else
              intZähler_Update = intZähler_Update + 1
              End If
           
           'Neu erstellen
           Else
           
           'Jetzt den neuen Eintrag erstellen - zuletzt geändert am: 21.05.2019
           intQF_ID = SPAktionsabfrage("Prod_Insert_Qualifikation", 1, 0, .Fields("Pers_ID").Value, .Fields("PersFZ_ID").Value, TempVars("VER_ID").Value, 1, _
                                       intQF_Art, -1, SQLDatum(Forms("Freizeit Menü").FZ_Ende.Value), SQLDatum(Forms("Freizeit Menü").QF_mit_Beschränkung_bis.Value), 0, Null, TempVars("Benutzer_ID").Value, 1)
                                       
           If intQF_ID = 0 Then
              Call Erfolgsmeldung(2, "Fehler beim Erzeugen einer neuen Qualifikation für die Person mit ID " & .Fields("Pers_ID").Value, 2, True, False)
              GoTo sprWeiter
              Else
              
              'Durch ein Update in die Zentraldatei überspielen
              If SPAktionsabfrage("Prod_Update_Qualifikation", 1, intQF_ID, .Fields("Pers_ID").Value, .Fields("PersFZ_ID").Value, _
                                  TempVars("VER_ID").Value, intQF_Art, -1, SQLDatum(Forms("Freizeit Menü").FZ_Ende.Value), SQLDatum(Forms("Freizeit Menü").QF_mit_Beschränkung_bis.Value), 0, , TempVars("Benutzer_ID").Value, 1) = 0 Then
                 Stop
                 End If
              
              intZähler_Insert = intZähler_Insert + 1
              End If
           
           End If
        
                
sprWeiter:
        
        .MoveNext
        Loop
     
     .Close
     End With


'Am Ende die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(2, "Es wurden " & intZähler_Insert & " Qualifikationen von Teilnehmern neu angelegt. Weiterhin wurden " & intZähler_Update & " bereits bestehende Datensätze aktualisiert", 0, True, False)


Set rst = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Qualifikationen_Modul", "Qualifikation_für_alle_TN_eintragen")

End Sub




'------------------------------------------------------------------------------------------
' Prozedur        : Zertifikate_für_alle_TN_eintragen
' Autor           : Stefan
' Datum           : 11.09.2019
' Letzte Änderung : 11.09.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Sub Zertifikate_für_alle_TN_erstellen(intFZ_ID As Long, intAufrufart As Integer, intErfolgsmeldung As Integer, intBerichtskopf_drucken As Integer)
On Error GoTo sprFehler


Dim intQF_Art As Long
Dim intZähler As Integer
Dim rst As DAO.Recordset


'Das Freizeitmenü erst einmal speichern
Call Freizeit_Änderungen_speichern(False)

'Die Qualifikationsart der Schulung übernehmen
intQF_Art = Forms("Freizeit Menü").QF_Art.Value


'Prüfen, ob überhaupt eine Qualifikationsart für die Schulung ausgewählt ist
If intQF_Art = 0 Then
   Call Erfolgsmeldung(2, "Es ist noch keine Schulungsart für die Freizeit festgelegt!", 1, True, False)
   Exit Sub
   End If


'Sicherheitsabfrage vor Datenbankeintrag, wenn nicht nur die Voransicht geöffnet wurde
If intAufrufart > 0 Then
   Select Case Meldung("Soll wirklich für alle Teilnehmer der Schulung ein Zertifikat erstellt werden?" & vbCrLf & vbCrLf & _
                      "Bitte vergewissern Sie sich, dass kein Teilnehmer bei der Schulung gefehlt hat", vbYesNo + vbQuestion, "Sicherheitsfrage vor Erstellung der Zertifikate")
          Case vbNo
               Exit Sub
          End Select
   End If



'Den Recordset mit den aktuellen Freizeitteilnehmern holen
Set rst = CurrentDb().OpenRecordset("SELECT * FROM [ptProd_Aufruf_Freizeit_Teilnehmer] WHERE StorniertOderAbgesagt=0 AND PersFZ_Warteliste=0")


With rst
     If .EOF Then
        Call Erfolgsmeldung(2, "Offensichtlich sind keine Teilnehmer für die Freizeit vorhanden!", 1, True, False)
        Set rst = Nothing
        Exit Sub
        End If
        
     .MoveFirst
     
     Do Until .EOF
                        
        If Schulungszertifikat_erstellen(.Fields("PersFZ_ID").Value, intFZ_ID, intAufrufart, intErfolgsmeldung, intBerichtskopf_drucken) = False Then GoTo sprWeiter
         
        intZähler = intZähler + 1
         
        If intAufrufart = 0 Then Exit Do


sprWeiter:
        
        .MoveNext
        Loop
     
     .Close
     End With


'Am Ende die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden " & intZähler & " Zertifikate für erworbene Qualifikationen von Teilnehmern erzeugt / gedruckt.", 0, True, False)


Set rst = Nothing

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Qualifikationen_Modul", "Zertifikate_für_alle_TN_erstellen")

End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Fehlende_Qualifikation_Erinnerung
' Autor          : Stefan
' Datum          : 05.10.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Fehlende_Qualifikation_Erinnerung(intPersFZ_ID As Long)

On Error GoTo sprFehler


Dim rst As DAO.Recordset


'Mailtext holen
Set rst = SPRecordset("Prod_Aufruf_Mailtext", 1, intPersFZ_ID, 306, "", "", "", "", "", TempVars("Benutzer_ID").Value)


With rst

     'Auf Treffer prüfen
     If .EOF Then GoTo sprFehler
     
     'Prüfen, ob ein Empfänger vorhanden ist
     If isEmail(.Fields("Empfänger").Value) = False Then
        Call Erfolgsmeldung(2, "Der Empfänger hat keine gültige E-Mailadresse: " & CStr(.Fields("Empfänger").Value), 2, True, False, vbExclamation, "Fehlende E-Mailadresse")
        Exit Sub
        End If


     'Prüfen, ob ein Mailtext vorhanden ist - falls nicht, aussteigen
     If IsNull(.Fields("Mailtext").Value) Then
        Call Erfolgsmeldung(2, "Der Mailtext konnte nicht erstellt werden. Bitte die Benutzerdaten und die Datenbankeinstellungen prüfen.", 2, True, False, vbExclamation, "Fehlender Mailtext")
        Exit Sub
        End If


     'Jetzt das Mail versenden - zuletzt geändert am: 04.03.2020
     If Funktion_Mailversand(.Fields("Empfänger").Value, .Fields("EmpfängerCC").Value, vbNullString, .Fields("Betreff").Value, _
                             .Fields("Mailtext").Value, False, True, 2, .Fields("Bestätigungsart").Value) = False Then
        Call Erfolgsmeldung(2, "Fehler beim Versand der E-Mail!", 2, True)
        Exit Sub
        End If

     End With




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Fehlende_Qualifikation_Erinnerung", 0, Err.Description)


End Sub



'------------------------------------------------------------------------------------------
' Prozedur        : Schulungszertifikat_erstellen
' Autor           : Stefan
' Datum           : 05.07.2019
' Letzte Änderung : 05.02.2020
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Public Function Schulungszertifikat_erstellen(intPersFZ_ID As Long, intFZ_ID As Long, intAufrufart As Integer, intErfolgsmeldung As Integer, intBerichtskopf_drucken As Integer) As Boolean

On Error GoTo sprFehler

Dim strName As String
Dim intQF_Art As Integer



intQF_Art = SPLookup("QF_Art", "Freizeiten", "FZ_ID=" & intFZ_ID)
strName = SPAktionsabfrage_str("Prod_Aufruf_Person_Eckdaten", 1, intPersFZ_ID, 5)

If Leer(strName) = False Then strName = " für " & strName


Select Case intQF_Art

       Case Is = 1001
            If Berichterstellung(500, intAufrufart, intErfolgsmeldung, intPersFZ_ID, "Schulungszertifikat Kinderschutz" & strName, "Zertifikat", "", intBerichtskopf_drucken) = False Then Exit Function
       
       Case Else
            If Berichterstellung(501, intAufrufart, intErfolgsmeldung, intPersFZ_ID, "Schulungszertifikat " & strName, "Zertifikat", "", intBerichtskopf_drucken) = False Then Exit Function
       
       
       End Select





Schulungszertifikat_erstellen = True


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Qualifikationen_Modul", "Schulungszertifikat_erstellen", 0, Err.Description)


End Function