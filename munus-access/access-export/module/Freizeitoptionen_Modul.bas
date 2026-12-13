Option Compare Database
Option Explicit



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Freizeitoption
' Autor          : Stefan
' Datum          : 18.04.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Freizeitoption(intFZO_ID As Long) As Boolean


On Error GoTo sprFehler


'Erst einmal überprüfen, ob das Freizeitmenü geladen ist
If isloaded("Freizeit Menü") = False Then
   Aufruf_Freizeitoption = False
   Exit Function
   End If

'Jetzt das Formular für den Einzeltreffer einstellen und die Datengrundlage laden
Forms("Freizeit Menü").Unterformular_Optionen.SourceObject = "FZ Option Einfachtreffer"

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Freizeit Menü").Unterformular_Optionen.Form, "Prod_Aufruf_Freizeitoption", intFZO_ID) = False Then GoTo sprFehler

'Jetzt noch ggf. die Felder sperren, falls das Freizeitmenü im Lesemodus geöffnet wurde
If isloaded("Freizeit Menü") = True Then
   If Forms("Freizeit Menü").Aufrufart.Value = 0 Then
     If Formular_Felder_sperren(Forms("Freizeit Menü").Unterformular_Optionen.Form) = False Then GoTo sprFehler
      End If
   End If

'Die Liste mit den Auswahlmöglichkeiten laden
If Freizeitoption_Auswahl_anzeigen(intFZO_ID) = False Then Exit Function




Aufruf_Freizeitoption = True


On Error GoTo 0
Exit Function

sprFehler:

Aufruf_Freizeitoption = False


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Freizeitoptionen_Modul", "Aufruf_Freizeitoption", 0, Err.Description)



End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Freizeitoption_Menü_aufrufen
' Autor          : Stefan
' Datum          : 09.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Freizeitoption_Menü_aufrufen(intFZO_ID As Long)

Dim intRes_ID As Long


On Error GoTo sprFehler



If intFZO_ID > 0 Then

   'Dann die Datengrundlage für die Liste der Ressourcen für die Zusatzoption laden
   If SPRecordsource("Prod_Aufruf_Ressourcen", "_FZOM", intFZO_ID, 3) = "" Then GoTo sprFehler
   
   'Falls Auswahlmöglichkeiten vorhanden sind, dann die niedrigste gleich einstellen
   If SPCount("Res_ID", "Ressourcen", "FZO_ID=" & intFZO_ID) > 0 Then
      
      intRes_ID = SPMin("Res_ID", "Ressourcen", "FZO_ID=" & intFZO_ID)
      
      If intRes_ID > 0 Then
         If SPRecordsource("Prod_Aufruf_Ressourcen_Personenliste", "_FZOM", intRes_ID, 2) = "" Then GoTo sprFehler
         End If
      End If
   
   
   'Formular laden
   DoCmd.OpenForm "Freizeitoption Menü", acNormal, , , acFormEdit, acHidden
   
   'Zuerst die ID der aktiven Auswahlmöglichkeit eintragen
   If intRes_ID > 0 Then
      Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Res_aktiv.Value = intRes_ID
      End If
   
   'Die Felder des Formulars mit Daten befüllen lassen
   If Formular_füllen(Forms("Freizeitoption Menü"), "Prod_Aufruf_Freizeitoption", intFZO_ID) = False Then Exit Sub
   
   'Jetzt noch ggf. die Felder sperren, falls das Freizeitmenü im Lesemodus geöffnet wurde
   If isloaded("Freizeit Menü") = True Then
      If Forms("Freizeit Menü").Aufrufart.Value = 0 Then
        If Formular_Felder_sperren(Forms("Freizeitoption Menü")) = False Then GoTo sprFehler
         End If
      End If
   
   
   
   'Die Unterformulare filtern und sortieren
   Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
   Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True
   Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.OrderBy = "Res_Sortierung"
   Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.OrderByOn = True
   
   
   
   'Jetzt noch sichtbar schalten
   Forms("Freizeitoption Menü").visible = True
   
   Else
   
   'Fehlermeldung ausgeben
   Call Erfolgsmeldung(2, "Fehler beim Öffnen des 'Freizeitoption Menü'!", 1, True, False)
   
   'Ggf. fehlerhaft geöffnetes Menü schließen
   On Error Resume Next
   DoCmd.Close acForm, "Freizeitoption Menü", acSaveNo
   
   Exit Sub
   
   End If




