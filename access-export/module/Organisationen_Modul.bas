Option Compare Database
Option Explicit



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Organisationmenü
' Autor          : Stefan Bauer
' Datum          : 09.12.2014
' Beschreibung   : Ruft das Organisationmenü auf
'---------------------------------------------------------------------------------------
'
Public Function Aufruf_Organisationsmenü(intOrg_ID As Long, intAufrufart As Integer) As Boolean

On Error GoTo sprFehler




'Fehler abfangen
If SPCount("Org_ID", "Organisationen", "Org_ID=" & intOrg_ID) = 0 Or intOrg_ID = 0 Then
   Call Erfolgsmeldung(2, "Fehler! es wurde keine gültige ID der Organisation übergeben! Bitte versuchen Sie es noch einmal...", 2, True, False)
   Aufruf_Organisationsmenü = True
   Exit Function
   End If


'Die Datengrundlage für die Unterformulare laden
If SPRecordsource("Prod_Aufruf_PersAdr", "_Org", intOrg_ID, , 5) = vbNullString Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersEmail", "_Org", intOrg_ID, , 5) = vbNullString Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersKto", "_Org", intOrg_ID, , 5) = vbNullString Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_PersTel", "_Org", intOrg_ID, , 5) = vbNullString Then GoTo sprFehler
If SPRecordsource("Prod_Aufruf_OrgPers", vbNullString, intOrg_ID) = vbNullString Then GoTo sprFehler

