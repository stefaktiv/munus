Option Compare Database
Option Explicit





'---------------------------------------------------------------------------------------
' Prozedur       : Voreinstellungen_Ressourcen_Einzeltreffer
' Autor          : Stefan
' Datum          : 07.02.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Voreinstellungen_Ressourcen_Einzeltreffer(objFormular As Variant)
On Error GoTo sprFehler


'Falls das Geschlecht der Teilnehmer egal ist, alle Felder ausblenden
objFormular.Res_max_männlich_Bez.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_max_männlich.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_max_männlich.enabled = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_max_weiblich_Bez.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_max_weiblich.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_max_weiblich.enabled = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_nur_männlich_Bez.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_nur_männlich.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_nur_weiblich_Bez.visible = Not objFormular.Res_Geschlecht_egal.Value
objFormular.Res_nur_weiblich.visible = Not objFormular.Res_Geschlecht_egal.Value

'Je nach vorausgewählten Ausschluss eines Geschlechtes, die anderen Felder deaktivieren
objFormular.Res_max_weiblich.enabled = Not objFormular.Res_nur_männlich.Value
objFormular.Res_max_männlich.enabled = Not objFormular.Res_nur_weiblich.Value
   
'Die Zielgruppe festlegen
objFormular.Zielgruppe_Auswahl.Value = objFormular.Res_Zielgruppe.Value


objFormular.Button_Übernehmen.SetFocus

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Ressourcen_Modul", "Voreinstellungen_Ressourcen_Einzeltreffer")

End Sub






'---------------------------------------------------------------------------------------
' Prozedur        : Funktion_Ressourcen_online
' Autor           : Stefan
' Datum           : 11.05.2017
' Letzte Änderung :
' Beschreibung    :
'---------------------------------------------------------------------------------------
' intAufrufart:
' 5 = Neu mit FZ_ID
' 6 = Neu mit FZO_ID
'
Function Ressourcen_online_stellen(intAufrufart As Integer, Optional intFZ_ID As Long = 0, Optional intFZO_ID As Integer = 0, _
                                            Optional intRes_Kategorie As Integer = 0, Optional bPers_Emailadresse As Boolean = False) As Boolean

On Error GoTo sprFehler



Dim strParameter As String
Dim strFehlermeldung As String
Dim strPers_Emailadresse As String

Dim rst As DAO.Recordset


'Fehler abfangen
If intFZ_ID = 0 And intFZO_ID = 0 Then GoTo sprFehler



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If

'Prüfen, ob die notwendigen Daten hinterlegt sind
If TempVars("DE_Ressource_URL").Value = vbNullString Then
   Call Erfolgsmeldung(2, "Es sind keine Anmeldedaten hinterlegt, um die Ressourcen / Auswahlmöglichkeiten online einer Freizeit zu hinterlegen!", 3, True, False)
   Exit Function
   End If



'Die Durchlaufschleife öffnen, damit jede Ressource online eingetragen werden kann
Select Case intAufrufart
       
       Case Is = 5
            Set rst = SPRecordset("Prod_Aufruf_Ressourcen", 1, intFZ_ID, intAufrufart, intRes_Kategorie)
            
       Case Is = 6
            Set rst = SPRecordset("Prod_Aufruf_Ressourcen", 1, intFZO_ID, intAufrufart)
            
       Case Else
            GoTo sprFehler

       End Select