On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Freizeitoptionen_Modul", "Freizeitoption_Menü_aufrufen", 0, Err.Description)



End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Freizeitoption_Menü_aktualisieren
' Autor          : Stefan
' Datum          : 09.06.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Freizeitoption_Menü_aktualisieren(strReiter As String, Optional bFilterNeu As Boolean = False)


Dim strFilter As String


On Error GoTo sprFehler


'Fehler abfangen
If strReiter = vbNullString Then Exit Sub
If isloaded("Freizeitoption Menü") = False Then Exit Sub



'Den entsprechenden Reiter des Freizeitoptionen-Menüs aktualisieren
Select Case strReiter

       Case Is = "Personen"
            
            If Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter = vbNullString Or bFilterNeu = True Then
               
               'Filter zusammenstellen
               strFilter = "PersFZ_ID>0"
               
               If Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_unverbucht.Value = True Then strFilter = strFilter & " AND Status_gebucht=0"
              
               If Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Zusatzfilter.Value = True Then
                  If Not Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Nachname.Value = vbNullString And _
                     IsNull(Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Nachname.Value) = False Then
                     strFilter = strFilter & " AND Pers_Nachname LIKE " & SQLSuchstring(Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Nachname.Value)
                     End If

                  If Not Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Vorname.Value = vbNullString And _
                     IsNull(Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Vorname.Value) = False Then
                     strFilter = strFilter & " AND Pers_Vorname LIKE " & SQLSuchstring(Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter_Vorname.Value)
                     End If
                                    
                  End If
               
               Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter = strFilter
               Else
               Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter = Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.Filter
               End If
      
            If Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.FilterOn = False Then Forms("Freizeitoption Menü").Freizeitoption_Unterformular_Personen.Form.FilterOn = True
            
            
            
            If Not Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter = vbNullString And _
               IsNull(Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter) = False Then
               Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter = Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter
               Else
               Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.Filter = "Res_ID>0"
               End If
            
            If Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = False Then Forms("Freizeitoption Menü").Unterformular_Optionen_Auflistung.Form.FilterOn = True

       End Select





On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Freizeitoptionen_Modul", "Freizeitoption_Menü_aktualisieren", 0, Err.Description)



End Sub




'---------------------------------------------------------------------------------------
' Prozedur       : Freizeitoption_Auswahl_anzeigen
' Autor          : Stefan
' Datum          : 03.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Freizeitoption_Auswahl_anzeigen(intFZO_ID As Long) As Boolean

On Error GoTo sprFehler

'Leerwerte abfangen
If intFZO_ID = 0 Then GoTo sprAusstieg


'TODO: 29.05.2020 Diese Abfrage läuft noch nicht performant
'Dann die Datengrundlage für die Liste der Ressourcen für die Zusatzoption laden
If SPRecordsource("Prod_Aufruf_Ressourcen", "_FZO", intFZO_ID, 3) = "" Then
   Freizeitoption_Auswahl_anzeigen = False
   Exit Function
   End If

'Jetzt das richtige Formular einstellen
Forms("Freizeit Menü").Unterformular_Optionen_Auflistung.SourceObject = "FZ FZO Res Mehrfachtreffer"

Call Freizeitmenü_FZO_filtern



sprAusstieg:

Freizeitoption_Auswahl_anzeigen = True

Exit Function

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Freizeitoption_Auswahl_anzeigen = False
Call Fehler("Freizeitoptionen_Modul", "Freizeitoption_Auswahl_anzeigen")

End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_PersFZ_Optionsauswahl_hinzufügen
' Autor          : Stefan
' Datum          : 08.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
' Aufrufart
' 1 Regulärer Aufruf mit Hinweisen
' 2 Aufruf ohne Hinweise außer Fragen
' 3 Aufruf aus dem Importmenü
'
'
Function Funktion_PersFZ_Optionsauswahl_hinzufügen(intAufrufart As Integer, intPersFZRes_ID As Long, intRes_ID As Integer, intFZ_ID As Integer, _
                                                   intPersFZ_ID As Long, XXX_löschen_XXX As Boolean, intPers_Geschlecht As Integer, bInaktuell As Boolean, _
                                                   bGebucht As Boolean, intKosten As Double, intPersFZ_Status_Person As Integer) As Boolean


