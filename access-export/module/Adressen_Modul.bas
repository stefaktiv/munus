Option Compare Database
Option Explicit


'Adressvariablen
Public intSucheAdr_ID As Variant
Public strSucheAdr_Straße As Variant
Public intSucheAdr_Nr_von As Variant
Public intSucheAdr_Nr_bis As Variant
Public strSucheAdr_Buchstabe As Variant
Public strSucheAdr_PLZ As Variant
Public strSucheAdr_Ort As Variant
Public strSucheAdr_Land As Variant
Public strSucheAdr_Zusatz As Variant
Public bSucheAdr_aktuell As Variant
'
'



'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Adressmenü
' Autor          : Stefan
' Datum          : 23.02.2015
' Beschreibung   : Ruft das Adressemenü für eine Anschrift auf
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Adressmenü(intAdr_ID As Long)


On Error GoTo sprFehler


'Erst die übergebene ID prüfen
If SPCount("Adr_ID", "Adressen", "Adr_ID=" & intAdr_ID) = 0 Then
   Call Erfolgsmeldung(2, "Die übergebene ID der Adresse ist nicht existent - ggf. wurde die Adresse zwischenzeitlich schon gelöscht?", 3, True, False, vbExclamation, "Fehlermeldung")
   GoTo sprAusstieg
   End If


'Falls das Adressmenü noch geöffnet war, jetzt schließen
If isloaded("Adresse Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Adresse Menü").Datenänderung.Value, 2, "Adresse Menü") = False Then GoTo sprAusstieg

   DoCmd.Close acForm, "Adresse Menü", acSaveYes
   End If


'Datenaufruf für die Nutzer der Adresse
If SPRecordsource("Prod_Aufruf_Adresse_Nutzer", "", intAdr_ID) = "" Then GoTo sprFehler

'Das Adressmenü versteckt öffnen
DoCmd.OpenForm "Adresse Menü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Adresse Menü"), "Prod_Aufruf_Adresse", intAdr_ID) = False Then Exit Sub

'Jetzt das Formular anzeigen
Forms("Adresse Menü").visible = True


sprAusstieg:

On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Adressen_Modul", "Aufruf_Adressmenü", 0, Err.Description)

End Sub


'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Adresse_suchen
' Autor           : Stefan
' Datum           : 17.09.2013
' Letzte Änderung : 30.01.2020
' Beschreibung    : Sucht eine Adresse und gibt die Treffer aus
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Adresse_suchen(strHauptformular As String, strUnterformular As String, strEinfachtreffer As String, strMehrfachtreffer As String, _
                                        intAufrufart As Integer, bAdresse_anlegen As Boolean, _
                                        intVerknüpfungsart As Integer, intErfolgsmeldung As Integer, _
                                        Optional intAdr_ID As Variant, Optional strAdr_Straße As Variant, _
                                        Optional intAdr_Nr_von As Variant, Optional intAdr_Nr_bis As Variant, _
                                        Optional strAdr_Buchstabe As Variant, Optional strAdr_PLZ As Variant, _
                                        Optional strAdr_Ort As Variant, Optional strAdr_Land As Variant, _
                                        Optional strAdr_Zusatz As Variant, Optional bAdr_aktuell As Variant, _
                                        Optional intID As Variant) As Integer

On Error GoTo sprFehler


Dim rst As DAO.Recordset




'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intSucheAdr_ID) And IsNull(strSucheAdr_Straße) And IsNull(strSucheAdr_PLZ) And _
   IsNull(strSucheAdr_Ort) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein relevantes Suchkriterium (ID, Straße, PLZ oder Ort) ausgewählt sein!", 1, True, False)
   Exit Function
   End If



'Die Suchanfrage starten
If SPRecordsource("Prod_Suche_Adresse", "", intAdr_ID, strAdr_Straße, intAdr_Nr_von, intAdr_Nr_bis, strAdr_Buchstabe, _
                  strAdr_PLZ, strAdr_Ort, strAdr_Land, strAdr_Zusatz, bAdr_aktuell, TempVars("Benutzer_ID").Value, intID, _
                  intVerknüpfungsart, CInt(bAdresse_anlegen)) = "" Then GoTo sprFehler