With rst
     
     If .EOF Then GoTo sprFehler
     
     .MoveFirst
          
     Do Until .EOF
        
        If Leer(.Fields("Res_ID")) = True Then GoTo sprWeiter_ohne_ID
        
        strParameter = vbNullString
        strParameter = strParameter & "Benutzer=" & URLEncode(Benutzername, False, True, False, 1) & "&"
        strParameter = strParameter & "RES_ID=" & .Fields("Res_ID").Value & "&"
        strParameter = strParameter & "FZO_ID=" & intFZO_ID & "&"
        strParameter = strParameter & "FZ_ID=" & intFZ_ID & "&"
        strParameter = strParameter & "Pers_ID=" & .Fields("Pers_ID").Value & "&"
        
        
        'Die E-Mailadresse der Person ggf. herausfinden
        If bPers_Emailadresse = True Then
           If .Fields("Pers_ID").Value = 0 Or IsNull(.Fields("Pers_ID").Value) = True Then
              strFehlermeldung = "Bei einer oder mehrerer Gruppen ist noch kein Gruppenleiter bestimmt, " & _
                                 "oder der Gruppenleiter hat keine E-Mailadresse!" & vbCrLf & vbCrLf & _
                                 "Wenn online Gruppenmitglieder angemeldet werden sollen, kann kein " & _
                                 "E-Mailversand an den Gruppenleiter erfolgen!"
              Else
              On Error Resume Next
              strPers_Emailadresse = vbNullString
              strPers_Emailadresse = SPEmail(.Fields("Pers_ID").Value, 2)
              On Error GoTo sprFehler
              
              If strPers_Emailadresse = vbNullString Then
                 strFehlermeldung = "Bei einer oder mehrerer Gruppen ist noch kein Gruppenleiter bestimmt, " & _
                                    "oder der Gruppenleiter hat keine E-Mailadresse!" & vbCrLf & vbCrLf & _
                                    "Wenn online Gruppenmitglieder angemeldet werden sollen, kann kein " & _
                                    "E-Mailversand an den Gruppenleiter erfolgen!"
                 Else
                 strParameter = strParameter & "Pers_Emailadresse=" & strPers_Emailadresse & "&"
                 End If
              End If
           End If
        
        
        strParameter = strParameter & "XML_ID=" & .Fields("XML_ID").Value & "&"
        strParameter = strParameter & "Res_Sortierung=" & .Fields("Res_Sortierung").Value & "&"
        strParameter = strParameter & "Res_Zielgruppe=" & .Fields("Res_Zielgruppe").Value & "&"
        
        If Leer(.Fields("Res_Zugangscode").Value) = False Then
           strParameter = strParameter & "Res_Zugangscode=" & URLEncode(.Fields("Res_Zugangscode").Value, False, True, False, 1) & "&"
           End If
           
        strParameter = strParameter & "Res_nur_maennlich=" & CInt(.Fields("Res_nur_männlich").Value) & "&"
        strParameter = strParameter & "Res_nur_weiblich=" & CInt(.Fields("Res_nur_weiblich").Value) & "&"
        If Leer(.Fields("Res_Kategorie").Value) = False Then strParameter = strParameter & "Res_Kategorie=" & URLEncode(.Fields("Res_Kategorie").Value, False, True, False, 1) & "&"
        strParameter = strParameter & "Res_Titel=" & URLEncode(.Fields("Res_Titel").Value, False, False, False, 1) & "&"
        strParameter = strParameter & "Res_Buchung=" & CInt(.Fields("Res_Buchung").Value) & "&"
        strParameter = strParameter & "Res_Buchung_Betrag=" & .Fields("Res_Buchung_Betrag").Value & "&"
        strParameter = strParameter & "zz=" & Format(Time, "hhmmss")
        
        'Sonderzeichen bereinigen
        strParameter = Replace(strParameter, " ", "%20")

        
        'Jetzt über die Schnittstelle online stellen - Rückmeldung bei Fehler geben
        If Onlineschnittstelle(TempVars("DE_Ressource_URL").Value, 1, strParameter, "Ressourcen") < 0 Then
           Call Erfolgsmeldung(2, "Ressource mit Kategorie " & intRes_Kategorie & " mit ID " & .Fields("Res_ID").Value & " (" & .Fields("Res_Titel").Value & " ) konnte nicht online eingetragen werden!", 2, True, False)
           Exit Function
           End If
        
        
sprWeiter_ohne_ID:
        
        .MoveNext
        Loop
     
     .Close
     End With
          


Set rst = Nothing


   
   
sprEnde:
   
   
'Fehlermeldung ausgeben, falls während der Abarbeitung z.B. keine E-Mailadresse des Gruppenleiters vorhanden war
If Leer(strFehlermeldung) = False Then
   Meldung strFehlermeldung, vbExclamation, "Infofenster"
   End If
   
   
'Funktion erfolgreich ausgeführt
Ressourcen_online_stellen = True
   


On Error GoTo 0
Exit Function


sprFehler:


Ressourcen_online_stellen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Ressourcen_Modul", "Ressourcen_online_stellen", 0, Err.Description)

Set rst = Nothing


End Function




'---------------------------------------------------------------------------------------
' Prozedur        : Ressourcen_online_entfernen
' Autor           : Stefan
' Datum           : 22.06.2021
' Letzte Änderung : 22.06.2021
' Beschreibung    :
'---------------------------------------------------------------------------------------
'
Public Function Ressourcen_online_entfernen(intAufrufart As Integer, intErfolgsmeldung As Integer, intRes_ID As Long, intFZ_ID As Long, intFZO_ID As Long, intRes_Kategorie As Long) As Boolean
On Error GoTo sprFehler


Dim strParameter As String