Dim intBU_ID As Long
Dim intBUA_ID As Integer
Dim strRes_Titel As String
Dim bInaktuell_anlegen As Boolean
Dim dTagesdatum As Date
Dim varInaktuellDatum As Variant
Dim rst As DAO.Recordset


On Error GoTo sprFehler


'Variable zurücksetzen
bInaktuell_anlegen = False

'Tagesdatum holen
dTagesdatum = Format(Date, "dd.mm.yyyy")

'Datum setzen, falls inaktuell
If bInaktuell = True Then
   varInaktuellDatum = Format(Date, "dd.mm.yyyy")
   Else
   varInaktuellDatum = Null
   End If


'Die Buchungsart je nach Status der Person bestimmen
If intPersFZ_Status_Person >= 300 Then
   If intKosten > 0 Then
      intBUA_ID = 55
      Else
      intBUA_ID = 155
      End If
   Else
   If intKosten > 0 Then
      intBUA_ID = 52
      Else
      intBUA_ID = 151
      End If
   End If




'Prüfen, ob die Änderung der Auswahl Auswirkungen auf die Kosten der Anmeldung hat - falls ja, dann rückfragen
If intKosten <> 0 And intAufrufart < 3 Then
   
   Select Case Meldung("Die Zuteilung der Auswahlmöglichkeit hat auch eine Auswirkung auf die Buchhaltung der Anmeldung. Wollen Sie wirklich weitermachen?" & vbCrLf & vbCrLf & _
                      "Sie müssen dann den Teilnehmer ggf. noch einmal über die geänderten Kosten informieren!", vbYesNo + vbQuestion, _
                      "Auswirkung auf Buchhaltung")
                      
          Case vbNo
               GoTo sprEnde
               
               
          Case vbYes
               
               'Den Reiter Buchhaltung im Anmeldemenü einblenden, wenn er noch nicht sichtbar ist
               If isloaded("Anmeldung Menü") = True Then
                  If Forms("Anmeldung Menü").Reiter_Buchhaltung.visible = False And TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = True Then
                     Forms("Anmeldung Menü").Reiter_Buchhaltung.visible = True
                     End If
                  End If
               
          End Select
   
   End If



