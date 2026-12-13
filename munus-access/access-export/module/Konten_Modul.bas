Option Compare Database
Option Explicit


Public intSucheKto_ID As Variant
Public strSucheKto_Nr As Variant
Public strSucheKto_BLZ As Variant
Public strSucheKto_IBAN As Variant
Public strSucheKto_BIC As Variant
Public strKto_Bank As Variant
Public strKto_Bank_Ort As Variant
Public bSucheKto_aktuell As Variant



'------------------------------------------------------------------------------------------
' Prozedur        : Aufruf_Kontomenü
' Autor           : Stefan
' Datum           : 18.07.2019
' Letzte Änderung : 18.07.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Aufruf_Kontomenü(intKto_ID As Long)

On Error GoTo sprFehler



'Erst die übergebene ID prüfen
If SPCount("Kto_ID", "Konten", "Kto_ID=" & intKto_ID) = 0 Then
   Call Erfolgsmeldung(2, "Die übergebene ID des Kontos ist nicht existent - ggf. wurde das Konto zwischenzeitlich schon gelöscht?", 3, True, False)
   GoTo sprAusstieg
   End If


'Falls das Konto-Menü noch geöffnet war, jetzt schließen
If isloaded("Konto Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Konto Menü").Datenänderung.Value, 2, "Konto Menü") = False Then GoTo sprAusstieg

   DoCmd.Close acForm, "Konto Menü", acSaveYes
   End If



'Datenaufruf für die Nutzer des Kontos
If SPRecordsource("Prod_Aufruf_Konto_Nutzer", "", intKto_ID) = "" Then GoTo sprFehler

'Datenaufruf für die Umsätze des Kontos
If SPRecordsource("Prod_Aufruf_Konto_Umsätze", "", intKto_ID, Format(Date, "yyyy") & "0101", Format(Date, "yyyy") & "1231") = "" Then GoTo sprFehler


'Das Konto-Menü versteckt öffnen
DoCmd.OpenForm "Konto Menü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Konto Menü"), "Prod_Aufruf_Konto", intKto_ID) = False Then Exit Sub

'Jetzt das Formular anzeigen
Forms("Konto Menü").visible = True



sprAusstieg:


On Error GoTo 0
Exit Sub

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Konten_Modul", "Aufruf_Kontomenü", 0, Err.Description)


End Sub





'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Konto_suchen
' Autor           : Stefan
' Datum           : 23.02.2018
' Letzte Änderung : 30.01.2020
' Beschreibung    : Sucht Konten anhand der übergebenen Parameter und zeigt die Treffer an
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Konto_suchen(strHauptformular As String, strUnterformular As String, strEinfachtreffer As String, strMehrfachtreffer As String, _
                                      intAufrufart As Integer, bKonto_anlegen As Boolean, _
                                      intVerknüpfungsart As Integer, intErfolgsmeldung As Integer, _
                                      Optional intKto_ID As Variant, Optional strKto_Inhaber As Variant, Optional strKto_Nr As Variant, Optional strKto_BLZ As Variant, _
                                      Optional strKto_IBAN As Variant, Optional strKto_BIC As Variant, Optional strKto_Bank As Variant, _
                                      Optional strKto_Bank_Ort As Variant, Optional bKto_aktuell As Variant, _
                                      Optional intID As Variant) As Boolean

On Error GoTo sprFehler


Dim rst As DAO.Recordset



'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intKto_ID) And IsNull(strKto_Nr) And IsNull(strKto_BLZ) And IsNull(strKto_IBAN) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein relevantes Suchkriterium (ID, Konto-Nr, Bankleitzahl oder IBAN) ausgewählt sein!", 1, True, False)
   Exit Function
   End If



'Die Suchanfrage starten - zuletzt geändert am: 19.07.2019
If SPRecordsource("Prod_Suche_Konto", "", intSucheKto_ID, Null, strSucheKto_Nr, strSucheKto_BLZ, _
                  strSucheKto_IBAN, strSucheKto_BIC, strKto_Bank, strKto_Bank_Ort, Null, Null, bSucheKto_aktuell, TempVars("Benutzer_ID").Value, intID, _
                  intVerknüpfungsart, CInt(bKonto_anlegen)) = "" Then GoTo sprFehler