'Prüfen, ob die Schlüssel für die signierten Aufrufe der Onlinekomponente hinterlegt sind
If Not Munus_Schluessel_vorhanden() Then
   Call Erfolgsmeldung(2, "Für die Onlineschnittstelle ist kein HMAC-Schlüssel hinterlegt (Datenbankmenü, Reiter Verband)", 2, True, False)
   Exit Function
   End If


'Prüfen, ob die notwendigen Daten hinterlegt sind - Stand: 06.05.2021
If Leer(TempVars("DE_Online_URL").Value) = True Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es sind keine Anmeldedaten hinterlegt, um eine Ressourcen online zu entfernen!", 1, True, False, vbInformation, "Fehlende Anmeldedaten")
   Exit Function
   End If


     
'Parameter zusammenstellen
strParameter = strParameter & "Aufrufart=" & intAufrufart & "&"
strParameter = strParameter & "Res_ID=" & intRes_ID & "&"
strParameter = strParameter & "FZ_ID=" & intFZ_ID & "&"
strParameter = strParameter & "FZO_ID=" & intFZO_ID & "&"
strParameter = strParameter & "Res_Kategorie=" & intRes_Kategorie

'Zeitangabe hinzufügen, um den Internetcache zu umgehen
strParameter = strParameter & "&zz=" & Format(Time, "hhmmss")


'Jetzt den Löschvorgang durchführen
If Onlineschnittstelle("ressourcen_delete.php", 1, strParameter, "Ressourcen") < 1 Then
   Call Erfolgsmeldung(2, "Fehler beim Entfernen der Ressourcen aus der Onlinekomponente!", 2, True, False)
   Exit Function
   End If



'Jetzt die Erfolgsmeldung ausgeben
Call Erfolgsmeldung(intErfolgsmeldung, "Die Ressourcen wurde erfolgreich aus der Onlinedatenbank entfernt!", 0, True, False)
 
   
'Funktion erfolgreich ausgeführt
Ressourcen_online_entfernen = True
   
   
Exit Function
   
   
sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Ressourcen_Modul", "Ressourcen_online_entfernen")
Ressourcen_online_entfernen = False
   
   
End Function




'---------------------------------------------------------------------------------------
' Prozedur       : Auswahlmöglichkeit_Menü_aufrufen
' Autor          : Stefan
' Datum          : 26.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Sub Auswahlmöglichkeit_Menü_aufrufen(intRes_ID As Long)


On Error GoTo sprFehler



'Jetzt das Formular mit dem Datensatz aufrufen
If intRes_ID > 0 Then
   
   'Datengrundlage für die Zielgruppe erstellen
   If Abfrage_existiert("ptProd_Aufruf_Katalogwerte_4") = False Then
      If SPRecordsource("Prod_Aufruf_Katalogwerte", "_4", 1, 4) = "" Then GoTo sprFehler
      End If
   
   'Die Teilnehmerliste erzeugen
   If SPRecordsource("Prod_Aufruf_Ressourcen_Personenliste", "", intRes_ID, 1) = "" Then GoTo sprFehler
   
   'Formular laden
   DoCmd.OpenForm "Auswahlmöglichkeit Menü", acNormal, , , acFormEdit, acHidden
   
   
   'Die Felder des Formulars mit Daten befüllen lassen
   If Formular_füllen(Forms("Auswahlmöglichkeit Menü"), "Prod_Aufruf_Ressourcen", intRes_ID) = False Then Exit Sub
   
   'Felder sperren, falls nur im Lesemodus geöffnet
   If isloaded("Freizeit Menü") = True Then
      If Forms("Freizeit Menü").Aufrufart.Value = 0 Then
         If Formular_Felder_sperren(Forms("Auswahlmöglichkeit Menü")) = False Then GoTo sprFehler
         End If
      End If
   
   
   'Voreinstellungen
   Call Voreinstellungen_Ressourcen_Einzeltreffer(Forms("Auswahlmöglichkeit Menü"))
   
   'Filter setzen
   Call Auswahlmöglichkeit_Menü_aktualisieren("Personen", True)
   
   
   'Jetzt noch sichtbar schalten
   Forms("Auswahlmöglichkeit Menü").visible = True
   
   Else
   
   'Fehlermeldung ausgeben
   Call Erfolgsmeldung(2, "Fehler beim Öffnen des 'Auswahlmöglichkeit Menü'!", 1, True, False)
   
   'Ggf. fehlerhaft geöffnetes Menü schließen
   On Error Resume Next
   DoCmd.Close acForm, "Auswahlmöglichkeit Menü", acSaveNo
   
   Exit Sub
   
   End If






On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume
   
Call Fehler("Ressourcen_Modul", "Auswahlmöglichkeit_Menü_aufrufen", 0, Err.Description)