'Falls die Zusatzoption bereits gebucht ist, dann hier weitermachen
If bGebucht = -1 Then
   
   strRes_Titel = SPLookup("Res_Titel", "Ressourcen", "Res_ID=" & intRes_ID)
   
   'Verbindung zwischen Person und Auswahlmöglichkeit löschen
   If SPAktionsabfrage("Prod_Delete_PersFZRes", 1, intPersFZRes_ID) = 0 Then
      Call Erfolgsmeldung(2, "Fehler! Die Auswahlmöglichkeit '" & strRes_Titel & "' konnte nicht entfernt werden!", 1, True, False, vbExclamation, "Fehlermeldung")
      GoTo sprEnde
      Else
      Call Erfolgsmeldung(2, "Die Auswahlmöglichkeit '" & strRes_Titel & "' wurde abgebucht", 0, True, False)
      End If
   
   
   'Logfile schreiben - entweder mit Hinweis auf Kosten oder ohne
   If intKosten <> 0 Then
      
      If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Auswahlmöglichkeit abgebucht", 0, _
                          "Auswahlmöglichkeit '" & strRes_Titel & "' (ID " & intRes_ID & ") sowie Kosten in Höhe von " & intKosten & " Euro", _
                          TempVars("Benutzer_ID").Value, 1) = 0 Then
         Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
         End If
   
      Else
      
      If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Auswahlmöglichkeit abgebucht", 0, _
                          "Auswahlmöglichkeit '" & strRes_Titel & "' (ID " & intRes_ID & ")", _
                          TempVars("Benutzer_ID").Value, 1) = 0 Then
         Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
         End If
      
      End If
   
   
   Else
   
   'Zuerst einmal prüfen, ob die Freizeitanmeldung bereits mit der Optionsauswahl verknüpft ist - eigentlich darf das gar nicht mehr vorkommen
   If bInaktuell = False Then
      If SPCount("PersFZRes_ID", "PersFZRes", "Res_ID=" & intRes_ID & " AND PersFZ_ID=" & intPersFZ_ID) > 0 Then
         Call Erfolgsmeldung(2, "Die Auswahlmöglichkeit ist der Person bereits zugeteilt!", 0, True, False)
         GoTo sprEnde
         End If
      End If
 
 
   'Die Übersicht der Auswahl laden
   Set rst = SPRecordset("Prod_Aufruf_Ressource_Übersicht", 1, intRes_ID, intPersFZ_ID)
   
   With rst
            
        If .EOF = True Then GoTo sprFehler
         
         
        'Zuerst prüfen, ob für die Person überhaupt noch eine Auswahlmöglichkeit zugeteilt werden kann
        If .Fields("Anzahl_gebuchte").Value > .Fields("FZO_Anzahl_pro_Person").Value - 1 Then
   
           If intAufrufart < 2 Then
              Call Erfolgsmeldung(2, "Der Person sind schon die maximale Anzahl an Auswahlmöglichkeiten (" & .Fields("FZO_Anzahl_pro_Person").Value & " " & _
                                  "x) für die Option '" & .Fields("FZO_Titel").Value & "' zugeteilt! Sie müssen erst wieder eine Auswahlmöglichkeit entfernen, " & _
                                  "bevor die Person einer neuen Auswahlmöglichkeit zugeteilt werden kann!", 1, True, False, vbInformation, "Zu viele Auswahlmöglichkeiten")
              End If
      
           GoTo sprEnde
   
           End If
         

        'Jetzt prüfen, ob generell noch ein Platz frei ist
        If .Fields("frei_gesamt").Value < 1 Then
        
           If intAufrufart < 2 Then
              Call Erfolgsmeldung(2, "Es sind keine Plätze mehr bei der Auswahlmöglichkeit für weitere Personen! " & _
                                  "Sie müssen entweder die Platzzahl im Freizeitmenü erhöhen, oder andere Personen ausbuchen!", 1, True, False)
              End If
           
           'Falls es sich um den Datenimport handelt, dann als inaktuellen Satz anlegen
           If intAufrufart = 3 Then
              bInaktuell_anlegen = True
              GoTo sprInaktuelle_anlegen
              End If
           
           GoTo sprEnde
           
           End If


        'Soweit auf Geschlecht eingeschränkt wurde, prüfen, ob ein Platz vorhanden ist
        If .Fields("Res_Geschlecht_egal").Value = 0 Then
   
           If intPers_Geschlecht = 10 And .Fields("frei_männlich").Value < 1 Then
              
              If intAufrufart < 2 Then
                 Call Erfolgsmeldung(2, "Es sind keine Plätze mehr bei der Auswahlmöglichkeit für weitere Männer! " & _
                                     "Sie müssen entweder die Platzzahl im Freizeitmenü erhöhen, oder andere Männer ausbuchen!", 1, True, False, _
                                      vbExclamation, "Auswahlmöglichkeit der Zusatzoption voll!")
                 End If
               
              'Falls es sich um den Datenimport handelt, dann als inaktuellen Satz anlegen
              If intAufrufart = 3 Then
                 bInaktuell_anlegen = True
                 GoTo sprInaktuelle_anlegen
                 End If
               
               
              GoTo sprEnde
               
              End If
   
   
           If intPers_Geschlecht = 20 And .Fields("frei_weiblich").Value < 1 Then
           
              If intAufrufart < 2 Then
           
                 Call Erfolgsmeldung(2, "Es sind keine Plätze mehr bei der Auswahlmöglichkeit für weitere Frauen! " & _
                                     "Sie müssen entweder die Platzzahl im Freizeitmenü erhöhen, oder andere Frauen ausbuchen!", 1, True, False, _
                                     vbExclamation, "Auswahlmöglichkeit der Zusatzoption voll!")
                 End If
               
              'Falls es sich um den Datenimport handelt, dann als inaktuellen Satz anlegen
              If intAufrufart = 3 Then
                 bInaktuell_anlegen = True
                 GoTo sprInaktuelle_anlegen
                 End If
               
              GoTo sprEnde
              
              End If
   
           End If

          
          
        If bInaktuell = False Then
                    
           'Eine neue Auswahlmöglichkeit für die Anmeldung der Person erstellen
           If SPAktionsabfrage("Prod_Insert_PersFZRes", 1, intRes_ID, intPersFZ_ID, Null, CInt(bInaktuell), Format(varInaktuellDatum, "YYYYMMDD"), TempVars("Benutzer_ID").Value) = 0 Then
              
              If intAufrufart < 2 Then
                 Call Erfolgsmeldung(1, "Fehler! Die Auswahlmöglichkeit konnte nicht zugeteilt werden!", 3, True, False, vbExclamation, "Fehlermeldung")
                 GoTo sprEnde
                 End If
                 
              Else
              
              If intAufrufart < 2 Then
                 Call Erfolgsmeldung(2, "Die Auswahlmöglichkeit wurde erfolgreich neu gebucht", 0, True, False)
                 End If
              
              '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
              If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Auswahlmöglichkeit gebucht", 0, _
                                  "Freizeitoption: '" & .Fields("FZO_Titel").Value & "' // Auswahl: '" & .Fields("Res_Titel").Value & "'", _
                                  TempVars("Benutzer_ID").Value, 1) = 0 Then
                 Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
                 End If
              
              End If
    
           Else
           
           'Die bereits bestehende Auswahlmöglichkeit für die Anmeldung der Person aktivieren
           If SPAktionsabfrage("Prod_Update_PersFZRes", 1, intPersFZRes_ID, intRes_ID, intPersFZ_ID, Null, 0, Null, TempVars("Benutzer_ID").Value) = 0 Then
              
              If intAufrufart < 2 Then
                 Call Erfolgsmeldung(1, "Fehler! Die Auswahlmöglichkeit konnte nicht gebucht werden!", 3, True, False, vbExclamation, "Fehlermeldung")
                 GoTo sprEnde
                 End If
                 
              Else
              
              If intAufrufart < 2 Then
                 Call Erfolgsmeldung(2, "Die inaktuelle Auswahlmöglichkeit wurde wieder aktiviert", 0, True, False)
                 End If
              
              '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
              If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Auswahlmöglichkeit gebucht", 0, _
                                  "Freizeitoption: '" & .Fields("FZO_Titel").Value & "' // Auswahl: '" & .Fields("Res_Titel").Value & "'", _
                                  TempVars("Benutzer_ID").Value, 1) = 0 Then
                 Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
                 End If
              
              End If
           End If
    
       
        'Jetzt noch Kosten eintragen, falls die Auswahl Auswirkungen auf die Buchhaltung haben soll
        If intKosten <> 0 Then
           
           'Code zuletzt geändert am: 24.01.2020
           intBU_ID = SPAktionsabfrage("Prod_Insert_Buchung", 1, Null, intFZ_ID, intPersFZ_ID, .Fields("Pers_ID").Value, _
                                       Null, Null, Null, Null, intRes_ID, intBUA_ID, Null, Format(Date, "YYYYMMDD"), intKosten, .Fields("FZO_Titel").Value & " - " & .Fields("Res_Titel").Value, "", "", _
                                       TempVars("Benutzer_ID").Value, 1)

           
           'Zur Sicherheit prüfen, ob die Buchung richtig angelegt wurde
           If intBU_ID = 0 Then GoTo sprFehler


           '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
           If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Buchung für Freizeitanmeldung erstellt", 0, _
                               "Buchung für Freizeitoption: '" & .Fields("FZO_Titel").Value & "' // Auswahl: '" & .Fields("Res_Titel").Value & _
                               "' in Höhe von: " & intKosten & " Euro", _
                               TempVars("Benutzer_ID").Value, 1) = 0 Then
              Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
              End If
           
           End If
       
              
