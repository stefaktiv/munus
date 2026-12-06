Option Compare Database
Option Explicit

'Rufnummernvariablen
Public strRufnummerLöschenID As String
Public strIDPersZurRufnummer As String
Public strIDTelefon As String
Public strPrüfTelID As String
Public intRufnummerverknüpfungen As Integer

Public intSucheTel_ID As Variant
Public strSucheTel_Landesvorwahl As Variant
Public intSucheTel_Vorwahl As Variant
Public intSucheTel_Rufnummer As Variant
Public strSucheTel_Durchwahl As Variant
Public strSucheTel_Dienstlich As Variant
Public strSucheTel_Privat As Variant
Public strSucheTel_Handy As Variant
Public strSucheTel_Fax As Variant
Public bSucheTel_aktuell As Variant


'------------------------------------------------------------------------------------------
' Prozedur        : Funktion_Rufnummer_suchen
' Autor           : Stefan
' Datum           : 13.02.2015
' Letzte Änderung : 30.01.2020
' Beschreibung    : Sucht eine Rufnummer anhand von Suchparametern
'------------------------------------------------------------------------------------------
'
Public Function Funktion_Rufnummer_suchen(strHauptformular As String, strUnterformular As String, strEinfachtreffer As String, strMehrfachtreffer As String, _
                                          intAufrufart As Integer, bRufnummer_anlegen As Boolean, _
                                          intVerknüpfungsart As Integer, intErfolgsmeldung As Integer, _
                                          Optional intTel_ID As Variant, Optional strTel_Landesvorwahl As Variant, _
                                          Optional strTel_Vorwahl As Variant, Optional strTel_Rufnummer As Variant, _
                                          Optional strTel_Durchwahl As Variant, Optional bTel_Dienstlich As Variant, _
                                          Optional bTel_Privat As Variant, Optional bTel_Handy As Variant, _
                                          Optional bTel_Fax As Variant, Optional bTel_Aktuell As Variant, _
                                          Optional intID As Variant) As Integer

On Error GoTo sprFehler

Dim rst As DAO.Recordset



'Zu Beginn prüfen, ob überhaupt ein Filterkriterium ausgewählt wurde
If IsNull(intTel_ID) And IsNull(strTel_Landesvorwahl) And IsNull(strTel_Vorwahl) And _
   IsNull(strTel_Rufnummer) Then
   Call Erfolgsmeldung(intErfolgsmeldung, "Es muss mindestens ein relevantes Suchkriterium (ID, Vorwahl, Rufnummer) ausgewählt sein!", 1, True, False)
   Exit Function
   End If


'Die Suchanfrage starten
If SPRecordsource("Prod_Suche_Rufnummer", vbNullString, intTel_ID, strTel_Landesvorwahl, _
                  strTel_Vorwahl, strTel_Rufnummer, strTel_Durchwahl, bTel_Dienstlich, bTel_Privat, bTel_Handy, _
                  bTel_Fax, bTel_Aktuell, TempVars("Benutzer_ID").Value, intID, _
                  intVerknüpfungsart, CInt(bRufnummer_anlegen)) = "" Then GoTo sprFehler