'Jetzt den Recordset laden
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Konto", dbOpenDynaset)


With rst
     
     'Falls kein Treffer gefunden wurde, dann aussteigen
     If .EOF Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Kein Suchtreffer - auch die alternative Suche bringt keine Ergebnisse!", 1, True, False)
        GoTo sprEnde
        End If
        
     'Es wurden Treffer gefunden - auswerten
     .MoveLast
     .MoveFirst
     
     
     'Es wurden zu viele Suchtreffer gefunden
     If .RecordCount > 100 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Über 100 Suchtreffer - bitte schränken Sie die Suche weiter ein!", 1, True, False)
        GoTo sprEnde
        End If
        
     'Es handelt sich um einen neu erstellten Datensatz - dann direkt aufrufen
     If .RecordCount = 1 And .Fields("Kto_ID_neu").Value > 0 Then
        If UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular, strUnterformular, strEinfachtreffer, "Prod_Aufruf_Konto", .Fields("Kto_ID_neu").Value, intAufrufart) = False Then Exit Function
        Call Erfolgsmeldung(intErfolgsmeldung, "Ein neues Konto wurde angelegt und die Person mit diesem verknüpft!", 1, True, False)
        GoTo sprEnde
        End If
        
         
     'Es wurden Treffer gefunden - Zielformular einstellen
     Forms(strHauptformular).Controls(strUnterformular).SourceObject = strMehrfachtreffer
     
     'Buttons ein- oder ausblenden
     If bKonto_anlegen = False Then Forms(strHauptformular).Controls(strUnterformular).Form.Button_gehe_zu.SetFocus
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Neu.visible = bKonto_anlegen
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.visible = bKonto_anlegen
        
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere Konten gefunden. Bitte wählen Sie das zutreffende Konto mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                      
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde ein Konto gefunden. Falls dieses zutreffend ist, wählen Sie das Konto mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde kein Konto gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Konten gefunden - die alternative Suche ergab jedoch einen möglichen Treffer.", 0, True, False)
        End If
     
     
sprEnde:
     
     .Close
     End With
   
   
   
Set rst = Nothing
        
   
Funktion_Konto_suchen = True
  


On Error GoTo 0
Exit Function

sprFehler:


If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Konten_Modul", "Funktion_Konto_suchen", 0, Err.Description)


End Function




'------------------------------------------------------------------------------------------
' Prozedur        : Filter_Konto_Umsätze
' Autor           : Stefan
' Datum           : 13.08.2019
' Letzte Änderung : 13.08.2019
' Beschreibung    :
'------------------------------------------------------------------------------------------
'
Sub Filter_Konto_Umsätze(bFilter_setzen As Boolean)
On Error GoTo sprFehler



If bFilter_setzen = True Then

   If Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Absender.Value <> vbNullString And IsNull(Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Absender.Value <> vbNullString) = False Then
      Forms("Konto Menü").Unterformular_Umsätze.Form.Filter = Forms("Konto Menü").Unterformular_Umsätze.Form.Filter & _
                                                                 " AND Ums_Auftraggeber LIKE '%" & Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Absender.Value & "%'"
      End If


   If Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value <> vbNullString And IsNull(Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value <> vbNullString) = False Then
      Forms("Konto Menü").Unterformular_Umsätze.Form.Filter = Forms("Konto Menü").Unterformular_Umsätze.Form.Filter & _
                                                                 " AND Ums_Verwendungszweck LIKE '%" & Forms("Konto Menü").Unterformular_Umsätze.Form.Filter_Verwendungszweck.Value & "%'"
      End If
      
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter_löschen.visible = True
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter_löschen.SetFocus
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter.visible = False
      
   Else
   
   Forms("Konto Menü").Unterformular_Umsätze.Form.Filter = "Ums_ID>0"
   
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter.visible = True
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter.SetFocus
   Forms("Konto Menü").Unterformular_Umsätze.Form.Button_Filter_löschen.visible = False
   
   End If



If Forms("Konto Menü").Unterformular_Umsätze.Form.FilterOn = False Then Forms("Konto Menü").Unterformular_Umsätze.Form.FilterOn = True

Exit Sub

sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Konten_Modul", "Filter_Konto_Umsätze")

End Sub