sprInaktuelle_anlegen:
       
          
         'Varianten berücksichtigen, bei denen automatisch ein inaktueller Satz angelegt wird
         If bInaktuell_anlegen = True Then
            
            If SPAktionsabfrage("Prod_Insert_PersFZRes", 1, intRes_ID, intPersFZ_ID, Null, -1, Format(varInaktuellDatum, "YYYYMMDD"), TempVars("Benutzer_ID").Value) = 0 Then
               Call Erfolgsmeldung(1, "Fehler! Die Auswahlmöglichkeit konnte nicht gebucht werden!", 3, True, False, vbExclamation, "Fehlermeldung")
               GoTo sprEnde
               Else
               Call Erfolgsmeldung(2, "Die ausgewählte Freizeitoption: '" & .Fields("FZO_Titel").Value & "' // Auswahl: '" & .Fields("Res_Titel").Value & "' war bereits voll!", 1, True, False)
               End If
             
             
             
            '(((Logfile-Eintrag bzgl. der neuen Buchung erstellen)))
            If SPAktionsabfrage("Prod_Insert_LogPersFZ", 1, intPersFZ_ID, "Auswahlmöglichkeit inaktuell eingebucht", 0, _
                                "Freizeitoption: '" & .Fields("FZO_Titel").Value & "' // Auswahl: '" & .Fields("Res_Titel").Value & "'", _
                                TempVars("Benutzer_ID").Value, 1) = 0 Then
               Call Erfolgsmeldung(2, "Fehler beim Erstellen des Logfile-Eintrags!", 1, True, False)
               End If
             
            End If
        
        
        bInaktuell_anlegen = False
       
        .Close

        End With
   
   End If