End Sub





'---------------------------------------------------------------------------------------
' Prozedur       : Auswahlmöglichkeit_Menü_aktualisieren
' Autor          : Stefan
' Datum          : 27.05.2017
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Sub Auswahlmöglichkeit_Menü_aktualisieren(strReiter As String, Optional bFilterNeu As Boolean = False)

On Error GoTo sprFehler

Dim strFilter As String
Dim strFilterTemp As String



'Fehler abfangen
If strReiter = vbNullString Then Exit Sub
If isloaded("Auswahlmöglichkeit Menü") = False Then Exit Sub



'Den entsprechenden Reiter des Auswahlmöglichkeiten-Menüs aktualisieren
Select Case strReiter

       Case Is = "Personen"
            
            If Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter = vbNullString Or bFilterNeu = True Then
               
               'Filter zusammenstellen
               strFilter = "PersFZ_ID>0"
               
               If Forms("Auswahlmöglichkeit Menü").Res_nur_männlich.Value = -1 Then strFilter = strFilter & " AND Pers_Geschlecht=10"
               If Forms("Auswahlmöglichkeit Menü").Res_nur_weiblich.Value = -1 Then strFilter = strFilter & " AND Pers_Geschlecht=20"
               
               strFilterTemp = Forms("Auswahlmöglichkeit Menü").Res_Zielgruppe.Value
               
               If Len(strFilterTemp) < 4 Then GoTo sprWeiter
               
               If Mid(strFilterTemp, 2, 1) = 1 And Mid(strFilterTemp, 3, 1) = 1 And Mid(strFilterTemp, 4, 1) = 1 Then strFilter = strFilter & " AND PersFZ_Status_Person>=100 AND PersFZ_Status_Person<400"
               If Mid(strFilterTemp, 2, 1) = 1 And Mid(strFilterTemp, 3, 1) = 1 And Mid(strFilterTemp, 4, 1) = 0 Then strFilter = strFilter & " AND PersFZ_Status_Person>=100 AND PersFZ_Status_Person<300"
               If Mid(strFilterTemp, 2, 1) = 1 And Mid(strFilterTemp, 3, 1) = 0 And Mid(strFilterTemp, 4, 1) = 0 Then strFilter = strFilter & " AND PersFZ_Status_Person>=100 AND PersFZ_Status_Person<200"
               If Mid(strFilterTemp, 2, 1) = 1 And Mid(strFilterTemp, 3, 1) = 0 And Mid(strFilterTemp, 4, 1) = 1 Then strFilter = strFilter & " AND (PersFZ_Status_Person<200 OR PersFZ_Status_Person>399)"
               If Mid(strFilterTemp, 2, 1) = 0 And Mid(strFilterTemp, 3, 1) = 1 And Mid(strFilterTemp, 4, 1) = 1 Then strFilter = strFilter & " AND PersFZ_Status_Person>=200 AND PersFZ_Status_Person<400"
               If Mid(strFilterTemp, 2, 1) = 0 And Mid(strFilterTemp, 3, 1) = 1 And Mid(strFilterTemp, 4, 1) = 0 Then strFilter = strFilter & " AND PersFZ_Status_Person>=200 AND PersFZ_Status_Person<300"
               If Mid(strFilterTemp, 2, 1) = 0 And Mid(strFilterTemp, 3, 1) = 0 And Mid(strFilterTemp, 4, 1) = 1 Then strFilter = strFilter & " AND PersFZ_Status_Person>=300 AND PersFZ_Status_Person<400"
               
sprWeiter:
               
               If Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_unverbucht.Value = True Then strFilter = strFilter & " AND Status_gebucht=0"
               
               If Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Zusatzfilter.Value = True Then
                  If Not Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Nachname.Value = vbNullString And _
                     IsNull(Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Nachname.Value) = False Then
                     strFilter = strFilter & " AND Pers_Nachname LIKE " & SQLSuchstring(Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Nachname.Value)
                     End If

                  If Not Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Vorname.Value = vbNullString And _
                     IsNull(Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Vorname.Value) = False Then
                     strFilter = strFilter & " AND Pers_Vorname LIKE " & SQLSuchstring(Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter_Vorname.Value)
                     End If
                                    
                  End If
               
               Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter = strFilter
               Else
               Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter = Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.Filter
               End If
      
            If Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.FilterOn = False Then Forms("Auswahlmöglichkeit Menü").Auswahlmöglichkeit_Unterformular_Personen.Form.FilterOn = True


       End Select









On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Ressourcen_Modul", "Auswahlmöglichkeit_Menü_aktualisieren", 0, Err.Description)


End Sub