'Jetzt den Recordset laden
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Adresse", dbOpenDynaset)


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
        
        
     'Sonderbehandlung für Datenimport
     If strHauptformular = "Import Menü" Then
        If .RecordCount = 1 And .Fields("Adr_ID_neu").Value > 0 Then
           Forms("Import Menü").Adr_ID.Value = .Fields("Adr_ID_neu").Value
           Forms("Import Menü").PersAdr_ID.Value = .Fields("PersAdr_ID_neu").Value
           Call Datenimport_Farbe_Adresse_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        If .RecordCount = 1 And .Fields("Alternativtreffer").Value = 0 Then
           Forms("Import Menü").Adr_ID.Value = .Fields("Adr_ID").Value
           Forms("Import Menü").PersAdr_ID.Value = .Fields("PersAdr_ID_neu").Value
           Call Datenimport_Farbe_Adresse_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        'Die Seite für die Adresse einblenden
        Call Datenimport_Importmenü_einstellen(True, True, False, False, True, False, False, False, False, False, True, True, True, False, True, False, False)
        Forms("Import Menü").Datenimport_Seite_Adresse.SetFocus
        
        End If
        
        
        
     'Es handelt sich um einen neu erstellten Datensatz - dann direkt aufrufen
     If .RecordCount = 1 And .Fields("Adr_ID_neu").Value > 0 Then
        If UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular, strUnterformular, strEinfachtreffer, "Prod_Aufruf_Adresse", .Fields("Adr_ID_neu").Value, intAufrufart) = False Then Exit Function
        Call Erfolgsmeldung(intErfolgsmeldung, "Eine neue Adresse wurde angelegt und die Person mit dieser verknüpft!", 1, True, False)
        GoTo sprEnde
        End If
        
         
     'Es wurden Treffer gefunden - Zielformular einstellen
     Forms(strHauptformular).Controls(strUnterformular).SourceObject = strMehrfachtreffer
     
     'Buttons ein- oder ausblenden
     If bAdresse_anlegen = False Then Forms(strHauptformular).Controls(strUnterformular).Form.Button_gehe_zu.SetFocus
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Neu.visible = bAdresse_anlegen
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.visible = bAdresse_anlegen
        
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere Adressen gefunden. Bitte wählen Sie die zutreffende Adresse mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                      
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde eine Adresse gefunden. Falls diese zutreffend ist, wählen Sie die Adresse mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Adresse gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Adresse gefunden - die alternative Suche ergab jedoch einen möglichen Treffer.", 0, True, False)
        End If
     
     
sprEnde:
     
     .Close
     End With
   
   
   
Set rst = Nothing
   
Funktion_Adresse_suchen = 2
  
  
On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprEndeDatenimport:
     
rst.Close
Set rst = Nothing
 
Funktion_Adresse_suchen = 3


Exit Function

sprFehler:

Funktion_Adresse_suchen = 0

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Adressen_Modul", "Funktion_Adresse_suchen", 0, Err.Description)


End Function

'---------------------------------------------------------------------------------------
' Prozedur       : Funktion_Geoaufruf
' Autor          : Stefan
' Datum          : 12.02.2015
' Beschreibung   : Funktion zum Aufruf einer Adresse in Google Maps
'---------------------------------------------------------------------------------------
'
Function Funktion_Geoaufruf(strStraße As Variant, intHausnummer As Variant, _
                            strPLZ As Variant, strOrt As Variant) As Boolean

On Error GoTo sprFehler

Dim strLink As String


'Link zusammenstellen
strLink = "http://maps.google.de/maps?q="

If strStraße <> vbNullString And IsNull(strStraße) = False Then strLink = strLink & CNullString(strStraße) & "+"
If intHausnummer <> 0 And IsNull(intHausnummer) = False Then strLink = strLink & intHausnummer & "+"
If strPLZ <> vbNullString And IsNull(strPLZ) = False Then strLink = strLink & CNullString(strPLZ) & "+"
If strOrt <> vbNullString And IsNull(strOrt) = False Then strLink = strLink & CNullString(strOrt) & "&oe=utf-8"


If Linkaufruf(strLink, 2) = True Then
   Funktion_Geoaufruf = True
   Exit Function
   End If


Exit Function



sprFehler:
If Fehler_Entwickler() = True Then Stop: Resume
Call Fehler("Adressen_Modul", "Funktion_Geoaufruf")
Funktion_Geoaufruf = False

End Function

'---------------------------------------------------------------------------------------
' Prozedur       : Straßenbereinigung
' Autor          : Stefan Bauer
' Datum          : 22.11.2013
' Beschreibung   : Ändert Abkürzungen bei Straßennamen in die ausgeschriebene Form
'---------------------------------------------------------------------------------------
'
Function Straßenbereinigung(varStraße As Variant) As Variant

On Error GoTo sprFehler


'Bei übergebenen Nullwert aussteigen
If IsNull(varStraße) = True Then
   Straßenbereinigung = Null
   Exit Function
   End If

'Bei übergebenen Leerstring aussteigen
If varStraße = vbNullString Then
   Straßenbereinigung = vbNullString
   Exit Function
   End If


'Bei sehr kurzen Suchstrings aussteigen
If Len(varStraße) < 4 Then
   Straßenbereinigung = varStraße
   Exit Function
   End If



'Jetzt die Werte überprüfen und Abkürzungen bereinigen
If Mid$(varStraße, Len(varStraße) - 3, 4) = "str." Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 4) & "straße"
   Exit Function
   End If

If Mid$(varStraße, Len(varStraße) - 3, 4) = "Str." Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 4) & "Straße"
   Exit Function
   End If

If Mid$(varStraße, Len(varStraße) - 2, 3) = "str" Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 3) & "straße"
   Exit Function
   End If

If Mid$(varStraße, Len(varStraße) - 2, 3) = "Str" Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 3) & "Straße"
   Exit Function
   End If

If Mid$(varStraße, Len(varStraße) - 2, 3) = "Pl." Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 3) & "Platz"
   Exit Function
   End If

If Mid$(varStraße, Len(varStraße) - 2, 3) = "pl." Then
   Straßenbereinigung = Mid$(varStraße, 1, Len(varStraße) - 2) & "platz"
   Exit Function
   End If



'Falls nicht geändert wurde, ursprünglichen Wert zurückgeben
Straßenbereinigung = varStraße


Exit Function


sprFehler:
Call Fehler("Adressen_Modul", "Straßenbereinigung", 0, vbNullString)

Straßenbereinigung = varStraße


End Function