sprEnde:

Set rst = Nothing


'Jetzt noch die Menüs erneuern
If intAufrufart < 3 Then
   Call Anmeldemenü_aktualisieren("Optionen")
   Call Anmeldemenü_aktualisieren("Buchhaltung")
   Call Freizeitmenü_aktualisieren("Optionen")
   Call Auswahlmöglichkeit_Menü_aktualisieren("Personen")
   Call Freizeitoption_Menü_aktualisieren("Personen")
   End If



Funktion_PersFZ_Optionsauswahl_hinzufügen = True

Exit Function


sprFehler:
If Err.Number <> 0 Then
   If Fehler_Entwickler() = True Then Stop: Resume
   Call Fehler("Freizeitoptionen_Modul", "Funktion_PersFZ_Optionsauswahl_hinzufügen")
   End If
Set rst = Nothing
Funktion_PersFZ_Optionsauswahl_hinzufügen = False

End Function






'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Freizeitoptionen_online
' Autor           : Stefan
' Datum           : 11.05.2017
' Letzte Änderung : 22.05.2021
' Beschreibung    : Stellt die Freizeitoptionen zu einer Freizeit online
'------------------------------------------------------------------------------------------
'
Public Function Freizeitoption_online_stellen(intFZ_ID As Long) As Boolean

Dim strParameter As String

Dim rst As DAO.Recordset


On Error GoTo sprFehler



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Freizeitoption_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Freizeitoptionen online zu hinterlegen!", 3, True, False)
   Exit Function
   End If




'Jetzt die aktiven und für die Onlinekomponente vorgesehenen Freizeitoptionen der Freizeit laden
Set rst = SPRecordset("Prod_Aufruf_Freizeitoptionen", 1, 3, intFZ_ID)



With rst

     If .EOF Then GoTo sprEnde
     .MoveFirst
     
     Do Until .EOF
        
        'Prüfung, ob für die Freizeitoption mindestens zwei Auswahlmöglichkeiten vorhanden sind, die online gestellt werden können
        If SPCount("Res_ID", "Ressourcen", "FZO_ID=" & .Fields("FZO_ID").Value & " AND Res_aktuell=1 AND Res_Onlinekomponente_sperren=0") < (.Fields("FZO_Anzahl_pro_Person").Value + 1) Then
           Call Erfolgsmeldung(2, "Für die Freizeitoption mit ID " & .Fields("FZO_ID").Value & " (" & .Fields("FZO_Titel").Value & " ) gibt es nicht ausreichend Auswahlmöglichkeiten!", 2, True, False)
           GoTo sprWeiter
           End If
        
        
        
        'Die Parameter bestimmen
        strParameter = vbNullString
        strParameter = strParameter & "fzoid=" & .Fields("FZO_ID").Value & "&"
        strParameter = strParameter & "fzid=" & intFZ_ID & "&"
        strParameter = strParameter & "fzot=" & URLEncode(.Fields("FZO_Titel").Value, False, False, False, 1) & "&"
        strParameter = strParameter & "fzob=" & "" & "&"
        strParameter = strParameter & "app=" & .Fields("FZO_Anzahl_pro_Person").Value & "&"
        strParameter = strParameter & "afo=" & .Fields("FZO_Anzahl_Felder_online").Value & "&"
        strParameter = strParameter & "oas=" & CInt(.Fields("FZO_oberste_Auswahl_als_Standard").Value) & "&"
        strParameter = strParameter & "Ben=" & URLEncode(Benutzername, False, False, False, 1) & "&"
        strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
        
        
        'Jetzt über die Schnittstelle ausführen - Rückmeldung bei Fehler geben
        If Onlineschnittstelle(TempVars("DE_Freizeitoption_URL").Value, 1, strParameter, "FZO") < 0 Then
           Call Erfolgsmeldung(2, "Freizeitoption mit ID " & .Fields("FZO_ID").Value & " (" & .Fields("FZO_Titel").Value & " ) konnte nicht online eingetragen werden!", 2, True, False)
           GoTo sprFehler
           
           
           'Die Freizeitoption wurde korrekt eingetragen - nur dann auch die Ressourcen dazu hochladen
           Else
           
           If Ressourcen_online_stellen(6, intFZ_ID, .Fields("FZO_ID").Value) = False Then
              'Debug.Print "Fehler beim Eintragen der Auswahlmöglichkeit einer Freizeitoption in die Onlinekomponente!"
              End If
           
           End If
        
        
        