'Jetzt den Recordset laden
Set rst = CurrentDb.OpenRecordset("ptProd_Suche_Rufnummer", dbOpenDynaset)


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
        If .RecordCount = 1 And .Fields("Tel_ID_neu").Value > 0 Then
           Forms("Import Menü").Tel_ID.Value = .Fields("Tel_ID_neu").Value
           Forms("Import Menü").PersTel_ID.Value = .Fields("PersTel_ID_neu").Value
           Call Datenimport_Farbe_Rufnummer_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        If .RecordCount = 1 And .Fields("Alternativtreffer").Value = 0 Then
           Forms("Import Menü").Tel_ID.Value = .Fields("Tel_ID").Value
           Forms("Import Menü").PersTel_ID.Value = .Fields("PersTel_ID_neu").Value
           Call Datenimport_Farbe_Rufnummer_einstellen(6750105, 6750105)
           GoTo sprEndeDatenimport
           End If
        
        'Die Seite für die Rufnummer einblenden
        If strUnterformular = "Datenimport_Unterformular_Telefon" Then
           Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, True, False, False, False, True, True, True, False, True, False, False)
           Forms("Import Menü").Datenimport_Seite_Telefon.SetFocus
           End If
           
        'Die Seite für die Handynummer einblenden
        If strUnterformular = "Datenimport_Unterformular_Handy" Then
           Call Datenimport_Importmenü_einstellen(True, True, False, False, False, False, False, True, False, False, True, True, True, False, True, False, False)
           Forms("Import Menü").Datenimport_Seite_Handy.SetFocus
           End If

        
        End If
        
        
     'Es handelt sich um einen neu erstellten Datensatz - dann direkt aufrufen
     If .RecordCount = 1 And .Fields("Tel_ID_neu").Value > 0 Then
        If UFO_nach_HFO_einstellen_Einfachtreffer(strHauptformular, strUnterformular, strEinfachtreffer, "Prod_Aufruf_Rufnummer", .Fields("Tel_ID_neu").Value, intAufrufart) = False Then Exit Function
        Call Erfolgsmeldung(intErfolgsmeldung, "Eine neue Rufnummer wurde angelegt und die Person mit dieser verknüpft!", 1, True, False)
        GoTo sprEnde
        End If
        
         
     'Es wurden Treffer gefunden - Zielformular einstellen
     Forms(strHauptformular).Controls(strUnterformular).SourceObject = strMehrfachtreffer
     
     'Buttons ein- oder ausblenden
     If bRufnummer_anlegen = False Then Forms(strHauptformular).Controls(strUnterformular).Form.Button_gehe_zu.SetFocus
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Neu.visible = bRufnummer_anlegen
     Forms(strHauptformular).Controls(strUnterformular).Form.Button_Übernehmen.visible = bRufnummer_anlegen
        
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurden mehrere Rufnummern gefunden. Bitte wählen Sie die zutreffende Rufnummer mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                      
     If .Fields("Alternativtreffer").Value = 0 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Es wurde eine Rufnummer gefunden. Falls diese zutreffend ist, wählen Sie die Rufnummer mit 'übernehmen' aus der Liste aus.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount > 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Rufnummer gefunden - die alternative Suche ergab jedoch mögliche Treffer.", 0, True, False)
        End If
                       
     If .Fields("Alternativtreffer").Value = -1 And .RecordCount = 1 Then
        Call Erfolgsmeldung(intErfolgsmeldung, "Mit den ausgewählten Suchkriterien wurde keine Rufnummer gefunden - die alternative Suche ergab jedoch einen möglichen Treffer.", 0, True, False)
        End If
     
     
sprEnde:
     
     .Close
     End With
   
   
   
Set rst = Nothing


Funktion_Rufnummer_suchen = 2

On Error GoTo sprFehler   'zurück zur Fehlerbehandlung (statt GoTo 0)
Exit Function


sprEndeDatenimport:
     
rst.Close
Set rst = Nothing
 
Funktion_Rufnummer_suchen = 3


Exit Function



sprFehler:

Funktion_Rufnummer_suchen = 0

If Fehler_Entwickler() = True Then Stop: Resume


   
Call Fehler("Rufnummern_Modul", "Funktion_Rufnummer_suchen", 0, Err.Description)


End Function





'---------------------------------------------------------------------------------------
' Prozedur       : Aufruf_Rufnummermenü
' Autor          : Stefan
' Datum          : 23.02.2015
' Beschreibung   : Ruft das Rufnummermenü mit einer ID auf
'---------------------------------------------------------------------------------------
'
Sub Aufruf_Rufnummermenü(intTel_ID As Long)


On Error GoTo sprFehler


'Erst die übergebene ID prüfen
If SPCount("Tel_ID", "Rufnummern", "Tel_ID=" & intTel_ID) = 0 Then
   Call Erfolgsmeldung(2, "Die übergebene ID der Rufnummer ist nicht existent - ggf. wurde die Rufnummer zwischenzeitlich schon gelöscht?", 3, True, False, vbExclamation, "Fehlermeldung")
   GoTo sprAusstieg
   End If


'Falls das Rufnummermenü noch geöffnet war, jetzt schließen
If isloaded("Rufnummer Menü") = True Then
   
   'Vorab noch prüfen, ob im bereits geöffneten Menü Daten geändert wurden, die noch nicht gespeichert sind
   If Abbruchwarnung(Forms("Rufnummer Menü").Datenänderung.Value, 2, "Rufnummer Menü") = False Then GoTo sprAusstieg
   
   DoCmd.Close acForm, "Rufnummer Menü", acSaveYes
   End If


'Datenaufruf für die Nutzer der Rufnummer
If SPRecordsource("Prod_Aufruf_Rufnummer_Nutzer", "", intTel_ID) = "" Then GoTo sprFehler

'Das Rufnummermenü versteckt öffnen
DoCmd.OpenForm "Rufnummer Menü", acNormal, , , acFormEdit, acHidden

'Die Felder des Formulars mit Daten befüllen lassen
If Formular_füllen(Forms("Rufnummer Menü"), "Prod_Aufruf_Rufnummer", intTel_ID) = False Then Exit Sub

'Jetzt das Formular anzeigen
Forms("Rufnummer Menü").visible = True


sprAusstieg:

On Error GoTo 0
Exit Sub



sprFehler:

Call Fehler("Rufnummern_Modul", "Aufruf_Rufnummermenü", 0, Err.Description)

End Sub