'Falls der Benutzer Buchaltungsdaten sehen darf, dann diese jetzt laden
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = -1 Then
   If SPRecordsource("Prod_Aufruf_Organisation_Buchungen", "", 1, intOrg_ID, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler
   End If



'Das Organisationmenü versteckt öffnen
DoCmd.OpenForm "Organisation Menü", acNormal, , , acFormEdit, acHidden

'Die Aufrufart übergeben
Forms("Organisation Menü").Aufrufart.Value = intAufrufart

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Organisation Menü"), "Prod_Aufruf_Organisation", intOrg_ID) = False Then Exit Function

'Die Dropdownfelder auswählen
Forms("Organisation Menü").Org_Art_Klartext.Value = Forms("Organisation Menü").Org_Art.Value
Forms("Organisation Menü").Org_Rechtsform_Klartext.Value = Forms("Organisation Menü").Org_Rechtsform.Value


'Die Beschriftung der Unterformulare anpassen
If UFO_nach_Aufrufart("Organisation Menü", "Unterformular_Adressen", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Organisation Menü", "Unterformular_Email", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Organisation Menü", "Unterformular_Konto", intAufrufart) = False Then Exit Function
If UFO_nach_Aufrufart("Organisation Menü", "Unterformular_Telefon", intAufrufart) = False Then Exit Function


'Die Datengrundlage für die verknüpften Entitäten setzen
Forms("Organisation Menü").Unterformular_Adressen.Form.RecordSource = "ptProd_Aufruf_PersAdr_Org"
Forms("Organisation Menü").Unterformular_Email.Form.RecordSource = "ptProd_Aufruf_PersEmail_Org"
Forms("Organisation Menü").Unterformular_Konto.Form.RecordSource = "ptProd_Aufruf_PersKto_Org"
Forms("Organisation Menü").Unterformular_Telefon.Form.RecordSource = "ptProd_Aufruf_PersTel_Org"


'Jetzt das Organisationsmenü anpassen
If intAufrufart = 0 Then Forms("Organisation Menü").Button_Übernehmen.SetFocus
Forms("Organisation Menü").Button_Abbrechen.enabled = CBool(intAufrufart)
Forms("Organisation Menü").Button_Löschen.enabled = CBool(intAufrufart)
Forms("Organisation Menü").Button_Abbrechen.visible = CBool(intAufrufart)
Forms("Organisation Menü").Button_Löschen.visible = CBool(intAufrufart)


If intAufrufart = 0 Then
   Forms("Organisation Menü").Button_Übernehmen.Caption = "Schließen"
   Forms("Organisation Menü").Unterformular_Personen.Form.Button_Art_ändern.visible = False
   Forms("Organisation Menü").Unterformular_Personen.Form.Button_Neu.visible = False
   Forms("Organisation Menü").Unterformular_Personen.Form.Button_Löschen.visible = False
   Else
   Forms("Organisation Menü").Button_Übernehmen.Caption = "Übernehmen"
   End If



'Den Reiter für die Buchhaltung ausblenden, falls der Benutzer nicht das nötige Recht dazu hat
If TempVars("Benutzer_Buchhaltungsdaten_sehen").Value = -1 Then
   Forms("Organisation Menü").Unterformular_Buchhaltung.Form.Filter = "BUA_ID>0"
   Forms("Organisation Menü").Unterformular_Buchhaltung.Form.FilterOn = True
   Forms("Organisation Menü").Reiter_Buchhaltung.visible = True
   Else
   Forms("Organisation Menü").Reiter_Buchhaltung.visible = False
   End If



'Jetzt das Formular anzeigen
Forms("Organisation Menü").visible = True



'Funktion erfolgreich durchlaufen
Aufruf_Organisationsmenü = True



On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Organisationen_Modul", "Aufruf_Organisationsmenü", 0, Err.Description)


End Function



'---------------------------------------------------------------------------------------
' Prozedur       : Organisation_suchen
' Autor          : Stefan
' Datum          : 17.05.2018
' Beschreibung   :
'---------------------------------------------------------------------------------------
'
Public Function Organisation_Suchen(varZielformular As Variant, _
                                    strMehrfachtreffer As String, _
                                    intAufrufart As Integer, _
                                    Optional intOrg_ID As Variant, _
                                    Optional strOrg_Name As Variant, _
                                    Optional intOrg_Art As Variant, _
                                    Optional strOrg_Rechtsform As Variant) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset




'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intOrg_ID) And IsNull(strOrg_Name) And IsNull(intOrg_Art) And IsNull(strOrg_Rechtsform) Then
   Call Erfolgsmeldung(2, "Es muss mindestens ein Suchkriterium ausgewählt sein!", 1, True, False)
   GoTo sprAusstieg
   End If




'Jetzt die Suchabfrage starten
If SPRecordsource("Prod_Suche_Organisationen", "", intOrg_ID, strOrg_Name, intOrg_Art, strOrg_Rechtsform, TempVars("Benutzer_ID").Value, intAufrufart) = "" Then GoTo sprFehler

'Suchergebnis abrufen
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Organisationen", dbOpenDynaset)


With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If .EOF Then
        Call Erfolgsmeldung(2, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
        
        Forms("Hauptmenü").Hauptmenü_Seite_Organisationen.SetFocus
        Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = False
        
        GoTo sprAusstieg
        
        End If


     .MoveLast
     .MoveFirst
     
     'Die Treffer auswerten
     Select Case .RecordCount
                
            'Es wurden über 100 Treffer gefunden - aussteigen
            Case Is > 100
                 Call Erfolgsmeldung(2, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)

            'Es wurden mehrere Treffer gefunden
            Case Is > 1
                    
                 Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                 Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                 Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                    
                 'Zielformular einstellen
                 varZielformular.SourceObject = strMehrfachtreffer
                 varZielformular.Form.Aufrufart = intAufrufart
                 
                 If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                 
                 If .Fields("Alternativtreffer").Value = 0 Then
                    Call Erfolgsmeldung(2, "Es wurden mehrere Organisationen gefunden. Bitte wählen Sie die zutreffende mit 'übernehmen' aus der Liste aus.", 0, True, False)
                    Else
                    Call Erfolgsmeldung(2, "Mit den ausgewählten Suchkriterien wurde keine Organisation gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 1, True, False)
                    End If
            
            
            'Es wurde genau ein Treffer gefunden
            Case Is = 1
                    
                 'Keine Alternativtreffer
                 If .Fields("Alternativtreffer").Value = 0 Then
                       
                    If .Fields("Org_ID_neu").Value > 0 Then
                       Organisation_Suchen = Aufruf_Organisationsmenü(rst.Fields("Org_ID_neu").Value, intAufrufart)
                       Call Erfolgsmeldung(2, "Die Organisation wurde nicht gefunden und daher neu angelegt", 1, True, False)
                       Else
                       Organisation_Suchen = Aufruf_Organisationsmenü(rst.Fields("Org_ID").Value, intAufrufart)
                       Call Erfolgsmeldung(2, "Mit den Suchkriterien wurde eine Organisation gefunden und direkt aufgerufen", 0, False, False)
                       End If
                       
                    Else
                    
                    Forms("Hauptmenü").Hauptmenü_Seite_Treffer.visible = True
                    Forms("Hauptmenü").Hauptmenü_Seite_Treffer.enabled = True
                    Forms("Hauptmenü").Hauptmenü_Seite_Treffer.SetFocus
                    
                    'Zielformular einstellen
                    varZielformular.SourceObject = strMehrfachtreffer
                 
                    If intAufrufart = 2 Then varZielformular.Form.Button_Neu.visible = True
                         
                    Call Erfolgsmeldung(2, "Es wurde genau ein Alternativtreffer gefunden - falls es sich nicht um die gesuchte Gemeinde " & _
                                        "handelt, bitte auf 'Neu' klicken, um eine neue Organisation zu erstellen!", 1, True, False)
                       
                    End If
 
               End Select
               
     
     .Close
     
     End With




sprAusstieg:


Set rst = Nothing

Organisation_Suchen = True


On Error GoTo 0
Exit Function

sprFehler:

Organisation_Suchen = False


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Organisationen_Modul", "Organisation_Suchen", 0, Err.Description)


End Function