sprWeiter:
        
        .MoveNext
        Loop
     
     
     .Close
     
     End With




sprEnde:

Set rst = Nothing



Freizeitoption_online_stellen = True


On Error GoTo 0
Exit Function

sprFehler:


Freizeitoption_online_stellen = False

If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Freizeitoptionen_Modul", "Freizeitoption_online_stellen", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur        : Freizeitoption_online_entfernen
' Autor           : Stefan
' Datum           : 22.06.2021
' Letzte Änderung : 22.06.2021
' Beschreibung    : Löscht eine Freizeitoption aus der Onlinekomponente
'---------------------------------------------------------------------------------------
'
Public Function Freizeitoption_online_entfernen(intAufrufart As Integer, intErfolgsmeldung As Integer, intFZO_ID As Long, intFZ_ID As Long) As Boolean
On Error GoTo sprFehler


Dim strParameter As String




'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind - 22.06.2021 die TempVars muss noch angepasst werden
If Leer(TempVars("DE_Freizeitoption_URL").Value) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Anmeldedaten hinterlegt, um eine Ressourcen online zu entfernen!", 1, True, False, vbInformation, "Fehlende Anmeldedaten")
   Exit Function
   End If
    
'Parameter zusammenstellen
strParameter = strParameter & "Aufrufart=" & intAufrufart & "&"
strParameter = strParameter & "FZO_ID=" & intFZO_ID & "&"
strParameter = strParameter & "FZ_ID=" & intFZ_ID

'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")

'Jetzt den Löschvorgang ausführen
If Onlineschnittstelle("freizeitoptionen_delete.php", 1, strParameter, "FZO") < 1 Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Fehler beim Entfernen der Freizeitoption aus der Onlinekomponente!", 2, True, False)
   Exit Function
   End If


'Jetzt die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Die Freizeitoption wurde erfolgreich aus der Onlinedatenbank entfernt!", 0, True, False)
 
   
'Funktion erfolgreich ausgeführt
Freizeitoption_online_entfernen = True
   
   
Exit Function
   
   
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Freizeitoptionen_Modul", "Freizeitoption_online_entfernen")
Freizeitoption_online_entfernen = False
   
   
End Function



'---------------------------------------------------------------------------------------------------------------------
' Prozedur        : Freizeitoptionen_Datenimport
' Autor           : Stefan
' Datum           : 14.05.2017
' Letzte Änderung : 16.05.2021
' Beschreibung    : Ruft die ausgewählten Freizeitoptionen zu einer Freizeitanmeldung ab und importiert sie
'---------------------------------------------------------------------------------------------------------------------
'
Sub Freizeitoptionen_Datenimport()

Dim xmlDoc As New MSXML2.DOMDocument60
Dim xmlKnoten As IXMLDOMNode
Dim xmlUnterknoten As IXMLDOMNode
Dim strParameter As String



On Error GoTo sprFehler




'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Sub
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Ressource_einlesen_URL").Value = vbNullString Or TempVars("DE_Ressource_importiert_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Daten von einer eigenen Anmelde-Datenbank zu importieren!", 2, True)
   Exit Sub
   End If


'Die Parameter zum Abruf der Liste zusammenstellen
strParameter = vbNullString
strParameter = strParameter & "zz=" & Format(Time, "hhmmss")


'Die Liste mit den Werten über die Onlineschnittstelle holen
Set xmlDoc = Onlineschnittstelle_XML(TempVars("DE_Ressource_einlesen_URL").Value, 1, strParameter)

'Prüfen, ob überhaupt ein auswertbarer XML-Code gefunden wurde
If xmlDoc.childNodes.Length = 0 Then
   Call Erfolgsmeldung(2, "Es sollen ausgewählte Freizeitoptionen ausgelesen werden - tatsächlich sind aber keine vorhanden", 2, True, False)
   GoTo sprKeineNeueFZO
   End If
   

'Knoten "Anmeldung_Res" auswählen
Set xmlKnoten = xmlDoc.childNodes(1)

'Alle vorhandenen Freizeitoptionen einzeln durchlaufen
For Each xmlUnterknoten In xmlKnoten.childNodes
   
    'Prüfen, ob die ausgewählte Freizeitoption der eigenen Anmeldedatenbank schon vorhanden ist - falls ja, weiter
    If SPCount("Anmeldung_Res_ID", "XML_Res", "Anmeldung_Res_ID=" & xmlUnterknoten.childNodes.Item(0).nodeTypedValue) = 0 Then

       'Jetzt einen neuen Datensatz erzeugen
       If SPAktionsabfrage("Prod_Insert_Anmeldung_Res", 1, _
                           CInt(xmlUnterknoten.childNodes.Item(0).nodeTypedValue), _
                           CInt(xmlUnterknoten.childNodes.Item(1).nodeTypedValue), _
                           CInt(xmlUnterknoten.childNodes.Item(2).nodeTypedValue), _
                           CInt(xmlUnterknoten.childNodes.Item(3).nodeTypedValue), _
                           xmlUnterknoten.childNodes.Item(4).nodeTypedValue, _
                           CInt(xmlUnterknoten.childNodes.Item(5).nodeTypedValue), _
                           xmlUnterknoten.childNodes.Item(6).nodeTypedValue, TempVars("Benutzer_ID").Value) = 0 Then
          Call Erfolgsmeldung(2, "Fehler beim Import der Daten der ausgewählten Freizeitoptionen!", 3, True, False)
          End If
       
       'Die Anmeldung online auf importiert stellen
       strParameter = vbNullString
       strParameter = strParameter & "Anmeldung_Res_ID=" & xmlUnterknoten.childNodes.Item(0).nodeTypedValue & "&"
       strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
       
      'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
      If Onlineschnittstelle(TempVars("DE_Ressource_importiert_URL").Value, 1, strParameter, "FZO_importiert") < 0 Then
         Call Erfolgsmeldung(2, "Fehler! " & "Die ausgewählte Freizeitoption mit der ID " & xmlUnterknoten.childNodes.Item(0).nodeTypedValue & " konnte nicht als importiert markiert werden!", 2, True, False)
         GoTo sprWeiter
         End If
      
      
       End If
       
sprWeiter:
       
   
    Next xmlUnterknoten



'Sprungmarke, falls keine ausgewählte Freizeitoption gefunden wurde
sprKeineNeueFZO:



Set xmlDoc = Nothing


On Error GoTo 0
Exit Sub


sprFehler:


If TempVars("Benutzer_Entwickler").Value = -1 And TempVars("Frontend_gesperrt").Value = False Then
   Debug.Print Err.Description
   Debug.Print "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
               "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
               "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
               "Zeilentext      : " & xmlDoc.parseError.srcText
   Stop
   End If
   
   
   
Call Fehler("Freizeitoptionen_Modul", "Freizeitoptionen_Datenimport", 0, Err.Description & vbCrLf & _
            "Fehlernummer    : " & xmlDoc.parseError.errorCode & vbCrLf & _
            "Fehlerursache   : " & xmlDoc.parseError.reason & vbCrLf & _
            "Fehler in Zeile : " & xmlDoc.parseError.Line & vbCrLf & _
            "Zeilentext      : " & xmlDoc.parseError.srcText)


Set xmlDoc = Nothing


End Sub